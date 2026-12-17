<?php
require_once __DIR__ . '/../database.php'; require_once __DIR__ . '/../helpers.php'; exigir_metodo('POST');
$b=corpo_json(); $id=id_para_int($b['id_cliente']??null); $tipo=trim((string)($b['tipo']??'')); $answers=$b['answers']??[];
if($id===null||$tipo===''||!is_array($answers)) erro('Dados de briefing inválidos.'); exigir_acesso_cliente($pdo,$id);
try{$pdo->beginTransaction();$st=$pdo->prepare('INSERT INTO briefing_resposta(id_cliente,tipo,campo,resposta) VALUES(?,?,?,?) ON DUPLICATE KEY UPDATE resposta=VALUES(resposta)');foreach($answers as $campo=>$resposta){if(!preg_match('/^[A-Za-z0-9_]{1,120}$/',(string)$campo))continue;$st->execute([$id,$tipo,$campo,is_scalar($resposta)?(string)$resposta:'']);}$pdo->commit();}catch(Throwable $e){if($pdo->inTransaction())$pdo->rollBack();falha($e,'Erro ao salvar briefing.');} responder();
