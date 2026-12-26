<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/push.php';
header('Cache-Control: no-store');
$u = exigir_login();
$cliente = id_cliente_da_sessao();
if (!$cliente) erro('Acesso do cliente obrigatório.',403);
exigir_acesso_cliente($pdo,$cliente);
$empresa = id_empresa_da_sessao();
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    responder(['chave'=>push_configurado() ? getenv('VAPID_PUBLIC_KEY') : null]);
}
exigir_metodo('POST');
$b = corpo_json();
$url = $b['endpoint'] ?? '';
if (!is_string($url) || !endpoint_push_valido($url)) erro('Endereço de push inválido.');
$hash = hash('sha256',$url,true);
if (($b['acao'] ?? '') === 'remover') {
    $pdo->prepare('DELETE FROM push_assinatura WHERE endpoint_hash=? AND id_empresa=? AND id_cliente=? AND id_usuario=?')
        ->execute([$hash,$empresa,$cliente,$u['id_usuario']]);
    responder();
}
if (($b['acao'] ?? '') !== 'assinar') erro('Ação inválida.');
if (!push_configurado()) erro('Push indisponível.',503);
$pk = $b['keys']['p256dh'] ?? '';
$auth = $b['keys']['auth'] ?? '';
if (!is_string($pk) || !is_string($auth) || !preg_match('/^[a-zA-Z0-9_-]{87}$/D',$pk)
    || !preg_match('/^[a-zA-Z0-9_-]{22}$/D',$auth)) erro('Assinatura inválida.');
$pdo->beginTransaction();
$st = $pdo->prepare('SELECT id_usuario,id_empresa,id_cliente FROM push_assinatura WHERE endpoint_hash=? FOR UPDATE');
$st->execute([$hash]);
$old = $st->fetch(PDO::FETCH_ASSOC);
if ($old && ((int)$old['id_usuario'] !== (int)$u['id_usuario'] || (int)$old['id_empresa'] !== $empresa
    || (int)$old['id_cliente'] !== $cliente)) erro('Assinatura já vinculada a outra conta.',409);
$pdo->prepare('INSERT INTO push_assinatura (id_empresa,id_cliente,id_usuario,endpoint_hash,endpoint,p256dh,auth,criado_em)
    VALUES (?,?,?,?,?,?,?,UTC_TIMESTAMP()) ON DUPLICATE KEY UPDATE p256dh=VALUES(p256dh),auth=VALUES(auth)')
    ->execute([$empresa,$cliente,$u['id_usuario'],$hash,$url,$pk,$auth]);
$pdo->commit();
responder();
