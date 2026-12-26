CREATE TABLE IF NOT EXISTS fatura_recorrencia (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, valor DECIMAL(12,2) NOT NULL,
 dia TINYINT UNSIGNED NOT NULL, inicio CHAR(7) NOT NULL, fim CHAR(7) NULL,
 ativa TINYINT NOT NULL DEFAULT 1, PRIMARY KEY(id_empresa,id_cliente)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fatura_recorrencia_emissao (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, mes CHAR(7) NOT NULL, id_fatura BIGINT NOT NULL,
 PRIMARY KEY(id_empresa,id_cliente,mes)
) ENGINE=InnoDB;
