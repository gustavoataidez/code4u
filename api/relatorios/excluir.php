<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
$id = id_para_int(corpo_json()['id_relatorio'] ?? null);
if ($id === null) erro("id_relatorio é obrigatório.");
exigir_acesso_recurso($pdo, 'relatorio', 'id_relatorio', $id);
$pdo->prepare("DELETE FROM relatorio WHERE id_relatorio = ? AND id_empresa = ?")
    ->execute([$id, id_empresa_da_sessao()]);
responder();
