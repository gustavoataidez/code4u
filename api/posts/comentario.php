<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$body = corpo_json();
$idPost = id_para_int($body['id_post'] ?? null);
$autor  = trim($body['autor'] ?? '');
$texto  = trim($body['texto'] ?? '');
$interno = id_cliente_da_sessao() === null ? bool_para_sn($body['interno'] ?? true) : 'N';
if ($idPost === null) erro("id_post é obrigatório.");
exigir_acesso_recurso($pdo, 'post', 'id_post', $idPost);
if ($texto === '')    erro("Texto do comentário é obrigatório.");
if ($autor === '')    $autor = 'Anônimo';
try {
    inserir($pdo, 'comentario_post', ["id_post"=>$idPost,"autor"=>$autor,"texto"=>$texto,"interno"=>$interno]);
    if ($interno === 'N') {
        $stC = $pdo->prepare("SELECT c.nome FROM post p JOIN cliente c ON c.id_cliente=p.id_cliente WHERE p.id_post=?");
        $stC->execute([$idPost]);
        notificar_equipe($pdo, $stC->fetchColumn() ?: $autor, "comentou em um post.", $idPost);
    }
} catch (Throwable $e) { falha($e, "Erro ao salvar comentário."); }
responder();
