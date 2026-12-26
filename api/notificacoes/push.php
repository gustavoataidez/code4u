<?php
function push_configurado(): bool {
    return getenv('VAPID_PUBLIC_KEY') && getenv('VAPID_PRIVATE_KEY') && getenv('VAPID_SUBJECT')
        && is_file(__DIR__.'/../../vendor/autoload.php');
}

function endpoint_push_valido(string $url): bool {
    return strlen($url) <= 2048 && preg_match(
        '~\Ahttps://(?:fcm\.googleapis\.com|updates\.push\.services\.mozilla\.com|web\.push\.apple\.com|[a-z0-9-]+\.notify\.windows\.com)/[^\s#]+\z~i',
        $url
    );
}

function enviar_push(PDO $pdo, array $f, ?callable $transporte = null): string {
    if (!push_configurado()) return 'pendente';
    $st = $pdo->prepare("SELECT p.endpoint,p.auth,p.p256dh FROM push_assinatura p
        JOIN usuario u ON u.id_usuario=p.id_usuario AND u.id_empresa=p.id_empresa AND u.id_cliente=p.id_cliente
        WHERE p.id_push=? AND p.id_empresa=? AND p.id_cliente=? AND u.ativo='S'");
    $st->execute([$f['id_push'],$f['id_empresa'],$f['id_cliente']]);
    $sub = $st->fetch(PDO::FETCH_ASSOC);
    if (!$sub || !endpoint_push_valido($sub['endpoint'])) return 'cancelado';
    require_once __DIR__.'/../../vendor/autoload.php';
    $subscription = Minishlink\WebPush\Subscription::create([
        'endpoint'=>$sub['endpoint'],'keys'=>['auth'=>$sub['auth'],'p256dh'=>$sub['p256dh']],
        'contentEncoding'=>'aes128gcm',
    ]);
    $payload = json_encode(['aba'=>AVISOS[$f['evento']][1],'item'=>(int)$f['recurso']],JSON_THROW_ON_ERROR);
    if ($transporte) {
        $report = $transporte($subscription,$payload);
    } else {
        $webPush = new Minishlink\WebPush\WebPush(['VAPID'=>[
            'subject'=>getenv('VAPID_SUBJECT'),'publicKey'=>getenv('VAPID_PUBLIC_KEY'),
            'privateKey'=>getenv('VAPID_PRIVATE_KEY'),
        ]],['TTL'=>3600],10);
        $report = $webPush->sendOneNotification($subscription,$payload);
    }
    if ($report->isSuccess()) return 'enviado';
    if ($report->isSubscriptionExpired()) {
        $pdo->prepare('DELETE FROM push_assinatura WHERE id_push=? AND id_empresa=? AND id_cliente=?')
            ->execute([$f['id_push'],$f['id_empresa'],$f['id_cliente']]);
        return 'cancelado';
    }
    $status = $report->getResponse()?->getStatusCode();
    return $status === 429 || ($status !== null && $status >= 500) ? 'pendente' : 'revisar';
}
