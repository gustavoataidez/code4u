-- Consulta única de leitura para phpMyAdmin / Percona 5.7.
-- Selecione o banco da aplicação antes de executar.
-- Usa as colunas confirmadas na validação anterior da empresa Code4U.

SELECT 'ambiente' AS categoria, 'servidor' AS item, NULL AS total, NULL AS problemas, CONCAT(COALESCE(DATABASE(),'SEM_BANCO'), ' / ', VERSION()) AS detalhe
UNION ALL
SELECT 'empresa', 'ID 1', COUNT(*), NULL, COALESCE(MAX(CONCAT(slug, ' / ', status)), 'NAO_ENCONTRADA') FROM empresa WHERE id_empresa=1
UNION ALL
SELECT 'estrutura', 'empresa', COUNT(*), NULL, '1=presente; 0=ausente ou sem visibilidade' FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa'
UNION ALL
SELECT 'estrutura', 'plano', COUNT(*), NULL, '1=presente; 0=ausente ou sem visibilidade' FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano'
UNION ALL
SELECT 'estrutura', 'plano_funcionalidade', COUNT(*), NULL, '1=presente; 0=ausente ou sem visibilidade' FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano_funcionalidade'
UNION ALL
SELECT 'estrutura', 'empresa_plano', COUNT(*), NULL, '1=presente; 0=ausente ou sem visibilidade' FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano'
UNION ALL
SELECT 'estrutura', 'auditoria_saas', COUNT(*), NULL, '1=presente; 0=ausente ou sem visibilidade' FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas'
UNION ALL
SELECT 'estrutura', 'code4u_schema_migration', COUNT(*), NULL, '1=presente; 0=ausente ou sem visibilidade' FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration'
UNION ALL
SELECT 'dados', 'usuario', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `usuario` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'cliente', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `cliente` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'post', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `post` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'midia_post', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `midia_post` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'story', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `story` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'midia_story', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `midia_story` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'relatorio', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `relatorio` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'fatura', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `fatura` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'dados', 'notificacao', COUNT(*), COALESCE(SUM(e.id_empresa IS NULL),0), CONCAT('Code4U=',COALESCE(SUM(x.id_empresa=1),0)) FROM `notificacao` x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL
SELECT 'relacao', 'post/cliente', COUNT(*), COALESCE(SUM(p.`id_cliente` IS NULL OR NOT (x.id_empresa <=> p.id_empresa)),0), 'total=registros examinados' FROM `post` x LEFT JOIN `cliente` p ON p.`id_cliente`=x.`id_cliente`
UNION ALL
SELECT 'relacao', 'story/cliente', COUNT(*), COALESCE(SUM(p.`id_cliente` IS NULL OR NOT (x.id_empresa <=> p.id_empresa)),0), 'total=registros examinados' FROM `story` x LEFT JOIN `cliente` p ON p.`id_cliente`=x.`id_cliente`
UNION ALL
SELECT 'relacao', 'relatorio/cliente', COUNT(*), COALESCE(SUM(p.`id_cliente` IS NULL OR NOT (x.id_empresa <=> p.id_empresa)),0), 'total=registros examinados' FROM `relatorio` x LEFT JOIN `cliente` p ON p.`id_cliente`=x.`id_cliente`
UNION ALL
SELECT 'relacao', 'fatura/cliente', COUNT(*), COALESCE(SUM(p.`id_cliente` IS NULL OR NOT (x.id_empresa <=> p.id_empresa)),0), 'total=registros examinados' FROM `fatura` x LEFT JOIN `cliente` p ON p.`id_cliente`=x.`id_cliente`
UNION ALL
SELECT 'relacao', 'midia_post/post', COUNT(*), COALESCE(SUM(p.`id_post` IS NULL OR NOT (x.id_empresa <=> p.id_empresa)),0), 'total=registros examinados' FROM `midia_post` x LEFT JOIN `post` p ON p.`id_post`=x.`id_post`
UNION ALL
SELECT 'relacao', 'midia_story/story', COUNT(*), COALESCE(SUM(p.`id_story` IS NULL OR NOT (x.id_empresa <=> p.id_empresa)),0), 'total=registros examinados' FROM `midia_story` x LEFT JOIN `story` p ON p.`id_story`=x.`id_story`
ORDER BY categoria, item;

