<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
$id = id_para_int(corpo_json()['id_story'] ?? null);
if ($id === null) erro("id_story é obrigatório.");
exigir_acesso_recurso($pdo, 'story', 'id_story', $id);
try {
    $pdo->beginTransaction();
    foreach (['midia_story','story_rede_social'] as $t) {
        if (!tem_tabela($pdo, $t)) continue;
        $sql = "DELETE FROM $t WHERE id_story = ?";
        $params = [$id];
        if (tem_coluna($pdo, $t, 'id_empresa')) {
            $sql .= ' AND id_empresa = ?';
            $params[] = id_empresa_da_sessao();
        }
        $pdo->prepare($sql)->execute($params);
    }
    $pdo->prepare("DELETE FROM story WHERE id_story = ? AND id_empresa = ?")
        ->execute([$id, id_empresa_da_sessao()]);
    $pdo->commit();
} catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); falha($e,"Erro ao excluir story."); }
responder();
