<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/asaas.php';
exigir_metodo('POST');
exigir_admin();
$b = corpo_json();
$empresa = id_empresa_da_sessao();
$id = id_para_int($b['id_cliente'] ?? null);
if (!$id) erro('Cliente obrigatório.');
exigir_acesso_cliente($pdo,$id);
if (($b['acao'] ?? '') === 'pausar') {
    $pdo->prepare('UPDATE fatura_recorrencia SET ativa=0 WHERE id_empresa=? AND id_cliente=?')->execute([$empresa,$id]);
    responder();
}
$inicio = $b['inicio'] ?? '';
$fim = $b['fim'] ?? '';
$dia = $b['dia'] ?? null;
$valor = $b['valor'] ?? null;
$pattern = '/^\d{4}-(0[1-9]|1[0-2])$/D';
if (!is_int($dia) || $dia < 1 || $dia > 31 || centavos_asaas($valor) <= 0 ||
    !is_string($inicio) || !preg_match($pattern,$inicio) ||
    ($fim !== '' && (!is_string($fim) || !preg_match($pattern,$fim) || $fim < $inicio))) erro('Recorrência inválida.');
$pdo->prepare('INSERT INTO fatura_recorrencia (id_empresa,id_cliente,valor,dia,inicio,fim,ativa)
    VALUES (?,?,?,?,?,?,1) ON DUPLICATE KEY UPDATE valor=VALUES(valor),dia=VALUES(dia),
    inicio=VALUES(inicio),fim=VALUES(fim),ativa=1')->execute([$empresa,$id,$valor,$dia,$inicio,$fim ?: null]);
responder();
