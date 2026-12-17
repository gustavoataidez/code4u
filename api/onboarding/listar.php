<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
if ($idCliente === null) erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
$concluidos = [];
if (tem_tabela($pdo, 'onboarding_item')) {
    $st = $pdo->prepare("SELECT indice FROM onboarding_item WHERE id_cliente = ?");
    $st->execute([$idCliente]);
    $concluidos = array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
}
responder(["concluidos" => $concluidos]);
