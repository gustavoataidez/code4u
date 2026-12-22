-- Code4U SaaS — preflight de produção (SOMENTE LEITURA)
-- Execute antes de production_migration.sql no phpMyAdmin.

-- 1) Versão e engine do servidor.
SELECT VERSION() AS versao, @@version_comment AS ambiente,
       @@max_allowed_packet AS max_allowed_packet;

-- 2) Tabelas esperadas pelo sistema atual.
SELECT t.TABLE_NAME, t.ENGINE, t.TABLE_ROWS, t.TABLE_COLLATION
FROM information_schema.TABLES t
WHERE t.TABLE_SCHEMA = DATABASE()
  AND t.TABLE_NAME IN (
    'usuario','cliente','post','midia_post','story','midia_story',
    'relatorio','fatura','notificacao','comentario_post',
    'post_rede_social','story_rede_social','onboarding_item',
    'briefing_resposta','feedback_cliente','sugestao_cliente',
    'anexo_sugestao','perfil','rede_social'
  )
ORDER BY t.TABLE_NAME;

-- 3) Colunas relacionadas a empresa já existentes.
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND COLUMN_NAME IN ('id_empresa','id_cliente','id_usuario','id_post','id_story')
ORDER BY TABLE_NAME, COLUMN_NAME;

-- 4) Objetos SaaS já existentes.
SELECT TABLE_NAME, TABLE_TYPE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('empresa','plano','plano_funcionalidade','empresa_plano','auditoria_saas');

-- 5) Quantidades atuais para comparação pós-migration.
SELECT 'empresa' AS tabela, COUNT(*) AS total FROM empresa
UNION ALL SELECT 'cliente' AS tabela, COUNT(*) AS total FROM cliente
UNION ALL SELECT 'usuario' AS tabela, COUNT(*) AS total FROM usuario
UNION ALL SELECT 'post' AS tabela, COUNT(*) AS total FROM post
UNION ALL SELECT 'story' AS tabela, COUNT(*) AS total FROM story
UNION ALL SELECT 'relatorio' AS tabela, COUNT(*) AS total FROM relatorio
UNION ALL SELECT 'fatura' AS tabela, COUNT(*) AS total FROM fatura
UNION ALL SELECT 'midia_post' AS tabela, COUNT(*) AS total FROM midia_post
UNION ALL SELECT 'midia_story' AS tabela, COUNT(*) AS total FROM midia_story
UNION ALL SELECT 'comentario_post' AS tabela, COUNT(*) AS total FROM comentario_post
UNION ALL SELECT 'post_rede_social' AS tabela, COUNT(*) AS total FROM post_rede_social
UNION ALL SELECT 'story_rede_social' AS tabela, COUNT(*) AS total FROM story_rede_social
UNION ALL SELECT 'onboarding_item' AS tabela, COUNT(*) AS total FROM onboarding_item
UNION ALL SELECT 'briefing_resposta' AS tabela, COUNT(*) AS total FROM briefing_resposta
UNION ALL SELECT 'feedback_cliente' AS tabela, COUNT(*) AS total FROM feedback_cliente
UNION ALL SELECT 'sugestao_cliente' AS tabela, COUNT(*) AS total FROM sugestao_cliente
UNION ALL SELECT 'anexo_sugestao' AS tabela, COUNT(*) AS total FROM anexo_sugestao
UNION ALL SELECT 'notificacao' AS tabela, COUNT(*) AS total FROM notificacao;

-- 6) Situação atual das colunas id_empresa, sem assumir que já existam.
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND COLUMN_NAME = 'id_empresa'
  AND TABLE_NAME IN (
    'usuario','cliente','post','midia_post','story','midia_story',
    'relatorio','fatura','notificacao','comentario_post',
    'post_rede_social','story_rede_social','onboarding_item',
    'briefing_resposta','feedback_cliente','sugestao_cliente','anexo_sugestao'
  )
ORDER BY TABLE_NAME;

-- 7) Funciona com o schema legado e com colunas de execuções anteriores.
SELECT * FROM empresa WHERE id_empresa = 1;
SHOW GRANTS;
SHOW TABLES LIKE 'code4u_schema_migration';
