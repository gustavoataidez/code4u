<?php
function asaas_requisicao(string $path, ?array $payload = null): array {
    $key = getenv('ASAAS_API_KEY');
    $modo = getenv('ASAAS_AMBIENTE');
    $urls = ['sandbox'=>'https://api-sandbox.asaas.com/v3','producao'=>'https://api.asaas.com/v3'];
    if (!$key || !isset($urls[$modo]) || !function_exists('curl_init')) throw new RuntimeException('Asaas indisponível.');
    $curl = curl_init($urls[$modo].$path);
    curl_setopt_array($curl,[
        CURLOPT_RETURNTRANSFER=>true, CURLOPT_TIMEOUT=>20, CURLOPT_CONNECTTIMEOUT=>5,
        CURLOPT_HTTPHEADER=>['access_token: '.$key,'Content-Type: application/json','User-Agent: Code4U-Social-Hub'],
    ]);
    if ($payload !== null) {
        curl_setopt($curl,CURLOPT_POST,true);
        curl_setopt($curl,CURLOPT_POSTFIELDS,json_encode($payload, JSON_THROW_ON_ERROR));
    }
    $body = curl_exec($curl);
    $http = curl_getinfo($curl,CURLINFO_HTTP_CODE);
    curl_close($curl);
    if ($http < 200 || $http >= 300 || !$body) throw new RuntimeException('Erro no Asaas.');
    return json_decode($body,true,512,JSON_THROW_ON_ERROR);
}

function centavos_asaas($valor): int {
    if (!is_numeric($valor) || !preg_match('/^\d{1,10}(?:\.\d{1,2})?$/D',(string)$valor)) return -1;
    [$reais,$centavos] = array_pad(explode('.',(string)$valor),2,'');
    return (int)$reais * 100 + (int)str_pad($centavos,2,'0');
}

function validar_cobranca(array $registro, array $pagamento): bool {
    return ($pagamento['customer'] ?? '') === $registro['customer']
        && ($pagamento['externalReference'] ?? '') === $registro['referencia']
        && ($pagamento['billingType'] ?? '') === $registro['tipo']
        && centavos_asaas($pagamento['originalValue'] ?? $pagamento['value'] ?? null) === centavos_asaas($registro['valor'])
        && ($pagamento['dueDate'] ?? '') === $registro['vencimento']
        && preg_match('/^pay_[a-zA-Z0-9_]+$/D',$pagamento['id'] ?? '')
        && (!$registro['pagamento'] || $registro['pagamento'] === $pagamento['id']);
}

function emitir_asaas(PDO $pdo, array $registro, callable $http): void {
    $payload = [
        'customer'=>$registro['customer'],'billingType'=>$registro['tipo'],
        'value'=>(float)$registro['valor'],'dueDate'=>$registro['vencimento'],
        'externalReference'=>$registro['referencia'],
    ];
    if (isset($registro['base_dias'])) {
        $payload['fine'] = ['value'=>(float)$registro['multa'],'type'=>'PERCENTAGE'];
        $payload['interest'] = ['value'=>(float)$registro['juros']];
    }
    $pagamento = $http('/payments',$payload);
    if (!validar_cobranca($registro,$pagamento)) throw new RuntimeException('Divergência na cobrança.');
    $boleto = $pagamento['bankSlipUrl'] ?? null;
    if ($boleto && !preg_match('~^https://(?:[a-z0-9-]+\.)*asaas\.com/~i',$boleto)) $boleto = null;
    $st = $pdo->prepare("UPDATE asaas_cobranca SET pagamento=?,estado='PENDENTE',boleto=?
        WHERE referencia=? AND estado='EMITINDO'");
    $st->execute([$pagamento['id'],$boleto,$registro['referencia']]);
    if (!$st->rowCount()) throw new RuntimeException('Reserva alterada.');
    if ($registro['tipo'] === 'PIX') {
        $pix = $http('/payments/'.$pagamento['id'].'/pixQrCode');
        if (empty($pix['payload']) || empty($pix['encodedImage']) || !base64_decode($pix['encodedImage'],true)) {
            throw new RuntimeException('Pix indisponível.');
        }
        $pdo->prepare('UPDATE asaas_cobranca SET pix=?,qr=? WHERE referencia=? AND pagamento=?')
            ->execute([$pix['payload'],$pix['encodedImage'],$registro['referencia'],$pagamento['id']]);
    }
}
