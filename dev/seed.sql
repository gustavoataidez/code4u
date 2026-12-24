-- DEV. Fixture parcial para autenticação e leitura de clientes.
SET NAMES utf8mb4;
CREATE TABLE empresa (id_empresa INT PRIMARY KEY, nome VARCHAR(100), status VARCHAR(20)) DEFAULT CHARSET=utf8mb4;
CREATE TABLE perfil (id_perfil INT PRIMARY KEY, nome VARCHAR(40)) DEFAULT CHARSET=utf8mb4;
CREATE TABLE cliente (id_cliente INT PRIMARY KEY, id_empresa INT NOT NULL, nome VARCHAR(100), IND_ATIVO CHAR(1)) DEFAULT CHARSET=utf8mb4;
CREATE TABLE usuario (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY, usuario VARCHAR(100) UNIQUE, nome VARCHAR(100),
    senha VARCHAR(255), id_perfil INT, id_cliente INT, id_empresa INT NOT NULL, ativo CHAR(1)
) DEFAULT CHARSET=utf8mb4;
CREATE TABLE usuario_cliente_permissao (id_usuario INT, id_cliente INT, PRIMARY KEY (id_usuario, id_cliente));
CREATE TABLE paleta_cor (id_paleta_cor INT PRIMARY KEY, id_cliente INT, cor VARCHAR(20));
CREATE TABLE rede_social (id_rede_social INT PRIMARY KEY, id_cliente INT, link VARCHAR(255));
CREATE TABLE link_importante (id_link_importante INT PRIMARY KEY, id_cliente INT, link VARCHAR(255));

INSERT INTO empresa VALUES (1,'Empresa A','ATIVA'), (2,'Empresa B','ATIVA'), (3,'Empresa C','SUSPENSA');
INSERT INTO perfil VALUES (1,'ADMIN_MASTER'), (2,'ADMIN'), (3,'FUNCIONARIO'), (4,'CLIENTE');
INSERT INTO cliente VALUES (11,1,'Cliente sintético A','S'), (12,1,'Cliente sintético A2','S'), (21,2,'Cliente sintético B','S');
INSERT INTO usuario VALUES
    (1,'master-admin','Admin A','dev-only-login',1,NULL,1,'S'),
    (2,'master-funcionario','Funcionário A','dev-only-login',3,NULL,1,'S'),
    (3,'empresa-admin','Admin B','dev-only-login',2,NULL,2,'S'),
    (4,'empresa-funcionario','Funcionário B','dev-only-login',3,NULL,2,'S'),
    (5,'suspenso','Admin C','dev-only-login',2,NULL,3,'S'),
    (6,'cliente-a','Portal A','dev-only-login',4,11,1,'S');
INSERT INTO usuario_cliente_permissao VALUES (2,11), (2,21), (4,21);

CREATE TABLE post (id_post INT PRIMARY KEY, ordem INT, id_cliente INT NOT NULL, id_empresa INT NOT NULL, status VARCHAR(40));
CREATE TABLE notificacao (
    id_notificacao INT PRIMARY KEY, id_usuario INT NOT NULL, id_empresa INT NOT NULL,
    id_post INT NULL, titulo VARCHAR(100), mensagem VARCHAR(100), lida CHAR(1) NOT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO post (id_post,id_cliente,id_empresa,status) VALUES (11,11,1,'EM_DESENVOLVIMENTO'), (21,21,2,'EM_DESENVOLVIMENTO');
INSERT INTO notificacao (id_notificacao,id_usuario,id_empresa,id_post,titulo,mensagem,lida)
VALUES (1,2,1,11,'A','Permitida','N'), (2,2,2,NULL,'B','Empresa incorreta','N'),
       (3,2,1,21,'B','Post fora do escopo','N'), (4,2,1,NULL,'A','Sem post','N');

CREATE TABLE midia_post (
    id_midia_post INT PRIMARY KEY, id_post INT NOT NULL, id_empresa INT NOT NULL,
    caminho_arquivo VARCHAR(255), tipo VARCHAR(100)
);
CREATE TABLE midia_story (
    id_midia_story INT PRIMARY KEY, id_story INT NOT NULL, id_empresa INT NOT NULL, caminho_arquivo VARCHAR(255)
);
CREATE TABLE story (id_story INT PRIMARY KEY, id_cliente INT NOT NULL, id_empresa INT NOT NULL);
CREATE TABLE relatorio (id_relatorio INT PRIMARY KEY, id_cliente INT NOT NULL, id_empresa INT NOT NULL, caminho_arquivo VARCHAR(255));
CREATE TABLE sugestao_cliente (id_sugestao INT PRIMARY KEY, id_cliente INT NOT NULL, id_empresa INT NOT NULL);
CREATE TABLE anexo_sugestao (id_anexo_sugestao INT PRIMARY KEY, id_sugestao INT NOT NULL, id_empresa INT NOT NULL, caminho_arquivo VARCHAR(255));
INSERT INTO midia_post VALUES (11,11,1,'media-a.txt','text/plain'), (21,21,2,'media-b.txt','text/plain');
