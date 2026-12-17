<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$id = id_para_int(corpo_json()['id_story'] ?? null);
if ($id === null) erro("id_story é obrigatório.");
exigir_acesso_recurso($pdo, 'story', 'id_story', $id);
try {
    $pdo->beginTransaction();
    $st = $pdo->prepare("SELECT caminho_arquivo FROM midia_story WHERE id_story = ?");
    $st->execute([$id]);
    foreach ($st->fetchAll(PDO::FETCH_COLUMN) as $arq) @unlink(pasta_img() . '/' . $arq);
    foreach (['midia_story','story_rede_social'] as $t) {
        if (tem_tabela($pdo,$t)) { try { $pdo->prepare("DELETE FROM $t WHERE id_story = ?")->execute([$id]); } catch (Throwable $e) {} }
    }
    $pdo->prepare("DELETE FROM story WHERE id_story = ?")->execute([$id]);
    $pdo->commit();
} catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); falha($e,"Erro ao excluir story."); }
responder();
