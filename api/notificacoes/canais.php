<?php
function enviar_aviso(array $f, ?callable $transporte = null): string {
    $base = getenv('CODE4U_URL');
    if (!$base || !preg_match('~^https://[^/?#]+(?:/[^?#]*)?$~D',$base)) return 'pendente';
    [$titulo,$aba] = AVISOS[$f['evento']];
    if ($f['evento'] === 'fatura' && $f['agendado'] > $f['referencia']) $titulo = 'Fatura vencida';
    if ($f['evento'] === 'reuniao') $titulo .= ' · ' . $f['referencia'] . ' UTC';
    $link = rtrim($base,'/').'/?aba='.$aba.'&item='.(int)$f['recurso'];
    if ($f['canal'] === 'email') {
        $key = getenv('RESEND_API_KEY');
        $from = getenv('RESEND_FROM');
        if (!$key || !$from) return 'pendente';
        $url = 'https://api.resend.com/emails';
        $headers = ['Authorization: Bearer '.$key,'Idempotency-Key: '.$f['chave']];
        $payload = ['from'=>$from,'to'=>[$f['email']],'subject'=>$titulo,'text'=>$titulo."\n".$link];
    } else {
        $key = getenv('META_WHATSAPP_TOKEN');
        $phone = getenv('META_PHONE_ID');
        $template = getenv('META_TEMPLATE');
        $version = getenv('META_GRAPH_VERSION');
        if (!$key || !$template || !preg_match('/^\d+$/D',$phone) || !preg_match('/^v\d+\.\d+$/D',$version)) return 'pendente';
        $url = "https://graph.facebook.com/$version/$phone/messages";
        $headers = ['Authorization: Bearer '.$key];
        $payload = ['messaging_product'=>'whatsapp','to'=>ltrim($f['whatsapp'],'+'),'type'=>'template',
            'template'=>['name'=>$template,'language'=>['code'=>'pt_BR'],'components'=>[['type'=>'body',
            'parameters'=>[['type'=>'text','text'=>$titulo],['type'=>'text','text'=>$link]]]]]];
    }
    if ($transporte) {
        [$code,$result] = $transporte($url,$headers,$payload);
    } else {
        if (!function_exists('curl_init')) return 'falhou';
        $curl = curl_init($url);
        curl_setopt_array($curl,[CURLOPT_POST=>true,CURLOPT_RETURNTRANSFER=>true,CURLOPT_TIMEOUT=>15,
            CURLOPT_HTTPHEADER=>[...$headers,'Content-Type: application/json'],CURLOPT_POSTFIELDS=>json_encode($payload)]);
        $result = curl_exec($curl);
        $code = curl_getinfo($curl,CURLINFO_HTTP_CODE);
        curl_close($curl);
    }
    if ($result === false) return $f['canal']==='email' ? 'pendente' : 'revisar';
    if ($code >= 200 && $code < 300) return 'enviado';
    if ($code === 429 || ($code >= 500 && $f['canal']==='email')) return 'pendente';
    return $code >= 500 ? 'revisar' : 'falhou';
}
