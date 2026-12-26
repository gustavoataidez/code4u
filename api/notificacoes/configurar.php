<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/eventos.php';
exigir_admin();
$empresa = id_empresa_da_sessao();
exigir_empresa_ativa($pdo,$empresa);
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $st = $pdo->prepare('SELECT id_cliente,email,whatsapp FROM aviso_contato WHERE id_empresa=?');
    $st->execute([$empresa]);
    $contatos = $st->fetchAll(PDO::FETCH_ASSOC);
    $regras = array_map(fn($r)=>$r[2], AVISOS);
    $st = $pdo->prepare('SELECT evento,horas FROM aviso_regra WHERE id_empresa=?');
    $st->execute([$empresa]);
    foreach ($st as $r) $regras[$r['evento']] = json_decode($r['horas'],true);
    $st = $pdo->prepare('SELECT e.evento,e.id_cliente,f.canal,f.agendado,f.estado,f.tentativas,f.erro
        FROM aviso_fila f JOIN aviso_evento e ON e.id_empresa=f.id_empresa AND e.id_evento=f.id_evento
        WHERE f.id_empresa=? ORDER BY f.id_fila DESC LIMIT 50');
    $st->execute([$empresa]);
    responder(['contatos'=>$contatos,'regras'=>$regras,'fila'=>$st->fetchAll(PDO::FETCH_ASSOC)]);
}
exigir_metodo('POST');
$b = corpo_json();
if (isset($b['horas'])) {
    $evento = $b['evento'] ?? '';
    if (!isset(AVISOS[$evento]) || !is_array($b['horas']) || count($b['horas'])>8) erro('Regra inválida.');
    foreach ($b['horas'] as $h) {
        if (!is_int($h) || abs($h)>8760 || ($h<0 && !in_array($evento,['fatura','reuniao'],true))) erro('Intervalo inválido.');
    }
    $pdo->prepare('INSERT INTO aviso_regra VALUES (?,?,?) ON DUPLICATE KEY UPDATE horas=VALUES(horas)')
        ->execute([$empresa,$evento,json_encode(array_values(array_unique($b['horas'])))]);
    responder();
}
$id = id_para_int($b['id_cliente'] ?? null);
if (!$id) erro('Cliente obrigatório.');
exigir_acesso_cliente($pdo,$id);
$email = trim($b['email'] ?? '');
$telefone = trim($b['whatsapp'] ?? '');
if ($email && !filter_var($email,FILTER_VALIDATE_EMAIL)) erro('E-mail inválido.');
if ($telefone && !preg_match('/^\+[1-9]\d{7,14}$/D',$telefone)) erro('Informe o WhatsApp com código do país.');
$pdo->prepare('INSERT INTO aviso_contato VALUES (?,?,?,?) ON DUPLICATE KEY UPDATE email=VALUES(email), whatsapp=VALUES(whatsapp)')
    ->execute([$empresa,$id,$email ?: null,$telefone ?: null]);
responder();
