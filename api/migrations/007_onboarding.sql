CREATE TABLE IF NOT EXISTS onboarding_modelo (
    id_empresa BIGINT NOT NULL, servico VARCHAR(40) NOT NULL, itens JSON NOT NULL,
    PRIMARY KEY (id_empresa,servico)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS cliente_servico (
    id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL, servico VARCHAR(40) NOT NULL,
    PRIMARY KEY (id_empresa,id_cliente,servico)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS onboarding_tarefa (
    id_tarefa BIGINT AUTO_INCREMENT PRIMARY KEY, id_empresa BIGINT NOT NULL, id_cliente BIGINT NOT NULL,
    descricao VARCHAR(255) NOT NULL, chave BINARY(32) NOT NULL, responsavel ENUM('cliente','equipe') NOT NULL,
    prazo DATE NULL, concluido CHAR(1) NOT NULL DEFAULT 'N', ativa CHAR(1) NOT NULL DEFAULT 'S',
    UNIQUE KEY uq_onboarding_tarefa(id_empresa,id_cliente,chave)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
