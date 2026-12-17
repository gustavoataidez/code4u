<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$u = exigir_login();
$idUsuario = (int)$u['id_usuario'];
$ids = corpo_json()['ids'] ?? [];
if (!is_array($ids) || !$ids) responder();
$intIds = [];
foreach ($ids as $i) { $n = id_para_int($i); if ($n !== null) $intIds[] = $n; }
if (!$intIds) responder();
$ph = implode(',', array_fill(0, count($intIds), '?'));
$pdo->prepare("UPDATE notificacao SET lida='S' WHERE id_usuario=? AND id_notificacao IN ($ph)")
    ->execute(array_merge([$idUsuario], $intIds));
responder();
