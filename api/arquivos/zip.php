<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

exigir_metodo('GET');
exigir_login();
if (!DATABASE_DISPONIVEL) erro('Serviço indisponível.', 503);
$empresa = id_empresa_da_sessao();
$post = id_para_int($_GET['id_post'] ?? null);
$mes = $_GET['mes'] ?? '';
if ($post !== null) {
    $cliente = exigir_acesso_recurso($pdo, 'post', 'id_post', $post);
    $filtro = 'p.id_post = ?';
    $params = [$post];
    $nome = "post-$post.zip";
} else {
    $cliente = id_para_int($_GET['id_cliente'] ?? null);
    if (!$cliente || !is_string($mes) || !preg_match('/\A\d{4}-(0[1-9]|1[0-2])\z/', $mes)) {
        erro('Informe o cliente e o mês.');
    }
    exigir_acesso_cliente($pdo, $cliente);
    $filtro = 'p.data_publicacao >= ? AND p.data_publicacao < DATE_ADD(?, INTERVAL 1 MONTH)';
    $params = [$mes . '-01', $mes . '-01'];
    $nome = "arquivos-$mes.zip";
}
if (!class_exists('ZipArchive')) erro('ZIP indisponível neste servidor.', 503);
$portal = id_cliente_da_sessao() !== null ? " AND p.status <> 'EM_DESENVOLVIMENTO' AND NOT (p.status='AGUARDANDO_APROVACAO' AND p.aprovacao='N')" : '';
$st = $pdo->prepare("SELECT p.id_post, m.id_midia_post, m.caminho_arquivo
    FROM post p JOIN midia_post m ON m.id_post=p.id_post AND m.id_empresa=p.id_empresa
    WHERE p.id_empresa=? AND p.id_cliente=? AND $filtro $portal
    ORDER BY p.id_post, m.id_midia_post LIMIT 501");
$st->execute(array_merge([$empresa, $cliente], $params));
$midias = $st->fetchAll(PDO::FETCH_ASSOC);
if ($post === null) {
    $st = $pdo->prepare('SELECT a.id_arquivo,a.caminho_arquivo FROM drive_arquivo a
        JOIN drive_pasta p ON p.id_pasta=a.id_pasta AND p.id_empresa=a.id_empresa AND p.id_cliente=a.id_cliente
        WHERE a.id_empresa=? AND a.id_cliente=? AND p.nome=? ORDER BY a.id_arquivo LIMIT 501');
    $st->execute([$empresa, $cliente, $mes]);
    $midias = array_merge($midias, $st->fetchAll(PDO::FETCH_ASSOC));
}
if (!$midias) erro('Nenhuma mídia disponível.', 404);
if (count($midias) > 500) erro('Muitos arquivos. Baixe por post.', 413);

$raiz = realpath(pasta_img());
$arquivos = [];
$total = 0;
foreach ($midias as $midia) {
    $arquivo = $midia['caminho_arquivo'];
    $caminho = $raiz ? realpath($raiz . '/' . $arquivo) : false;
    if (!$caminho || dirname($caminho) !== $raiz || basename($arquivo) !== $arquivo || !is_file($caminho)) {
        erro('Uma das mídias está indisponível.', 409);
    }
    $total += filesize($caminho);
    if ($total > 256 * 1024 * 1024) erro('O ZIP excede 256 MB. Baixe por post ou por arquivo.', 413);
    $ext = pathinfo($arquivo, PATHINFO_EXTENSION);
    $entrada = isset($midia['id_arquivo']) ? 'drive/arquivo-' . $midia['id_arquivo']
        : 'post-' . $midia['id_post'] . '/card-' . $midia['id_midia_post'];
    if (preg_match('/\A[a-z0-9]{1,12}\z/i', $ext)) $entrada .= '.' . $ext;
    $arquivos[$entrada] = $caminho;
}
session_write_close();
$temp = tempnam(sys_get_temp_dir(), 'code4u-zip-');
if ($temp === false) erro('Não foi possível criar o ZIP.', 503);
register_shutdown_function(static function () use ($temp) {
    if (is_file($temp)) unlink($temp);
});
$zip = new ZipArchive();
if ($zip->open($temp, ZipArchive::OVERWRITE) !== true) erro('Não foi possível criar o ZIP.', 503);
foreach ($arquivos as $entrada => $caminho) {
    if (!$zip->addFile($caminho, $entrada) || !$zip->setCompressionName($entrada, ZipArchive::CM_STORE)) {
        erro('Não foi possível incluir a mídia no ZIP.', 503);
    }
}
if (!$zip->close()) erro('Não foi possível concluir o ZIP.', 503);
header('Content-Type: application/zip');
header('Cache-Control: private, no-store');
header('Content-Disposition: attachment; filename="' . $nome . '"');
header('Content-Length: ' . filesize($temp));
readfile($temp);
