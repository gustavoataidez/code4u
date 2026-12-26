<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
if ($idCliente === null) erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
$concluidos = [];
if (tem_tabela($pdo, 'onboarding_item')) {
    $st = $pdo->prepare("SELECT indice FROM onboarding_item WHERE id_cliente = ? AND id_empresa = ?");
    $st->execute([$idCliente, id_empresa_da_sessao()]);
    $concluidos = array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
}
$portal = id_cliente_da_sessao() !== null;
$sql = "SELECT id_tarefa,descricao,responsavel,prazo,concluido FROM onboarding_tarefa
    WHERE id_cliente=? AND id_empresa=? AND ativa='S'";
if ($portal) $sql .= " AND responsavel='cliente'";
$st = $pdo->prepare($sql . ' ORDER BY id_tarefa');
$st->execute([$idCliente, id_empresa_da_sessao()]);
$tarefas = $st->fetchAll(PDO::FETCH_ASSOC);
$st = $pdo->prepare('SELECT servico FROM cliente_servico WHERE id_cliente=? AND id_empresa=?');
$st->execute([$idCliente, id_empresa_da_sessao()]);
responder(['concluidos' => $portal ? [] : $concluidos, 'tarefas' => $tarefas, 'servicos' => $st->fetchAll(PDO::FETCH_COLUMN)]);
