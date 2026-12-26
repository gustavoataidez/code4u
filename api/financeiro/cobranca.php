<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/asaas.php';
exigir_metodo('POST');
exigir_admin();
$b = corpo_json();
$empresa = id_empresa_da_sessao();
if (!function_exists('curl_init') || !getenv('ASAAS_API_KEY') || !in_array(getenv('ASAAS_AMBIENTE'),['sandbox','producao'],true)) erro('Asaas não configurado.',503);
$id = id_para_int($b['id_fatura'] ?? null);
$tipo = $b['tipo'] ?? '';
if (!$id || !in_array($tipo,['PIX','BOLETO'],true)) erro('Fatura ou forma de pagamento inválida.');
$cliente = exigir_acesso_recurso($pdo,'fatura','id_fatura',$id);
try {
    $pdo->beginTransaction();
    $st = $pdo->prepare("SELECT f.valor,f.vencimento,a.customer,enc.multa,enc.juros,enc.base_dias FROM fatura f
        LEFT JOIN fatura_encargos enc ON enc.id_empresa=f.id_empresa AND enc.id_cliente=f.id_cliente AND enc.id_fatura=f.id_fatura
        JOIN asaas_cliente a ON a.id_empresa=f.id_empresa AND a.id_cliente=f.id_cliente
        WHERE f.id_empresa=? AND f.id_cliente=? AND f.id_fatura=? AND f.status='PENDENTE' FOR UPDATE");
    $st->execute([$empresa,$cliente,$id]);
    $registro = $st->fetch(PDO::FETCH_ASSOC);
    if (!$registro || centavos_asaas($registro['valor']) <= 0 || !$registro['vencimento']) erro('Verifique o cadastro Asaas, valor e vencimento.',409);
    if ($registro['base_dias'] && (int)$registro['base_dias'] !== 30 && (float)$registro['juros'] > 0) {
        erro('A emissão pelo Asaas requer juros mensais. Confira a regra do contrato.',409);
    }
    $registro['referencia'] = 'code4u-'.bin2hex(random_bytes(16));
    $registro['pagamento'] = null;
    $registro['tipo'] = $tipo;
    $st = $pdo->prepare("INSERT INTO asaas_cobranca
        (id_empresa,id_cliente,id_fatura,referencia,customer,valor,vencimento,tipo,estado,criado_em)
        VALUES (?,?,?,?,?,?,?,?,'EMITINDO',UTC_TIMESTAMP())");
    $st->execute([$empresa,$cliente,$id,$registro['referencia'],$registro['customer'],$registro['valor'],$registro['vencimento'],$tipo]);
    $pdo->commit();
    emitir_asaas($pdo,$registro,'asaas_requisicao');
    responder();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    if ($e instanceof PDOException && $e->getCode()==='23000') erro('Esta fatura já tem uma cobrança registrada.',409);
    erro('Emissão não confirmada. Confira a referência no Asaas antes de repetir.',502);
}
