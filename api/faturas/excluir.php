<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
$id=id_para_int(corpo_json()['id_fatura'] ?? null);
if ($id === null) erro("id_fatura é obrigatório.");
exigir_acesso_recurso($pdo, 'fatura', 'id_fatura', $id);
$pdo->prepare("DELETE FROM fatura WHERE id_fatura = ? AND id_empresa = ?")->execute([$id, id_empresa_da_sessao()]);
responder();
