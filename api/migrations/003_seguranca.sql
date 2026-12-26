-- Percona 5.7. Aplicar após a fundação SaaS, com escritas suspensas.
-- O campo legado permanece para a migração gradual. Novas senhas usam senha_hash.
SET @sql = IF(EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='senha_hash'
), 'SELECT 1', 'ALTER TABLE usuario ADD senha_hash VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NULL');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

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

SET @sql = IF(EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='versao_sessao'
), 'SELECT 1', 'ALTER TABLE usuario ADD versao_sessao BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='ultimo_acesso'
), 'SELECT 1', 'ALTER TABLE usuario ADD ultimo_acesso DATETIME NULL');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
