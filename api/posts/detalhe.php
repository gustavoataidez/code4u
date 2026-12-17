<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$id = id_para_int($_GET['id_post'] ?? null);
if ($id === null) erro("Post não encontrado.", 404);
$st = $pdo->prepare("SELECT * FROM post WHERE id_post = ? LIMIT 1");
$st->execute([$id]);
$p = $st->fetch(PDO::FETCH_ASSOC);
if (!$p) erro("Post não encontrado.", 404);
exigir_cliente_ativo($pdo, (int)$p['id_cliente']);
if (usuario_sessao()) exigir_acesso_cliente($pdo, (int)$p['id_cliente']);
$post = montar_post($pdo, $p);
$stC = $pdo->prepare("SELECT nome FROM cliente WHERE id_cliente = ? LIMIT 1");
$stC->execute([(int)$p['id_cliente']]);
$post['cliente'] = ["name" => $stC->fetchColumn() ?: null];
responder(["post" => $post]);
