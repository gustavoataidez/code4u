-- Só há encargos quando o ADM os define expressamente. Cada fatura preserva sua própria regra.
CREATE TABLE IF NOT EXISTS financeiro_encargos (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
 multa DECIMAL(7,4) NOT NULL, juros DECIMAL(7,4) NOT NULL, base_dias TINYINT UNSIGNED NOT NULL,
 id_usuario BIGINT NOT NULL, atualizado_em DATETIME NOT NULL,
 PRIMARY KEY(id_empresa,id_cliente)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fatura_encargos (
 id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, id_fatura BIGINT NOT NULL,
 multa DECIMAL(7,4) NOT NULL, juros DECIMAL(7,4) NOT NULL, base_dias TINYINT UNSIGNED NOT NULL,
 id_usuario BIGINT NOT NULL, registrado_em DATETIME NOT NULL,
 PRIMARY KEY(id_empresa,id_fatura)
) ENGINE=InnoDB;
