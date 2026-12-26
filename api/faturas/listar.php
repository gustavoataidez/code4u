<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
require_once __DIR__.'/../financeiro/calculo.php';
exigir_metodo('GET');
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
$ids = ids_clientes_autorizados($pdo);
if ($ids !== null && !$ids) responder(['faturas' => []]);
if ($ids !== null && $idCliente !== null && !in_array($idCliente, $ids, true)) erro('Acesso não permitido.', 403);
$sql = "SELECT f.*, c0.fuso_horario, enc.multa, enc.juros, enc.base_dias, n.caminho_arquivo AS nota_fiscal, a.estado AS asaas_estado,a.boleto,a.pix,a.qr FROM fatura f LEFT JOIN fatura_encargos enc ON enc.id_empresa=f.id_empresa AND enc.id_cliente=f.id_cliente AND enc.id_fatura=f.id_fatura LEFT JOIN fatura_nota n ON n.id_fatura=f.id_fatura AND n.id_empresa=f.id_empresa AND n.id_cliente=f.id_cliente LEFT JOIN asaas_cobranca a ON a.id_fatura=f.id_fatura AND a.id_empresa=f.id_empresa AND a.id_cliente=f.id_cliente INNER JOIN cliente c0 ON c0.id_cliente = f.id_cliente AND c0.IND_ATIVO = 'S' AND f.id_empresa = c0.id_empresa"; $params = [];
if ($idCliente !== null) { $sql .= " WHERE f.id_cliente = ?"; $params[] = $idCliente; }
elseif ($ids !== null) { $sql .= ' WHERE f.id_cliente IN (' . implode(',', array_fill(0, count($ids), '?')) . ')'; $params = $ids; }
$sql .= " ORDER BY f.mes DESC, f.id_fatura DESC";
$st = $pdo->prepare($sql); $st->execute($params);
$faturas = array_map(function ($f) {
    $item = montar_fatura($f);
    $item['encargos'] = calcular_encargos($f,new DateTimeImmutable('today',new DateTimeZone($f['fuso_horario'])));
    $item['regra'] = $f['base_dias'] ? ['multa'=>$f['multa'],'juros'=>$f['juros'],'base_dias'=>(int)$f['base_dias']] : null;
    return $item;
}, $st->fetchAll(PDO::FETCH_ASSOC));
$historico = [];
if ($faturas) {
    $idsFaturas = array_map(fn($f) => id_para_int($f['id']), $faturas);
    $ph = implode(',', array_fill(0, count($idsFaturas), '?'));
    $st = $pdo->prepare("SELECT id_fatura, status, criado_em, id_usuario FROM fatura_evento
        WHERE id_empresa=? AND id_fatura IN ($ph) ORDER BY id_evento DESC");
    $st->execute(array_merge([id_empresa_da_sessao()], $idsFaturas));
    foreach ($st as $evento) {
        $item = ['status' => fatura_status_para_front($evento['status']), 'data' => str_replace(' ', 'T', $evento['criado_em']) . 'Z'];
        $item['origem'] = $evento['id_usuario'] === null ? 'Asaas' : 'Manual';
        if (usuario_admin() && $evento['id_usuario'] !== null) $item['ator'] = (int)$evento['id_usuario'];
        $historico['inv' . $evento['id_fatura']][] = $item;
    }
}
foreach ($faturas as &$fatura) $fatura['historico'] = $historico[$fatura['id']] ?? [];
unset($fatura);
$recorrente = null;
if (usuario_admin() && $ids) {
    $ph = implode(',', array_fill(0,count($ids),'?'));
    $st = $pdo->prepare("SELECT COALESCE(SUM(valor),0) FROM fatura_recorrencia
        WHERE id_empresa=? AND ativa=1 AND inicio<=? AND (fim IS NULL OR fim>=?) AND id_cliente IN ($ph)");
    $mes = (new DateTimeImmutable('now',new DateTimeZone('America/Sao_Paulo')))->format('Y-m');
    $st->execute(array_merge([id_empresa_da_sessao(),$mes,$mes],$ids));
    $recorrente = (float)$st->fetchColumn();
}
responder(['faturas'=>$faturas, 'recorrente'=>$recorrente, 'asaas'=>usuario_admin() && (bool)getenv('ASAAS_API_KEY')]);
