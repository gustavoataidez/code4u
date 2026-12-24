-- 002_simplify_profiles.sql
-- Simplifica a tabela perfil para os 3 níveis de equipe:
--   ADMIN_MASTER -> acesso à administração da plataforma (empresa 1)
--   ADMIN        -> administrador restrito à própria empresa
--   FUNCIONARIO  -> colaborador sem acesso à gestão de usuários
-- (CLIENTE permanece apenas para usuários do portal.)
--
-- Compatível com MySQL / Percona 5.7 e idempotente.
-- Execute somente após backup validado.

START TRANSACTION;

INSERT INTO perfil (nome)
SELECT 'ADMIN_MASTER'
WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome)) = 'ADMIN_MASTER');

INSERT INTO perfil (nome)
SELECT 'ADMIN'
WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome)) = 'ADMIN');

INSERT INTO perfil (nome)
SELECT 'FUNCIONARIO'
WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome)) = 'FUNCIONARIO');

INSERT INTO perfil (nome)
SELECT 'CLIENTE'
WHERE NOT EXISTS (SELECT 1 FROM perfil WHERE UPPER(TRIM(nome)) = 'CLIENTE');

SET @p_master = (SELECT id_perfil FROM perfil WHERE UPPER(TRIM(nome)) = 'ADMIN_MASTER' ORDER BY id_perfil LIMIT 1);
SET @p_admin  = (SELECT id_perfil FROM perfil WHERE UPPER(TRIM(nome)) = 'ADMIN'        ORDER BY id_perfil LIMIT 1);
SET @p_func   = (SELECT id_perfil FROM perfil WHERE UPPER(TRIM(nome)) = 'FUNCIONARIO'  ORDER BY id_perfil LIMIT 1);
SET @p_cli    = (SELECT id_perfil FROM perfil WHERE UPPER(TRIM(nome)) = 'CLIENTE'      ORDER BY id_perfil LIMIT 1);

-- 1) Usuários de portal (vinculados a cliente) sempre ficam com CLIENTE
UPDATE usuario u
SET u.id_perfil = @p_cli
WHERE u.id_cliente IS NOT NULL
  AND @p_cli IS NOT NULL
  AND (u.id_perfil IS NULL OR u.id_perfil <> @p_cli);

-- 2) Empresa 1: ADM / MASTER_ADMIN -> ADMIN_MASTER
UPDATE usuario u
INNER JOIN perfil p ON p.id_perfil = u.id_perfil
SET u.id_perfil = @p_master
WHERE u.id_cliente IS NULL
  AND u.id_empresa = 1
  AND UPPER(TRIM(p.nome)) IN ('ADM', 'MASTER_ADMIN')
  AND @p_master IS NOT NULL;

-- 3) Outras empresas: EMPRESA_ADMIN -> ADMIN
UPDATE usuario u
INNER JOIN perfil p ON p.id_perfil = u.id_perfil
SET u.id_perfil = @p_admin
WHERE u.id_cliente IS NULL
  AND u.id_empresa <> 1
  AND UPPER(TRIM(p.nome)) = 'EMPRESA_ADMIN'
  AND @p_admin IS NOT NULL;

-- 4) Demais perfis de equipe (incluindo ADM/MASTER_ADMIN fora da empresa 1,
--    para não elevar privilégios indevidamente) -> FUNCIONARIO
UPDATE usuario u
INNER JOIN perfil p ON p.id_perfil = u.id_perfil
SET u.id_perfil = @p_func
WHERE u.id_cliente IS NULL
  AND UPPER(TRIM(p.nome)) NOT IN ('ADMIN_MASTER', 'ADMIN', 'FUNCIONARIO')
  AND @p_func IS NOT NULL;

-- 5) Remove perfis legados que não possuem mais usuários vinculados
DELETE p
FROM perfil p
LEFT JOIN usuario u ON u.id_perfil = p.id_perfil
WHERE u.id_usuario IS NULL
  AND UPPER(TRIM(p.nome)) IN (
    'ADM',
    'MASTER_ADMIN',
    'MASTER_FUNCIONARIO',
    'EMPRESA_ADMIN',
    'EMPRESA_FUNCIONARIO',
    'SOCIALMEDIA',
    'DESIGNER'
  );

COMMIT;
