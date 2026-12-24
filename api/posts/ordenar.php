<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
$u = exigir_login();
$itens = corpo_json()['posts'] ?? [];
if (!is_array($itens)) erro('Lista de posts inválida.');
if (!tem_coluna($pdo, 'post', 'ordem')) erro('A ordenação ainda não está disponível no banco.', 409);
try {
    foreach ($itens as $id) if (($n = id_para_int($id)) !== null) exigir_acesso_recurso($pdo, 'post', 'id_post', $n);
    $pdo->beginTransaction(); $st = $pdo->prepare('UPDATE post SET ordem = ? WHERE id_post = ? AND id_empresa = ?');
    foreach ($itens as $i => $id) if (($n = id_para_int($id)) !== null) $st->execute([$i + 1, $n, id_empresa_da_sessao()]);
    $pdo->commit();
} catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); falha($e, 'Erro ao ordenar posts.'); }
responder();
