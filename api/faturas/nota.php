<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
exigir_metodo('POST');
$admin = exigir_admin();
$id = id_para_int($_POST['id_fatura'] ?? null);
if (!$id) erro('Fatura obrigatória.');
$cliente = exigir_acesso_recurso($pdo,'fatura','id_fatura',$id);
$empresa = id_empresa_da_sessao();
$file = arquivos_de('arquivo')[0] ?? null;
if (!$file || $file['error'] !== UPLOAD_ERR_OK || (new finfo(FILEINFO_MIME_TYPE))->file($file['tmp_name']) !== 'application/pdf') {
    erro('Envie a nota fiscal em PDF.');
}
$nome = salvar_arquivo($file,'nota_'.$empresa.'_'.$id);
if (!$nome) erro('Erro ao salvar arquivo.');
try {
    $pdo->prepare('INSERT INTO fatura_nota (id_empresa,id_cliente,id_fatura,caminho_arquivo,criado_em,id_usuario)
        VALUES (?,?,?,?,UTC_TIMESTAMP(),?)')->execute([$empresa,$cliente,$id,$nome,$admin['id_usuario']]);
} catch (Throwable $e) {
    unlink(pasta_img().'/'.$nome);
    if ($e instanceof PDOException && $e->getCode() === '23000') erro('Já existe uma nota fiscal vinculada.',409);
    falha($e,'Não foi possível vincular a nota.');
}
responder();
