<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/../notificacoes/eventos.php';
exigir_login();
$empresa = id_empresa_da_sessao();
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $cliente = id_para_int($_GET['id_cliente'] ?? null);
    if (!$cliente) erro('Cliente obrigatório.');
    exigir_acesso_cliente($pdo,$cliente);
    $st = $pdo->prepare("SELECT id_contrato,nome,caminho_arquivo,criado_em,status FROM contrato_cliente
        WHERE id_empresa=? AND id_cliente=? AND status<>'arquivado' ORDER BY id_contrato DESC");
    $st->execute([$empresa,$cliente]);
    responder(['contratos'=>$st->fetchAll(PDO::FETCH_ASSOC)]);
}
exigir_metodo('POST');
$admin = exigir_admin();
$id = id_para_int($_POST['id_contrato'] ?? null);
$acao = $_POST['acao'] ?? '';
if ($id) {
    $cliente = exigir_acesso_recurso($pdo,'contrato_cliente','id_contrato',$id);
    if (!in_array($acao,['assinado','arquivado'],true)) erro('Ação inválida.');
    $pdo->beginTransaction();
    $st = $pdo->prepare("UPDATE contrato_cliente SET status=?,confirmado_em=UTC_TIMESTAMP(),id_confirmador=?
        WHERE id_contrato=? AND id_empresa=? AND id_cliente=? AND status='pendente'");
    $st->execute([$acao,$admin['id_usuario'],$id,$empresa,$cliente]);
    if (!$st->rowCount()) erro('Documento já finalizado.',409);
    cancelar_aviso($pdo,$empresa,'contrato',$id);
    if ($acao === 'assinado') notificar_cliente_equipe($pdo,$empresa,$cliente,'Contrato','Assinatura confirmada pela equipe.',null,null);
    $pdo->commit();
    responder();
}
$cliente = id_para_int($_POST['id_cliente'] ?? null);
if (!$cliente) erro('Cliente obrigatório.');
exigir_acesso_cliente($pdo,$cliente);
$file = arquivos_de('arquivo')[0] ?? null;
if (!$file || $file['error'] !== UPLOAD_ERR_OK || strlen($file['name']) > 255) erro('Documento inválido.');
$tipo = (new finfo(FILEINFO_MIME_TYPE))->file($file['tmp_name']);
if (!in_array($tipo,['application/pdf','application/msword','application/vnd.openxmlformats-officedocument.wordprocessingml.document','image/jpeg','image/png','image/webp'],true)) erro('Formato inválido.');
$nome = salvar_arquivo($file,"contrato_{$empresa}_{$cliente}");
if (!$nome) erro('Falha no envio.');
try {
    $pdo->beginTransaction();
    $st = $pdo->prepare('INSERT INTO contrato_cliente (id_empresa,id_cliente,nome,caminho_arquivo,criado_em)
        VALUES (?,?,?,?,UTC_TIMESTAMP())');
    $st->execute([$empresa,$cliente,$file['name'],$nome]);
    $id = (int)$pdo->lastInsertId();
    agendar_aviso($pdo,$empresa,$cliente,'contrato',$id);
    $pdo->commit();
    responder(['id_contrato'=>$id]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    unlink(pasta_img().'/'.$nome);
    falha($e,'Falha ao salvar o documento.');
}
