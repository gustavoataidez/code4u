-- Histórico de baixas e reaberturas. Não atribuir ator ou data retroativa.
CREATE TABLE IF NOT EXISTS fatura_evento (
    id_evento BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    id_fatura BIGINT NOT NULL,
    id_usuario BIGINT NOT NULL,
    status ENUM('PAGO','PENDENTE') NOT NULL,
    criado_em DATETIME NOT NULL,
    INDEX idx_fatura_evento (id_empresa,id_fatura,id_evento)
) ENGINE=InnoDB;
