<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
$id = id_para_int(corpo_json()['id_cliente'] ?? null);
if ($id === null) erro('id_cliente é obrigatório.');
if (!tem_coluna($pdo, 'cliente', 'IND_ATIVO')) erro('Banco de dados sem a coluna IND_ATIVO.', 409);
exigir_acesso_cliente($pdo, $id);
$pdo->prepare("UPDATE cliente SET IND_ATIVO = 'N' WHERE id_cliente = ? AND id_empresa = ?")->execute([$id, id_empresa_da_sessao()]);
responder();
