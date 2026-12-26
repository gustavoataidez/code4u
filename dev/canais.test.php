<?php
require __DIR__.'/../api/notificacoes/eventos.php';
require __DIR__.'/../api/notificacoes/canais.php';
$env = ['CODE4U_URL'=>'https://dev.example.test/','RESEND_API_KEY'=>'dev-key','RESEND_FROM'=>'dev@example.test',
    'META_WHATSAPP_TOKEN'=>'dev-key','META_PHONE_ID'=>'1234','META_TEMPLATE'=>'dev_aviso','META_GRAPH_VERSION'=>'v1.0'];
foreach ($env as $name=>$value) putenv("$name=$value");
$event = ['evento'=>'aprovacao','recurso'=>31,'email'=>'dev@example.test','whatsapp'=>'+15550101111',
    'canal'=>'email','chave'=>str_repeat('a',64)];
$mock = function ($url,$headers,$payload) use ($event) {
    if ($url === 'https://api.resend.com/emails') {
        if (!in_array('Idempotency-Key: '.$event['chave'],$headers,true) ||
            !str_contains($payload['text'],'?aba=aprovacao&item=31')) throw new RuntimeException('E-mail incorreto');
    } elseif ($url === 'https://graph.facebook.com/v1.0/1234/messages') {
        if ($payload['to'] !== '15550101111' || $payload['type'] !== 'template') throw new RuntimeException('WhatsApp incorreto');
    } else throw new RuntimeException('URL incorreta');
    return [200,'{}'];
};
if (enviar_aviso($event,$mock)!=='enviado') exit(1);
$event['canal']='whatsapp';
if (enviar_aviso($event,$mock)!=='enviado') exit(1);
if (enviar_aviso($event,fn()=>[0,false])!=='revisar') exit(1);
putenv('META_WHATSAPP_TOKEN');
if (enviar_aviso($event,fn()=>throw new RuntimeException('Rede indevida'))!=='pendente') exit(1);
echo "Payloads, idempotência e falhas simuladas dos canais verificados.\n";
