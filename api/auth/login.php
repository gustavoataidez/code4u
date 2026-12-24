<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

exigir_metodo('POST');

$body  = corpo_json();
$login = trim($body['usuario'] ?? '');
$senha = (string)($body['senha'] ?? '');

if ($login === '' || $senha === '') erro("Usuário ou senha incorretos.", 401);

if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);

$temPerfil    = tem_tabela($pdo, 'perfil') && tem_coluna($pdo, 'usuario', 'id_perfil');
$temIdCliente = tem_coluna($pdo, 'usuario', 'id_cliente');
$temEmpresa   = tem_coluna($pdo, 'usuario', 'id_empresa');
$temAtivo     = tem_coluna($pdo, 'usuario', 'ativo');

$sel = "u.id_usuario, u.usuario, u.nome";
if ($temPerfil)    $sel .= ", u.id_perfil";
if ($temIdCliente) $sel .= ", u.id_cliente";
if ($temEmpresa)   $sel .= ", u.id_empresa";
$sel .= $temPerfil ? ", p.nome AS perfil" : ", NULL AS perfil";

$sql = "SELECT $sel FROM usuario u";
if ($temPerfil) $sql .= " LEFT JOIN perfil p ON p.id_perfil = u.id_perfil";
$sql .= " WHERE u.usuario = ? AND u.senha = ?";
if ($temAtivo) $sql .= " AND u.ativo = 'S'";
$sql .= " LIMIT 1";

$st = $pdo->prepare($sql);
$st->execute([$login, $senha]);
$u = $st->fetch(PDO::FETCH_ASSOC);

if (!$u) erro("Usuário ou senha incorretos.", 401);
$idEmpresa = (int)($u['id_empresa'] ?? 0);
if ($idEmpresa <= 0) erro('Usuário sem empresa vinculada.', 403);
exigir_empresa_ativa($pdo, $idEmpresa);
if ($temIdCliente && !empty($u['id_cliente']) && tem_coluna($pdo, 'cliente', 'IND_ATIVO')) {
    $sa = $pdo->prepare("SELECT 1 FROM cliente WHERE id_cliente = ? AND id_empresa = ? AND IND_ATIVO = 'S' LIMIT 1");
    $sa->execute([(int)$u['id_cliente'], $idEmpresa]);
    if (!$sa->fetchColumn()) erro('Cliente inativo.', 403);
}

$empresa = null;
if ($temEmpresa && !empty($u['id_empresa']) && tem_tabela($pdo, 'empresa')) {
    $se = $pdo->prepare("SELECT nome FROM empresa WHERE id_empresa = ? LIMIT 1");
    $se->execute([$u['id_empresa']]);
    $empresa = $se->fetchColumn() ?: null;
    if ($empresa === null) erro('Empresa não encontrada.', 403);
}

$saasRole = saas_role_from_record($u);
$frontRole = in_array($saasRole, ['MASTER_ADMIN', 'EMPRESA_ADMIN'], true)
    ? 'admin'
    : role_de_perfil($u['perfil'] ?? null);

if ($temIdCliente && !empty($u['id_cliente'])) {
    $usuario = [
        "id_usuario" => (int)$u['id_usuario'],
        "usuario"    => $u['usuario'],
        "nome"       => $u['nome'],
        "perfil"     => "CLIENTE",
        "id_perfil"  => isset($u['id_perfil']) ? (int)$u['id_perfil'] : null,
        "id_cliente" => "c" . (int)$u['id_cliente'],
        "id_empresa" => $idEmpresa,
        "saas_role"  => $saasRole,
    ];
} else {
    $usuario = [
        "id_usuario" => (int)$u['id_usuario'],
        "usuario"    => $u['usuario'],
        "nome"       => $u['nome'],
        "perfil"     => $u['perfil'] ?? 'FUNCIONARIO',
        "perfil_label" => nome_perfil_exibicao($u['perfil'] ?? null),
        "id_perfil"  => isset($u['id_perfil']) ? (int)$u['id_perfil'] : null,
        "id_empresa" => $idEmpresa,
        "empresa"    => $empresa,
        "cor"        => cor_de_perfil($u['perfil'] ?? null),
        "saas_role"  => $saasRole,
    ];
}

session_regenerate_id(true);
$_SESSION['usuario'] = array_merge($usuario, [
    "_id_cliente_int" => ($temIdCliente && !empty($u['id_cliente'])) ? (int)$u['id_cliente'] : null,
    "_id_empresa"     => $u['id_empresa'] ?? null,
    "_id_perfil"      => isset($u['id_perfil']) ? (int)$u['id_perfil'] : null,
    "_role"           => $frontRole,
    "_saas_role"      => $saasRole,
]);

responder(["usuario" => $usuario]);
