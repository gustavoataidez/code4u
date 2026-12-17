<?php
require_once __DIR__ . '/../database.php'; require_once __DIR__ . '/../helpers.php'; exigir_metodo('GET');
$id=id_para_int($_GET['id_cliente']??null); if($id===null) erro('Cliente obrigatório.'); exigir_acesso_cliente($pdo,$id);
$st=$pdo->prepare('SELECT tipo,campo,resposta,atualizado_em FROM briefing_resposta WHERE id_cliente=? ORDER BY tipo,campo'); $st->execute([$id]);
$out=[]; foreach($st as $r){$out[$r['tipo']]['answers'][$r['campo']]=$r['resposta'];$out[$r['tipo']]['date']=substr($r['atualizado_em'],0,10);} responder(['briefings'=>$out]);
