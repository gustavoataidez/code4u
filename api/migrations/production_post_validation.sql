-- Code4U SaaS — post-validation de produção (SOMENTE LEITURA)
-- Execute após production_migration.sql.

SELECT VERSION() AS versao;

SELECT id_empresa, nome, slug, status
FROM empresa
WHERE id_empresa = 1;

SELECT 'usuario' AS tabela, COUNT(*) AS total, SUM(id_empresa IS NULL) AS sem_empresa FROM usuario
UNION ALL SELECT 'cliente', COUNT(*), SUM(id_empresa IS NULL) FROM cliente
UNION ALL SELECT 'post', COUNT(*), SUM(id_empresa IS NULL) FROM post
UNION ALL SELECT 'midia_post', COUNT(*), SUM(id_empresa IS NULL) FROM midia_post
UNION ALL SELECT 'story', COUNT(*), SUM(id_empresa IS NULL) FROM story
UNION ALL SELECT 'midia_story', COUNT(*), SUM(id_empresa IS NULL) FROM midia_story
UNION ALL SELECT 'relatorio', COUNT(*), SUM(id_empresa IS NULL) FROM relatorio
UNION ALL SELECT 'fatura', COUNT(*), SUM(id_empresa IS NULL) FROM fatura
UNION ALL SELECT 'notificacao', COUNT(*), SUM(id_empresa IS NULL) FROM notificacao;

SELECT 'post_cliente' AS verificacao, COUNT(*) AS inconsistentes
FROM post p JOIN cliente c ON c.id_cliente=p.id_cliente
WHERE p.id_empresa <> c.id_empresa OR p.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'story_cliente', COUNT(*)
FROM story s JOIN cliente c ON c.id_cliente=s.id_cliente
WHERE s.id_empresa <> c.id_empresa OR s.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'relatorio_cliente', COUNT(*)
FROM relatorio r JOIN cliente c ON c.id_cliente=r.id_cliente
WHERE r.id_empresa <> c.id_empresa OR r.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'fatura_cliente', COUNT(*)
FROM fatura f JOIN cliente c ON c.id_cliente=f.id_cliente
WHERE f.id_empresa <> c.id_empresa OR f.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'midia_post_pai', COUNT(*)
FROM midia_post m JOIN post p ON p.id_post=m.id_post
WHERE m.id_empresa <> p.id_empresa OR m.id_empresa IS NULL OR p.id_empresa IS NULL
UNION ALL SELECT 'midia_story_pai', COUNT(*)
FROM midia_story m JOIN story s ON s.id_story=m.id_story
WHERE m.id_empresa <> s.id_empresa OR m.id_empresa IS NULL OR s.id_empresa IS NULL;

SELECT u.id_usuario, u.id_empresa
FROM usuario u LEFT JOIN empresa e ON e.id_empresa=u.id_empresa
WHERE u.id_empresa IS NOT NULL AND e.id_empresa IS NULL;

SELECT TABLE_NAME, TABLE_TYPE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('empresa','plano','plano_funcionalidade','empresa_plano','auditoria_saas');

-- Aprovação: empresa 1 existe, sem_empresa = 0, inconsistentes = 0,
-- nenhum usuário aponta para empresa inexistente e as contagens batem com o preflight.
