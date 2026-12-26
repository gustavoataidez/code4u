<?php
if (getenv('DB_NAME') !== 'code4u_synthetic' || getenv('DB_HOST') !== 'db' || getenv('ASAAS_API_KEY')) exit(1);
require 'api/database.php';
require 'api/financeiro/asaas.php';
$pdo->beginTransaction();
$pdo->exec("INSERT INTO fatura VALUES (90,11,1,'2026-06',120.50,'2026-06-10','PENDENTE')");
$pdo->exec("INSERT INTO asaas_cobranca (id_empresa,id_cliente,id_fatura,referencia,customer,valor,vencimento,tipo,estado,criado_em)
    VALUES (1,11,90,'ref_dev_90','cus_dev_a',120.50,'2026-06-10','PIX','EMITINDO',UTC_TIMESTAMP())");
$registro = $pdo->query('SELECT * FROM asaas_cobranca WHERE id_fatura=90')->fetch(PDO::FETCH_ASSOC);
emitir_asaas($pdo,$registro,function ($path,$body=null) {
    if ($path === '/payments') {
        if ($body['customer'] !== 'cus_dev_a' || $body['value'] !== 120.5 || isset($body['interest']) || isset($body['fine'])) {
            throw new RuntimeException('Payload incorreto');
        }
        return $body + ['id'=>'pay_dev_a'];
    }
    if ($path !== '/payments/pay_dev_a/pixQrCode') throw new RuntimeException('Caminho incorreto');
    return ['encodedImage'=>base64_encode(file_get_contents('brand/code4u-192.png')),'payload'=>'DEV-PIX-SINTETICO'];
});
$pdo->commit();
echo "Emissão Pix simulada e validada.\n";
