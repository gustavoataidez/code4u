-- DEV. Tokens expirados conhecidos para testes negativos.
INSERT INTO usuario_acesso_link (id_usuario,id_empresa,token_hash,finalidade,expira_em)
VALUES (6,1,UNHEX(SHA2(REPEAT('a',64),256)),'reset',UTC_TIMESTAMP() - INTERVAL 1 HOUR);
INSERT INTO post_aprovacao_link (id_post,id_empresa,id_cliente,token_hash,versao_hash,expira_em)
VALUES (32,2,21,UNHEX(SHA2(REPEAT('b',64),256)),UNHEX(REPEAT('00',32)),UTC_TIMESTAMP() - INTERVAL 1 HOUR);
