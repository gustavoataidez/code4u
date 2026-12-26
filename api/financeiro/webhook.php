<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/../notificacoes/eventos.php';
require_once __DIR__.'/asaas.php';
exigir_metodo('POST');
$secret = getenv('ASAAS_WEBHOOK_TOKEN');
if (!$secret || !hash_equals($secret,$_SERVER['HTTP_ASAAS_ACCESS_TOKEN'] ?? '')) erro('Acesso negado.',401);
if (!DATABASE_DISPONIVEL) erro('Serviço indisponível.',503);
$b = corpo_json();
$eventId = $b['id'] ?? '';
$event = $b['event'] ?? '';
$payment = $b['payment'] ?? [];
if (!is_string($eventId) || !preg_match('/^[a-zA-Z0-9_&-]{1,128}$/D',$eventId) || !is_string($event)) erro('Evento inválido.');
$states = ['PAYMENT_CONFIRMED'=>'CONFIRMED','PAYMENT_RECEIVED'=>'RECEIVED','PAYMENT_OVERDUE'=>'OVERDUE'];
$revisao = in_array($event,['PAYMENT_REFUNDED','PAYMENT_PARTIALLY_REFUNDED','PAYMENT_REFUND_IN_PROGRESS',
    'PAYMENT_REFUND_DENIED','PAYMENT_CHARGEBACK_REQUESTED','PAYMENT_CHARGEBACK_DISPUTE','PAYMENT_AWAITING_CHARGEBACK_REVERSAL'],true);
if (!$revisao && !isset($states[$event])) responder(['ignorado'=>true]);
if (!is_array($payment) || !is_string($payment['id'] ?? null) || (!$revisao && ($payment['status'] ?? '') !== $states[$event])) erro('Pagamento inválido.');
try {
    $pdo->beginTransaction();
    $st = $pdo->prepare('SELECT * FROM asaas_cobranca WHERE pagamento=? FOR UPDATE');
    $st->execute([$payment['id']]);
    $registro = $st->fetch(PDO::FETCH_ASSOC);
    if (!$registro) {
        $st = $pdo->prepare("SELECT 1 FROM asaas_cobranca WHERE referencia=? AND estado='EMITINDO'");
        $st->execute([$payment['externalReference'] ?? '']);
        if ($st->fetchColumn()) erro('Emissão em confirmação. Repita o evento.',503);
        responder(['ignorado'=>true]);
    }
    if (!validar_cobranca($registro,$payment)) erro('Divergência na cobrança.',409);
    $empresa = (int)$registro['id_empresa'];
    $id = (int)$registro['id_fatura'];
    $cliente = (int)$registro['id_cliente'];
    $st = $pdo->prepare('SELECT 1 FROM asaas_webhook WHERE id_evento=?');
    $st->execute([$eventId]);
    if ($st->fetchColumn()) responder(['duplicado'=>true]);
    $st = $pdo->prepare('SELECT status,valor,vencimento FROM fatura WHERE id_empresa=? AND id_cliente=? AND id_fatura=? FOR UPDATE');
    $st->execute([$empresa,$cliente,$id]);
    $fatura = $st->fetch(PDO::FETCH_ASSOC);
    if (!$fatura || centavos_asaas($fatura['valor']) !== centavos_asaas($registro['valor']) ||
        $fatura['vencimento'] !== $registro['vencimento']) erro('Fatura divergente.',409);
    $pdo->prepare('INSERT INTO asaas_webhook VALUES (?,?,?,?,UTC_TIMESTAMP())')->execute([$eventId,$empresa,$id,$event]);
    if ($revisao) {
        $pdo->prepare("UPDATE asaas_cobranca SET estado='REVISAO' WHERE id_empresa=? AND id_fatura=?")->execute([$empresa,$id]);
        notificar_cliente_equipe($pdo,$empresa,$cliente,'Financeiro','Estorno ou contestação. Revisar fatura '.$id.'.',null,null);
        $pdo->commit();
        responder(['revisao'=>true]);
    }
    if ($registro['estado'] === 'REVISAO') {
        $pdo->commit();
        responder(['revisao'=>true]);
    }
    if ($fatura['status'] !== 'PAGO') {
        if ($event === 'PAYMENT_OVERDUE') {
            $pdo->prepare("UPDATE asaas_cobranca SET estado='VENCIDA' WHERE id_empresa=? AND id_fatura=?")->execute([$empresa,$id]);
        } else {
            $pdo->prepare("UPDATE fatura SET status='PAGO' WHERE id_empresa=? AND id_cliente=? AND id_fatura=?")
                ->execute([$empresa,$cliente,$id]);
            $pdo->prepare("INSERT INTO fatura_evento (id_empresa,id_cliente,id_fatura,id_usuario,status,criado_em)
                VALUES (?,?,?,NULL,'PAGO',UTC_TIMESTAMP())")->execute([$empresa,$cliente,$id]);
            cancelar_aviso($pdo,$empresa,'fatura',$id);
            notificar_cliente_equipe($pdo,$empresa,$cliente,'Financeiro','Pagamento confirmado pelo Asaas.',null,null);
        }
    }
    if ($event === 'PAYMENT_RECEIVED' || ($event === 'PAYMENT_CONFIRMED' && $registro['estado'] !== 'RECEIVED')) {
        $pdo->prepare('UPDATE asaas_cobranca SET estado=? WHERE id_empresa=? AND id_fatura=?')
            ->execute([$states[$event],$empresa,$id]);
    }
    $pdo->commit();
    responder();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e,'Falha ao processar o evento.');
}
