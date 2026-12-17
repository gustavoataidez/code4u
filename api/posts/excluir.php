<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$id = id_para_int(corpo_json()['id_post'] ?? null);
if ($id === null) erro("id_post é obrigatório.");
exigir_acesso_recurso($pdo, 'post', 'id_post', $id);
try {
    $pdo->beginTransaction();
    $st = $pdo->prepare("SELECT caminho_arquivo FROM midia_post WHERE id_post = ?");
    $st->execute([$id]);
    foreach ($st->fetchAll(PDO::FETCH_COLUMN) as $arq) @unlink(pasta_img() . '/' . $arq);
    foreach (['midia_post','comentario_post','post_rede_social','historico_status'] as $t) {
        if (tem_tabela($pdo, $t)) { try { $pdo->prepare("DELETE FROM $t WHERE id_post = ?")->execute([$id]); } catch (Throwable $e) {} }
    }
    $pdo->prepare("DELETE FROM post WHERE id_post = ?")->execute([$id]);
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, "Erro ao excluir post.");
}
responder();
