<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$u = exigir_login();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
$idUsuario = (int)$u['id_usuario'];
$ids = corpo_json()['ids'] ?? [];
if (!is_array($ids) || !$ids) responder();
$intIds = [];
foreach ($ids as $i) { $n = id_para_int($i); if ($n !== null) $intIds[] = $n; }
if (!$intIds) responder();
$ph = implode(',', array_fill(0, count($intIds), '?'));
[$escopo, $params] = escopo_notificacao($pdo, $idUsuario);
$pdo->prepare("UPDATE notificacao n SET lida='S' WHERE $escopo AND n.id_notificacao IN ($ph)")
    ->execute(array_merge($params, $intIds));
responder();
