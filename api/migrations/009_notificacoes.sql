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
