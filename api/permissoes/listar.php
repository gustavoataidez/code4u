<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
exigir_admin();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);

$temPerfil = tem_tabela($pdo, 'perfil') && tem_coluna($pdo, 'usuario', 'id_perfil');
$temCliente = tem_coluna($pdo, 'usuario', 'id_cliente');
$tenant = id_empresa_da_sessao();
if ($tenant === null) erro('Sessão sem empresa vinculada.', 403);
$sql = 'SELECT u.id_usuario, u.nome, u.usuario' . ($temPerfil ? ', u.id_perfil, p.nome AS perfil' : ', NULL AS id_perfil, NULL AS perfil') . ' FROM usuario u';
if ($temPerfil) $sql .= ' LEFT JOIN perfil p ON p.id_perfil = u.id_perfil';
if ($temCliente) $sql .= ' WHERE u.id_cliente IS NULL AND u.id_empresa = ' . (int)$tenant;
else $sql .= ' WHERE u.id_empresa = ' . (int)$tenant;
$sql .= ' ORDER BY u.nome, u.usuario';
$usuarios = $pdo->query($sql)->fetchAll(PDO::FETCH_ASSOC);
$perfis = $temPerfil ? $pdo->query('SELECT id_perfil, nome FROM perfil ORDER BY nome')->fetchAll(PDO::FETCH_ASSOC) : [];

$vinculos = [];
if (tem_tabela($pdo, 'usuario_cliente_permissao')) {
    $stLinks = $pdo->prepare("SELECT p.id_usuario,p.id_cliente FROM usuario_cliente_permissao p INNER JOIN cliente c ON c.id_cliente=p.id_cliente AND c.id_empresa=? AND c.IND_ATIVO='S'");
    $stLinks->execute([$tenant]);
    $rows = $stLinks->fetchAll(PDO::FETCH_ASSOC);
    foreach ($rows as $r) $vinculos[(int)$r['id_usuario']][] = 'c' . (int)$r['id_cliente'];
}
foreach ($usuarios as &$u) {
    $u = [
        'id' => (int)$u['id_usuario'], 'nome' => $u['nome'] ?: $u['usuario'],
        'usuario' => $u['usuario'], 'id_perfil' => isset($u['id_perfil']) ? (int)$u['id_perfil'] : null, 'perfil' => $u['perfil'] ?? null,
        'clientes' => $vinculos[(int)$u['id_usuario']] ?? [],
    ];
}
unset($u);
responder(['usuarios' => $usuarios, 'perfis' => $perfis]);
