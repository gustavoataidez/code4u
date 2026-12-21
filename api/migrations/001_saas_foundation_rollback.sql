-- Code4U SaaS — rollback da migration 001.
-- Executar somente após backup e validação. Remove apenas a estrutura criada
-- pela migration; as colunas id_empresa exigem decisão explícita porque podem
-- receber dados de tenants novos.

DROP TABLE IF EXISTS auditoria_saas;
DROP TABLE IF EXISTS empresa_plano;
DROP TABLE IF EXISTS plano_funcionalidade;
DROP TABLE IF EXISTS plano;
DROP TABLE IF EXISTS empresa;

-- Não remover automaticamente id_empresa das tabelas existentes.
-- A remoção dessas colunas pode destruir vínculos de tenants futuros.
