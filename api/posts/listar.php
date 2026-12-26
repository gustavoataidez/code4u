<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
$idCliente = id_para_int($_GET['id_cliente'] ?? null);
$mes       = trim($_GET['mes'] ?? '');
$periodo   = array_key_exists('periodo', $_GET) && ($_GET['periodo'] ?? '30') !== 'all' ? '30' : 'all';
$direcao   = ($_GET['ordem_data'] ?? 'desc') === 'asc' ? 'ASC' : 'DESC';
$limit     = max(1, min(100000, (int)($_GET['limit'] ?? 100)));
$offset    = max(0, (int)($_GET['offset'] ?? 0));
$visaoCliente = ($_GET['visao_cliente'] ?? '') === '1';
$idsPermitidos = ids_clientes_autorizados($pdo);
if ($idsPermitidos !== null && !$idsPermitidos) responder(['posts' => []]);
if ($idsPermitidos !== null) {
    if ($idCliente !== null && !in_array($idCliente, $idsPermitidos, true)) erro('Acesso não permitido.', 403);
    if (count($idsPermitidos) === 1) $idCliente = $idsPermitidos[0];
    if (id_cliente_da_sessao() !== null) $visaoCliente = true;
}
$sql = "SELECT p.* FROM post p INNER JOIN cliente c0 ON c0.id_cliente = p.id_cliente AND c0.IND_ATIVO = 'S' AND p.id_empresa = c0.id_empresa WHERE 1=1"; $params = [];
if ($idCliente !== null) { $sql .= " AND p.id_cliente = ?"; $params[] = $idCliente; }
elseif ($idsPermitidos !== null) { $sql .= ' AND p.id_cliente IN (' . implode(',', array_fill(0, count($idsPermitidos), '?')) . ')'; $params = array_merge($params, $idsPermitidos); }
if ($mes !== '' && preg_match('/^\d{4}-\d{2}$/', $mes)) { $sql .= " AND p.data_publicacao LIKE ?"; $params[] = $mes . '%'; }
if ($periodo !== 'all') $sql .= " AND (p.data_publicacao IS NULL OR p.data_publicacao >= DATE_SUB(CURDATE(), INTERVAL 30 DAY))";
if ($visaoCliente) { $sql .= " AND p.status <> 'EM_DESENVOLVIMENTO' AND NOT (p.status='AGUARDANDO_APROVACAO' AND p.aprovacao='N')"; }
$ordemTie = tem_coluna($pdo, 'post', 'ordem') ? ', p.ordem IS NULL, p.ordem ASC' : '';
$sql .= " ORDER BY p.data_publicacao IS NULL ASC, p.data_publicacao $direcao, p.horario $direcao$ordemTie, p.id_post $direcao LIMIT $limit OFFSET $offset";
$st = $pdo->prepare($sql); $st->execute($params);
$posts = array_map(fn($p) => montar_post($pdo, $p), $st->fetchAll(PDO::FETCH_ASSOC));
if (id_cliente_da_sessao() !== null) {
    foreach ($posts as &$post) {
        unset($post['notes']);
        $post['cms'] = array_values(array_filter($post['cms'], fn($comentario) => !$comentario['isT']));
    }
    unset($post);
}
responder(["posts" => $posts, "has_more" => count($posts) === $limit, "offset" => $offset]);
