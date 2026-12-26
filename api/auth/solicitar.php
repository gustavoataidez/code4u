<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
exigir_metodo('POST');
header('Cache-Control: no-store');
$b = corpo_json();
$tipo = $b['finalidade'] ?? '';
$email = trim((string)($b['email'] ?? ''));
if (!in_array($tipo,['reset','magico'],true) || !filter_var($email,FILTER_VALIDATE_EMAIL)) erro('Informe um e-mail válido.');
$base = getenv('CODE4U_URL');
$key = getenv('RESEND_API_KEY');
$from = getenv('RESEND_FROM');
if (!DATABASE_DISPONIVEL || getenv('CODE4U_ENVIO') !== 'ativo' || !$key || !$from || !function_exists('curl_init')
    || !preg_match('~^https://[^/?#]+(?:/[^?#]*)?$~D',$base)) erro('Envio indisponível. Solicite um link ao administrador.',503);
$pdo->beginTransaction();
$st = $pdo->prepare("SELECT u.id_usuario,u.id_empresa,a.email FROM usuario_email_acesso a
    JOIN usuario u ON u.id_usuario=a.id_usuario AND u.id_empresa=a.id_empresa AND u.ativo='S'
    JOIN empresa b ON b.id_empresa=u.id_empresa AND b.status='ATIVA'
    LEFT JOIN cliente c ON c.id_cliente=u.id_cliente AND c.id_empresa=u.id_empresa
    WHERE a.email=? AND (u.id_cliente IS NULL OR c.IND_ATIVO='S')
    AND (a.ultimo_envio IS NULL OR a.ultimo_envio<UTC_TIMESTAMP()-INTERVAL 2 MINUTE) FOR UPDATE");
$st->execute([$email]);
$alvo = $st->fetch(PDO::FETCH_ASSOC);
if (!$alvo) { $pdo->rollBack(); responder(); }
$token = bin2hex(random_bytes(32));
$hash = hash('sha256',$token,true);
$minutos = $tipo === 'magico' ? 15 : 60;
$pdo->prepare("INSERT INTO usuario_acesso_link (id_usuario,id_empresa,token_hash,finalidade,expira_em)
    VALUES (?,?,?,?,UTC_TIMESTAMP()+INTERVAL $minutos MINUTE)
    ON DUPLICATE KEY UPDATE token_hash=VALUES(token_hash),finalidade=VALUES(finalidade),expira_em=VALUES(expira_em),usado_em=NULL")
    ->execute([$alvo['id_usuario'],$alvo['id_empresa'],$hash,$tipo]);
$pdo->prepare('UPDATE usuario_email_acesso SET ultimo_envio=UTC_TIMESTAMP() WHERE id_usuario=? AND id_empresa=?')
    ->execute([$alvo['id_usuario'],$alvo['id_empresa']]);
$pdo->commit();
$link = rtrim($base,'/').'/#acesso='.$token.'&finalidade='.$tipo;
$subject = $tipo === 'magico' ? 'Entrar no Code4U Social Hub' : 'Redefinir senha do Code4U Social Hub';
$curl = curl_init('https://api.resend.com/emails');
curl_setopt_array($curl,[CURLOPT_POST=>true,CURLOPT_RETURNTRANSFER=>true,CURLOPT_TIMEOUT=>10,
    CURLOPT_HTTPHEADER=>['Authorization: Bearer '.$key,'Content-Type: application/json'],
    CURLOPT_POSTFIELDS=>json_encode(['from'=>$from,'to'=>[$alvo['email']],'subject'=>$subject,
        'text'=>$subject."\n".$link."\nLink válido por $minutos minutos e para um único uso."])]);
$result = curl_exec($curl);
$code = curl_getinfo($curl,CURLINFO_HTTP_CODE);
curl_close($curl);
if (!$result || $code < 200 || $code >= 300) {
    $pdo->prepare('DELETE FROM usuario_acesso_link WHERE token_hash=?')->execute([$hash]);
}
responder();
