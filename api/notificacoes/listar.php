<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$u = exigir_login();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
$idUsuario = (int)$u['id_usuario'];
$temIdPost = tem_coluna($pdo, 'notificacao', 'id_post');
$temAtivoCliente = tem_coluna($pdo, 'cliente', 'IND_ATIVO');
$cols = "id_notificacao, titulo, mensagem, lida, criado_em" . ($temIdPost ? ", id_post" : "");
$sql = "SELECT n.$cols FROM notificacao n";
if ($temIdPost) $sql .= " LEFT JOIN post p ON p.id_post = n.id_post LEFT JOIN cliente c ON c.id_cliente = p.id_cliente";
$sql .= " WHERE n.id_usuario = ?" . ($temIdPost && $temAtivoCliente ? " AND (n.id_post IS NULL OR c.IND_ATIVO = 'S')" : '') . " ORDER BY n.criado_em DESC, n.id_notificacao DESC";
$st = $pdo->prepare($sql);
$st->execute([$idUsuario]);
$notificacoes = [];
foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
    $titulo = trim((string)$r['titulo']); $msg = trim((string)$r['mensagem']);
    $notificacoes[] = [
        "id"   => "n" . (int)$r['id_notificacao'],
        "txt"  => $titulo !== '' ? ($titulo . ': ' . $msg) : $msg,
        "time" => str_replace(' ', 'T', (string)$r['criado_em']),
        "read" => sn_para_bool($r['lida']),
        "pid"  => ($temIdPost && !empty($r['id_post'])) ? "p" . (int)$r['id_post'] : null,
    ];
}
responder(["notificacoes" => $notificacoes]);
