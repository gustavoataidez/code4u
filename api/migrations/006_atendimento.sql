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
SET @sql = IF(EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_ticket'
), 'SELECT 1', 'ALTER TABLE notificacao ADD id_ticket BIGINT NULL');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
