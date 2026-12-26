CREATE TABLE IF NOT EXISTS push_assinatura (
 id_push BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 id_usuario BIGINT NOT NULL, endpoint_hash BINARY(32) NOT NULL UNIQUE, endpoint VARCHAR(2048) NOT NULL,
 p256dh VARCHAR(128) NOT NULL, auth VARCHAR(64) NOT NULL, criado_em DATETIME NOT NULL,
 KEY idx_push_cliente (id_empresa,id_cliente,id_usuario)
) ENGINE=InnoDB;
ALTER TABLE aviso_fila MODIFY canal ENUM('email','whatsapp','push') NOT NULL;
SET @sql=IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE()
 AND TABLE_NAME='aviso_fila' AND COLUMN_NAME='id_push'),'SELECT 1','ALTER TABLE aviso_fila ADD id_push BIGINT NULL');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
