<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/eventos.php';
exigir_metodo('GET');
exigir_login();
$cliente = id_cliente_da_sessao();
if (!$cliente) erro('Acesso do cliente obrigatório.',403);
exigir_acesso_cliente($pdo,$cliente);
$st = $pdo->prepare('SELECT * FROM aviso_evento WHERE id_empresa=? AND id_cliente=? AND ativo=1 ORDER BY criado_em DESC');
$st->execute([id_empresa_da_sessao(),$cliente]);
$avisos = [];
foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $e) {
    if (!aviso_ativo($pdo,$e)) continue;
    [$titulo,$aba] = AVISOS[$e['evento']];
    $avisos[] = ['titulo'=>$titulo,'aba'=>$aba,'item'=>(int)$e['recurso'],'evento'=>$e['evento'],'referencia'=>$e['referencia'].' UTC'];
}
responder(['avisos'=>$avisos]);
