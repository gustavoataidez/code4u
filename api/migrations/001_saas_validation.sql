-- Code4U SaaS — validação somente leitura da migration 001.
-- Execute em homologação. Este arquivo não contém INSERT, UPDATE, DELETE,
-- ALTER, CREATE ou DROP.

-- 1) Empresa MASTER esperada.
SELECT id_empresa, nome, slug, status
FROM empresa
WHERE id_empresa = 1;

-- 2) Quantidade de registros por empresa nas tabelas tenantizadas.
SELECT 'usuario' AS tabela, id_empresa, COUNT(*) AS total FROM usuario GROUP BY id_empresa
UNION ALL SELECT 'cliente', id_empresa, COUNT(*) FROM cliente GROUP BY id_empresa
UNION ALL SELECT 'post', id_empresa, COUNT(*) FROM post GROUP BY id_empresa
UNION ALL SELECT 'midia_post', id_empresa, COUNT(*) FROM midia_post GROUP BY id_empresa
UNION ALL SELECT 'story', id_empresa, COUNT(*) FROM story GROUP BY id_empresa
UNION ALL SELECT 'midia_story', id_empresa, COUNT(*) FROM midia_story GROUP BY id_empresa
UNION ALL SELECT 'relatorio', id_empresa, COUNT(*) FROM relatorio GROUP BY id_empresa
UNION ALL SELECT 'fatura', id_empresa, COUNT(*) FROM fatura GROUP BY id_empresa
UNION ALL SELECT 'notificacao', id_empresa, COUNT(*) FROM notificacao GROUP BY id_empresa
UNION ALL SELECT 'comentario_post', id_empresa, COUNT(*) FROM comentario_post GROUP BY id_empresa
UNION ALL SELECT 'post_rede_social', id_empresa, COUNT(*) FROM post_rede_social GROUP BY id_empresa
UNION ALL SELECT 'story_rede_social', id_empresa, COUNT(*) FROM story_rede_social GROUP BY id_empresa
UNION ALL SELECT 'onboarding_item', id_empresa, COUNT(*) FROM onboarding_item GROUP BY id_empresa
UNION ALL SELECT 'briefing_resposta', id_empresa, COUNT(*) FROM briefing_resposta GROUP BY id_empresa
UNION ALL SELECT 'feedback_cliente', id_empresa, COUNT(*) FROM feedback_cliente GROUP BY id_empresa
UNION ALL SELECT 'sugestao_cliente', id_empresa, COUNT(*) FROM sugestao_cliente GROUP BY id_empresa
UNION ALL SELECT 'anexo_sugestao', id_empresa, COUNT(*) FROM anexo_sugestao GROUP BY id_empresa;

-- 3) Registros sem empresa vinculada.
SELECT 'usuario' AS tabela, COUNT(*) AS sem_empresa FROM usuario WHERE id_empresa IS NULL
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente WHERE id_empresa IS NULL
UNION ALL SELECT 'post', COUNT(*) FROM post WHERE id_empresa IS NULL
UNION ALL SELECT 'midia_post', COUNT(*) FROM midia_post WHERE id_empresa IS NULL
UNION ALL SELECT 'story', COUNT(*) FROM story WHERE id_empresa IS NULL
UNION ALL SELECT 'midia_story', COUNT(*) FROM midia_story WHERE id_empresa IS NULL
UNION ALL SELECT 'relatorio', COUNT(*) FROM relatorio WHERE id_empresa IS NULL
UNION ALL SELECT 'fatura', COUNT(*) FROM fatura WHERE id_empresa IS NULL
UNION ALL SELECT 'notificacao', COUNT(*) FROM notificacao WHERE id_empresa IS NULL
UNION ALL SELECT 'comentario_post', COUNT(*) FROM comentario_post WHERE id_empresa IS NULL
UNION ALL SELECT 'post_rede_social', COUNT(*) FROM post_rede_social WHERE id_empresa IS NULL
UNION ALL SELECT 'story_rede_social', COUNT(*) FROM story_rede_social WHERE id_empresa IS NULL
UNION ALL SELECT 'onboarding_item', COUNT(*) FROM onboarding_item WHERE id_empresa IS NULL
UNION ALL SELECT 'briefing_resposta', COUNT(*) FROM briefing_resposta WHERE id_empresa IS NULL
UNION ALL SELECT 'feedback_cliente', COUNT(*) FROM feedback_cliente WHERE id_empresa IS NULL
UNION ALL SELECT 'sugestao_cliente', COUNT(*) FROM sugestao_cliente WHERE id_empresa IS NULL
UNION ALL SELECT 'anexo_sugestao', COUNT(*) FROM anexo_sugestao WHERE id_empresa IS NULL;

-- 4) Consistência: filhos devem ter a mesma empresa do cliente/recurso pai.
SELECT 'post_cliente' AS verificacao, COUNT(*) AS inconsistentes
FROM post p JOIN cliente c ON c.id_cliente = p.id_cliente
WHERE p.id_empresa <> c.id_empresa OR p.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'story_cliente', COUNT(*)
FROM story s JOIN cliente c ON c.id_cliente = s.id_cliente
WHERE s.id_empresa <> c.id_empresa OR s.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'relatorio_cliente', COUNT(*)
FROM relatorio r JOIN cliente c ON c.id_cliente = r.id_cliente
WHERE r.id_empresa <> c.id_empresa OR r.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'fatura_cliente', COUNT(*)
FROM fatura f JOIN cliente c ON c.id_cliente = f.id_cliente
WHERE f.id_empresa <> c.id_empresa OR f.id_empresa IS NULL OR c.id_empresa IS NULL
UNION ALL SELECT 'midia_post_pai', COUNT(*)
FROM midia_post m JOIN post p ON p.id_post = m.id_post
WHERE m.id_empresa <> p.id_empresa OR m.id_empresa IS NULL OR p.id_empresa IS NULL
UNION ALL SELECT 'midia_story_pai', COUNT(*)
FROM midia_story m JOIN story s ON s.id_story = m.id_story
WHERE m.id_empresa <> s.id_empresa OR m.id_empresa IS NULL OR s.id_empresa IS NULL;

-- 5) Usuários apontando para empresa inexistente.
SELECT u.id_usuario, u.id_empresa
FROM usuario u
LEFT JOIN empresa e ON e.id_empresa = u.id_empresa
WHERE u.id_empresa IS NOT NULL AND e.id_empresa IS NULL;

-- 6) Consistência das tabelas SaaS.
SELECT 'empresa_plano_sem_empresa' AS verificacao, COUNT(*) AS total
FROM empresa_plano ep LEFT JOIN empresa e ON e.id_empresa = ep.id_empresa
WHERE e.id_empresa IS NULL
UNION ALL SELECT 'empresa_plano_sem_plano', COUNT(*)
FROM empresa_plano ep LEFT JOIN plano p ON p.id_plano = ep.id_plano
WHERE p.id_plano IS NULL
UNION ALL SELECT 'plano_funcionalidade_sem_plano', COUNT(*)
FROM plano_funcionalidade pf LEFT JOIN plano p ON p.id_plano = pf.id_plano
WHERE p.id_plano IS NULL;

-- Critério de aprovação: todos os totais de inconsistência devem ser zero;
-- toda a base atual deve estar vinculada a id_empresa = 1.
