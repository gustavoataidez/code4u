-- Code4U SaaS — migration de produção 001
-- Execute manualmente, somente após production_preflight.sql e backup.
-- Esta versão não usa DELIMITER/procedure, para facilitar o phpMyAdmin.
-- Não executar dentro de uma requisição web.

CREATE TABLE IF NOT EXISTS empresa (
    id_empresa INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(160) NOT NULL,
    slug VARCHAR(120) NOT NULL,
    status ENUM('ATIVA','SUSPENSA','CANCELADA','PENDENTE') NOT NULL DEFAULT 'ATIVA',
    email VARCHAR(180) NULL,
    documento VARCHAR(40) NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_empresa),
    UNIQUE KEY uq_empresa_slug (slug),
    KEY idx_empresa_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- A tabela empresa já existe neste banco com id_empresa e nome. Acrescentar
-- colunas sem atualizar valores da linha Code4U existente.
SET @sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='slug'), 'ALTER TABLE empresa ADD COLUMN slug VARCHAR(120) NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='status'), 'ALTER TABLE empresa ADD COLUMN status ENUM(\'ATIVA\',\'SUSPENSA\',\'CANCELADA\',\'PENDENTE\') NOT NULL DEFAULT \'ATIVA\'', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='email'), 'ALTER TABLE empresa ADD COLUMN email VARCHAR(180) NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='documento'), 'ALTER TABLE empresa ADD COLUMN documento VARCHAR(40) NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='criado_em'), 'ALTER TABLE empresa ADD COLUMN criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empresa' AND COLUMN_NAME='atualizado_em'), 'ALTER TABLE empresa ADD COLUMN atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Abortar antes de tocar dados se não houver exatamente Code4U no ID 1.
SET @master_ok = (SELECT COUNT(*) FROM empresa WHERE id_empresa=1 AND nome='Agência Code4U');
SELECT IF(@master_ok=1, 'OK: empresa MASTER existente preservada', 'ERRO: confira empresa.id_empresa=1 e nome antes de continuar') AS precheck_master;

-- Completa slug somente quando estiver vazio; não troca nome nem ID.
UPDATE empresa SET slug='code4u' WHERE id_empresa=1 AND (slug IS NULL OR slug='');

-- Adição condicional de colunas. Cada bloco é idempotente.
SET @sql = IF(
  EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario')
  AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuario' AND COLUMN_NAME='id_empresa'),
  'ALTER TABLE usuario ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE cliente ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE post ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_post' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE midia_post ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE story ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='midia_story' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE midia_story ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='relatorio' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE relatorio ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='fatura' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE fatura ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='notificacao' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE notificacao ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comentario_post' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE comentario_post ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='post_rede_social' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE post_rede_social ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='story_rede_social' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE story_rede_social ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='onboarding_item' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE onboarding_item ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='briefing_resposta' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE briefing_resposta ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='feedback_cliente' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE feedback_cliente ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='sugestao_cliente' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE sugestao_cliente ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao') AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='anexo_sugestao' AND COLUMN_NAME='id_empresa'), 'ALTER TABLE anexo_sugestao ADD COLUMN id_empresa INT NULL', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Preenchimento conservador: só completa valores nulos.
UPDATE usuario SET id_empresa = 1 WHERE id_empresa IS NULL;
UPDATE cliente SET id_empresa = 1 WHERE id_empresa IS NULL;
UPDATE post p JOIN cliente c ON c.id_cliente=p.id_cliente SET p.id_empresa=c.id_empresa WHERE p.id_empresa IS NULL;
UPDATE midia_post m JOIN post p ON p.id_post=m.id_post SET m.id_empresa=p.id_empresa WHERE m.id_empresa IS NULL;
UPDATE story s JOIN cliente c ON c.id_cliente=s.id_cliente SET s.id_empresa=c.id_empresa WHERE s.id_empresa IS NULL;
UPDATE midia_story m JOIN story s ON s.id_story=m.id_story SET m.id_empresa=s.id_empresa WHERE m.id_empresa IS NULL;
UPDATE relatorio r JOIN cliente c ON c.id_cliente=r.id_cliente SET r.id_empresa=c.id_empresa WHERE r.id_empresa IS NULL;
UPDATE fatura f JOIN cliente c ON c.id_cliente=f.id_cliente SET f.id_empresa=c.id_empresa WHERE f.id_empresa IS NULL;
UPDATE notificacao n JOIN usuario u ON u.id_usuario=n.id_usuario SET n.id_empresa=u.id_empresa WHERE n.id_empresa IS NULL;
UPDATE comentario_post x JOIN post p ON p.id_post=x.id_post SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
UPDATE post_rede_social x JOIN post p ON p.id_post=x.id_post SET x.id_empresa=p.id_empresa WHERE x.id_empresa IS NULL;
UPDATE story_rede_social x JOIN story s ON s.id_story=x.id_story SET x.id_empresa=s.id_empresa WHERE x.id_empresa IS NULL;
UPDATE onboarding_item x JOIN cliente c ON c.id_cliente=x.id_cliente SET x.id_empresa=c.id_empresa WHERE x.id_empresa IS NULL;
UPDATE briefing_resposta x JOIN cliente c ON c.id_cliente=x.id_cliente SET x.id_empresa=c.id_empresa WHERE x.id_empresa IS NULL;
UPDATE feedback_cliente x JOIN cliente c ON c.id_cliente=x.id_cliente SET x.id_empresa=c.id_empresa WHERE x.id_empresa IS NULL;
UPDATE sugestao_cliente x JOIN cliente c ON c.id_cliente=x.id_cliente SET x.id_empresa=c.id_empresa WHERE x.id_empresa IS NULL;
UPDATE anexo_sugestao x JOIN sugestao_cliente s ON s.id_sugestao=x.id_sugestao SET x.id_empresa=s.id_empresa WHERE x.id_empresa IS NULL;

CREATE TABLE IF NOT EXISTS plano (
    id_plano INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT NULL,
    ativo CHAR(1) NOT NULL DEFAULT 'S',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_plano), UNIQUE KEY uq_plano_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS plano_funcionalidade (
    id_plano INT NOT NULL, codigo VARCHAR(100) NOT NULL,
    habilitado CHAR(1) NOT NULL DEFAULT 'S', limite INT NULL,
    PRIMARY KEY (id_plano, codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS empresa_plano (
    id_empresa INT NOT NULL, id_plano INT NOT NULL,
    status ENUM('ATIVA','SUSPENSA','CANCELADA','VENCIDA') NOT NULL DEFAULT 'ATIVA',
    inicio DATE NOT NULL, vencimento DATE NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_empresa), KEY idx_empresa_plano_plano (id_plano)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS auditoria_saas (
    id_auditoria BIGINT NOT NULL AUTO_INCREMENT,
    id_usuario INT NULL, id_empresa INT NULL, acao VARCHAR(100) NOT NULL,
    recurso VARCHAR(100) NULL, id_recurso INT NULL, detalhes JSON NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_auditoria), KEY idx_auditoria_empresa (id_empresa, criado_em),
    KEY idx_auditoria_usuario (id_usuario, criado_em)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Não adicionar NOT NULL, índices adicionais ou FKs nesta janela sem revisar
-- os resultados do post-validation e o impacto de lock no banco de produção.
