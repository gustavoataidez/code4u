<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
require_once __DIR__ . '/aprovacao_publica.php';
exigir_metodo('POST');
header('Cache-Control: no-store');
if (!DATABASE_DISPONIVEL || !tem_tabela($pdo, 'post_aprovacao_link')) erro('Serviço indisponível.', 503);
$body = corpo_json();
$acao = $body['acao'] ?? '';
if (!in_array($acao, ['gerar', 'consultar', 'aprovar', 'alterar'], true)) erro('Ação inválida.');
try {
    $pdo->beginTransaction();
    if ($acao === 'gerar') {
        exigir_equipe();
        $id = id_para_int($body['id_post'] ?? null);
        if (!$id) erro('Post obrigatório.');
        exigir_acesso_recurso($pdo, 'post', 'id_post', $id);
        $empresa = id_empresa_da_sessao();
        [$post, $midias, $versao] = post_para_aprovacao($pdo, $id, $empresa);
        $token = bin2hex(random_bytes(32));
        $st = $pdo->prepare('INSERT INTO post_aprovacao_link
            (id_post,id_empresa,id_cliente,token_hash,versao_hash,expira_em)
            VALUES (?,?,?,?,?,UTC_TIMESTAMP() + INTERVAL 48 HOUR)
            ON DUPLICATE KEY UPDATE id_empresa=VALUES(id_empresa), id_cliente=VALUES(id_cliente),
              token_hash=VALUES(token_hash), versao_hash=VALUES(versao_hash),
              expira_em=VALUES(expira_em), usado_em=NULL');
        $st->execute([$id, $empresa, $post['id_cliente'], hash('sha256', $token, true), $versao]);
        $pdo->commit();
        responder(['token' => $token]);
    }

    [$post, $midias, $hash] = validar_link_aprovacao($pdo, (string)($body['token'] ?? ''));
    $id = (int)$post['id_post'];
    $empresa = (int)$post['id_empresa'];
    if ($acao === 'consultar') {
        $pdo->commit();
        responder(['post' => [
            'cliente' => ['name' => $post['cliente_nome']],
            'cap' => $post['legenda'] ?? '', 'date' => $post['data_publicacao'] ?? null,
            'time' => $post['horario'] ?? null,
            'media' => array_map(fn($m) => ['id' => $m['id'], 'type' => $m['type'], 'data' => $m['data'],
                'caption' => $m['caption'], 'content' => $m['content']], $midias),
        ]]);
    }
    $nome = trim((string)($body['nome'] ?? '')) ?: 'Cliente';
    $comentario = trim((string)($body['comentario'] ?? ''));
    if (strlen($nome) > 100 || strlen($comentario) > 10000) erro('Nome ou comentário muito longo.');
    $st = $pdo->prepare('UPDATE post_aprovacao_link SET usado_em=UTC_TIMESTAMP()
        WHERE token_hash=? AND usado_em IS NULL AND expira_em > UTC_TIMESTAMP()');
    $st->execute([$hash]);
    if (!$st->rowCount()) erro('Link inválido ou expirado.', 404);
    $status = $acao === 'aprovar' ? 'APROVADO' : 'ALTERACAO_SOLICITADA';
    $st = $pdo->prepare('UPDATE post SET status=? WHERE id_post=? AND id_empresa=? AND id_cliente=?');
    $st->execute([$status, $id, $empresa, $post['id_cliente']]);
    if (!$st->rowCount()) throw new RuntimeException('Post alterado.');
    if ($comentario !== '') {
        inserir($pdo, 'comentario_post', ['id_post' => $id, 'autor' => $nome,
            'texto' => $comentario, 'interno' => 'N'], $empresa);
    }
    notificar_equipe($pdo, $post['cliente_nome'], $acao === 'aprovar'
        ? 'aprovou um post.' : 'solicitou alteração em um post.', $id, $empresa);
    $pdo->commit();
    responder();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, 'Não foi possível processar a aprovação.');
}
