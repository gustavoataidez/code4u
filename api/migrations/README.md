# Migrações SaaS

As migrações desta pasta são versionadas e devem ser executadas manualmente em homologação, após backup, nunca pelo request web.

Fluxo recomendado:

1. Exportar o banco completo.
2. Executar `001_saas_foundation.sql` em uma cópia de homologação.
3. Validar contagens, registros órfãos e funcionamento atual.
4. Só então repetir em produção, com janela de manutenção e plano de restauração.
5. Registrar a versão aplicada.

O rollback remove as tabelas novas, mas não remove automaticamente `id_empresa` das tabelas existentes, pois isso poderia causar perda de vínculos criados depois da migração.

Para execução controlada no phpMyAdmin, use os arquivos `production_preflight.sql`, `production_migration.sql`, `production_post_validation.sql` e o procedimento em `PRODUCAO.md`.
