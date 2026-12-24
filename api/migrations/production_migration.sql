-- Code4U SaaS 001. Importar como arquivo SQL após preflight e backup.
-- A conta precisa de CREATE ROUTINE, ALTER ROUTINE e EXECUTE.
DROP PROCEDURE IF EXISTS code4u_aplicar_saas_001;
DELIMITER $$
CREATE PROCEDURE code4u_aplicar_saas_001()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: empresa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: usuario';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: story';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: relatorio';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: fatura';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: midia_post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: midia_story';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: comentario_post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: post_rede_social';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: story_rede_social';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: onboarding_item';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: briefing_resposta';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: feedback_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: sugestao_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: anexo_sugestao';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND ENGINE='InnoDB') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tabela InnoDB obrigatória: notificacao';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM empresa WHERE id_empresa=1 AND CONVERT(nome USING utf8mb4) COLLATE utf8mb4_unicode_ci = 'Agencia Code4U') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa Code4U esperada no ID 1';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='id_empresa') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: empresa.id_empresa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='nome') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: empresa.nome';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: cliente.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='id_usuario') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: usuario.id_usuario';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: usuario.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: post.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post' AND COLUMN_NAME='id_post') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: post.id_post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: story.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story' AND COLUMN_NAME='id_story') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: story.id_story';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: relatorio.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: fatura.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post' AND COLUMN_NAME='id_post') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: midia_post.id_post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story' AND COLUMN_NAME='id_story') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: midia_story.id_story';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post' AND COLUMN_NAME='id_post') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: comentario_post.id_post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social' AND COLUMN_NAME='id_post') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: post_rede_social.id_post';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social' AND COLUMN_NAME='id_story') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: story_rede_social.id_story';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: onboarding_item.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: briefing_resposta.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: feedback_cliente.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente' AND COLUMN_NAME='id_cliente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: sugestao_cliente.id_cliente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente' AND COLUMN_NAME='id_sugestao') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: sugestao_cliente.id_sugestao';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao' AND COLUMN_NAME='id_sugestao') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: anexo_sugestao.id_sugestao';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_usuario') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna obrigatória: notificacao.id_usuario';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='slug') AND EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='slug' AND DATA_TYPE NOT IN ('char','varchar')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: empresa.slug';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: cliente.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: usuario.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: post.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: story.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: relatorio.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: fatura.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: midia_post.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: midia_story.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: comentario_post.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: post_rede_social.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: story_rede_social.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: onboarding_item.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: briefing_resposta.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: feedback_cliente.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: sugestao_cliente.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: anexo_sugestao.id_empresa';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_empresa' AND DATA_TYPE NOT IN ('tinyint','smallint','mediumint','int','bigint')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo incompatível: notificacao.id_empresa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='slug') THEN
        ALTER TABLE empresa ADD COLUMN slug VARCHAR(120) NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='status') THEN
        ALTER TABLE empresa ADD COLUMN status ENUM('ATIVA','SUSPENSA','CANCELADA','PENDENTE') NOT NULL DEFAULT 'ATIVA';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='email') THEN
        ALTER TABLE empresa ADD COLUMN email VARCHAR(180) NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='documento') THEN
        ALTER TABLE empresa ADD COLUMN documento VARCHAR(40) NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='criado_em') THEN
        ALTER TABLE empresa ADD COLUMN criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='atualizado_em') THEN
        ALTER TABLE empresa ADD COLUMN atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE cliente ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE usuario ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE post ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE story ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE relatorio ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE fatura ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE midia_post ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE midia_story ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE comentario_post ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE post_rede_social ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE story_rede_social ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE onboarding_item ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE briefing_resposta ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE feedback_cliente ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE sugestao_cliente ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE anexo_sugestao ADD COLUMN id_empresa INT NULL;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_empresa') THEN
        ALTER TABLE notificacao ADD COLUMN id_empresa INT NULL;
    END IF;
    -- DDL tem commit implícito. O preenchimento começa após as alterações de schema.
    CREATE TABLE IF NOT EXISTS plano (
        id_plano INT NOT NULL AUTO_INCREMENT,
        nome VARCHAR(120) NOT NULL,
        descricao TEXT NULL,
        ativo CHAR(1) NOT NULL DEFAULT 'S',
        criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (id_plano), UNIQUE KEY uq_plano_nome (nome)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano' AND COLUMN_NAME='id_plano') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano.id_plano';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano' AND COLUMN_NAME='nome') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano.nome';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano' AND COLUMN_NAME='descricao') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano.descricao';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano' AND COLUMN_NAME='ativo') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano.ativo';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano' AND COLUMN_NAME='criado_em') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano.criado_em';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano' AND COLUMN_NAME='atualizado_em') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano.atualizado_em';
    END IF;
    CREATE TABLE IF NOT EXISTS plano_funcionalidade (
        id_plano INT NOT NULL, codigo VARCHAR(100) NOT NULL,
        habilitado CHAR(1) NOT NULL DEFAULT 'S', limite INT NULL,
        PRIMARY KEY (id_plano, codigo)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano_funcionalidade' AND COLUMN_NAME='id_plano') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano_funcionalidade.id_plano';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano_funcionalidade' AND COLUMN_NAME='codigo') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano_funcionalidade.codigo';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano_funcionalidade' AND COLUMN_NAME='habilitado') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano_funcionalidade.habilitado';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='plano_funcionalidade' AND COLUMN_NAME='limite') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: plano_funcionalidade.limite';
    END IF;
    CREATE TABLE IF NOT EXISTS empresa_plano (
        id_empresa INT NOT NULL, id_plano INT NOT NULL,
        status ENUM('ATIVA','SUSPENSA','CANCELADA','VENCIDA') NOT NULL DEFAULT 'ATIVA',
        inicio DATE NOT NULL, vencimento DATE NULL,
        criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (id_empresa), KEY idx_empresa_plano_plano (id_plano)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano' AND COLUMN_NAME='id_empresa') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: empresa_plano.id_empresa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano' AND COLUMN_NAME='id_plano') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: empresa_plano.id_plano';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano' AND COLUMN_NAME='status') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: empresa_plano.status';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano' AND COLUMN_NAME='inicio') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: empresa_plano.inicio';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano' AND COLUMN_NAME='vencimento') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: empresa_plano.vencimento';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa_plano' AND COLUMN_NAME='criado_em') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: empresa_plano.criado_em';
    END IF;
    CREATE TABLE IF NOT EXISTS auditoria_saas (
        id_auditoria BIGINT NOT NULL AUTO_INCREMENT,
        id_usuario INT NULL, id_empresa INT NULL, acao VARCHAR(100) NOT NULL,
        recurso VARCHAR(100) NULL, id_recurso INT NULL, detalhes JSON NULL,
        criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (id_auditoria), KEY idx_auditoria_empresa (id_empresa, criado_em),
        KEY idx_auditoria_usuario (id_usuario, criado_em)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='id_auditoria') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.id_auditoria';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='id_usuario') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.id_usuario';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='id_empresa') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.id_empresa';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='acao') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.acao';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='recurso') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.recurso';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='id_recurso') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.id_recurso';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='detalhes') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.detalhes';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='auditoria_saas' AND COLUMN_NAME='criado_em') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Coluna SaaS ausente: auditoria_saas.criado_em';
    END IF;
    CREATE TABLE IF NOT EXISTS code4u_schema_migration (
        versao VARCHAR(64) PRIMARY KEY,
        aplicada_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB;

    START TRANSACTION;
    IF EXISTS (SELECT 1 FROM empresa WHERE (id_empresa=1 AND slug IS NOT NULL AND slug<>'' AND slug<>'code4u') OR (id_empresa<>1 AND slug='code4u')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Conflito com slug code4u';
    END IF;
    IF EXISTS (SELECT 1 FROM cliente WHERE id_empresa IS NULL) AND EXISTS (SELECT 1 FROM empresa WHERE id_empresa<>1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Clientes sem empresa em base com vários tenants';
    END IF;
    IF EXISTS (SELECT 1 FROM usuario WHERE id_cliente IS NULL AND id_empresa IS NULL) AND EXISTS (SELECT 1 FROM empresa WHERE id_empresa<>1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuários de equipe sem empresa em base com vários tenants';
    END IF;
    UPDATE empresa SET slug='code4u' WHERE id_empresa=1 AND (slug IS NULL OR slug='');
    UPDATE cliente SET id_empresa=1 WHERE id_empresa IS NULL;
    UPDATE usuario SET id_empresa=1 WHERE id_empresa IS NULL AND id_cliente IS NULL;
    UPDATE usuario u JOIN cliente c ON c.id_cliente=u.id_cliente
      SET u.id_empresa=c.id_empresa WHERE u.id_empresa IS NULL;

    IF EXISTS (SELECT 1 FROM usuario u LEFT JOIN cliente c ON c.id_cliente=u.id_cliente WHERE u.id_cliente IS NOT NULL AND (c.id_cliente IS NULL OR NOT (u.id_empresa <=> c.id_empresa))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: usuario/cliente';
    END IF;
    UPDATE post x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM post x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: post/cliente';
    END IF;
    UPDATE story x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM story x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: story/cliente';
    END IF;
    UPDATE relatorio x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM relatorio x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: relatorio/cliente';
    END IF;
    UPDATE fatura x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM fatura x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: fatura/cliente';
    END IF;
    UPDATE midia_post x JOIN post p ON p.id_post=x.id_post
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM midia_post x LEFT JOIN post p ON p.id_post=x.id_post WHERE p.id_post IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: midia_post/post';
    END IF;
    UPDATE midia_story x JOIN story p ON p.id_story=x.id_story
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM midia_story x LEFT JOIN story p ON p.id_story=x.id_story WHERE p.id_story IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: midia_story/story';
    END IF;
    UPDATE comentario_post x JOIN post p ON p.id_post=x.id_post
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM comentario_post x LEFT JOIN post p ON p.id_post=x.id_post WHERE p.id_post IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: comentario_post/post';
    END IF;
    UPDATE post_rede_social x JOIN post p ON p.id_post=x.id_post
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM post_rede_social x LEFT JOIN post p ON p.id_post=x.id_post WHERE p.id_post IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: post_rede_social/post';
    END IF;
    UPDATE story_rede_social x JOIN story p ON p.id_story=x.id_story
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM story_rede_social x LEFT JOIN story p ON p.id_story=x.id_story WHERE p.id_story IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: story_rede_social/story';
    END IF;
    UPDATE onboarding_item x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM onboarding_item x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: onboarding_item/cliente';
    END IF;
    UPDATE briefing_resposta x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM briefing_resposta x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: briefing_resposta/cliente';
    END IF;
    UPDATE feedback_cliente x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM feedback_cliente x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: feedback_cliente/cliente';
    END IF;
    UPDATE sugestao_cliente x JOIN cliente p ON p.id_cliente=x.id_cliente
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM sugestao_cliente x LEFT JOIN cliente p ON p.id_cliente=x.id_cliente WHERE p.id_cliente IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: sugestao_cliente/cliente';
    END IF;
    UPDATE anexo_sugestao x JOIN sugestao_cliente p ON p.id_sugestao=x.id_sugestao
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM anexo_sugestao x LEFT JOIN sugestao_cliente p ON p.id_sugestao=x.id_sugestao WHERE p.id_sugestao IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: anexo_sugestao/sugestao_cliente';
    END IF;
    UPDATE notificacao x JOIN usuario p ON p.id_usuario=x.id_usuario
      SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
    IF EXISTS (SELECT 1 FROM notificacao x LEFT JOIN usuario p ON p.id_usuario=x.id_usuario WHERE p.id_usuario IS NULL OR NOT (x.id_empresa <=> p.id_empresa)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vínculo inconsistente: notificacao/usuario';
    END IF;
    IF EXISTS (SELECT 1 FROM cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: cliente';
    END IF;
    IF EXISTS (SELECT 1 FROM usuario x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: usuario';
    END IF;
    IF EXISTS (SELECT 1 FROM post x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: post';
    END IF;
    IF EXISTS (SELECT 1 FROM story x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: story';
    END IF;
    IF EXISTS (SELECT 1 FROM relatorio x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: relatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM fatura x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: fatura';
    END IF;
    IF EXISTS (SELECT 1 FROM midia_post x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: midia_post';
    END IF;
    IF EXISTS (SELECT 1 FROM midia_story x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: midia_story';
    END IF;
    IF EXISTS (SELECT 1 FROM comentario_post x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: comentario_post';
    END IF;
    IF EXISTS (SELECT 1 FROM post_rede_social x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: post_rede_social';
    END IF;
    IF EXISTS (SELECT 1 FROM story_rede_social x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: story_rede_social';
    END IF;
    IF EXISTS (SELECT 1 FROM onboarding_item x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: onboarding_item';
    END IF;
    IF EXISTS (SELECT 1 FROM briefing_resposta x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: briefing_resposta';
    END IF;
    IF EXISTS (SELECT 1 FROM feedback_cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: feedback_cliente';
    END IF;
    IF EXISTS (SELECT 1 FROM sugestao_cliente x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: sugestao_cliente';
    END IF;
    IF EXISTS (SELECT 1 FROM anexo_sugestao x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: anexo_sugestao';
    END IF;
    IF EXISTS (SELECT 1 FROM notificacao x LEFT JOIN empresa e ON e.id_empresa=x.id_empresa WHERE e.id_empresa IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empresa nula ou inexistente: notificacao';
    END IF;
    INSERT INTO code4u_schema_migration (versao)
      SELECT '001_saas_foundation' FROM DUAL
      WHERE NOT EXISTS (SELECT 1 FROM code4u_schema_migration WHERE versao='001_saas_foundation');
    COMMIT;
END$$
DELIMITER ;
CALL code4u_aplicar_saas_001();
DROP PROCEDURE code4u_aplicar_saas_001;
