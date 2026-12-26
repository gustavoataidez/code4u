<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$u = exigir_login();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
$idUsuario = (int)$u['id_usuario'];
$temIdPost = tem_coluna($pdo, 'notificacao', 'id_post');
$cols = 'n.id_notificacao, n.titulo, n.mensagem, n.lida, n.criado_em' . ($temIdPost ? ', n.id_post' : '');
if (tem_coluna($pdo, 'notificacao', 'id_ticket')) $cols .= ', n.id_ticket';
[$escopo, $params] = escopo_notificacao($pdo, $idUsuario);
$sql = "SELECT $cols FROM notificacao n WHERE $escopo ORDER BY n.criado_em DESC, n.id_notificacao DESC";
$st = $pdo->prepare($sql);
$st->execute($params);
$notificacoes = [];
foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
    $titulo = trim((string)$r['titulo']); $msg = trim((string)$r['mensagem']);
    $notificacoes[] = [
        "id"   => "n" . (int)$r['id_notificacao'],
        "txt"  => $titulo !== '' ? ($titulo . ': ' . $msg) : $msg,
        "time" => str_replace(' ', 'T', (string)$r['criado_em']),
        "read" => sn_para_bool($r['lida']),
        "ticket" => isset($r["id_ticket"]) ? (int)$r["id_ticket"] : null,
        "pid"  => ($temIdPost && !empty($r['id_post'])) ? "p" . (int)$r['id_post'] : null,
    ];
}
responder(["notificacoes" => $notificacoes]);
