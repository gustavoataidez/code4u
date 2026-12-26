<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

require_once __DIR__ . '/senhas.php';
exigir_metodo('POST');

$body  = corpo_json();
$login = trim($body['usuario'] ?? '');
$senha = (string)($body['senha'] ?? '');

header('Cache-Control: no-store');
$token = $body['token'] ?? null;
if ($token !== null && (!is_string($token) || !preg_match('/\A[a-f0-9]{64}\z/', $token))) {
    erro('Link inválido ou expirado.', 401);
}
if ($token === null && ($login === '' || $senha === '')) erro("Usuário ou senha incorretos.", 401);

if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);

$temPerfil    = tem_tabela($pdo, 'perfil') && tem_coluna($pdo, 'usuario', 'id_perfil');
$temIdCliente = tem_coluna($pdo, 'usuario', 'id_cliente');
$temEmpresa   = tem_coluna($pdo, 'usuario', 'id_empresa');
$temAtivo     = tem_coluna($pdo, 'usuario', 'ativo');

if (!tem_coluna($pdo, 'usuario', 'senha_hash')) erro('Atualização de segurança pendente.', 503);
$sel = "u.id_usuario, u.usuario, u.nome, u.senha, u.senha_hash, u.versao_sessao";
if ($temPerfil)    $sel .= ", u.id_perfil";
if ($temIdCliente) $sel .= ", u.id_cliente";
if ($temEmpresa)   $sel .= ", u.id_empresa";
$sel .= $temPerfil ? ", p.nome AS perfil" : ", NULL AS perfil";

$sql = "SELECT " . ($token !== null ? "l.finalidade, " : "") . "$sel FROM usuario u";
if ($temPerfil) $sql .= " LEFT JOIN perfil p ON p.id_perfil = u.id_perfil";
if ($token !== null) {
    $pdo->beginTransaction();
    $sql .= " JOIN usuario_acesso_link l ON l.id_usuario=u.id_usuario AND l.id_empresa=u.id_empresa
        WHERE l.token_hash=? AND l.usado_em IS NULL AND l.expira_em > UTC_TIMESTAMP()";
} else {
    $sql .= " WHERE u.usuario = ?";
}
if ($temAtivo) $sql .= " AND u.ativo = 'S'";
$sql .= $token === null ? " LIMIT 2" : " LIMIT 1 FOR UPDATE";

$st = $pdo->prepare($sql);
$st->execute([$token === null ? $login : hash('sha256', $token, true)]);
$u = $st->fetch(PDO::FETCH_ASSOC);

if ($token !== null && (!$u || $u['finalidade'] !== ($body['finalidade'] ?? ''))) {
    erro('Link inválido ou expirado.', 401);
}
if ($token === null && (!$u || $st->fetch(PDO::FETCH_ASSOC) || !senha_valida($u, $senha))) erro("Usuário ou senha incorretos.", 401);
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

if ($token === null) {
    migrar_senha_legada($pdo, $u, $senha);
} else {
    $st = $pdo->prepare('UPDATE usuario_acesso_link SET usado_em=UTC_TIMESTAMP()
        WHERE token_hash=? AND usado_em IS NULL AND expira_em > UTC_TIMESTAMP()');
    $st->execute([hash('sha256', $token, true)]);
    if (!$st->rowCount()) erro('Link inválido ou expirado.', 401);
    if ($u['finalidade'] !== 'magico') {
        $st = $pdo->prepare("UPDATE usuario SET senha='', senha_hash=?, versao_sessao=versao_sessao+1
            WHERE id_usuario=? AND id_empresa=?");
        $st->execute([hash_senha($senha), $u['id_usuario'], $idEmpresa]);
        $u['versao_sessao']++;
    }
    $pdo->commit();
}
$pdo->prepare('UPDATE usuario SET ultimo_acesso=UTC_TIMESTAMP() WHERE id_usuario=? AND id_empresa=?')
    ->execute([$u['id_usuario'], $idEmpresa]);
unset($u['senha'], $u['senha_hash']);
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
$_SESSION['versao_sessao'] = (int)$u['versao_sessao'];
$_SESSION['usuario'] = array_merge($usuario, [
    "_id_cliente_int" => ($temIdCliente && !empty($u['id_cliente'])) ? (int)$u['id_cliente'] : null,
    "_id_empresa"     => $u['id_empresa'] ?? null,
    "_id_perfil"      => isset($u['id_perfil']) ? (int)$u['id_perfil'] : null,
    "_role"           => $frontRole,
    "_saas_role"      => $saasRole,
]);

responder(["usuario" => $usuario]);
