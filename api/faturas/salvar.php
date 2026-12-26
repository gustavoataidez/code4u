<?php
require_once __DIR__ . '/../notificacoes/eventos.php';
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
require_once __DIR__ . '/baixa.php';
require_once __DIR__ . '/../financeiro/calculo.php';
exigir_metodo('POST');
exigir_admin();
$body=corpo_json();
$idFatura=id_para_int($body['id_fatura'] ?? null);
$idCliente=id_para_int($body['id_cliente'] ?? null);
$mes=trim($body['mes'] ?? '');
$valor=$body['valor'] ?? null;
$vencimento=($body['vencimento'] ?? '') !== '' ? $body['vencimento'] : null;
$status=fatura_status_para_banco($body['status'] ?? 'pendente');
if ($idCliente === null) erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
if ($idFatura !== null && exigir_acesso_recurso($pdo, 'fatura', 'id_fatura', $idFatura) !== $idCliente) {
    erro('A fatura pertence a outro cliente.', 403);
}
if ($mes === '')         erro("Mês é obrigatório.");
if (!is_numeric($valor)) erro("Valor inválido.");
$valor=(float)$valor;
try {
    $pdo->beginTransaction();
    if ($idFatura !== null) {
        $st = $pdo->prepare('SELECT id_fatura FROM fatura WHERE id_empresa=? AND id_fatura=? FOR UPDATE');
        $st->execute([id_empresa_da_sessao(),$idFatura]);
        $st = $pdo->prepare('SELECT 1 FROM asaas_cobranca WHERE id_empresa=? AND id_fatura=?');
        $st->execute([id_empresa_da_sessao(),$idFatura]);
        if ($st->fetchColumn()) erro('Esta fatura é gerenciada pelo Asaas.',409);
    }
    $dados=["id_cliente" =>$idCliente,"mes"=>$mes,"valor"=>$valor,"vencimento"=>$vencimento];
    if ($idFatura === null) $dados['status'] = 'PENDENTE';
    if ($idFatura === null) {
        $idFatura = inserir($pdo,'fatura',$dados);
        copiar_encargos($pdo,id_empresa_da_sessao(),$idCliente,$idFatura);
    }
    else atualizar($pdo,'fatura',$dados,'id_fatura',$idFatura);
    registrar_status_fatura($pdo, $idFatura, $status);
    aviso_fatura($pdo,id_empresa_da_sessao(),$idFatura);
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, 'Erro ao salvar fatura.');
}
$st=$pdo->prepare("SELECT * FROM fatura WHERE id_fatura = ? AND id_empresa = ? LIMIT 1");
$st->execute([$idFatura, id_empresa_da_sessao()]);
responder(["fatura" => montar_fatura($st->fetch(PDO::FETCH_ASSOC))]);
