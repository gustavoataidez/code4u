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
SELECT 'usuario' AS tabela, COUNT(*) AS total FROM usuario
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'post', COUNT(*) FROM post
UNION ALL SELECT 'midia_post', COUNT(*) FROM midia_post
UNION ALL SELECT 'story', COUNT(*) FROM story
UNION ALL SELECT 'midia_story', COUNT(*) FROM midia_story
UNION ALL SELECT 'relatorio', COUNT(*) FROM relatorio
UNION ALL SELECT 'fatura', COUNT(*) FROM fatura
UNION ALL SELECT 'notificacao', COUNT(*) FROM notificacao;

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

-- 7) Verificar se o ID 1 já está ocupado, sem falhar se empresa ainda não existir.
SET @sql = IF(
  EXISTS (SELECT 1 FROM information_schema.TABLES
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'empresa'),
  'SELECT id_empresa, nome, slug, status FROM empresa WHERE id_empresa = 1',
  'SELECT NULL AS id_empresa, NULL AS nome, NULL AS slug, NULL AS status WHERE 1=0'
);
PREPARE stmt_preflight FROM @sql;
EXECUTE stmt_preflight;
DEALLOCATE PREPARE stmt_preflight;

-- Critérios para continuar:
-- - todas as tabelas operacionais esperadas existem;
-- - não há conflito conhecido com empresa.id_empresa = 1;
-- - o backup completo foi validado;
-- - a versão do servidor é compatível com InnoDB, JSON e prepared statements.
