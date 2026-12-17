<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$body=corpo_json();
$idPost=id_para_int($body['id_post'] ?? null);
$nome=trim($body['nome'] ?? '');
$comentario=trim($body['comentario'] ?? '');
if ($idPost === null) erro("id_post é obrigatório.");
$stAtivo = $pdo->prepare("SELECT p.id_cliente FROM post p INNER JOIN cliente c ON c.id_cliente=p.id_cliente AND c.IND_ATIVO='S' WHERE p.id_post=?"); $stAtivo->execute([$idPost]);
if ($stAtivo->fetchColumn() === false) erro('Post não encontrado.', 404);
// O link público de aprovação continua disponível; uma sessão autenticada,
// porém, nunca pode usá-lo para agir sobre cliente fora do seu escopo.
if (usuario_sessao()) exigir_acesso_recurso($pdo, 'post', 'id_post', $idPost);
$stC=$pdo->prepare("SELECT c.nome FROM post p JOIN cliente c ON c.id_cliente=p.id_cliente WHERE p.id_post=?");
$stC->execute([$idPost]);
$nomeCliente=$stC->fetchColumn() ?: null;
try {
    $pdo->beginTransaction();
    $pdo->prepare("UPDATE post SET status='APROVADO' WHERE id_post=?")->execute([$idPost]);
    if ($comentario !== '' && tem_tabela($pdo,'comentario_post')) {
        inserir($pdo,'comentario_post',["id_post"=>$idPost,"autor"=>($nome!==''?$nome:($nomeCliente??'Cliente')),"texto"=>$comentario,"interno"=>'N']);
    }
    $pdo->commit();
} catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); falha($e,"Erro ao aprovar post."); }
notificar_equipe($pdo, $nomeCliente ?? 'Cliente', "aprovou um post.", $idPost);
responder();
