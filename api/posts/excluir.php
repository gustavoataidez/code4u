<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
$id = id_para_int(corpo_json()['id_post'] ?? null);
if ($id === null) erro("id_post é obrigatório.");
exigir_acesso_recurso($pdo, 'post', 'id_post', $id);
try {
    $pdo->beginTransaction();
    foreach (['midia_post','comentario_post','post_rede_social','historico_status'] as $t) {
        if (!tem_tabela($pdo, $t)) continue;
        $sql = "DELETE FROM $t WHERE id_post = ?";
        $params = [$id];
        if (tem_coluna($pdo, $t, 'id_empresa')) {
            $sql .= ' AND id_empresa = ?';
            $params[] = id_empresa_da_sessao();
        }
        $pdo->prepare($sql)->execute($params);
    }
    $pdo->prepare("DELETE FROM post WHERE id_post = ? AND id_empresa = ?")
        ->execute([$id, id_empresa_da_sessao()]);
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, "Erro ao excluir post.");
}
responder();
