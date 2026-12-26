<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
$ids = ids_clientes_autorizados($pdo);
if ($ids !== null && !$ids) responder(['relatorios' => []]);
if ($ids !== null && $idCliente !== null && !in_array($idCliente, $ids, true)) erro('Acesso não permitido.', 403);
$sql = "SELECT r.*, s.nota, l.aberto_em FROM relatorio r LEFT JOIN relatorio_leitura l ON l.id_relatorio=r.id_relatorio AND l.id_empresa=r.id_empresa AND l.id_cliente=r.id_cliente LEFT JOIN satisfacao_relatorio s ON s.id_relatorio=r.id_relatorio AND s.id_empresa=r.id_empresa AND s.id_cliente=r.id_cliente INNER JOIN cliente c0 ON c0.id_cliente = r.id_cliente AND c0.IND_ATIVO = 'S' AND r.id_empresa = c0.id_empresa"; $params = [];
if ($idCliente !== null) { $sql .= " WHERE r.id_cliente = ?"; $params[] = $idCliente; }
elseif ($ids !== null) { $sql .= ' WHERE r.id_cliente IN (' . implode(',', array_fill(0, count($ids), '?')) . ')'; $params = $ids; }
$sql .= " ORDER BY r.mes DESC, r.id_relatorio DESC";
$st = $pdo->prepare($sql); $st->execute($params);
$relatorios = array_map('montar_relatorio', $st->fetchAll(PDO::FETCH_ASSOC));
responder(["relatorios" => $relatorios]);
