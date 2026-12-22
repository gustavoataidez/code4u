-- Somente leitura. Compare total de cada tabela com o preflight.
SELECT versao, aplicada_em FROM code4u_schema_migration WHERE versao='001_saas_foundation';
SELECT id_empresa, nome, slug, status FROM empresa WHERE id_empresa=1;

SELECT 'empresa' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM empresa x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'cliente' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'usuario' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM usuario x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'post' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM post x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'story' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM story x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'relatorio' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM relatorio x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'fatura' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM fatura x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'midia_post' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM midia_post x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'midia_story' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM midia_story x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'comentario_post' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM comentario_post x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'post_rede_social' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM post_rede_social x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'story_rede_social' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM story_rede_social x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'onboarding_item' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM onboarding_item x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'briefing_resposta' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM briefing_resposta x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'feedback_cliente' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM feedback_cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'sugestao_cliente' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM sugestao_cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'anexo_sugestao' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM anexo_sugestao x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa
UNION ALL SELECT 'notificacao' AS tabela, COUNT(*) AS total, COALESCE(SUM(e.id_empresa IS NULL),0) AS empresa_invalida
FROM notificacao x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa;

SELECT 'usuario/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM usuario x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE x.id_cliente IS NOT NULL AND (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'post/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM post x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'story/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM story x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'relatorio/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM relatorio x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'fatura/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM fatura x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'midia_post/post' AS relacao, COUNT(*) AS inconsistentes
FROM midia_post x LEFT JOIN post p ON p.id_post=x.id_post
WHERE (p.id_post IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'midia_story/story' AS relacao, COUNT(*) AS inconsistentes
FROM midia_story x LEFT JOIN story p ON p.id_story=x.id_story
WHERE (p.id_story IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'comentario_post/post' AS relacao, COUNT(*) AS inconsistentes
FROM comentario_post x LEFT JOIN post p ON p.id_post=x.id_post
WHERE (p.id_post IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'post_rede_social/post' AS relacao, COUNT(*) AS inconsistentes
FROM post_rede_social x LEFT JOIN post p ON p.id_post=x.id_post
WHERE (p.id_post IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'story_rede_social/story' AS relacao, COUNT(*) AS inconsistentes
FROM story_rede_social x LEFT JOIN story p ON p.id_story=x.id_story
WHERE (p.id_story IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'onboarding_item/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM onboarding_item x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'briefing_resposta/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM briefing_resposta x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'feedback_cliente/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM feedback_cliente x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'sugestao_cliente/cliente' AS relacao, COUNT(*) AS inconsistentes
FROM sugestao_cliente x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente
WHERE (p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'anexo_sugestao/sugestao_cliente' AS relacao, COUNT(*) AS inconsistentes
FROM anexo_sugestao x LEFT JOIN sugestao_cliente p ON p.id_sugestao=x.id_sugestao
WHERE (p.id_sugestao IS NULL OR NOT (x.id_empresa <=> p.id_empresa))
UNION ALL SELECT 'notificacao/usuario' AS relacao, COUNT(*) AS inconsistentes
FROM notificacao x LEFT JOIN usuario p ON p.id_usuario=x.id_usuario
WHERE (p.id_usuario IS NULL OR NOT (x.id_empresa <=> p.id_empresa));
