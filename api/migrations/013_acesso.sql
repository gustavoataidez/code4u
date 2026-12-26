CREATE TABLE IF NOT EXISTS usuario_email_acesso (
 id_usuario BIGINT NOT NULL PRIMARY KEY, id_empresa BIGINT NOT NULL, email VARCHAR(254) NOT NULL,
 ultimo_envio DATETIME NULL, UNIQUE KEY uq_email_acesso (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
