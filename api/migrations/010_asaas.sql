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
-- A baixa automática não tem operador humano.
ALTER TABLE fatura_evento MODIFY id_usuario BIGINT NULL;
