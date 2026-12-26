<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/calculo.php';
$admin = exigir_admin();
$empresa = id_empresa_da_sessao();
$dados = $_SERVER['REQUEST_METHOD'] === 'GET' ? $_GET : corpo_json();
$cliente = id_para_int($dados['id_cliente'] ?? null);
if (!$cliente) erro('Cliente obrigatório.');
exigir_acesso_cliente($pdo,$cliente);
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $st = $pdo->prepare('SELECT multa,juros,base_dias FROM financeiro_encargos WHERE id_empresa=? AND id_cliente=?');
    $st->execute([$empresa,$cliente]);
    responder(['regra'=>$st->fetch(PDO::FETCH_ASSOC) ?: null]);
}
exigir_metodo('POST');
$acao = $dados['acao'] ?? '';
if ($acao === 'desativar') {
    $pdo->prepare('DELETE FROM financeiro_encargos WHERE id_empresa=? AND id_cliente=?')->execute([$empresa,$cliente]);
    responder();
}
if (!percentual_valido($dados['multa'] ?? null) || !percentual_valido($dados['juros'] ?? null)
    || !in_array($dados['base_dias'] ?? null,[30,365],true)) erro('Informe os percentuais e a base contratual.');
$params = [$empresa,$cliente,$dados['multa'],$dados['juros'],$dados['base_dias'],$admin['id_usuario']];
if ($acao === 'configurar') {
    $st = $pdo->prepare('INSERT INTO financeiro_encargos VALUES (?,?,?,?,?,?,UTC_TIMESTAMP())
        ON DUPLICATE KEY UPDATE multa=VALUES(multa),juros=VALUES(juros),base_dias=VALUES(base_dias),
        id_usuario=VALUES(id_usuario),atualizado_em=UTC_TIMESTAMP()');
    $st->execute($params);
} elseif ($acao === 'aplicar') {
    $id = id_para_int($dados['id_fatura'] ?? null);
    if (!$id || exigir_acesso_recurso($pdo,'fatura','id_fatura',$id) !== $cliente) erro('Fatura inválida.',403);
    $pdo->beginTransaction();
    $st = $pdo->prepare("SELECT status FROM fatura WHERE id_empresa=? AND id_cliente=? AND id_fatura=? FOR UPDATE");
    $st->execute([$empresa,$cliente,$id]);
    if ($st->fetchColumn() !== 'PENDENTE') erro('Fatura indisponível.',409);
    $st = $pdo->prepare('SELECT 1 FROM asaas_cobranca WHERE id_empresa=? AND id_fatura=?');
    $st->execute([$empresa,$id]);
    if ($st->fetchColumn()) erro('A cobrança já foi emitida.',409);
    $st = $pdo->prepare('INSERT INTO fatura_encargos (id_empresa,id_cliente,multa,juros,base_dias,id_usuario,id_fatura,registrado_em)
        VALUES (?,?,?,?,?,?,?,UTC_TIMESTAMP()) ON DUPLICATE KEY UPDATE multa=VALUES(multa),juros=VALUES(juros),
        base_dias=VALUES(base_dias),id_usuario=VALUES(id_usuario),registrado_em=UTC_TIMESTAMP()');
    $st->execute([...$params,$id]);
    $pdo->commit();
} else erro('Ação inválida.');
responder();
