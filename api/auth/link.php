<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

exigir_metodo('POST');
header('Cache-Control: no-store');
if (!DATABASE_DISPONIVEL) erro('Serviço indisponível.', 503);
$body = corpo_json();
$tipo = $body['finalidade'] ?? '';
if (!in_array($tipo, ['convite', 'reset', 'magico'], true)) erro('Finalidade inválida.');
$ator = $tipo === 'magico' ? exigir_login() : exigir_admin();
$empresa = id_empresa_da_sessao();
exigir_empresa_ativa($pdo, $empresa);
$id = $tipo === 'magico' ? (int)$ator['id_usuario'] : id_para_int($body['id_usuario'] ?? null);
$cliente = $tipo === 'magico' ? null : id_para_int($body['id_cliente'] ?? null);
if (!$id && !$cliente) erro('Informe o usuário ou o cliente.');
if ($cliente) exigir_acesso_cliente($pdo, $cliente);
$campo = $cliente ? 'u.id_cliente' : 'u.id_usuario';
$st = $pdo->prepare("SELECT u.id_usuario, u.id_cliente, u.senha_hash, u.senha, p.nome AS perfil
    FROM usuario u LEFT JOIN perfil p ON p.id_perfil=u.id_perfil
    WHERE $campo=? AND u.id_empresa=? AND u.ativo='S' LIMIT 2");
$st->execute([$cliente ?: $id, $empresa]);
$alvo = $st->fetch(PDO::FETCH_ASSOC);
if (!$alvo || $st->fetch() || (perfil_eh_master($alvo['perfil']) && !usuario_master())) {
    erro('Conta indisponível.', 404);
}
if ($alvo['id_cliente']) exigir_acesso_cliente($pdo, (int)$alvo['id_cliente']);
if ($tipo === 'convite' && ($alvo['senha_hash'] !== null || $alvo['senha'] !== '')) {
    erro('A conta já possui senha. Use a redefinição.', 409);
}
$token = bin2hex(random_bytes(32));
$minutos = $tipo === 'magico' ? 15 : ($tipo === 'reset' ? 60 : 1440);
$st = $pdo->prepare("INSERT INTO usuario_acesso_link (id_usuario,id_empresa,token_hash,finalidade,expira_em)
    VALUES (?,?,?,?,UTC_TIMESTAMP() + INTERVAL $minutos MINUTE)
    ON DUPLICATE KEY UPDATE id_empresa=VALUES(id_empresa), token_hash=VALUES(token_hash),
        finalidade=VALUES(finalidade), expira_em=VALUES(expira_em), usado_em=NULL");
$st->execute([$alvo['id_usuario'], $empresa, hash('sha256', $token, true), $tipo]);
responder(['token' => $token, 'minutos' => $minutos]);
