<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

$method = $_SERVER['REQUEST_METHOD'] ?? '';
if (!in_array($method, ['GET', 'HEAD'], true)) erro('Método não permitido.', 405);
$nome = $_GET['arquivo'] ?? '';
if (!is_string($nome) || !preg_match('/\A[^\/\\\\\x00-\x1f\x7f]+\z/u', $nome)
    || $nome[0] === '.') {
    erro('Arquivo não encontrado.', 404);
}

if (isset($_SERVER['HTTP_X_APPROVAL_TOKEN'])) {
    require_once __DIR__ . '/../posts/aprovacao_publica.php';
    if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
    $pdo->beginTransaction();
    [, $midias] = validar_link_aprovacao($pdo, $_SERVER['HTTP_X_APPROVAL_TOKEN']);
    $pdo->commit();
    if (!in_array($nome, array_column($midias, 'data'), true)) erro('Arquivo não encontrado.', 404);
} elseif ($nome !== 'logo-code4u.png') {
    exigir_login();
    if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
    $ids = ids_clientes_autorizados($pdo);
    if (!$ids) erro('Arquivo não encontrado.', 404);
    $empresa = id_empresa_da_sessao();
    $placeholders = implode(',', array_fill(0, count($ids), '?'));
    $filtroPortal = id_cliente_da_sessao() === null ? '' : " AND p.status <> 'EM_DESENVOLVIMENTO' AND NOT (p.status='AGUARDANDO_APROVACAO' AND p.aprovacao='N')";
    $referencias = [
        ["cliente f", "f.logo", "f.id_cliente"],
        ["atendimento_mensagem f JOIN atendimento t ON t.id_ticket=f.id_ticket AND t.id_empresa=f.id_empresa", "f.anexo", "t.id_cliente"],
        ["fatura_nota f JOIN fatura ft ON ft.id_fatura=f.id_fatura AND ft.id_empresa=f.id_empresa AND ft.id_cliente=f.id_cliente", "f.caminho_arquivo", "f.id_cliente"],
        ["contrato_cliente f", "f.caminho_arquivo", "f.id_cliente"],
        ["drive_arquivo f", "f.caminho_arquivo", "f.id_cliente"],
        ["relatorio f", "f.caminho_arquivo", "f.id_cliente"],
        ["midia_post f JOIN post p ON p.id_post=f.id_post AND p.id_empresa=f.id_empresa$filtroPortal", "f.caminho_arquivo", "p.id_cliente"],
        ["midia_story f JOIN story s ON s.id_story=f.id_story AND s.id_empresa=f.id_empresa", "f.caminho_arquivo", "s.id_cliente"],
        ["anexo_sugestao f JOIN sugestao_cliente s ON s.id_sugestao=f.id_sugestao AND s.id_empresa=f.id_empresa", "f.caminho_arquivo", "s.id_cliente"],
    ];
    $autorizado = false;
    foreach ($referencias as [$from, $arquivo, $cliente]) {
        if ($from === 'contrato_cliente f') $from .= " JOIN cliente cdoc ON cdoc.id_cliente=f.id_cliente AND cdoc.id_empresa=f.id_empresa AND f.status<>'arquivado'";
        if ($arquivo === 'f.logo'  && !tem_coluna($pdo, 'cliente', 'logo')) continue;
        $st = $pdo->prepare("SELECT 1 FROM $from WHERE f.id_empresa=?
            AND BINARY $arquivo=BINARY ? AND $cliente IN ($placeholders) LIMIT 1");
        $st->execute(array_merge([$empresa, $nome], $ids));
        if ($st->fetchColumn()) {
            $autorizado = true;
            break;
        }
    }
    if (!$autorizado) erro('Arquivo não encontrado.', 404);
}

$raiz = realpath(pasta_img());
$caminho = $raiz ? realpath($raiz . DIRECTORY_SEPARATOR . $nome) : false;
if ($caminho === false || dirname($caminho) !== $raiz || !is_file($caminho)) {
    erro('Arquivo não encontrado.', 404);
}
$arquivo = fopen($caminho, 'rb');
if (!$arquivo) erro('Arquivo não encontrado.', 404);
$tamanho = fstat($arquivo)['size'];
$mime = (new finfo(FILEINFO_MIME_TYPE))->file($caminho);
$inline = in_array($mime, [
    'image/jpeg', 'image/png', 'image/gif', 'image/webp', 'image/avif',
    'video/mp4', 'video/quicktime', 'video/webm', 'application/pdf',
], true);
$baixar = ($_GET['download'] ?? '') === '1' || !$inline;

session_write_close();
header('Cache-Control: private, no-store');
header('X-Content-Type-Options: nosniff');
header('Content-Security-Policy: sandbox');
header('Content-Type: ' . ($inline ? $mime : 'application/octet-stream'));
header("Content-Disposition: " . ($baixar ? 'attachment' : 'inline') . "; filename*=UTF-8''" . rawurlencode($nome));
header('Accept-Ranges: bytes');

$inicio = 0;
$fim = $tamanho - 1;
$range = $_SERVER['HTTP_RANGE'] ?? '';
if ($range !== '') {
    if (preg_match('/\Abytes=(\d*)-(\d*)\z/', $range, $partes) && $partes[1] . $partes[2] !== '') {
        if ($partes[1] === '') {
            $inicio = max(0, $tamanho - (int)$partes[2]);
        } else {
            $inicio = (int)$partes[1];
            if ($partes[2] !== '') $fim = min($fim, (int)$partes[2]);
        }
    } else {
        $inicio = $tamanho;
    }
    if ($inicio > $fim) {
        http_response_code(416);
        header("Content-Range: bytes */$tamanho");
        fclose($arquivo);
        exit;
    }
    http_response_code(206);
    header("Content-Range: bytes $inicio-$fim/$tamanho");
}
$restante = $fim - $inicio + 1;
header("Content-Length: $restante");
if ($method === 'GET' && fseek($arquivo, $inicio) === 0) {
    while ($restante > 0 && !connection_aborted()) {
        $bloco = fread($arquivo, min($restante, 65536));
        if ($bloco === false || $bloco === '') break;
        echo $bloco;
        $restante -= strlen($bloco);
    }
}
fclose($arquivo);
