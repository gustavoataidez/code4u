#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if docker compose version >/dev/null 2>&1; then
    compose=(docker compose)
else
    compose=(docker-compose)
fi
db() {
    "${compose[@]}" -f dev/compose.yaml exec -T db mysql --protocol=socket \
        --user=root --password=dev-only-root-synthetic --batch --skip-column-names "$@"
}
fixture=code4u_migration_fixture
migration=api/migrations/production_migration.sql
db --execute="CREATE DATABASE $fixture"
trap 'db --execute="DROP DATABASE $fixture"' EXIT
db < dev/migration-fixture.sql
db "$fixture" < api/migrations/production_preflight.sql >/dev/null
apply() { db "$fixture" < "$migration"; }
query() { db "$fixture" --execute="$1"; }

query "UPDATE empresa SET nome='Empresa incorreta'"
if failure=$(apply 2>&1); then exit 1; fi
[[ $failure == *"Empresa Code4U esperada no ID 1"* ]]
[[ $(query "SHOW COLUMNS FROM empresa LIKE 'slug'") == '' ]]

query "UPDATE empresa SET nome='Agencia Code4U'; ALTER TABLE post ADD COLUMN id_empresa INT NULL; UPDATE post SET id_empresa=99"
if failure=$(apply 2>&1); then exit 1; fi
[[ $failure == *"Vínculo inconsistente: post/cliente"* ]]
[[ $(query "SELECT COALESCE(id_empresa,0) FROM cliente") == 0 ]]
[[ $(query "SELECT COUNT(*) FROM code4u_schema_migration") == 0 ]]

query "UPDATE post SET id_empresa=NULL"
apply
apply
db "$fixture" < api/migrations/production_post_validation.sql >/dev/null
[[ $(query "SELECT COUNT(*) FROM code4u_schema_migration") == 1 ]]
[[ $(query "SELECT CONCAT(nome,':',slug) FROM empresa") == 'Agencia Code4U:code4u' ]]
while read -r table; do
    [[ $(query "SELECT CONCAT(COUNT(*),':',MIN(id_empresa),':',MAX(id_empresa)) FROM $table") == '1:1:1' ]]
done < <(sed -n 's/^CREATE TABLE \([a-z_]*\) .*/\1/p' dev/migration-fixture.sql)
echo 'Preflight, rollback de DML, retomada e repetição verificados.'
