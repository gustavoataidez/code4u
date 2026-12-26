<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$u = exigir_login();
$empresa = id_empresa_da_sessao();
$cliente = id_cliente_da_sessao();
$id = id_para_int($_POST['id_ticket'] ?? null);
$tipo = $_POST['tipo'] ?? '';
$texto = trim((string)($_POST['texto'] ?? ''));
$anexos = arquivos_de('anexo');
$anexo = $anexos[0] ?? null;
$editar = isset($_POST['status']);
if ($editar) {
    exigir_equipe();
    if (!$id || !in_array($_POST['status'], ['recebido','andamento','resolvido'], true)
        || !in_array($_POST['escopo'] ?? '', ['','dentro','fora'], true)) erro('Status ou escopo inválido.');
} elseif (!$texto && !$anexo) {
    erro('Escreva uma mensagem ou selecione um arquivo.');
}
if (!$id && (!$cliente || !in_array($tipo, ['feedback','sugestao','duvida','demanda'], true))) {
    erro('Tipo ou cliente inválido.');
}
if ($id) $cliente = exigir_acesso_recurso($pdo, 'atendimento', 'id_ticket', $id);
else exigir_acesso_cliente($pdo, $cliente);
if ($anexo && ($anexo['error'] !== UPLOAD_ERR_OK || count($anexos) > 1 || strlen($anexo['name']) > 255)) {
    erro('Anexo inválido.');
}
$nome = null;
try {
    $pdo->beginTransaction();
    if (!$id) {
        $pdo->prepare('INSERT INTO atendimento (id_empresa,id_cliente,tipo,atualizado_em)
            VALUES (?,?,?,UTC_TIMESTAMP())')->execute([$empresa, $cliente, $tipo]);
        $id = (int)$pdo->lastInsertId();
    }
    $st = $pdo->prepare('SELECT status FROM atendimento WHERE id_ticket=? AND id_empresa=? AND id_cliente=? FOR UPDATE');
    $st->execute([$id, $empresa, $cliente]);
    $status = $st->fetchColumn();
    if (!$status) erro('Conversa indisponível.', 404);
    if ($editar) {
        $pdo->prepare('UPDATE atendimento SET status=?,escopo=?,atualizado_em=UTC_TIMESTAMP()
            WHERE id_ticket=? AND id_empresa=?')->execute([$_POST['status'], $_POST['escopo'] ?: null, $id, $empresa]);
    } else {
        if ($status === 'resolvido') erro('Conversa encerrada.', 409);
        if ($anexo) {
            $nome = salvar_arquivo($anexo, "atendimento_{$id}");
            if (!$nome) throw new RuntimeException('Falha no upload.');
        }
        $pdo->prepare('INSERT INTO atendimento_mensagem (id_ticket,id_empresa,id_usuario,autor,texto,anexo,nome_original,criado_em)
            VALUES (?,?,?,?,?,?,?,UTC_TIMESTAMP())')->execute([
                $id, $empresa, $u['id_usuario'], $u['nome'], $texto, $nome, $anexo['name'] ?? null,
            ]);
        $pdo->prepare('UPDATE atendimento SET atualizado_em=UTC_TIMESTAMP() WHERE id_ticket=? AND id_empresa=?')
            ->execute([$id, $empresa]);
        if (id_cliente_da_sessao()) {
            notificar_cliente_equipe($pdo, $empresa, $cliente, $u['nome'], 'enviou uma mensagem.', null, $id);
        }
    }
    $pdo->commit();
    responder(['id_ticket' => $id]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    if ($nome) unlink(pasta_img() . '/' . $nome);
    falha($e, 'Não foi possível salvar a conversa.');
}
