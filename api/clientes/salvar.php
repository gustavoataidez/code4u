<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';

require_once __DIR__ . '/../auth/senhas.php';
require_once __DIR__ . '/../auth/email.php';
require_once __DIR__ . '/../onboarding/modelos.php';
exigir_metodo('POST');
exigir_admin();
if (!DATABASE_DISPONIVEL || !tem_coluna($pdo, 'usuario', 'senha_hash')) {
    erro('Atualização de segurança pendente.', 503);
}

$idCliente = id_para_int($_POST['id_cliente'] ?? null);
$idEmpresa = id_empresa_da_sessao();
if ($idEmpresa === null) erro('Sessão sem empresa vinculada.', 403);
$nome      = trim($_POST['nome'] ?? '');
$usuario   = array_key_exists('usuario', $_POST) ? trim($_POST['usuario']) : null;
$senha     = array_key_exists('senha', $_POST) ? (string)$_POST['senha'] : null;
$segmento  = trim($_POST['segmento'] ?? '');
$contato   = array_key_exists('contato', $_POST) ? trim($_POST['contato']) : null;
$aprovacao = array_key_exists('aprovacao', $_POST) ? aprovacao_para_banco($_POST['aprovacao']) : null;

if ($nome === '') erro("Nome é obrigatório.");
if ($idCliente === null) {
    if (!$usuario) erro("Usuário é obrigatório.");
    if (!$senha && empty($_POST['convite'])) erro('Informe a senha ou escolha o convite.');
}

$senhaHash = $senha !== null && $senha !== '' ? hash_senha($senha) : null;
$bib = [];
if (!empty($_POST['bib'])) {
    $decoded = json_decode($_POST['bib'], true);
    if (is_array($decoded)) $bib = $decoded;
}
$cores  = is_array($bib['cores']  ?? null) ? $bib['cores']  : [];
$social = is_array($bib['social'] ?? null) ? $bib['social'] : [];
$links  = is_array($bib['links']  ?? null) ? $bib['links']  : [];

// Campos de cliente — só os que existirem no banco serão gravados (so_colunas_existentes).
$dadosCliente = [
    "nome"         => $nome,
    "segmento"     => $segmento,
    "cor"          => $cores[0] ?? null,
    "tom_voz"      => $bib['tom']     ?? null,
    "persona"      => $bib['persona'] ?? null,
    "publico_alvo" => $bib['publico'] ?? null,
    "concorrentes" => $bib['conc']    ?? null,
    "fontes"       => $bib['fontes']  ?? null,
    "id_empresa"   => $idEmpresa
];
if (isset($_POST['fuso_horario'])) {
    if (!in_array($_POST['fuso_horario'], DateTimeZone::listIdentifiers(), true)) erro('Fuso IANA inválido.');
    $dadosCliente['fuso_horario'] = $_POST['fuso_horario'];
}
if (isset($_POST['idioma'])) {
    if (!in_array($_POST['idioma'], ['pt', 'en'], true)) erro('Idioma inválido.');
    $dadosCliente['idioma'] = $_POST['idioma'];
}
if ($contato !== null)   $dadosCliente["contato"]   = $contato;
if ($aprovacao !== null) $dadosCliente["aprovacao"] = $aprovacao;

try {
    $pdo->beginTransaction();

    if ($idCliente === null) {
        $idCliente = inserir($pdo, 'cliente', $dadosCliente);
    } else {
        exigir_acesso_cliente($pdo, $idCliente);
        atualizar($pdo, 'cliente', $dadosCliente, 'id_cliente', $idCliente);
    }
if ($idCliente !== null) exigir_cliente_ativo($pdo, $idCliente);

    if (isset($_POST['servicos'])) {
        $servicos = json_decode($_POST['servicos'], true);
        if (!is_array($servicos) || array_filter($servicos, fn($v) => !is_string($v))) erro('Serviços inválidos.');
        configurar_onboarding($pdo, $idEmpresa, $idCliente, $servicos);
    }
    // ---- Logo (upload opcional) ----
    $arqLogo = arquivos_de('logo');
    if ($arqLogo && tem_coluna($pdo, 'cliente', 'logo')) {
        $nomeLogo = salvar_arquivo($arqLogo[0], "cliente_{$idCliente}_logo");
        if ($nomeLogo) {
            atualizar($pdo, 'cliente', ["logo" => $nomeLogo], 'id_cliente', $idCliente);
        }
    }

    // ---- Usuário vinculado (criar/atualizar) ----
    $stU = $pdo->prepare("SELECT id_usuario FROM usuario WHERE id_cliente = ? AND id_empresa = ? LIMIT 1");
    // se a coluna id_cliente não existir, esse SELECT falha; protege:
    if (tem_coluna($pdo, 'usuario', 'id_cliente')) {
        $stU->execute([$idCliente, $idEmpresa]);
        $idUsuario = $stU->fetchColumn();
    } else {
        $idUsuario = false;
    }

    if ($idUsuario === false) {
        // perfil CLIENTE (se a coluna id_perfil existir e for necessária)
        $idPerfilCliente = null;
        if (tem_coluna($pdo, 'usuario', 'id_perfil')) {
            $idPerfilCliente = $pdo->query("SELECT id_perfil FROM perfil WHERE nome = 'CLIENTE' LIMIT 1")->fetchColumn();
            if ($idPerfilCliente === false) {
                // tenta criar o perfil CLIENTE
                try {
                    $pdo->prepare("INSERT INTO perfil (nome) VALUES ('CLIENTE')")->execute();
                    $idPerfilCliente = (int)$pdo->lastInsertId();
                } catch (Throwable $e) { $idPerfilCliente = null; }
            }
        }
        $idUsuario = inserir($pdo, 'usuario', [
            "usuario"    => $usuario,
            "senha"      => '',
            "senha_hash" => $senhaHash,
            "nome"       => $nome,
            "id_perfil"  => $idPerfilCliente,
            "id_empresa" => $idEmpresa,
            "id_cliente" => $idCliente,
            "ativo"      => 'S',
        ]);
    } else {
        $dadosU = ["nome" => $nome];
        if ($usuario !== null && $usuario !== '') $dadosU["usuario"] = $usuario;
        if ($senhaHash !== null) {
            $dadosU['senha'] = '';
            $dadosU['senha_hash'] = $senhaHash;
            $pdo->prepare('UPDATE usuario SET versao_sessao=versao_sessao+1 WHERE id_usuario=? AND id_empresa=?')
                ->execute([$idUsuario, $idEmpresa]);
            $pdo->prepare('DELETE FROM usuario_acesso_link WHERE id_usuario=? AND id_empresa=?')
                ->execute([$idUsuario, $idEmpresa]);
        }
        atualizar($pdo, 'usuario', $dadosU, 'id_usuario', $idUsuario);
    }

    if (isset($_POST['email_acesso'])) salvar_email_acesso($pdo,$idEmpresa,(int)$idUsuario,$_POST['email_acesso']);
    // ---- Paleta de cores (delete + insert) ----
    if (tem_tabela($pdo, 'paleta_cor')) {
        $pdo->prepare("DELETE FROM paleta_cor WHERE id_cliente = ?")->execute([$idCliente]);
        if ($cores) {
            $insC = $pdo->prepare("INSERT INTO paleta_cor (id_cliente, cor) VALUES (?, ?)");
            foreach ($cores as $cor) {
                $cor = trim((string)$cor);
                if ($cor !== '') $insC->execute([$idCliente, $cor]);
            }
        }
    }

    // ---- Links importantes (delete + insert) ----
    if (tem_tabela($pdo, 'link_importante')) {
        $pdo->prepare("DELETE FROM link_importante WHERE id_cliente = ?")->execute([$idCliente]);
        if ($links) {
            $insL = $pdo->prepare("INSERT INTO link_importante (id_cliente, link) VALUES (?, ?)");
            foreach ($links as $lk) {
                $lk = trim((string)$lk);
                if ($lk !== '') $insL->execute([$idCliente, $lk]);
            }
        }
    }

    // ---- Redes sociais (bib.social = URLs) ----
    if (tem_tabela($pdo, 'rede_social')) {
        $pdo->prepare("UPDATE rede_social SET link = NULL WHERE id_cliente = ?")->execute([$idCliente]);
        if ($social) {
            $existentes = $pdo->prepare("SELECT id_rede_social FROM rede_social WHERE id_cliente = ? ORDER BY id_rede_social");
            $existentes->execute([$idCliente]);
            $idsExist = $existentes->fetchAll(PDO::FETCH_COLUMN);

            $i = 0;
            $updRede = $pdo->prepare("UPDATE rede_social SET link = ? WHERE id_rede_social = ?");
            $insRede = $pdo->prepare("INSERT INTO rede_social (id_cliente, rede, link) VALUES (?, 'INSTAGRAM', ?)");
            foreach ($social as $url) {
                $url = trim((string)$url);
                if ($url === '') continue;
                if (isset($idsExist[$i])) $updRede->execute([$url, $idsExist[$i]]);
                else                      $insRede->execute([$idCliente, $url]);
                $i++;
            }
        }
    }

    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, "Erro ao salvar cliente.");
}

$st = $pdo->prepare("SELECT * FROM cliente WHERE id_cliente = ? AND id_empresa = ? LIMIT 1");
$st->execute([$idCliente, $idEmpresa]);
$c = $st->fetch(PDO::FETCH_ASSOC);

responder(["cliente" => montar_cliente($pdo, $c)]);
