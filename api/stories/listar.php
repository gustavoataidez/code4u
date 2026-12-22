<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
$ids = ids_clientes_autorizados($pdo);
if ($ids !== null && !$ids) responder(['stories' => []]);
if ($ids !== null && $idCliente !== null && !in_array($idCliente, $ids, true)) erro('Acesso não permitido.', 403);
$sql = "SELECT s.* FROM story s INNER JOIN cliente c0 ON c0.id_cliente = s.id_cliente AND c0.IND_ATIVO = 'S' AND s.id_empresa = c0.id_empresa"; $params = [];
if ($idCliente !== null) { $sql .= " WHERE s.id_cliente = ?"; $params[] = $idCliente; }
elseif ($ids !== null) { $sql .= ' WHERE s.id_cliente IN (' . implode(',', array_fill(0, count($ids), '?')) . ')'; $params = $ids; }
$sql .= " ORDER BY s.data_publicacao IS NULL, s.data_publicacao, s.horario, s.id_story";
$st = $pdo->prepare($sql); $st->execute($params);
$stories = array_map(fn($s) => montar_story($pdo, $s), $st->fetchAll(PDO::FETCH_ASSOC));
responder(["stories" => $stories]);
