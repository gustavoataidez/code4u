<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
if (!tem_tabela($pdo, 'usuario_cliente_permissao')) erro('Tabela de permissões não instalada.', 409);
if (!tem_coluna($pdo, 'usuario', 'id_cliente')) erro('Banco de dados desatualizado.', 409);
if (!tem_coluna($pdo, 'usuario', 'id_perfil')) erro('Banco de dados desatualizado.', 409);

$body = corpo_json();
$idUsuario = id_para_int($body['id_usuario'] ?? null);
$tenant = id_empresa_da_sessao();
if ($tenant === null) erro('Sessão sem empresa vinculada.', 403);
$isMaster = usuario_master();
$idPerfil = id_para_int($body['id_perfil'] ?? null);
$clientes = $body['clientes'] ?? [];
if ($idUsuario === null || $idPerfil === null || !is_array($clientes)) erro('Dados de usuário inválidos.');

$sql = 'SELECT u.id_usuario, u.id_cliente, u.id_empresa, p.nome AS perfil'
    . ' FROM usuario u LEFT JOIN perfil p ON p.id_perfil = u.id_perfil'
    . ' WHERE u.id_usuario = ?';
$params = [$idUsuario];
if (!$isMaster) {
    $sql .= ' AND u.id_empresa = ?';
    $params[] = $tenant;
}
$sql .= ' LIMIT 1';
$st = $pdo->prepare($sql);
$st->execute($params);
$usuario = $st->fetch(PDO::FETCH_ASSOC);
if (!$usuario || $usuario['id_cliente'] !== null) erro('Usuário da equipe não encontrado.', 404);
if (!$isMaster && perfil_eh_master($usuario['perfil'] ?? null)) {
    erro('Sem permissão para alterar um Admin Master.', 403);
}
$empresaUsuario = (int)$usuario['id_empresa'];

$stPerfil = $pdo->prepare('SELECT id_perfil, nome FROM perfil WHERE id_perfil = ? LIMIT 1');
$stPerfil->execute([$idPerfil]);
$perfilRow = $stPerfil->fetch(PDO::FETCH_ASSOC);
if (!$perfilRow) erro('Perfil não encontrado.');

$nomePerfil = (string)$perfilRow['nome'];
if (perfil_eh_master($nomePerfil) && !$isMaster) {
    erro('Somente Admin Master pode atribuir o perfil Admin Master.', 403);
}
if (perfil_eh_master($nomePerfil) && $empresaUsuario !== 1) {
    erro('O perfil Admin Master só é permitido na empresa principal.', 400);
}
if (!perfil_saas_permitido_para_sessao($nomePerfil, $empresaUsuario)) {
    erro('Perfil inválido para usuário da equipe.', 400);
}

$ids = array_values(array_unique(array_filter(array_map('id_para_int', $clientes), fn($id) => $id !== null)));
if ($ids) {
    $check = $pdo->prepare("SELECT COUNT(*) FROM cliente WHERE id_empresa=? AND IND_ATIVO='S' AND id_cliente IN (" . implode(',', array_fill(0, count($ids), '?')) . ')');
    $check->execute(array_merge([$empresaUsuario], $ids));
    if ((int)$check->fetchColumn() !== count($ids)) erro('Um ou mais clientes não existem.');
}
try {
    $pdo->beginTransaction();
    $lock = $pdo->prepare('SELECT id_usuario FROM usuario WHERE id_usuario=? AND id_empresa=? AND id_cliente IS NULL FOR UPDATE');
    $lock->execute([$idUsuario, $empresaUsuario]);
    if (!$lock->fetchColumn()) {
        $pdo->rollBack();
        erro('Usuário da equipe não encontrado.', 404);
    }
    $pdo->prepare('UPDATE usuario SET id_perfil = ? WHERE id_usuario = ? AND id_empresa = ?')
        ->execute([$idPerfil, $idUsuario, $empresaUsuario]);
    $pdo->prepare('DELETE FROM usuario_cliente_permissao WHERE id_usuario = ?')->execute([$idUsuario]);
    if ($ids) {
        $ins = $pdo->prepare('INSERT INTO usuario_cliente_permissao (id_usuario, id_cliente) VALUES (?, ?)');
        foreach ($ids as $idCliente) $ins->execute([$idUsuario, $idCliente]);
    }
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, 'Erro ao salvar permissões.');
}
responder(['id_perfil' => $idPerfil, 'clientes' => array_map(fn($id) => 'c' . $id, $ids)]);
