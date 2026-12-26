<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$id = id_para_int($_GET['id_post'] ?? null);
if ($id === null) erro("Post não encontrado.", 404);
exigir_acesso_recurso($pdo, 'post', 'id_post', $id);
$st = $pdo->prepare("SELECT * FROM post WHERE id_post = ? AND id_empresa = ? LIMIT 1");
$st->execute([$id, id_empresa_da_sessao()]);
$p = $st->fetch(PDO::FETCH_ASSOC);
if (!$p) erro("Post não encontrado.", 404);
if (id_cliente_da_sessao() !== null && ($p['status'] === 'EM_DESENVOLVIMENTO' || ($p['status'] === 'AGUARDANDO_APROVACAO' && $p['aprovacao'] === 'N'))) {
    erro('Post não encontrado.', 404);
}
$post = montar_post($pdo, $p);
if (id_cliente_da_sessao() !== null) {
    unset($post['notes']);
    $post['cms'] = array_values(array_filter($post['cms'], fn($comentario) => !$comentario['isT']));
}
$stC = $pdo->prepare("SELECT nome FROM cliente WHERE id_cliente = ? LIMIT 1");
$stC->execute([(int)$p['id_cliente']]);
$post['cliente'] = ["name" => $stC->fetchColumn() ?: null];
responder(["post" => $post]);
