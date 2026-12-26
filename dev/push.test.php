<?php
if (getenv('DB_NAME') !== 'code4u_synthetic' || getenv('DB_HOST') !== 'db') exit(1);
require 'api/database.php';
require 'api/notificacoes/fila.php';
require 'vendor/autoload.php';
$keys=Minishlink\WebPush\VAPID::createVapidKeys();
putenv('VAPID_PUBLIC_KEY='.$keys['publicKey']);
putenv('VAPID_PRIVATE_KEY='.$keys['privateKey']);
putenv('VAPID_SUBJECT=mailto:dev@example.test');
$pdo->beginTransaction();
$url='https://fcm.googleapis.com/fcm/send/dev-only';
$st=$pdo->prepare('INSERT INTO push_assinatura (id_empresa,id_cliente,id_usuario,endpoint_hash,endpoint,p256dh,auth,criado_em)
 VALUES(1,11,6,?,?,?,?,UTC_TIMESTAMP()-INTERVAL 1 DAY)');
$st->execute([hash('sha256',$url,true),$url,$keys['publicKey'],rtrim(strtr(base64_encode(random_bytes(16)),'+/','-_'),'=')]);
agendar_aviso($pdo,1,11,'briefing',11);
preparar_fila($pdo,time()+2);
preparar_fila($pdo,time()+2);
$rows=$pdo->query("SELECT f.*,e.evento,e.recurso,e.id_cliente FROM aviso_fila f JOIN aviso_evento e ON e.id_evento=f.id_evento
 WHERE f.canal='push' AND e.evento='briefing'")->fetchAll(PDO::FETCH_ASSOC);
if (count($rows)!==1) throw new RuntimeException('Duplicidade');
$result = enviar_push($pdo,$rows[0],function($sub,$payload) use ($url) {
    if ($sub->getEndpoint() !== $url || json_decode($payload,true)['aba'] !== 'briefing') throw new RuntimeException('Destino incorreto');
    return new class { public function isSuccess(){return true;} };
});
if ($result !== 'enviado') throw new RuntimeException('Envio sintético falhou');
$pdo->rollBack();
echo "Push: assinatura, fila e transporte simulado verificados.\n";
