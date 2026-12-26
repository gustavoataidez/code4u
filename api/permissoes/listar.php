<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('GET');
exigir_admin();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);

$temPerfil = tem_tabela($pdo, 'perfil') && tem_coluna($pdo, 'usuario', 'id_perfil');
$temCliente = tem_coluna($pdo, 'usuario', 'id_cliente');
$temEmpresaTbl = tem_tabela($pdo, 'empresa');
$tenant = id_empresa_da_sessao();
if ($tenant === null) erro('Sessão sem empresa vinculada.', 403);
$isMaster = usuario_master();

$sql = 'SELECT u.id_usuario, u.nome, u.usuario, u.id_empresa, (SELECT a.email FROM usuario_email_acesso a WHERE a.id_usuario=u.id_usuario AND a.id_empresa=u.id_empresa) AS email_acesso'
    . ($temPerfil ? ', u.id_perfil, p.nome AS perfil' : ', NULL AS id_perfil, NULL AS perfil')
    . ($temEmpresaTbl ? ', e.nome AS empresa' : ', NULL AS empresa')
    . ' FROM usuario u';
if ($temPerfil) $sql .= ' LEFT JOIN perfil p ON p.id_perfil = u.id_perfil';
if ($temEmpresaTbl) $sql .= ' LEFT JOIN empresa e ON e.id_empresa = u.id_empresa';
$conds = [];
$params = [];
if ($temCliente) $conds[] = 'u.id_cliente IS NULL';
if (!$isMaster) {
    $conds[] = 'u.id_empresa = ?';
    $params[] = $tenant;
}
if ($conds) $sql .= ' WHERE ' . implode(' AND ', $conds);
$sql .= ' ORDER BY ' . ($temEmpresaTbl ? 'e.nome, ' : '') . 'u.nome, u.usuario';
$stUsers = $pdo->prepare($sql);
$stUsers->execute($params);
$usuariosRaw = $stUsers->fetchAll(PDO::FETCH_ASSOC);

if (!$isMaster) {
    $usuariosRaw = array_values(array_filter(
        $usuariosRaw,
        fn($u) => !perfil_eh_master($u['perfil'] ?? null)
    ));
}

$perfis = [];
if ($temPerfil) {
    $perfisRaw = $pdo->query('SELECT id_perfil, nome FROM perfil ORDER BY id_perfil')->fetchAll(PDO::FETCH_ASSOC);
    foreach ($perfisRaw as $p) {
        $nome = strtoupper(trim((string)$p['nome']));
        if ($nome === '' || $nome === 'CLIENTE') continue;
        if (perfil_eh_master($nome) && !$isMaster) continue;
        $perfis[] = [
            'id_perfil' => (int)$p['id_perfil'],
            'nome'      => $p['nome'],
            'label'     => nome_perfil_exibicao($p['nome']),
            'master'    => perfil_eh_master($p['nome']),
        ];
    }
}

$empresas = [];
if ($temEmpresaTbl) {
    if ($isMaster) {
        $empresas = $pdo->query('SELECT id_empresa, nome, status FROM empresa ORDER BY id_empresa')->fetchAll(PDO::FETCH_ASSOC);
    } else {
        $stEmp = $pdo->prepare('SELECT id_empresa, nome, status FROM empresa WHERE id_empresa = ? LIMIT 1');
        $stEmp->execute([$tenant]);
        $empresas = $stEmp->fetchAll(PDO::FETCH_ASSOC);
    }
    $empresas = array_map(fn($e) => [
        'id_empresa' => (int)$e['id_empresa'],
        'nome'       => $e['nome'],
        'status'     => $e['status'] ?? null,
    ], $empresas);
}

$clientes = [];
if (tem_tabela($pdo, 'cliente')) {
    $cliConds = [];
    $cliParams = [];
    if (tem_coluna($pdo, 'cliente', 'IND_ATIVO')) $cliConds[] = "c.IND_ATIVO='S'";
    if (!$isMaster) {
        $cliConds[] = 'c.id_empresa = ?';
        $cliParams[] = $tenant;
    }
    $cliSql = 'SELECT c.id_cliente, c.nome, c.id_empresa'
        . ($temEmpresaTbl ? ', e.nome AS empresa' : ', NULL AS empresa')
        . ' FROM cliente c'
        . ($temEmpresaTbl ? ' LEFT JOIN empresa e ON e.id_empresa = c.id_empresa' : '')
        . ($cliConds ? ' WHERE ' . implode(' AND ', $cliConds) : '')
        . ' ORDER BY c.nome';
    $stCli = $pdo->prepare($cliSql);
    $stCli->execute($cliParams);
    foreach ($stCli->fetchAll(PDO::FETCH_ASSOC) as $c) {
        $clientes[] = [
            'id'         => 'c' . (int)$c['id_cliente'],
            'name'       => $c['nome'],
            'id_empresa' => (int)$c['id_empresa'],
            'empresa'    => $c['empresa'] ?? null,
            'color'      => '#18A89A',
        ];
    }
}

$vinculos = [];
if (tem_tabela($pdo, 'usuario_cliente_permissao')) {
    $linkSql = "SELECT p.id_usuario, p.id_cliente FROM usuario_cliente_permissao p INNER JOIN cliente c ON c.id_cliente=p.id_cliente";
    $linkConds = [];
    $linkParams = [];
    if (tem_coluna($pdo, 'cliente', 'IND_ATIVO')) $linkConds[] = "c.IND_ATIVO='S'";
    if (!$isMaster) {
        $linkConds[] = 'c.id_empresa = ?';
        $linkParams[] = $tenant;
    }
    if ($linkConds) $linkSql .= ' WHERE ' . implode(' AND ', $linkConds);
    $stLinks = $pdo->prepare($linkSql);
    $stLinks->execute($linkParams);
    foreach ($stLinks->fetchAll(PDO::FETCH_ASSOC) as $r) {
        $vinculos[(int)$r['id_usuario']][] = 'c' . (int)$r['id_cliente'];
    }
}

$usuarios = [];
foreach ($usuariosRaw as $u) {
    $usuarios[] = [
        'id'           => (int)$u['id_usuario'],
        'nome'         => $u['nome'] ?: $u['usuario'],
        'usuario'      => $u['usuario'],
        'email_acesso' => $u['email_acesso'],
        'id_empresa'   => isset($u['id_empresa']) ? (int)$u['id_empresa'] : null,
        'empresa'      => $u['empresa'] ?? null,
        'id_perfil'    => isset($u['id_perfil']) ? (int)$u['id_perfil'] : null,
        'perfil'       => $u['perfil'] ?? null,
        'perfil_label' => nome_perfil_exibicao($u['perfil'] ?? null),
        'clientes'     => $vinculos[(int)$u['id_usuario']] ?? [],
    ];
}

responder([
    'is_master' => $isMaster,
    'usuarios'  => $usuarios,
    'perfis'    => $perfis,
    'empresas'  => $empresas,
    'clientes'  => $clientes,
]);
