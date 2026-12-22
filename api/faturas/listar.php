<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
$ids = ids_clientes_autorizados($pdo);
if ($ids !== null && !$ids) responder(['faturas' => []]);
if ($ids !== null && $idCliente !== null && !in_array($idCliente, $ids, true)) erro('Acesso não permitido.', 403);
$sql = "SELECT f.* FROM fatura f INNER JOIN cliente c0 ON c0.id_cliente = f.id_cliente AND c0.IND_ATIVO = 'S' AND f.id_empresa = c0.id_empresa"; $params = [];
if ($idCliente !== null) { $sql .= " WHERE f.id_cliente = ?"; $params[] = $idCliente; }
elseif ($ids !== null) { $sql .= ' WHERE f.id_cliente IN (' . implode(',', array_fill(0, count($ids), '?')) . ')'; $params = $ids; }
$sql .= " ORDER BY f.mes DESC, f.id_fatura DESC";
$st = $pdo->prepare($sql); $st->execute($params);
$faturas = array_map(fn($f) => montar_fatura($f), $st->fetchAll(PDO::FETCH_ASSOC));
responder(["faturas" => $faturas]);
