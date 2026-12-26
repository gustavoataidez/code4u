<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

exigir_login();
if (!DATABASE_DISPONIVEL) erro('Serviço indisponível.', 503);
$method = $_SERVER['REQUEST_METHOD'] ?? '';
if (!in_array($method, ['GET', 'POST'], true)) erro('Método inválido.', 405);
$dados = $method === 'GET' ? $_GET : $_POST;
$cliente = id_para_int($dados['id_cliente'] ?? null);
if (!$cliente) erro('Cliente obrigatório.');
exigir_acesso_cliente($pdo, $cliente);
$empresa = id_empresa_da_sessao();
if ($method === 'GET') {
    $st = $pdo->prepare('SELECT p.nome,a.nome_original,a.caminho_arquivo,a.tipo FROM drive_pasta p
        LEFT JOIN drive_arquivo a ON a.id_pasta=p.id_pasta AND a.id_empresa=p.id_empresa AND a.id_cliente=p.id_cliente
        WHERE p.id_empresa=? AND p.id_cliente=? ORDER BY p.nome,a.id_arquivo');
    $st->execute([$empresa, $cliente]);
    $pastas = [];
    foreach ($st as $row) {
        $pastas[$row['nome']] ??= [];
        if ($row['caminho_arquivo']) {
            $pastas[$row['nome']][] = ['name' => $row['nome_original'], 'data' => $row['caminho_arquivo'], 'type' => $row['tipo']];
        }
    }
    responder(['pastas' => (object)$pastas]);
}

$pasta = trim((string)($dados['pasta'] ?? ''));
if (!preg_match('/\A[\p{L}\p{N} _-]{1,100}\z/u', $pasta) || in_array($pasta, ['__proto__','constructor','prototype'], true)) {
    erro('Use letras, números, espaços, hífens ou sublinhados no nome da pasta.');
}
$arquivos = arquivos_de('arquivos');
if (!$arquivos && ($dados['acao'] ?? '') !== 'criar') erro('Selecione um arquivo.');
$tipos = ['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'application/pdf', 'video/mp4', 'video/webm', 'video/quicktime'];
$finfo = new finfo(FILEINFO_MIME_TYPE);
foreach ($arquivos as &$arquivo) {
    if ($arquivo['error'] !== UPLOAD_ERR_OK || !is_uploaded_file($arquivo['tmp_name'])) erro('Falha no envio. Verifique o limite de upload.');
    $arquivo['tipo_real'] = $finfo->file($arquivo['tmp_name']);
    if (!in_array($arquivo['tipo_real'], $tipos, true)) erro('Formato não suportado.');
    if (strlen($arquivo['name']) > 255 || preg_match('/[\x00-\x1f]/', $arquivo['name'])) erro('Nome de arquivo inválido.');
}
unset($arquivo);
$novos = [];
try {
    $pdo->beginTransaction();
    $st = $pdo->prepare('INSERT INTO drive_pasta (id_empresa,id_cliente,nome) VALUES (?,?,?)
        ON DUPLICATE KEY UPDATE id_pasta=LAST_INSERT_ID(id_pasta)');
    $st->execute([$empresa, $cliente, $pasta]);
    $idPasta = (int)$pdo->lastInsertId();
    $st = $pdo->prepare('INSERT INTO drive_arquivo
        (id_empresa,id_cliente,id_pasta,nome_original,caminho_arquivo,tipo,tamanho,criado_em)
        VALUES (?,?,?,?,?,?,?,UTC_TIMESTAMP())');
    foreach ($arquivos as $arquivo) {
        $nome = salvar_arquivo($arquivo, "drive_{$empresa}_{$cliente}");
        if (!$nome) throw new RuntimeException('Falha no armazenamento.');
        $novos[] = $nome;
        $st->execute([$empresa, $cliente, $idPasta, $arquivo['name'], $nome, $arquivo['tipo_real'], $arquivo['size']]);
    }
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    foreach ($novos as $nome) unlink(pasta_img() . '/' . $nome);
    falha($e, 'Não foi possível salvar no Drive.');
}
responder();
