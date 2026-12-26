-- Code4U Social Hub | Parte 1 | code fe21bf5 | MySQL / Percona 5.7
-- Selecione o banco existente no phpMyAdmin. Importe o arquivo inteiro.
-- Requer backup restauravel, janela sem gravacoes e cron parado.
-- Base 001 ja aplicada. A 002 e limitada a inserir nomes de perfis ausentes.
-- 003 a 015. Sem remocao de perfis, troca de senhas ou alteracao de vinculos.
-- DDL tem commit implicito. Em erro, interrompa e investigue antes de repetir.
-- A rotina temporaria exige CREATE ROUTINE, ALTER ROUTINE e EXECUTE.
SET NAMES utf8mb4;
DROP PROCEDURE IF EXISTS code4u_parte1_fe21bf5;
DELIMITER $$
CREATE PROCEDURE code4u_parte1_fe21bf5()
SQL SECURITY INVOKER
BEGIN
DECLARE v_lock INT DEFAULT 0;
DECLARE v_users BIGINT;
DECLARE v_clients BIGINT;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
 ROLLBACK;
 IF v_lock = 1 THEN DO RELEASE_LOCK('code4u_parte1_fe21bf5'); END IF;
 RESIGNAL;
END;
IF DATABASE() IS NULL OR VERSION() NOT LIKE '5.7.%' THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Selecione a base Code4U em MySQL ou Percona 5.7';
END IF;
SELECT GET_LOCK('code4u_parte1_fe21bf5',0) INTO v_lock;
IF COALESCE(v_lock,0) <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Migracao em andamento'; END IF;
-- Preflight da base existente
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: empresa';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='perfil') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: perfil';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: usuario';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: cliente';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_cliente_permissao') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: usuario_cliente_permissao';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: plano';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano_funcionalidade') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: plano_funcionalidade';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: empresa_plano';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: auditoria_saas';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: post';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: story';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: fatura';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: relatorio';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: onboarding_item';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: briefing_resposta';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: feedback_cliente';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: sugestao_cliente';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: midia_post';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: comentario_post';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: post_rede_social';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: story_rede_social';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: midia_story';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: anexo_sugestao';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: base 001 incompleta: notificacao';
END IF;
IF NOT EXISTS (SELECT 1 FROM empresa WHERE id_empresa=1 AND CONVERT(TRIM(nome) USING utf8mb4) COLLATE utf8mb4_unicode_ci='Agencia Code4U' AND slug='code4u' AND status='ATIVA') OR (SELECT COUNT(*) FROM empresa WHERE slug='code4u')<>1 THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: empresa 1, slug ou status divergente';
END IF;
IF EXISTS (SELECT 1 FROM usuario x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario sem empresa valida';
END IF;
IF EXISTS (SELECT 1 FROM cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente sem empresa valida';
END IF;
IF EXISTS (SELECT 1 FROM usuario u LEFT JOIN cliente c ON c.id_cliente=u.id_cliente AND c.id_empresa=u.id_empresa WHERE u.id_cliente IS NOT NULL AND c.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario fora da empresa do cliente';
END IF;
IF EXISTS (SELECT 1 FROM usuario_cliente_permissao x LEFT JOIN usuario u ON u.id_usuario=x.id_usuario LEFT JOIN cliente c ON c.id_cliente=x.id_cliente AND c.id_empresa=u.id_empresa WHERE c.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: permissao sem vinculo valido';
END IF;
IF EXISTS (SELECT 1 FROM post x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM story x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: story com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM fatura x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM relatorio x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM onboarding_item x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_item com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM briefing_resposta x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: briefing_resposta com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM feedback_cliente x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: feedback_cliente com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM sugestao_cliente x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente AND p.id_empresa=x.id_empresa WHERE p.id_cliente IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: sugestao_cliente com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM midia_post x LEFT JOIN post p ON p.id_post=x.id_post AND p.id_empresa=x.id_empresa WHERE p.id_post IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: midia_post com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM comentario_post x LEFT JOIN post p ON p.id_post=x.id_post AND p.id_empresa=x.id_empresa WHERE p.id_post IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: comentario_post com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM post_rede_social x LEFT JOIN post p ON p.id_post=x.id_post AND p.id_empresa=x.id_empresa WHERE p.id_post IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_rede_social com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM story_rede_social x LEFT JOIN story p ON p.id_story=x.id_story AND p.id_empresa=x.id_empresa WHERE p.id_story IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: story_rede_social com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM midia_story x LEFT JOIN story p ON p.id_story=x.id_story AND p.id_empresa=x.id_empresa WHERE p.id_story IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: midia_story com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM anexo_sugestao x LEFT JOIN sugestao_cliente p ON p.id_sugestao=x.id_sugestao AND p.id_empresa=x.id_empresa WHERE p.id_sugestao IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: anexo_sugestao com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM notificacao x LEFT JOIN usuario p ON p.id_usuario=x.id_usuario AND p.id_empresa=x.id_empresa WHERE p.id_usuario IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: notificacao com vinculo invalido';
END IF;
IF EXISTS (SELECT 1 FROM usuario WHERE ativo='S' GROUP BY usuario HAVING COUNT(*)>1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: login ativo duplicado';
END IF;
IF EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome)) IN ('ADMIN_MASTER','ADMIN','FUNCIONARIO','CLIENTE') GROUP BY UPPER(TRIM(nome)) HAVING COUNT(*)>1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: perfil duplicado';
END IF;
IF EXISTS (SELECT 1 FROM usuario u LEFT JOIN perfil p ON p.id_perfil=u.id_perfil WHERE u.id_cliente IS NULL AND u.ativo='S' AND (p.id_perfil IS NULL OR (u.id_empresa<>1 AND UPPER(TRIM(p.nome)) IN ('ADMIN_MASTER','MASTER_ADMIN','ADM')))) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: revisar perfis de equipe';
END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='perfil' AND COLUMN_NAME='id_perfil' AND EXTRA='auto_increment') AND (SELECT COUNT(*) FROM perfil WHERE UPPER(TRIM(nome)) IN ('ADMIN_MASTER','ADMIN','FUNCIONARIO','CLIENTE'))<>4 THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: perfil sem geracao automatica de ID';
END IF;
SELECT COUNT(*) INTO v_users FROM usuario;
SELECT COUNT(*) INTO v_clients FROM cliente;
-- Conferencia de estruturas existentes
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='id_post' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.id_post ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='token_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.token_hash ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='versao_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.versao_hash ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='expira_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.expira_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='usado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.usado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_post' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link chave ausente: id_post';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='token_hash' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link chave ausente: token_hash';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='token_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.token_hash ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='finalidade' AND COLUMN_TYPE='enum(''convite'',''reset'',''magico'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.finalidade ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='expira_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.expira_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='usado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.usado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_usuario' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link chave ausente: id_usuario';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='token_hash' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link chave ausente: token_hash';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='bigint(20) unsigned' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='status' AND COLUMN_TYPE='enum(''PAGO'',''PENDENTE'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.status ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento chave ausente: id_evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='id_pasta' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.id_pasta ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='nome' AND COLUMN_TYPE='varchar(100)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.nome ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_pasta' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta chave ausente: id_pasta';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,nome' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta chave ausente: id_empresa,id_cliente,nome';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_arquivo' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_arquivo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_pasta' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_pasta ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='nome_original' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.nome_original ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='caminho_arquivo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.caminho_arquivo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='tipo' AND COLUMN_TYPE='varchar(100)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.tipo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='tamanho' AND COLUMN_TYPE='bigint(20) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.tamanho ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_arquivo' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo chave ausente: id_arquivo';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='caminho_arquivo' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo chave ausente: caminho_arquivo';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='id_ticket' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.id_ticket ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='tipo' AND COLUMN_TYPE='enum(''sugestao'',''feedback'',''duvida'',''demanda'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.tipo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='status' AND COLUMN_TYPE='enum(''recebido'',''andamento'',''resolvido'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.status ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='escopo' AND COLUMN_TYPE='enum(''dentro'',''fora'')' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.escopo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='atualizado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.atualizado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_ticket' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento chave ausente: id_ticket';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_mensagem' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_mensagem ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_ticket' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_ticket ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='autor' AND COLUMN_TYPE='varchar(160)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.autor ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='texto' AND COLUMN_TYPE='text' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.texto ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='anexo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.anexo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='nome_original' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.nome_original ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_mensagem' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem chave ausente: id_mensagem';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='id_relatorio' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.id_relatorio ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='nota' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.nota ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,id_relatorio' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio chave ausente: id_empresa,id_cliente,id_relatorio';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND COLUMN_NAME='servico' AND COLUMN_TYPE='varchar(40)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo.servico ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND COLUMN_NAME='itens' AND COLUMN_TYPE='json' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo.itens ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,servico' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo chave ausente: id_empresa,servico';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND COLUMN_NAME='servico' AND COLUMN_TYPE='varchar(40)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico.servico ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,servico' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico chave ausente: id_empresa,id_cliente,servico';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='id_tarefa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.id_tarefa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='descricao' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.descricao ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='chave' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.chave ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='responsavel' AND COLUMN_TYPE='enum(''cliente'',''equipe'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.responsavel ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='prazo' AND COLUMN_TYPE='date' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.prazo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='concluido' AND COLUMN_TYPE='char(1)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.concluido ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='ativa' AND COLUMN_TYPE='char(1)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.ativa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_tarefa' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa chave ausente: id_tarefa';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,chave' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa chave ausente: id_empresa,id_cliente,chave';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='email' AND COLUMN_TYPE='varchar(254)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.email ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='whatsapp' AND COLUMN_TYPE='varchar(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.whatsapp ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND COLUMN_NAME='evento' AND COLUMN_TYPE='varchar(30)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra.evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND COLUMN_NAME='horas' AND COLUMN_TYPE='json' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra.horas ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra chave ausente: id_empresa,evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.id_evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='evento' AND COLUMN_TYPE='varchar(30)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='recurso' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.recurso ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='referencia' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.referencia ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='versao' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.versao ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='ativo' AND COLUMN_TYPE='tinyint(4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.ativo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento chave ausente: id_evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,evento,recurso' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento chave ausente: id_empresa,evento,recurso';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_fila' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_fila ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='versao' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.versao ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='canal' AND (COLUMN_TYPE='enum(''email'',''whatsapp'',''push'')' AND IS_NULLABLE='NO' OR (COLUMN_TYPE='enum(''email'',''whatsapp'')' AND IS_NULLABLE='NO'))) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.canal ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='agendado' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.agendado ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='chave' AND COLUMN_TYPE='char(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.chave ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='estado' AND COLUMN_TYPE='enum(''pendente'',''enviando'',''enviado'',''falhou'',''cancelado'',''revisar'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.estado ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='tentativas' AND COLUMN_TYPE='int(11)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.tentativas ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='tentar_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.tentar_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='enviado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.enviado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='erro' AND COLUMN_TYPE='varchar(100)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.erro ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_push') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_push' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_push ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='chave' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila chave ausente: chave';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_fila' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila chave ausente: id_fila';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='id_relatorio' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.id_relatorio ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='aberto_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.aberto_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,id_relatorio' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura chave ausente: id_empresa,id_cliente,id_relatorio';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND COLUMN_NAME='customer' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente.customer ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='customer' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente chave ausente: customer';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='referencia' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.referencia ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='customer' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.customer ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='pagamento' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.pagamento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='valor' AND COLUMN_TYPE='decimal(12,2)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.valor ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='vencimento' AND COLUMN_TYPE='date' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.vencimento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='tipo' AND COLUMN_TYPE='enum(''PIX'',''BOLETO'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.tipo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='estado' AND COLUMN_TYPE='varchar(40)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.estado ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='boleto' AND COLUMN_TYPE='varchar(1024)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.boleto ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='pix' AND COLUMN_TYPE='text' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.pix ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='qr' AND COLUMN_TYPE='mediumtext' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.qr ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_fatura' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca chave ausente: id_empresa,id_fatura';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='pagamento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca chave ausente: pagamento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='referencia' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca chave ausente: referencia';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='varchar(128)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.id_evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='evento' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.evento ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='recebido_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.recebido_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook chave ausente: id_evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='valor' AND COLUMN_TYPE='decimal(12,2)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.valor ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='dia' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.dia ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='inicio' AND COLUMN_TYPE='char(7)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.inicio ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='fim' AND COLUMN_TYPE='char(7)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.fim ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='ativa' AND COLUMN_TYPE='tinyint(4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.ativa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='mes' AND COLUMN_TYPE='char(7)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.mes ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,mes' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao chave ausente: id_empresa,id_cliente,mes';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_contrato' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_contrato ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='nome' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.nome ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='caminho_arquivo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.caminho_arquivo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='status' AND COLUMN_TYPE='enum(''pendente'',''assinado'',''arquivado'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.status ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='confirmado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.confirmado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_confirmador' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_confirmador ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_contrato' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente chave ausente: id_contrato';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='caminho_arquivo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.caminho_arquivo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_fatura' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota chave ausente: id_empresa,id_fatura';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='email' AND COLUMN_TYPE='varchar(254)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.email ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='ultimo_envio' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.ultimo_envio ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_usuario' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso chave ausente: id_usuario';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='email' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso chave ausente: email';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='multa' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.multa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='juros' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.juros ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='base_dias' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.base_dias ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='atualizado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.atualizado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='multa' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.multa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='juros' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.juros ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='base_dias' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.base_dias ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='registrado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.registrado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_fatura' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos chave ausente: id_empresa,id_fatura';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_push' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_push ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_empresa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_cliente ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='endpoint_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.endpoint_hash ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='endpoint' AND COLUMN_TYPE='varchar(2048)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.endpoint ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='p256dh' AND COLUMN_TYPE='varchar(128)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.p256dh ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='auth' AND COLUMN_TYPE='varchar(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.auth ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='endpoint_hash' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura chave ausente: endpoint_hash';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_push' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura chave ausente: id_push';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration exige InnoDB';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND COLUMN_NAME='versao' AND COLUMN_TYPE='varchar(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration.versao ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND COLUMN_NAME='aplicada_em' AND COLUMN_TYPE='timestamp' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration.aplicada_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='versao' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration chave ausente: versao';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='senha_hash') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='senha_hash' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='YES' AND COLLATION_NAME='ascii_bin') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario.senha_hash ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='versao_sessao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='versao_sessao' AND COLUMN_TYPE='bigint(20) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario.versao_sessao ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='ultimo_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='ultimo_acesso' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario.ultimo_acesso ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_ticket') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_ticket' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: notificacao.id_ticket ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='fuso_horario') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='fuso_horario' AND COLUMN_TYPE='varchar(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente.fuso_horario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='idioma') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='idioma' AND COLUMN_TYPE='char(2)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente.idioma ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='resumo_resultados') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='resumo_resultados' AND COLUMN_TYPE='text' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio.resumo_resultados ausente ou incompativel';
END IF;
-- DDL aditivo e ajustes de compatibilidade
CREATE TABLE IF NOT EXISTS post_aprovacao_link (
    id_post BIGINT NOT NULL PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    token_hash BINARY(32) NOT NULL UNIQUE,
    versao_hash BINARY(32) NOT NULL,
    expira_em DATETIME NOT NULL,
    usado_em DATETIME NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS usuario_acesso_link (
    id_usuario BIGINT NOT NULL PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    token_hash BINARY(32) NOT NULL UNIQUE,
    finalidade ENUM('convite','reset','magico') NOT NULL,
    expira_em DATETIME NOT NULL,
    usado_em DATETIME NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fatura_evento (
    id_evento BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    id_fatura BIGINT NOT NULL,
    id_usuario BIGINT NOT NULL,
    status ENUM('PAGO','PENDENTE') NOT NULL,
    criado_em DATETIME NOT NULL,
    INDEX idx_fatura_evento (id_empresa,id_fatura,id_evento)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS drive_pasta (
    id_pasta BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_drive_pasta (id_empresa,id_cliente,nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS drive_arquivo (
    id_arquivo BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    id_pasta BIGINT NOT NULL,
    nome_original VARCHAR(255) NOT NULL,
    caminho_arquivo VARCHAR(255) NOT NULL,
    tipo VARCHAR(100) NOT NULL,
    tamanho BIGINT UNSIGNED NOT NULL,
    criado_em DATETIME NOT NULL,
    UNIQUE KEY uq_drive_caminho (caminho_arquivo),
    KEY idx_drive_arquivos (id_empresa,id_cliente,id_pasta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS atendimento (
    id_ticket BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    tipo ENUM('sugestao','feedback','duvida','demanda') NOT NULL,
    status ENUM('recebido','andamento','resolvido') NOT NULL DEFAULT 'recebido',
    escopo ENUM('dentro','fora') NULL,
    atualizado_em DATETIME NOT NULL,
    KEY idx_atendimento_cliente(id_empresa,id_cliente,atualizado_em)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS atendimento_mensagem (
    id_mensagem BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_ticket BIGINT NOT NULL,
    id_empresa BIGINT NOT NULL,
    id_usuario BIGINT NOT NULL,
    autor VARCHAR(160) NOT NULL,
    texto TEXT NOT NULL,
    anexo VARCHAR(255) NULL,
    nome_original VARCHAR(255) NULL,
    criado_em DATETIME NOT NULL,
    KEY idx_atendimento_mensagem(id_empresa,id_ticket,id_mensagem)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS satisfacao_relatorio (
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    id_relatorio BIGINT NOT NULL,
    nota TINYINT UNSIGNED NOT NULL,
    criado_em DATETIME NOT NULL,
    PRIMARY KEY(id_empresa,id_cliente,id_relatorio)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS onboarding_modelo (
    id_empresa BIGINT NOT NULL, servico VARCHAR(40) NOT NULL, itens JSON NOT NULL,
    PRIMARY KEY (id_empresa,servico)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS cliente_servico (
    id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, servico VARCHAR(40) NOT NULL,
    PRIMARY KEY (id_empresa,id_cliente,servico)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS onboarding_tarefa (
    id_tarefa BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
    descricao VARCHAR(255) NOT NULL, chave BINARY(32) NOT NULL, responsavel ENUM('cliente','equipe') NOT NULL,
    prazo DATE NULL, concluido CHAR(1) NOT NULL DEFAULT 'N', ativa CHAR(1) NOT NULL DEFAULT 'S',
    UNIQUE KEY uq_onboarding_tarefa(id_empresa,id_cliente,chave)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS aviso_contato (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, email VARCHAR(254), whatsapp VARCHAR(20),
 PRIMARY KEY(id_empresa,id_cliente)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS aviso_regra (
 id_empresa BIGINT NOT NULL, evento VARCHAR(30) NOT NULL, horas JSON NOT NULL,
 PRIMARY KEY(id_empresa,evento)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS aviso_evento (
 id_evento BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 evento VARCHAR(30) NOT NULL, recurso BIGINT NOT NULL, referencia DATETIME NOT NULL,
 criado_em DATETIME NOT NULL, versao BIGINT NOT NULL DEFAULT 1, ativo TINYINT NOT NULL DEFAULT 1,
 UNIQUE KEY uq_evento(id_empresa,evento,recurso), KEY idx_aviso_cliente(id_empresa,id_cliente,ativo)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS aviso_fila (
 id_fila BIGINT AUTO_INCREMENT PRIMARY KEY, id_evento BIGINT NOT NULL, id_empresa BIGINT NOT NULL,
 versao BIGINT NOT NULL, canal ENUM('email','whatsapp') NOT NULL, agendado DATETIME NOT NULL, chave CHAR(64) NOT NULL UNIQUE,
 estado ENUM('pendente','enviando','enviado','falhou','cancelado','revisar') NOT NULL DEFAULT 'pendente',
 tentativas INT NOT NULL DEFAULT 0, tentar_em DATETIME NOT NULL, enviado_em DATETIME NULL,
 erro VARCHAR(100) NULL, KEY idx_fila(estado,tentar_em)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS relatorio_leitura (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, id_relatorio BIGINT NOT NULL, aberto_em DATETIME NOT NULL,
 PRIMARY KEY(id_empresa,id_cliente,id_relatorio)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS asaas_cliente (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, customer VARCHAR(80) NOT NULL,
 PRIMARY KEY(id_empresa,id_cliente), UNIQUE KEY uq_customer(customer)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS asaas_cobranca (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, id_fatura BIGINT NOT NULL,
 referencia VARCHAR(80) NOT NULL, customer VARCHAR(80) NOT NULL, pagamento VARCHAR(80) NULL,
 valor DECIMAL(12,2) NOT NULL, vencimento DATE NOT NULL, tipo ENUM('PIX','BOLETO') NOT NULL,
 estado VARCHAR(40) NOT NULL, boleto VARCHAR(1024) NULL, pix TEXT NULL, qr MEDIUMTEXT NULL,
 criado_em DATETIME NOT NULL, PRIMARY KEY(id_empresa,id_fatura),
 UNIQUE KEY uq_asaas_pagamento(pagamento), UNIQUE KEY uq_asaas_ref(referencia)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS asaas_webhook (
 id_evento VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 id_empresa BIGINT NOT NULL, id_fatura BIGINT NOT NULL, evento VARCHAR(80) NOT NULL, recebido_em DATETIME NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fatura_recorrencia (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, valor DECIMAL(12,2) NOT NULL,
 dia TINYINT UNSIGNED NOT NULL, inicio CHAR(7) NOT NULL, fim CHAR(7) NULL,
 ativa TINYINT NOT NULL DEFAULT 1, PRIMARY KEY(id_empresa,id_cliente)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fatura_recorrencia_emissao (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, mes CHAR(7) NOT NULL, id_fatura BIGINT NOT NULL,
 PRIMARY KEY(id_empresa,id_cliente,mes)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS contrato_cliente (
 id_contrato BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 nome VARCHAR(255) NOT NULL, caminho_arquivo VARCHAR(255) NOT NULL, criado_em DATETIME NOT NULL,
 status ENUM('pendente','assinado','arquivado') NOT NULL DEFAULT 'pendente',
 confirmado_em DATETIME NULL, id_confirmador BIGINT NULL,
 KEY idx_contrato_cliente (id_empresa,id_cliente,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS fatura_nota (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, id_fatura BIGINT NOT NULL,
 caminho_arquivo VARCHAR(255) NOT NULL, criado_em DATETIME NOT NULL, id_usuario BIGINT NOT NULL,
 PRIMARY KEY (id_empresa,id_fatura)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS usuario_email_acesso (
 id_usuario BIGINT NOT NULL PRIMARY KEY, id_empresa BIGINT NOT NULL, email VARCHAR(254) NOT NULL,
 ultimo_envio DATETIME NULL, UNIQUE KEY uq_email_acesso (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS financeiro_encargos (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 multa DECIMAL(7,4) NOT NULL, juros DECIMAL(7,4) NOT NULL, base_dias TINYINT UNSIGNED NOT NULL,
 id_usuario BIGINT NOT NULL, atualizado_em DATETIME NOT NULL,
 PRIMARY KEY(id_empresa,id_cliente)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fatura_encargos (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, id_fatura BIGINT NOT NULL,
 multa DECIMAL(7,4) NOT NULL, juros DECIMAL(7,4) NOT NULL, base_dias TINYINT UNSIGNED NOT NULL,
 id_usuario BIGINT NOT NULL, registrado_em DATETIME NOT NULL,
 PRIMARY KEY(id_empresa,id_fatura)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS push_assinatura (
 id_push BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 id_usuario BIGINT NOT NULL, endpoint_hash BINARY(32) NOT NULL UNIQUE, endpoint VARCHAR(2048) NOT NULL,
 p256dh VARCHAR(128) NOT NULL, auth VARCHAR(64) NOT NULL, criado_em DATETIME NOT NULL,
 KEY idx_push_cliente (id_empresa,id_cliente,id_usuario)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS code4u_schema_migration (
 versao VARCHAR(64) PRIMARY KEY, aplicada_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='senha_hash') THEN ALTER TABLE usuario ADD senha_hash VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NULL; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='versao_sessao') THEN ALTER TABLE usuario ADD versao_sessao BIGINT UNSIGNED NOT NULL DEFAULT 0; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='ultimo_acesso') THEN ALTER TABLE usuario ADD ultimo_acesso DATETIME NULL; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_ticket') THEN ALTER TABLE notificacao ADD id_ticket BIGINT NULL; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='fuso_horario') THEN ALTER TABLE cliente ADD fuso_horario VARCHAR(64) NOT NULL DEFAULT 'America/Sao_Paulo'; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='idioma') THEN ALTER TABLE cliente ADD idioma CHAR(2) NOT NULL DEFAULT 'pt'; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='resumo_resultados') THEN ALTER TABLE relatorio ADD resumo_resultados TEXT NULL; END IF;
IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_push') THEN ALTER TABLE aviso_fila ADD id_push BIGINT NULL; END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_usuario' AND IS_NULLABLE='NO') THEN
 ALTER TABLE fatura_evento MODIFY id_usuario BIGINT NULL;
END IF;
IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='canal' AND COLUMN_TYPE='enum(''email'',''whatsapp'')') THEN
 ALTER TABLE aviso_fila MODIFY canal ENUM('email','whatsapp','push') NOT NULL;
END IF;
-- Conferencia de estruturas finais
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='id_post' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.id_post ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='token_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.token_hash ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='versao_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.versao_hash ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='expira_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.expira_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND COLUMN_NAME='usado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link.usado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_post' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link chave ausente: id_post';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_aprovacao_link' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='token_hash' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: post_aprovacao_link chave ausente: token_hash';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='token_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.token_hash ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='finalidade' AND COLUMN_TYPE='enum(''convite'',''reset'',''magico'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.finalidade ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='expira_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.expira_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND COLUMN_NAME='usado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link.usado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_usuario' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link chave ausente: id_usuario';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_acesso_link' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='token_hash' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_acesso_link chave ausente: token_hash';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='bigint(20) unsigned' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_fatura ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='status' AND COLUMN_TYPE='enum(''PAGO'',''PENDENTE'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.status ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_evento' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_evento chave ausente: id_evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='id_pasta' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.id_pasta ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND COLUMN_NAME='nome' AND COLUMN_TYPE='varchar(100)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta.nome ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_pasta' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta chave ausente: id_pasta';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_pasta' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,nome' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_pasta chave ausente: id_empresa,id_cliente,nome';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_arquivo' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_arquivo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='id_pasta' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.id_pasta ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='nome_original' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.nome_original ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='caminho_arquivo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.caminho_arquivo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='tipo' AND COLUMN_TYPE='varchar(100)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.tipo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='tamanho' AND COLUMN_TYPE='bigint(20) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.tamanho ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_arquivo' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo chave ausente: id_arquivo';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='drive_arquivo' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='caminho_arquivo' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: drive_arquivo chave ausente: caminho_arquivo';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='id_ticket' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.id_ticket ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='tipo' AND COLUMN_TYPE='enum(''sugestao'',''feedback'',''duvida'',''demanda'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.tipo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='status' AND COLUMN_TYPE='enum(''recebido'',''andamento'',''resolvido'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.status ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='escopo' AND COLUMN_TYPE='enum(''dentro'',''fora'')' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.escopo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND COLUMN_NAME='atualizado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento.atualizado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_ticket' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento chave ausente: id_ticket';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_mensagem' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_mensagem ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_ticket' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_ticket ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='autor' AND COLUMN_TYPE='varchar(160)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.autor ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='texto' AND COLUMN_TYPE='text' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.texto ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='anexo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.anexo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='nome_original' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.nome_original ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='atendimento_mensagem' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_mensagem' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: atendimento_mensagem chave ausente: id_mensagem';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='id_relatorio' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.id_relatorio ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='nota' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.nota ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='satisfacao_relatorio' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,id_relatorio' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: satisfacao_relatorio chave ausente: id_empresa,id_cliente,id_relatorio';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND COLUMN_NAME='servico' AND COLUMN_TYPE='varchar(40)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo.servico ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND COLUMN_NAME='itens' AND COLUMN_TYPE='json' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo.itens ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_modelo' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,servico' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_modelo chave ausente: id_empresa,servico';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND COLUMN_NAME='servico' AND COLUMN_TYPE='varchar(40)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico.servico ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente_servico' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,servico' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente_servico chave ausente: id_empresa,id_cliente,servico';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='id_tarefa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.id_tarefa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='descricao' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.descricao ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='chave' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.chave ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='responsavel' AND COLUMN_TYPE='enum(''cliente'',''equipe'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.responsavel ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='prazo' AND COLUMN_TYPE='date' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.prazo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='concluido' AND COLUMN_TYPE='char(1)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.concluido ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND COLUMN_NAME='ativa' AND COLUMN_TYPE='char(1)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa.ativa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_tarefa' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa chave ausente: id_tarefa';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_tarefa' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,chave' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: onboarding_tarefa chave ausente: id_empresa,id_cliente,chave';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='email' AND COLUMN_TYPE='varchar(254)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.email ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND COLUMN_NAME='whatsapp' AND COLUMN_TYPE='varchar(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato.whatsapp ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_contato' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_contato chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND COLUMN_NAME='evento' AND COLUMN_TYPE='varchar(30)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra.evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND COLUMN_NAME='horas' AND COLUMN_TYPE='json' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra.horas ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_regra' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_regra chave ausente: id_empresa,evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.id_evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='evento' AND COLUMN_TYPE='varchar(30)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='recurso' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.recurso ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='referencia' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.referencia ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.criado_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='versao' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.versao ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND COLUMN_NAME='ativo' AND COLUMN_TYPE='tinyint(4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento.ativo ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento chave ausente: id_evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_evento' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,evento,recurso' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_evento chave ausente: id_empresa,evento,recurso';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_fila' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_fila ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='versao' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.versao ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='canal' AND COLUMN_TYPE='enum(''email'',''whatsapp'',''push'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.canal ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='agendado' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.agendado ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='chave' AND COLUMN_TYPE='char(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.chave ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='estado' AND COLUMN_TYPE='enum(''pendente'',''enviando'',''enviado'',''falhou'',''cancelado'',''revisar'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.estado ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='tentativas' AND COLUMN_TYPE='int(11)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.tentativas ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='tentar_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.tentar_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='enviado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.enviado_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='erro' AND COLUMN_TYPE='varchar(100)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.erro ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_push' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila.id_push ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='chave' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila chave ausente: chave';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='aviso_fila' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_fila' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: aviso_fila chave ausente: id_fila';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='id_relatorio' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.id_relatorio ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND COLUMN_NAME='aberto_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura.aberto_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio_leitura' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,id_relatorio' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio_leitura chave ausente: id_empresa,id_cliente,id_relatorio';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND COLUMN_NAME='customer' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente.customer ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cliente' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='customer' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cliente chave ausente: customer';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.id_fatura ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='referencia' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.referencia ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='customer' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.customer ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='pagamento' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.pagamento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='valor' AND COLUMN_TYPE='decimal(12,2)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.valor ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='vencimento' AND COLUMN_TYPE='date' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.vencimento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='tipo' AND COLUMN_TYPE='enum(''PIX'',''BOLETO'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.tipo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='estado' AND COLUMN_TYPE='varchar(40)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.estado ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='boleto' AND COLUMN_TYPE='varchar(1024)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.boleto ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='pix' AND COLUMN_TYPE='text' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.pix ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='qr' AND COLUMN_TYPE='mediumtext' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.qr ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_fatura' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca chave ausente: id_empresa,id_fatura';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='pagamento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca chave ausente: pagamento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_cobranca' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='referencia' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_cobranca chave ausente: referencia';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='id_evento' AND COLUMN_TYPE='varchar(128)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.id_evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.id_fatura ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='evento' AND COLUMN_TYPE='varchar(80)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.evento ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND COLUMN_NAME='recebido_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook.recebido_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='asaas_webhook' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_evento' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: asaas_webhook chave ausente: id_evento';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='valor' AND COLUMN_TYPE='decimal(12,2)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.valor ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='dia' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.dia ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='inicio' AND COLUMN_TYPE='char(7)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.inicio ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='fim' AND COLUMN_TYPE='char(7)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.fim ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND COLUMN_NAME='ativa' AND COLUMN_TYPE='tinyint(4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia.ativa ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='mes' AND COLUMN_TYPE='char(7)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.mes ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao.id_fatura ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_recorrencia_emissao' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente,mes' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_recorrencia_emissao chave ausente: id_empresa,id_cliente,mes';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_contrato' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_contrato ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='nome' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.nome ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='caminho_arquivo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.caminho_arquivo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.criado_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='status' AND COLUMN_TYPE='enum(''pendente'',''assinado'',''arquivado'')' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.status ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='confirmado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.confirmado_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND COLUMN_NAME='id_confirmador' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente.id_confirmador ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='contrato_cliente' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_contrato' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contrato_cliente chave ausente: id_contrato';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_fatura ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='caminho_arquivo' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.caminho_arquivo ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.criado_em ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota.id_usuario ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_nota' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_fatura' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_nota chave ausente: id_empresa,id_fatura';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='email' AND COLUMN_TYPE='varchar(254)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.email ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND COLUMN_NAME='ultimo_envio' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso.ultimo_envio ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_usuario' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso chave ausente: id_usuario';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario_email_acesso' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='email' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario_email_acesso chave ausente: email';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='multa' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.multa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='juros' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.juros ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='base_dias' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.base_dias ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND COLUMN_NAME='atualizado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos.atualizado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='financeiro_encargos' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_cliente' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: financeiro_encargos chave ausente: id_empresa,id_cliente';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_fatura' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_fatura ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='multa' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.multa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='juros' AND COLUMN_TYPE='decimal(7,4)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.juros ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='base_dias' AND COLUMN_TYPE='tinyint(3) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.base_dias ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND COLUMN_NAME='registrado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos.registrado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura_encargos' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_empresa,id_fatura' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: fatura_encargos chave ausente: id_empresa,id_fatura';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_push' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO' AND EXTRA='auto_increment') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_push ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_empresa' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_empresa ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_cliente' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_cliente ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='id_usuario' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.id_usuario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='endpoint_hash' AND COLUMN_TYPE='binary(32)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.endpoint_hash ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='endpoint' AND COLUMN_TYPE='varchar(2048)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.endpoint ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='p256dh' AND COLUMN_TYPE='varchar(128)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.p256dh ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='auth' AND COLUMN_TYPE='varchar(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.auth ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND COLUMN_NAME='criado_em' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura.criado_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND NON_UNIQUE=0 GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='endpoint_hash' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura chave ausente: endpoint_hash';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='push_assinatura' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id_push' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: push_assinatura chave ausente: id_push';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration') AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND ENGINE='InnoDB') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration exige InnoDB';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND COLUMN_NAME='versao' AND COLUMN_TYPE='varchar(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration.versao ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND COLUMN_NAME='aplicada_em' AND COLUMN_TYPE='timestamp' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration.aplicada_em ausente ou incompativel';
END IF;
IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='code4u_schema_migration' AND NON_UNIQUE=0 AND INDEX_NAME='PRIMARY' GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='versao' AND COUNT(SUB_PART)=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: code4u_schema_migration chave ausente: versao';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='senha_hash' AND COLUMN_TYPE='varchar(255)' AND IS_NULLABLE='YES' AND COLLATION_NAME='ascii_bin') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario.senha_hash ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='versao_sessao' AND COLUMN_TYPE='bigint(20) unsigned' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario.versao_sessao ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='ultimo_acesso' AND COLUMN_TYPE='datetime' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: usuario.ultimo_acesso ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_ticket' AND COLUMN_TYPE='bigint(20)' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: notificacao.id_ticket ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='fuso_horario' AND COLUMN_TYPE='varchar(64)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente.fuso_horario ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='idioma' AND COLUMN_TYPE='char(2)' AND IS_NULLABLE='NO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: cliente.idioma ausente ou incompativel';
END IF;
IF TRUE AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='resumo_resultados' AND COLUMN_TYPE='text' AND IS_NULLABLE='YES') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: relatorio.resumo_resultados ausente ou incompativel';
END IF;
IF v_users<>(SELECT COUNT(*) FROM usuario) OR v_clients<>(SELECT COUNT(*) FROM cliente) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Code4U: contagens mudaram durante a migracao';
END IF;
START TRANSACTION;
INSERT INTO perfil (nome) SELECT 'ADMIN_MASTER' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome))='ADMIN_MASTER');
INSERT INTO perfil (nome) SELECT 'ADMIN' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome))='ADMIN');
INSERT INTO perfil (nome) SELECT 'FUNCIONARIO' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome))='FUNCIONARIO');
INSERT INTO perfil (nome) SELECT 'CLIENTE' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome))='CLIENTE');
INSERT INTO code4u_schema_migration (versao)
SELECT 'parte1_fe21bf5_003_015' FROM DUAL WHERE NOT EXISTS
 (SELECT 1 FROM code4u_schema_migration WHERE versao='parte1_fe21bf5_003_015');
COMMIT;
DO RELEASE_LOCK('code4u_parte1_fe21bf5');
SELECT 'OK: Parte 1 fe21bf5 validada' AS resultado;
END$$
DELIMITER ;
CALL code4u_parte1_fe21bf5();
DROP PROCEDURE code4u_parte1_fe21bf5;
