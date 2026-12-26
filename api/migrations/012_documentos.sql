CREATE TABLE IF NOT EXISTS contrato_cliente (
 id_contrato BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 nome VARCHAR(255) NOT NULL, caminho_arquivo VARCHAR(255) NOT NULL, criado_em DATETIME NOT NULL,
 status ENUM('pendente','assinado','arquivado') NOT NULL DEFAULT 'pendente',
 confirmado_em DATETIME NULL, id_confirmador BIGINT NULL,
 KEY idx_contrato_cliente (id_empresa,id_cliente,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET @sql=IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE()
 AND TABLE_NAME='relatorio' AND COLUMN_NAME='resumo_resultados'),'SELECT 1','ALTER TABLE relatorio ADD resumo_resultados TEXT NULL');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
CREATE TABLE IF NOT EXISTS fatura_nota (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, id_fatura BIGINT NOT NULL,
 caminho_arquivo VARCHAR(255) NOT NULL, criado_em DATETIME NOT NULL, id_usuario BIGINT NOT NULL,
 PRIMARY KEY (id_empresa,id_fatura)
) ENGINE=InnoDB;
