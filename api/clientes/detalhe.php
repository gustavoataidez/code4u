<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$id = id_para_int($_GET['id_cliente'] ?? null);
if ($id === null) erro("Cliente não encontrado.", 404);
exigir_acesso_cliente($pdo, $id);
$st = $pdo->prepare("SELECT * FROM cliente WHERE id_cliente = ? LIMIT 1");
$st->execute([$id]);
$c = $st->fetch(PDO::FETCH_ASSOC);
if (!$c) erro("Cliente não encontrado.", 404);
$cliente = montar_cliente($pdo, $c);
if (!usuario_admin()) unset($cliente['user'], $cliente['pass']);
responder(["cliente" => $cliente]);
