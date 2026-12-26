<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
require_once __DIR__ . '/../auth/senhas.php';
require_once __DIR__ . '/../auth/email.php';
exigir_metodo('POST');
exigir_admin();
if (!DATABASE_DISPONIVEL || !tem_coluna($pdo, 'usuario', 'senha_hash')) {
    erro('Atualização de segurança pendente.', 503);
}
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);

$tenant = id_empresa_da_sessao();
if ($tenant === null) erro('Sessão sem empresa vinculada.', 403);
$isMaster = usuario_master();

$b = corpo_json();
$acao = $b['acao'] ?? 'editar';
$id = id_para_int($b['id_usuario'] ?? null);
$nome = trim((string)($b['nome'] ?? ''));
$login = trim((string)($b['usuario'] ?? ''));
$senha = (string)($b['senha'] ?? '');
$perfil = id_para_int($b['id_perfil'] ?? null);
$empresaBody = id_para_int($b['id_empresa'] ?? null);

$temPerfil = tem_tabela($pdo, 'perfil');

if ($acao === 'excluir') {
    if ($id === null || $id === (int)(usuario_sessao()['id_usuario'] ?? -1)) {
        erro('Não é possível excluir este usuário.');
    }
    try {
        $pdo->beginTransaction();
        $sql = 'SELECT u.id_usuario, u.id_empresa'
            . ($temPerfil ? ', p.nome AS perfil' : ', NULL AS perfil')
            . ' FROM usuario u'
            . ($temPerfil ? ' LEFT JOIN perfil p ON p.id_perfil = u.id_perfil' : '')
            . ' WHERE u.id_usuario = ? AND u.id_cliente IS NULL';
        $params = [$id];
        if (!$isMaster) {
            $sql .= ' AND u.id_empresa = ?';
            $params[] = $tenant;
        }
        $sql .= ' FOR UPDATE';
        $st = $pdo->prepare($sql);
        $st->execute($params);
        $alvo = $st->fetch(PDO::FETCH_ASSOC);
        if (!$alvo) {
            $pdo->rollBack();
            erro('Usuário da equipe não encontrado.', 404);
        }
        if (!$isMaster && perfil_eh_master($alvo['perfil'] ?? null)) {
            $pdo->rollBack();
            erro('Sem permissão para excluir um Admin Master.', 403);
        }
        if (tem_tabela($pdo, 'usuario_cliente_permissao')) {
            $pdo->prepare('DELETE FROM usuario_cliente_permissao WHERE id_usuario=?')->execute([$id]);
        }
        $pdo->prepare('DELETE FROM usuario WHERE id_usuario=? AND id_empresa=? AND id_cliente IS NULL')
            ->execute([$id, (int)$alvo['id_empresa']]);
        $pdo->commit();
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) $pdo->rollBack();
        falha($e, 'Erro ao excluir usuário.');
    }
    responder();
}

if ($nome === '' || $login === '' || $perfil === null) erro('Nome, usuário e perfil são obrigatórios.');
if ($acao === 'criar' && $senha === '' && empty($b['convite'])) erro('Informe a senha ou escolha o convite.');
if ($acao === 'editar' && $id === null) erro('Usuário inválido.');

$alvo = null;
if ($acao === 'editar') {
    $sql = 'SELECT u.id_usuario, u.id_empresa'
        . ($temPerfil ? ', p.nome AS perfil' : ', NULL AS perfil')
        . ' FROM usuario u'
        . ($temPerfil ? ' LEFT JOIN perfil p ON p.id_perfil = u.id_perfil' : '')
        . ' WHERE u.id_usuario = ? AND u.id_cliente IS NULL';
    $params = [$id];
    if (!$isMaster) {
        $sql .= ' AND u.id_empresa = ?';
        $params[] = $tenant;
    }
    $check = $pdo->prepare($sql);
    $check->execute($params);
    $alvo = $check->fetch(PDO::FETCH_ASSOC);
    if (!$alvo) erro('Usuário não encontrado.', 404);
    if (!$isMaster && perfil_eh_master($alvo['perfil'] ?? null)) {
        erro('Sem permissão para editar um Admin Master.', 403);
    }
}

$empresaAlvo = $isMaster
    ? ($empresaBody ?? (int)($alvo['id_empresa'] ?? $tenant))
    : $tenant;

if ($isMaster && tem_tabela($pdo, 'empresa')) {
    $se = $pdo->prepare('SELECT 1 FROM empresa WHERE id_empresa = ? LIMIT 1');
    $se->execute([$empresaAlvo]);
    if (!$se->fetchColumn()) erro('Empresa não encontrada.', 404);
}

$st = $pdo->prepare('SELECT id_perfil, nome FROM perfil WHERE id_perfil = ? LIMIT 1');
$st->execute([$perfil]);
$perfilRow = $st->fetch(PDO::FETCH_ASSOC);
if (!$perfilRow) erro('Perfil não encontrado.');

$nomePerfil = (string)$perfilRow['nome'];
if (perfil_eh_master($nomePerfil) && !$isMaster) {
    erro('Somente Admin Master pode atribuir o perfil Admin Master.', 403);
}
if (perfil_eh_master($nomePerfil) && $empresaAlvo !== 1) {
    erro('O perfil Admin Master só é permitido na empresa principal.', 400);
}
if (!perfil_saas_permitido_para_sessao($nomePerfil, $empresaAlvo)) {
    erro('Perfil inválido para usuário da equipe.', 400);
}

$senhaHash = $senha === '' ? null : hash_senha($senha);
try {
    $pdo->beginTransaction();
    if ($acao === 'criar') {
        $stIns = $pdo->prepare('INSERT INTO usuario (nome, usuario, senha, senha_hash, id_perfil, ativo, id_empresa) VALUES (?, ?, ?, ?, ?, ?, ?)');
        $stIns->execute([$nome, $login, '', $senhaHash, $perfil, 'S', $empresaAlvo]);
        $id = (int)$pdo->lastInsertId();
    } else {
        $sets = ['nome = ?', 'usuario = ?', 'id_perfil = ?'];
        $paramsUpd = [$nome, $login, $perfil];
        if ($isMaster) {
            $sets[] = 'id_empresa = ?';
            $paramsUpd[] = $empresaAlvo;
        }
        if ($senha !== '') {
            $sets[] = "senha = ''";
            $sets[] = 'senha_hash = ?';
            $paramsUpd[] = $senhaHash;
        }
        if ($senhaHash !== null || $empresaAlvo !== (int)$alvo['id_empresa']) {
            $sets[] = 'versao_sessao = versao_sessao + 1';
            $pdo->prepare('DELETE FROM usuario_acesso_link WHERE id_usuario=? AND id_empresa=?')
                ->execute([$id, $alvo['id_empresa']]);
        }
        $paramsUpd[] = $id;
        $paramsUpd[] = (int)$alvo['id_empresa'];
        $pdo->prepare('UPDATE usuario SET ' . implode(', ', $sets) . ' WHERE id_usuario = ? AND id_empresa = ? AND id_cliente IS NULL')
            ->execute($paramsUpd);
        if ($isMaster && $empresaAlvo !== (int)$alvo['id_empresa'] && tem_tabela($pdo, 'usuario_cliente_permissao')) {
            $pdo->prepare('DELETE FROM usuario_cliente_permissao WHERE id_usuario = ?')->execute([$id]);
        }
    }
    if (isset($b['email_acesso'])) salvar_email_acesso($pdo,$empresaAlvo,$id,$b['email_acesso']);
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, 'Erro ao salvar usuário.');
}
responder(['id_usuario' => $id]);
