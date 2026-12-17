<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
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
if ($idFatura !== null) exigir_acesso_recurso($pdo, 'fatura', 'id_fatura', $idFatura);
if ($mes === '')         erro("Mês é obrigatório.");
if (!is_numeric($valor)) erro("Valor inválido.");
$valor=(float)$valor;
try {
    $dados=["id_cliente"=>$idCliente,"mes"=>$mes,"valor"=>$valor,"vencimento"=>$vencimento,"status"=>$status];
    if ($idFatura === null) $idFatura = inserir($pdo,'fatura',$dados);
    else atualizar($pdo,'fatura',$dados,'id_fatura',$idFatura);
} catch (Throwable $e) { falha($e,"Erro ao salvar fatura."); }
$st=$pdo->prepare("SELECT * FROM fatura WHERE id_fatura = ? LIMIT 1");
$st->execute([$idFatura]);
responder(["fatura" => montar_fatura($st->fetch(PDO::FETCH_ASSOC))]);
