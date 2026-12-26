<?php
function post_para_aprovacao(PDO $pdo, int $id, int $empresa): array {
    $st = $pdo->prepare("SELECT p.*, c.nome AS cliente_nome FROM post p
        JOIN cliente c ON c.id_cliente=p.id_cliente AND c.id_empresa=p.id_empresa
        JOIN empresa e ON e.id_empresa=p.id_empresa
        WHERE p.id_post=? AND p.id_empresa=? AND p.status='AGUARDANDO_APROVACAO'
        AND p.aprovacao='S' AND c.IND_ATIVO='S' AND e.status='ATIVA' FOR UPDATE");
    $st->execute([$id, $empresa]);
    $post = $st->fetch(PDO::FETCH_ASSOC);
    if (!$post) erro('Post indisponível para aprovação.', 404);
    $midias = midias_de($pdo, 'midia_post', 'id_post', $id, $empresa);
    $versao = hash('sha256', serialize([$post, $midias]), true);
    return [$post, $midias, $versao];
}

function validar_link_aprovacao(PDO $pdo, string $token): array {
    if (!preg_match('/\A[a-f0-9]{64}\z/', $token)) erro('Link inválido ou expirado.', 404);
    $hash = hash('sha256', $token, true);
    $st = $pdo->prepare('SELECT * FROM post_aprovacao_link WHERE token_hash=?
        AND usado_em IS NULL AND expira_em > UTC_TIMESTAMP() FOR UPDATE');
    $st->execute([$hash]);
    $link = $st->fetch(PDO::FETCH_ASSOC);
    if (!$link) erro('Link inválido ou expirado.', 404);
    [$post, $midias, $versao] = post_para_aprovacao($pdo, (int)$link['id_post'], (int)$link['id_empresa']);
    if ((int)$post['id_cliente'] !== (int)$link['id_cliente'] || !hash_equals($link['versao_hash'], $versao)) {
        erro('O post foi alterado. Solicite um novo link.', 409);
    }
    return [$post, $midias, $hash];
}
