<?php
 
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
 
if(!isset($_SESSION['usuario'])){
    responder([
        "logado"=>false
    ]);
}

if (!DATABASE_DISPONIVEL) responder(['logado' => true, 'usuario' => $_SESSION['usuario']]);

// Atualiza o perfil da sessão para que mudanças feitas na administração
// tenham efeito já no próximo carregamento da aplicação.
$sessao = $_SESSION['usuario'];
if (!empty($sessao['id_usuario']) && tem_coluna($pdo, 'usuario', 'id_perfil')) {
    $temPerfil = tem_tabela($pdo, 'perfil');
    $sql = 'SELECT u.id_perfil' . ($temPerfil ? ', p.nome AS perfil' : '') . ' FROM usuario u';
    if ($temPerfil) $sql .= ' LEFT JOIN perfil p ON p.id_perfil = u.id_perfil';
    $sql .= ' WHERE u.id_usuario = ? LIMIT 1';
    $st = $pdo->prepare($sql);
    $st->execute([(int)$sessao['id_usuario']]);
    if ($atual = $st->fetch(PDO::FETCH_ASSOC)) {
        $saasRole = saas_role_from_record($atual + [
            'id_empresa' => $sessao['_id_empresa'] ?? null,
            'id_cliente' => $sessao['_id_cliente_int'] ?? null,
        ]);
        $_SESSION['usuario']['id_perfil'] = (int)$atual['id_perfil'];
        $_SESSION['usuario']['_id_perfil'] = (int)$atual['id_perfil'];
        $_SESSION['usuario']['_saas_role'] = $saasRole;
        $_SESSION['usuario']['saas_role'] = $saasRole;
        if (empty($_SESSION['usuario']['id_cliente']) && !empty($atual['perfil'])) {
            $_SESSION['usuario']['perfil'] = $atual['perfil'];
            $_SESSION['usuario']['perfil_label'] = nome_perfil_exibicao($atual['perfil']);
        }
        $_SESSION['usuario']['_role'] = in_array($saasRole, ['MASTER_ADMIN', 'EMPRESA_ADMIN'], true)
            ? 'admin'
            : role_de_perfil($atual['perfil'] ?? null);
    }
}
 
responder([
    "logado"=>true,
    "usuario"=>$_SESSION['usuario']
]);
 
