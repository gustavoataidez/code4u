<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/eventos.php';
exigir_metodo('POST');
exigir_admin();
$body = corpo_json();
$cliente = id_para_int($body['id_cliente'] ?? null);
$evento = $body['evento'] ?? '';
$empresa = id_empresa_da_sessao();
if (!$cliente || !in_array($evento,['contrato','briefing','reuniao'],true)) erro('Evento inválido.');
exigir_acesso_cliente($pdo,$cliente);
if (($body['acao'] ?? '') === 'encerrar') {
    cancelar_aviso($pdo,$empresa,$evento,$evento === 'contrato' ? -$cliente : $cliente);
    responder();
}
$ref = null;
if ($evento === 'reuniao') {
    $st = $pdo->prepare('SELECT fuso_horario FROM cliente WHERE id_empresa=? AND id_cliente=?');
    $st->execute([$empresa,$cliente]);
    $zona = new DateTimeZone($st->fetchColumn());
    $data = $body['data'] ?? '';
    $local = DateTimeImmutable::createFromFormat('!Y-m-d\TH:i',$data,$zona);
    if (!$local || $local->format('Y-m-d\TH:i') !== $data || $local->getTimestamp() <= time()) erro('Data inválida.');
    $ref = $local->setTimezone(new DateTimeZone('UTC'))->format('Y-m-d H:i:s');
}
agendar_aviso($pdo,$empresa,$cliente,$evento,$evento === 'contrato' ? -$cliente : $cliente,$ref);
responder();
