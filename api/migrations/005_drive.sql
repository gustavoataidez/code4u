CREATE TABLE IF NOT EXISTS drive_pasta (
    id_pasta BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_drive_pasta (id_empresa,id_cliente,nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS drive_arquivo (
    id_arquivo BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_empresa BIGINT NOT NULL,
    id_cliente BIGINT NOT NULL,
    id_pasta BIGINT NOT NULL,
    nome_original VARCHAR(255) NOT NULL,
    caminho_arquivo VARCHAR(255) NOT NULL,
    tipo VARCHAR(100) NOT NULL,
    tamanho BIGINT UNSIGNED NOT NULL,
    criado_em DATETIME NOT NULL,
    UNIQUE KEY uq_drive_caminho (caminho_arquivo),
    KEY idx_drive_arquivos (id_empresa,id_cliente,id_pasta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
