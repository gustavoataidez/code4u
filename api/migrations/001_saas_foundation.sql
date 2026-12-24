-- Code4U SaaS — migration 001: fundação multiempresa
-- NÃO executar automaticamente. Faça backup e valide em homologação antes.
-- A migration é aditiva: não remove dados nem altera registros existentes além
-- de vincular os dados atuais à empresa MASTER (id_empresa = 1).

SET @old_sql_mode = @@SQL_MODE;
SET SQL_MODE = CONCAT(@@SQL_MODE, ',NO_AUTO_VALUE_ON_ZERO');

CREATE TABLE IF NOT EXISTS empresa (
    id_empresa INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(160) NOT NULL,
    slug VARCHAR(120) NOT NULL,
    status ENUM('ATIVA','SUSPENSA','CANCELADA','PENDENTE') NOT NULL DEFAULT 'ATIVA',
    email VARCHAR(180) NULL,
    documento VARCHAR(40) NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_empresa),
    UNIQUE KEY uq_empresa_slug (slug),
    KEY idx_empresa_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO empresa (id_empresa, nome, slug, status)
VALUES (1, 'Agência Code4U', 'code4u', 'ATIVA')
ON DUPLICATE KEY UPDATE id_empresa = id_empresa;

DELIMITER $$
DROP PROCEDURE IF EXISTS saas_add_column_if_missing$$
CREATE PROCEDURE saas_add_column_if_missing(
    IN p_table VARCHAR(64),
    IN p_column VARCHAR(64),
    IN p_definition TEXT
)
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = p_table
    ) AND NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = p_table
          AND COLUMN_NAME = p_column
    ) THEN
        SET @sql = CONCAT('ALTER TABLE `', p_table, '` ADD COLUMN `', p_column, '` ', p_definition);
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$
DELIMITER ;

CALL saas_add_column_if_missing('usuario', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('cliente', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('post', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('midia_post', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('story', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('midia_story', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('relatorio', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('fatura', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('notificacao', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('comentario_post', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('post_rede_social', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('story_rede_social', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('onboarding_item', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('briefing_resposta', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('feedback_cliente', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('sugestao_cliente', 'id_empresa', 'INT NULL');
CALL saas_add_column_if_missing('anexo_sugestao', 'id_empresa', 'INT NULL');

DROP PROCEDURE saas_add_column_if_missing;

UPDATE usuario SET id_empresa = 1 WHERE id_empresa IS NULL;
UPDATE cliente SET id_empresa = 1 WHERE id_empresa IS NULL;

UPDATE post p
JOIN cliente c ON c.id_cliente = p.id_cliente
SET p.id_empresa = c.id_empresa
WHERE p.id_empresa IS NULL;

UPDATE midia_post m
JOIN post p ON p.id_post = m.id_post
SET m.id_empresa = p.id_empresa
WHERE m.id_empresa IS NULL;

UPDATE story s
JOIN cliente c ON c.id_cliente = s.id_cliente
SET s.id_empresa = c.id_empresa
WHERE s.id_empresa IS NULL;

UPDATE midia_story m
JOIN story s ON s.id_story = m.id_story
SET m.id_empresa = s.id_empresa
WHERE m.id_empresa IS NULL;

UPDATE relatorio r
JOIN cliente c ON c.id_cliente = r.id_cliente
SET r.id_empresa = c.id_empresa
WHERE r.id_empresa IS NULL;

UPDATE fatura f
JOIN cliente c ON c.id_cliente = f.id_cliente
SET f.id_empresa = c.id_empresa
WHERE f.id_empresa IS NULL;

UPDATE notificacao n
JOIN usuario u ON u.id_usuario = n.id_usuario
SET n.id_empresa = u.id_empresa
WHERE n.id_empresa IS NULL;

UPDATE comentario_post cp
JOIN post p ON p.id_post = cp.id_post
SET cp.id_empresa = p.id_empresa
WHERE cp.id_empresa IS NULL;

UPDATE post_rede_social pr
JOIN post p ON p.id_post = pr.id_post
SET pr.id_empresa = p.id_empresa
WHERE pr.id_empresa IS NULL;

UPDATE story_rede_social sr
JOIN story s ON s.id_story = sr.id_story
SET sr.id_empresa = s.id_empresa
WHERE sr.id_empresa IS NULL;

UPDATE onboarding_item o
JOIN cliente c ON c.id_cliente = o.id_cliente
SET o.id_empresa = c.id_empresa
WHERE o.id_empresa IS NULL;

UPDATE briefing_resposta b
JOIN cliente c ON c.id_cliente = b.id_cliente
SET b.id_empresa = c.id_empresa
WHERE b.id_empresa IS NULL;

UPDATE feedback_cliente f
JOIN cliente c ON c.id_cliente = f.id_cliente
SET f.id_empresa = c.id_empresa
WHERE f.id_empresa IS NULL;

UPDATE sugestao_cliente s
JOIN cliente c ON c.id_cliente = s.id_cliente
SET s.id_empresa = c.id_empresa
WHERE s.id_empresa IS NULL;

UPDATE anexo_sugestao a
JOIN sugestao_cliente s ON s.id_sugestao = a.id_sugestao
SET a.id_empresa = s.id_empresa
WHERE a.id_empresa IS NULL;

CREATE TABLE IF NOT EXISTS plano (
    id_plano INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT NULL,
    ativo CHAR(1) NOT NULL DEFAULT 'S',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_plano),
    UNIQUE KEY uq_plano_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS plano_funcionalidade (
    id_plano INT NOT NULL,
    codigo VARCHAR(100) NOT NULL,
    habilitado CHAR(1) NOT NULL DEFAULT 'S',
    limite INT NULL,
    PRIMARY KEY (id_plano, codigo),
    CONSTRAINT fk_plano_func_plano FOREIGN KEY (id_plano) REFERENCES plano(id_plano) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS empresa_plano (
    id_empresa INT NOT NULL,
    id_plano INT NOT NULL,
    status ENUM('ATIVA','SUSPENSA','CANCELADA','VENCIDA') NOT NULL DEFAULT 'ATIVA',
    inicio DATE NOT NULL,
    vencimento DATE NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_empresa),
    CONSTRAINT fk_empresa_plano_empresa FOREIGN KEY (id_empresa) REFERENCES empresa(id_empresa),
    CONSTRAINT fk_empresa_plano_plano FOREIGN KEY (id_plano) REFERENCES plano(id_plano)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS auditoria_saas (
    id_auditoria BIGINT NOT NULL AUTO_INCREMENT,
    id_usuario INT NULL,
    id_empresa INT NULL,
    acao VARCHAR(100) NOT NULL,
    recurso VARCHAR(100) NULL,
    id_recurso INT NULL,
    detalhes JSON NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_auditoria),
    KEY idx_auditoria_empresa (id_empresa, criado_em),
    KEY idx_auditoria_usuario (id_usuario, criado_em)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET SQL_MODE = @old_sql_mode;
