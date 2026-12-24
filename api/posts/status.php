<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
$body = corpo_json();
$id = id_para_int($body['id_post'] ?? null);
$status = status_para_banco($body['status'] ?? null);
if ($id === null || $status === null) erro('Post ou status inválido.');
exigir_acesso_recurso($pdo, 'post', 'id_post', $id);
try { $pdo->prepare('UPDATE post SET status = ? WHERE id_post = ? AND id_empresa = ?')->execute([$status, $id, id_empresa_da_sessao()]); }
catch (Throwable $e) { falha($e, 'Erro ao mover post.'); }
responder();
