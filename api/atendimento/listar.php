<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
exigir_login();
$ids = ids_clientes_autorizados($pdo);
if (!$ids) responder(['tickets' => []]);
$ph = implode(',', array_fill(0, count($ids), '?'));
$st = $pdo->prepare("SELECT t.id_ticket,t.id_cliente,t.tipo,t.status,t.escopo,t.atualizado_em,c.nome
    FROM atendimento t JOIN cliente c ON c.id_cliente=t.id_cliente AND c.id_empresa=t.id_empresa
    WHERE t.id_empresa=? AND t.id_cliente IN ($ph) ORDER BY t.atualizado_em DESC,t.id_ticket DESC");
$st->execute(array_merge([id_empresa_da_sessao()], $ids));
$tickets = $st->fetchAll(PDO::FETCH_ASSOC);
$id = id_para_int($_GET['id_ticket'] ?? null);
$mensagens = [];
if ($id) {
    exigir_acesso_recurso($pdo, 'atendimento', 'id_ticket', $id);
    $st = $pdo->prepare('SELECT autor,texto,anexo,nome_original,criado_em FROM atendimento_mensagem
        WHERE id_ticket=? AND id_empresa=? ORDER BY id_mensagem');
    $st->execute([$id, id_empresa_da_sessao()]);
    $mensagens = $st->fetchAll(PDO::FETCH_ASSOC);
}
responder(['tickets' => $tickets, 'mensagens' => $mensagens]);
