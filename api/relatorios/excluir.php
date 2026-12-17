<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
$id = id_para_int(corpo_json()['id_relatorio'] ?? null);
if ($id === null) erro("id_relatorio é obrigatório.");
exigir_acesso_recurso($pdo, 'relatorio', 'id_relatorio', $id);
$st = $pdo->prepare("SELECT caminho_arquivo FROM relatorio WHERE id_relatorio = ?");
$st->execute([$id]);
$arq = $st->fetchColumn();
if ($arq) @unlink(pasta_img() . '/' . $arq);
$pdo->prepare("DELETE FROM relatorio WHERE id_relatorio = ?")->execute([$id]);
responder();
