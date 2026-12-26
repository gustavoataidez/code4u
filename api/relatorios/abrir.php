<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/../notificacoes/eventos.php';
exigir_metodo('POST');
exigir_login();
if (!id_cliente_da_sessao()) erro('Acesso do cliente obrigatório.',403);
$id = id_para_int(corpo_json()['id_relatorio'] ?? null);
if (!$id) erro('Relatório obrigatório.');
$cliente = exigir_acesso_recurso($pdo,'relatorio','id_relatorio',$id);
$empresa = id_empresa_da_sessao();
$pdo->beginTransaction();
$pdo->prepare('INSERT INTO relatorio_leitura VALUES (?,?,?,UTC_TIMESTAMP()) ON DUPLICATE KEY UPDATE aberto_em=aberto_em')
    ->execute([$empresa,$cliente,$id]);
cancelar_aviso($pdo,$empresa,'relatorio',$id);
$pdo->commit();
responder();
