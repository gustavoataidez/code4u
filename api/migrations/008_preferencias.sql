SET @sql = IF(EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='fuso_horario'
), 'SELECT 1', 'ALTER TABLE cliente ADD fuso_horario VARCHAR(64) NOT NULL DEFAULT ''America/Sao_Paulo''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
SET @sql = IF(EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cliente' AND COLUMN_NAME='idioma'
), 'SELECT 1', 'ALTER TABLE cliente ADD idioma CHAR(2) NOT NULL DEFAULT ''pt''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
