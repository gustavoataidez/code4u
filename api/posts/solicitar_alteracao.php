<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$body=corpo_json();
$idPost=id_para_int($body['id_post'] ?? null);
$nome=trim($body['nome'] ?? '');
$comentario=trim($body['comentario'] ?? '');
if ($idPost === null) erro("id_post é obrigatório.");
exigir_acesso_recurso($pdo, 'post', 'id_post', $idPost);
$stC=$pdo->prepare("SELECT c.nome FROM post p JOIN cliente c ON c.id_cliente=p.id_cliente WHERE p.id_post=?");
$stC->execute([$idPost]);
$nomeCliente=$stC->fetchColumn() ?: null;
try {
    $pdo->beginTransaction();
    if (id_cliente_da_sessao() !== null) {
        $st = $pdo->prepare("SELECT 1 FROM post WHERE id_post=? AND id_empresa=? AND id_cliente=?
            AND status='AGUARDANDO_APROVACAO' AND aprovacao='S' FOR UPDATE");
        $st->execute([$idPost,id_empresa_da_sessao(),id_cliente_da_sessao()]);
        if (!$st->fetchColumn()) erro('Este post não está disponível para aprovação.',403);
    }
    $pdo->prepare("UPDATE post SET status='ALTERACAO_SOLICITADA' WHERE id_post=? AND id_empresa=?")->execute([$idPost, id_empresa_da_sessao()]);
    if ($comentario !== '' && tem_tabela($pdo,'comentario_post')) {
        inserir($pdo,'comentario_post',["id_post"=>$idPost,"autor"=>($nome!==''?$nome:($nomeCliente??'Cliente')),"texto"=>$comentario,"interno"=>'N']);
    }
    $pdo->commit();
} catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); falha($e,"Erro ao solicitar alteração."); }
notificar_equipe($pdo, $nomeCliente ?? 'Cliente', "solicitou alteração em um post.", $idPost);
responder();
