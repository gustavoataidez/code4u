<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
$ids = ids_clientes_autorizados($pdo);
if ($ids === null) {
    $rows = $pdo->query("SELECT * FROM cliente WHERE IND_ATIVO = 'S' ORDER BY id_cliente")->fetchAll(PDO::FETCH_ASSOC);
} elseif (!$ids) {
    $rows = [];
} else {
    $st = $pdo->prepare("SELECT * FROM cliente WHERE IND_ATIVO = 'S' AND id_cliente IN (" . implode(',', array_fill(0, count($ids), '?')) . ') ORDER BY id_cliente');
    $st->execute($ids);
    $rows = $st->fetchAll(PDO::FETCH_ASSOC);
}
$clientes = array_map(fn($c) => montar_cliente($pdo, $c), $rows);
if (!usuario_admin()) foreach ($clientes as &$cliente) { unset($cliente['user'], $cliente['pass']); }
unset($cliente);
responder(["clientes" => $clientes]);
