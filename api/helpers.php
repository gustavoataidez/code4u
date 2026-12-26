<?php
/**
 * helpers.php — funções compartilhadas por toda a API Code4U.
 * Inclua sempre database.php ANTES deste arquivo (ele usa $pdo).
 */

/* =====================================================================
 * MODO DEBUG
 * Enquanto true, respostas de erro 500 incluem a causa técnica real
 * (mensagem do MySQL, arquivo e linha). DESLIGUE (false) em produção,
 * pois expõe detalhes internos.
 * ===================================================================== */
const DEBUG = false;

if (DEBUG) {
    error_reporting(E_ALL);
    ini_set('display_errors', '0'); // não imprime HTML; erros vão pro JSON
}

if (session_status() === PHP_SESSION_NONE) {
    $host = strtolower(explode(':', (string)($_SERVER['HTTP_HOST'] ?? ''))[0]);
    $isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
        || strtolower((string)($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '')) === 'https';
    $isLocalHttp = !$isHttps && in_array($host, ['127.0.0.1', 'localhost'], true);
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'domain'   => '',
        'secure'   => !$isLocalHttp,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}

header('Content-Type: application/json; charset=utf-8');

/* ----------------------------------------------------------------------------
 * Respostas JSON padronizadas
 * ------------------------------------------------------------------------- */

function responder(array $extra = []): void {
    echo json_encode(array_merge(["sucesso" => true], $extra), JSON_UNESCAPED_UNICODE);
    exit;
}

/** Erro "de negócio" (validação). Mensagem legível para o usuário. */
function erro(string $mensagem, int $http = 400): void {
    http_response_code($http);
    echo json_encode(["sucesso" => false, "erro" => $mensagem], JSON_UNESCAPED_UNICODE);
    exit;
}

/** Erro técnico (exceção). Mostra a causa real quando DEBUG=true. */
function falha(Throwable $e, string $mensagem = 'Erro interno.', int $http = 500): void {
    http_response_code($http);
    $out = ["sucesso" => false, "erro" => $mensagem];
    if (DEBUG) {
        $out["debug"] = [
            "tipo"    => get_class($e),
            "msg"     => $e->getMessage(),
            "arquivo" => basename($e->getFile()),
            "linha"   => $e->getLine(),
        ];
    }
    echo json_encode($out, JSON_UNESCAPED_UNICODE);
    exit;
}

// Qualquer exceção não capturada também vira JSON (em vez de página 500 em branco).
set_exception_handler(function (Throwable $e) {
    falha($e, 'Erro não tratado.');
});

/* ----------------------------------------------------------------------------
 * Entrada
 * ------------------------------------------------------------------------- */

function corpo_json(): array {
    $raw = file_get_contents('php://input');
    if ($raw === '' || $raw === false) return [];
    $dados = json_decode($raw, true);
    return is_array($dados) ? $dados : [];
}

function exigir_metodo(string $metodo): void {
    if (strtoupper($_SERVER['REQUEST_METHOD'] ?? '') !== strtoupper($metodo)) {
        erro("Método não permitido.", 405);
    }
}

function usuario_sessao(): ?array {
    static $verificada = false;
    if (!$verificada && isset($_SESSION['usuario'])) {
        global $pdo;
        if (!$pdo) erro('Serviço indisponível.', 503);
        $atual = $_SESSION['usuario'];
        $st = $pdo->prepare("SELECT u.versao_sessao FROM usuario u
            JOIN empresa e ON e.id_empresa=u.id_empresa AND e.status='ATIVA'
            LEFT JOIN cliente c ON c.id_cliente=u.id_cliente AND c.id_empresa=u.id_empresa
            WHERE u.id_usuario=? AND u.id_empresa=? AND u.ativo='S'
            AND (u.id_cliente IS NULL OR c.IND_ATIVO='S')");
        $st->execute([$atual['id_usuario'], $atual['_id_empresa']]);
        $versao = $st->fetchColumn();
        if ($versao === false || (int)$versao !== ($_SESSION['versao_sessao'] ?? -1)) {
            unset($_SESSION['usuario'], $_SESSION['versao_sessao']);
        }
        $verificada = true;
    }
    return $_SESSION['usuario'] ?? null;
}

function exigir_login(): array {
    $u = usuario_sessao();
    if (!$u) erro("Não autenticado.", 401);
    return $u;
}

function exigir_equipe(): array {
    $u = exigir_login();
    if (id_cliente_da_sessao() !== null) erro('Acesso restrito à equipe.', 403);
    return $u;
}

/** Acesso administrativo e escopo de clientes para usuários da equipe. */
function usuario_admin(): bool {
    return id_cliente_da_sessao() === null
        && in_array(papel_saas_da_sessao(), ['MASTER_ADMIN', 'EMPRESA_ADMIN'], true);
}
function exigir_admin(): array {
    $u = exigir_login();
    if (!usuario_admin()) erro('Acesso restrito a administradores.', 403);
    return $u;
}
function id_cliente_da_sessao(): ?int {
    $u = usuario_sessao() ?? [];
    return id_para_int($u['_id_cliente_int'] ?? $u['id_cliente'] ?? null);
}

/** Tenant da sessão. Nunca use um id_empresa enviado pelo navegador como fonte de autoridade. */
function id_empresa_da_sessao(): ?int {
    $u = usuario_sessao() ?? [];
    return id_para_int($u['_id_empresa'] ?? $u['id_empresa'] ?? null);
}

function papel_saas_da_sessao(): ?string {
    $u = usuario_sessao() ?? [];
    return $u['_saas_role'] ?? $u['saas_role'] ?? null;
}

function usuario_master(): bool {
    return id_cliente_da_sessao() === null
        && papel_saas_da_sessao() === 'MASTER_ADMIN'
        && id_empresa_da_sessao() === 1;
}

function perfil_eh_master(?string $perfil): bool {
    return in_array(strtoupper(trim((string)$perfil)), ['ADMIN_MASTER', 'MASTER_ADMIN', 'ADM'], true);
}

function perfil_eh_admin_empresa(?string $perfil): bool {
    return in_array(strtoupper(trim((string)$perfil)), ['ADMIN', 'EMPRESA_ADMIN'], true);
}

function perfil_eh_funcionario(?string $perfil): bool {
    return in_array(strtoupper(trim((string)$perfil)), ['FUNCIONARIO', 'MASTER_FUNCIONARIO', 'EMPRESA_FUNCIONARIO', 'SOCIALMEDIA', 'DESIGNER'], true);
}

function nome_perfil_exibicao(?string $perfil): string {
    if (perfil_eh_master($perfil)) return 'Admin Master';
    if (perfil_eh_admin_empresa($perfil)) return 'Admin';
    if (strtoupper(trim((string)$perfil)) === 'CLIENTE') return 'Cliente';
    return 'Funcionário';
}

function perfil_saas_permitido_para_sessao(string $nomePerfil, ?int $idEmpresaAlvo = null): bool {
    if (perfil_eh_master($nomePerfil)) {
        return usuario_master() && $idEmpresaAlvo === 1;
    }
    return perfil_eh_admin_empresa($nomePerfil) || perfil_eh_funcionario($nomePerfil);
}

function saas_role_from_record(array $u): string {
    if (!empty($u['id_cliente'])) return 'CLIENTE';

    $empresa = (int)($u['id_empresa'] ?? 0);
    $perfil = strtoupper(trim((string)($u['perfil'] ?? '')));
    $adminMaster = in_array($perfil, ['ADMIN_MASTER', 'MASTER_ADMIN'], true)
        || ((int)($u['id_perfil'] ?? 0) === 1 && $perfil === 'ADM');
    $adminEmpresa = perfil_eh_admin_empresa($perfil);

    if ($empresa === 1) {
        if ($adminMaster) return 'MASTER_ADMIN';
        if ($adminEmpresa) return 'EMPRESA_ADMIN';
        return 'MASTER_FUNCIONARIO';
    }
    if ($adminEmpresa) return 'EMPRESA_ADMIN';
    return 'EMPRESA_FUNCIONARIO';
}

function exigir_master(): array {
    $u = exigir_login();
    if (papel_saas_da_sessao() !== 'MASTER_ADMIN' || id_empresa_da_sessao() !== 1 || id_cliente_da_sessao() !== null) {
        erro('Acesso restrito à administração da plataforma.', 403);
    }
    return $u;
}

function exigir_empresa_ativa(PDO $pdo, int $idEmpresa): void {
    if (!tem_tabela($pdo, 'empresa') || !tem_coluna($pdo, 'empresa', 'status')) {
        erro('Serviço temporariamente indisponível.', 503);
    }
    $st = $pdo->prepare("SELECT 1 FROM empresa WHERE id_empresa = ? AND status = 'ATIVA' LIMIT 1");
    $st->execute([$idEmpresa]);
    if (!$st->fetchColumn()) erro('Empresa suspensa ou não encontrada.', 403);
}

function auditar_saas(PDO $pdo, string $acao, ?string $recurso = null, ?int $idRecurso = null, ?array $detalhes = null): void {
    if (!tem_tabela($pdo, 'auditoria_saas')) return;
    $u = usuario_sessao() ?? [];
    $st = $pdo->prepare('INSERT INTO auditoria_saas (id_usuario, id_empresa, acao, recurso, id_recurso, detalhes) VALUES (?, ?, ?, ?, ?, ?)');
    $st->execute([
        isset($u['id_usuario']) ? (int)$u['id_usuario'] : null,
        id_empresa_da_sessao(),
        $acao,
        $recurso,
        $idRecurso,
        $detalhes === null ? null : json_encode($detalhes, JSON_UNESCAPED_UNICODE),
    ]);
}
/**
 * Admins podem acessar todos os clientes. Clientes só acessam o próprio
 * cadastro; membros da equipe precisam de vínculo na tabela de permissões.
 */
function exigir_acesso_cliente(PDO $pdo, int $idCliente): void {
    $u = exigir_login();
    exigir_cliente_ativo($pdo, $idCliente);
    $idEmpresa = id_empresa_da_sessao();
    if ($idEmpresa === null) erro('Sessão sem empresa vinculada.', 403);
    $stEmpresa = $pdo->prepare('SELECT id_empresa FROM cliente WHERE id_cliente = ? LIMIT 1');
    $stEmpresa->execute([$idCliente]);
    if ((int)$stEmpresa->fetchColumn() !== $idEmpresa) erro('Acesso não permitido.', 403);
    exigir_empresa_ativa($pdo, $idEmpresa);
    if (usuario_admin()) return;
    $idProprio = id_cliente_da_sessao();
    if ($idProprio !== null) {
        if ($idProprio !== $idCliente) erro('Acesso não permitido.', 403);
        return;
    }
    if (!tem_tabela($pdo, 'usuario_cliente_permissao')) erro('Acesso não permitido.', 403);
    $st = $pdo->prepare('SELECT 1 FROM usuario_cliente_permissao WHERE id_usuario = ? AND id_cliente = ? LIMIT 1');
    $st->execute([(int)$u['id_usuario'], $idCliente]);
    if (!$st->fetchColumn()) erro('Acesso não permitido.', 403);
}
function exigir_cliente_ativo(PDO $pdo, int $idCliente): void {
    if (!tem_coluna($pdo, 'cliente', 'IND_ATIVO')) return;
    $st = $pdo->prepare("SELECT 1 FROM cliente WHERE id_cliente = ? AND IND_ATIVO = 'S' LIMIT 1");
    $st->execute([$idCliente]);
    if (!$st->fetchColumn()) erro('Cliente não encontrado.', 404);
}
function ids_clientes_autorizados(PDO $pdo): ?array {
    $u = exigir_login();
    $idEmpresa = id_empresa_da_sessao();
    if ($idEmpresa === null) erro('Sessão sem empresa vinculada.', 403);
    exigir_empresa_ativa($pdo, $idEmpresa);
    if (usuario_admin()) {
        $sql = 'SELECT id_cliente FROM cliente WHERE id_empresa = ?';
        if (tem_coluna($pdo, 'cliente', 'IND_ATIVO')) $sql .= " AND IND_ATIVO = 'S'";
        $sql .= ' ORDER BY id_cliente';
        $st = $pdo->prepare($sql);
        $st->execute([$idEmpresa]);
        return array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
    }
    $idProprio = id_cliente_da_sessao();
    if ($idProprio !== null) {
        exigir_acesso_cliente($pdo, $idProprio);
        return [$idProprio];
    }
    if (!tem_tabela($pdo, 'usuario_cliente_permissao')) return [];
    $sql = 'SELECT p.id_cliente FROM usuario_cliente_permissao p INNER JOIN cliente c ON c.id_cliente=p.id_cliente WHERE p.id_usuario=? AND c.id_empresa=?';
    $params = [(int)$u['id_usuario'], $idEmpresa];
    if (tem_coluna($pdo, 'cliente', 'IND_ATIVO')) $sql .= " AND c.IND_ATIVO='S'";
    $st = $pdo->prepare($sql);
    $st->execute($params);
    return array_map('intval', $st->fetchAll(PDO::FETCH_COLUMN));
}
function exigir_acesso_recurso(PDO $pdo, string $tabela, string $colId, int $id): int {
    exigir_login();
    $tenant = id_empresa_da_sessao();
    if ($tenant === null) erro('Sessão sem empresa vinculada.', 403);
    $st = $pdo->prepare("SELECT id_cliente, id_empresa FROM `$tabela` WHERE `$colId` = ? LIMIT 1");
    $st->execute([$id]);
    $recurso = $st->fetch(PDO::FETCH_ASSOC);
    if (!$recurso) erro('Registro não encontrado.', 404);
    if ((int)$recurso['id_empresa'] !== $tenant) erro('Acesso não permitido.', 403);
    exigir_acesso_cliente($pdo, (int)$recurso['id_cliente']);
    return (int)$recurso['id_cliente'];
}

/* ----------------------------------------------------------------------------
 * IDs ("c1","p15"...) <-> inteiros
 * ------------------------------------------------------------------------- */
function id_para_int($valor): ?int {
    if ($valor === null || $valor === '') return null;
    if (is_int($valor)) return $valor;
    if (preg_match('/(\d+)/', (string)$valor, $m)) return (int)$m[1];
    return null;
}

/* ----------------------------------------------------------------------------
 * Introspecção de schema (para tolerar diferenças de colunas no banco real)
 * ------------------------------------------------------------------------- */
function colunas(PDO $pdo, string $tabela): array {
    static $cache = [];
    if (isset($cache[$tabela])) return $cache[$tabela];
    try {
        $rows = $pdo->query("SHOW COLUMNS FROM `$tabela`")->fetchAll(PDO::FETCH_COLUMN);
    } catch (Throwable $e) {
        $rows = [];
    }
    return $cache[$tabela] = $rows;
}
function tem_coluna(PDO $pdo, string $tabela, string $col): bool {
    return in_array($col, colunas($pdo, $tabela), true);
}
function tem_tabela(PDO $pdo, string $tabela): bool {
    static $cache = [];
    if (isset($cache[$tabela])) return $cache[$tabela];
    try {
        $existe = (bool)$pdo->query("SHOW TABLES LIKE " . $pdo->quote($tabela))->fetch();
    } catch (Throwable $e) {
        $existe = false;
    }
    return $cache[$tabela] = $existe;
}

/* ----------------------------------------------------------------------------
 * Traduções de enums (banco <-> front)
 * ------------------------------------------------------------------------- */
const STATUS_BANCO_PARA_FRONT = [
    'EM_DESENVOLVIMENTO'   => 'desenvolvimento',
    'EM_CRIACAO'           => 'criacao',
    'AGUARDANDO_APROVACAO' => 'aprovacao',
    'ALTERACAO_SOLICITADA' => 'alteracao',
    'APROVADO'             => 'aprovado',
    'AGENDAR'              => 'agendar',
    'AGENDADO'             => 'agendado',
    'PUBLICADO'            => 'publicado',
];
function status_para_front(?string $banco): ?string {
    if ($banco === null) return null;
    return STATUS_BANCO_PARA_FRONT[$banco] ?? null;
}
function status_para_banco(?string $front): ?string {
    if ($front === null) return null;
    $mapa = array_flip(STATUS_BANCO_PARA_FRONT);
    return $mapa[$front] ?? null;
}

/**
 * aprovacao: aceita tanto os valores do FRONT (client/internal) quanto
 * os do BANCO (S/N) — o front deste sistema já manda S/N convertido.
 */
function aprovacao_para_front(?string $banco): string {
    return ($banco === 'S') ? 'client' : 'internal';
}
function aprovacao_para_banco($valor): string {
    if ($valor === 'S' || $valor === 'N') return $valor;       // já veio do banco
    return ($valor === 'client') ? 'S' : 'N';                   // veio do front
}

function sn_para_bool(?string $v): bool { return $v === 'S'; }
function bool_para_sn($v): string {
    return ($v === true || $v === 'true' || $v === 1 || $v === '1') ? 'S' : 'N';
}

function role_de_perfil(?string $perfil): string {
    if (perfil_eh_master($perfil) || perfil_eh_admin_empresa($perfil)) return 'admin';
    if (strtoupper(trim((string)$perfil)) === 'DESIGNER') return 'designer';
    return 'content';
}
function cor_de_perfil(?string $perfil): string {
    if (perfil_eh_master($perfil)) return '#18A89A';
    if (perfil_eh_admin_empresa($perfil)) return '#0e7a70';
    if (strtoupper(trim((string)$perfil)) === 'DESIGNER') return '#a855f7';
    if (strtoupper(trim((string)$perfil)) === 'SOCIALMEDIA') return '#2563eb';
    return '#2563eb';
}

function fatura_status_para_front(?string $banco): string {
    return ($banco === 'PAGO') ? 'pago' : 'pendente';
}
function fatura_status_para_banco($valor): string {
    if ($valor === 'PAGO' || $valor === 'PENDENTE') return $valor;
    return ($valor === 'pago') ? 'PAGO' : 'PENDENTE';
}

/* ----------------------------------------------------------------------------
 * Upload -> src/img/, retorna só o nome do arquivo.
 * ------------------------------------------------------------------------- */
function pasta_img(): string {
    return __DIR__ . '/src/img';
}

function salvar_arquivo(array $arquivo, string $prefixo): ?string {
    if (!isset($arquivo['tmp_name']) || $arquivo['tmp_name'] === '' ||
        (isset($arquivo['error']) && $arquivo['error'] !== UPLOAD_ERR_OK)) {
        return null;
    }
    $dir = pasta_img();
    if (!is_dir($dir)) @mkdir($dir, 0775, true);

    $ext = strtolower(pathinfo($arquivo['name'] ?? '', PATHINFO_EXTENSION));
    $extensoes = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'avif', 'bmp', 'mp4', 'mov', 'webm', 'm4v',
        'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'zip', 'txt'];
    $ext = in_array($ext, $extensoes, true) ? '.' . $ext : '.bin';
    $nome = $prefixo . '_' . bin2hex(random_bytes(16)) . $ext;
    $ok = move_uploaded_file($arquivo['tmp_name'], $dir . '/' . $nome);

    return $ok ? $nome : null;
}

function arquivos_de(string $campo): array {
    if (!isset($_FILES[$campo])) return [];
    $f = $_FILES[$campo];
    $lista = [];
    if (is_array($f['name'])) {
        $n = count($f['name']);
        for ($i = 0; $i < $n; $i++) {
            if (($f['error'][$i] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) continue;
            $lista[] = [
                'name'     => $f['name'][$i],
                'type'     => $f['type'][$i],
                'tmp_name' => $f['tmp_name'][$i],
                'error'    => $f['error'][$i],
                'size'     => $f['size'][$i],
            ];
        }
    } else {
        if (($f['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
            $lista[] = $f;
        }
    }
    return $lista;
}

function campo_array(string $nome): array {
    if (!isset($_POST[$nome])) return [];
    $v = $_POST[$nome];
    if (is_array($v)) return array_values(array_filter($v, fn($x) => $x !== ''));
    return ($v === '') ? [] : [$v];
}

/* ----------------------------------------------------------------------------
 * Helpers de SQL dinâmico (só grava colunas que existem no banco real)
 * ------------------------------------------------------------------------- */

/** Filtra um array assoc deixando só chaves que são colunas existentes. */
function so_colunas_existentes(PDO $pdo, string $tabela, array $dados): array {
    $existem = colunas($pdo, $tabela);
    return array_filter($dados, fn($k) => in_array($k, $existem, true), ARRAY_FILTER_USE_KEY);
}

/** INSERT dinâmico. Retorna lastInsertId. */

function inserir(PDO $pdo, string $tabela, array $dados, ?int $empresaVerificada = null): int {

    if (tem_coluna($pdo, $tabela, 'id_empresa')) {
        $dados['id_empresa'] = $empresaVerificada ?? id_empresa_da_sessao();
        if ($dados['id_empresa'] === null) erro('Sessão sem empresa vinculada.', 403);
    }

    $dados = so_colunas_existentes($pdo, $tabela, $dados);

    if (!$dados) throw new RuntimeException("Nenhuma coluna válida para inserir em $tabela.");

    $cols = array_keys($dados);
    $ph = implode(',', array_fill(0, count($cols), '?'));

    $sql = "INSERT INTO `$tabela` (`" . implode('`,`', $cols) . "`) VALUES ($ph)";

    $pdo->prepare($sql)->execute(array_values($dados));

    return (int)$pdo->lastInsertId();
}



/** UPDATE dinâmico por uma coluna-chave. */
function atualizar(PDO $pdo, string $tabela, array $dados, string $colChave, $valChave): void {
    $dados = so_colunas_existentes($pdo, $tabela, $dados);
    if (!$dados) return;
    $sets = implode(', ', array_map(fn($c) => "`$c` = ?", array_keys($dados)));
    $sql  = "UPDATE `$tabela` SET $sets WHERE `$colChave` = ?";
    $params = array_merge(array_values($dados), [$valChave]);
    if (tem_coluna($pdo, $tabela, 'id_empresa')) {
        $sql .= ' AND id_empresa = ?';
        $params[] = id_empresa_da_sessao();
    }
    $pdo->prepare($sql)->execute($params);
}

/* ----------------------------------------------------------------------------
 * Redes sociais
 * ------------------------------------------------------------------------- */
function resolver_redes(PDO $pdo, int $idCliente, array $nomes): array {
    $ids = [];
    foreach ($nomes as $nome) {
        $nome = trim($nome);
        if ($nome === '') continue;
        $rede = strtoupper($nome);

        $st = $pdo->prepare(
            "SELECT id_rede_social FROM rede_social WHERE id_cliente = ? AND rede = ? LIMIT 1"
        );
        $st->execute([$idCliente, $rede]);
        $id = $st->fetchColumn();

        if ($id === false) {
            $ins = $pdo->prepare(
                "INSERT INTO rede_social (id_cliente, rede, link) VALUES (?, ?, NULL)"
            );
            $ins->execute([$idCliente, $rede]);
            $id = (int)$pdo->lastInsertId();
        }
        $ids[] = (int)$id;
    }
    return array_values(array_unique($ids));
}

function rede_para_front(string $rede): string {
    $mapa = [
        'INSTAGRAM' => 'Instagram',
        'FACEBOOK'  => 'Facebook',
        'TIKTOK'    => 'TikTok',
        'LINKEDIN'  => 'LinkedIn',
    ];
    return $mapa[strtoupper($rede)] ?? ucfirst(strtolower($rede));
}

function vincular_redes(PDO $pdo, string $tabelaPivot, string $colId, int $idEntidade, array $idsRede): void {
    $empresa = id_empresa_da_sessao();
    $pdo->prepare("DELETE FROM $tabelaPivot WHERE $colId = ? AND id_empresa = ?")
        ->execute([$idEntidade, $empresa]);
    if (!$idsRede) return;
    $ins = $pdo->prepare("INSERT INTO $tabelaPivot ($colId, id_rede_social, id_empresa) VALUES (?, ?, ?)");
    foreach ($idsRede as $idr) $ins->execute([$idEntidade, $idr, $empresa]);
}

/* ----------------------------------------------------------------------------
 * Construtores de objetos
 * ------------------------------------------------------------------------- */
function montar_cliente(PDO $pdo, array $c): array {
    $idCliente = (int)$c['id_cliente'];

    $stU = $pdo->prepare("SELECT u.usuario,u.ultimo_acesso,a.email FROM usuario u LEFT JOIN usuario_email_acesso a ON a.id_usuario=u.id_usuario AND a.id_empresa=u.id_empresa WHERE u.id_cliente = ? AND u.id_empresa = ? LIMIT 1");
    $stU->execute([$idCliente, $c['id_empresa']]);
    $u = $stU->fetch(PDO::FETCH_ASSOC) ?: ['usuario' => null];

    $cores = $pdo->prepare("SELECT cor FROM paleta_cor WHERE id_cliente = ? ORDER BY id_paleta_cor");
    $cores->execute([$idCliente]);
    $cores = array_map(fn($r) => $r['cor'], $cores->fetchAll(PDO::FETCH_ASSOC));

    $social = $pdo->prepare(
        "SELECT link FROM rede_social WHERE id_cliente = ? AND link IS NOT NULL AND link <> '' ORDER BY id_rede_social"
    );
    $social->execute([$idCliente]);
    $social = array_map(fn($r) => $r['link'], $social->fetchAll(PDO::FETCH_ASSOC));

    $links = $pdo->prepare("SELECT link FROM link_importante WHERE id_cliente = ? ORDER BY id_link_importante");
    $links->execute([$idCliente]);
    $links = array_map(fn($r) => $r['link'], $links->fetchAll(PDO::FETCH_ASSOC));

    return [
        "id"         => "c" . $idCliente,
        "name"       => $c['nome'] ?? null,
        "user"       => $u['usuario'],
        "emailAcesso" => usuario_admin() ? ($u['email'] ?? '') : null,
        "ultimoAcesso" => usuario_admin() && !empty($u['ultimo_acesso']) ? str_replace(' ', 'T', $u['ultimo_acesso']) . 'Z' : null,
        "fuso"       => $c['fuso_horario'] ?? 'America/Sao_Paulo',
        "idioma"     => $c['idioma'] ?? 'pt',
        "seg"        => $c['segmento'] ?? null,
        "contact"    => $c['contato'] ?? null,
        "ap"         => aprovacao_para_front($c['aprovacao'] ?? 'N'),
        "color"      => $c['cor'] ?? null,
        "logo"       => $c['logo'] ?? null,
        "logoPortal" => $c['logo'] ?? null,
        "bib"        => [
            "tom"     => $c['tom_voz'] ?? null,
            "persona" => $c['persona'] ?? null,
            "publico" => $c['publico_alvo'] ?? null,
            "conc"    => $c['concorrentes'] ?? null,
            "fontes"  => $c['fontes'] ?? null,
            "cores"   => $cores,
            "social"  => $social,
            "links"   => $links,
        ],
    ];
}

function comentarios_de_post(PDO $pdo, int $idPost): array {
    if (!tem_tabela($pdo, 'comentario_post')) return [];
    $st = $pdo->prepare(
        "SELECT autor, texto, interno, criado_em FROM comentario_post
         WHERE id_post = ? AND id_empresa = ? ORDER BY criado_em ASC, id_comentario_post ASC"
    );
    $st->execute([$idPost, id_empresa_da_sessao()]);
    $out = [];
    foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
        $out[] = [
            "auth" => $r['autor'],
            "txt"  => $r['texto'],
            "date" => str_replace(' ', 'T', (string)$r['criado_em']),
            "isT"  => sn_para_bool($r['interno']),
        ];
    }
    return $out;
}

function midias_de(PDO $pdo, string $tabela, string $colId, int $id, ?int $empresa = null): array {
    $temOrdem = tem_coluna($pdo, $tabela, 'ordem');
    $order = $temOrdem ? "ordem IS NULL, ordem ASC, id_$tabela ASC" : "id_$tabela ASC";
    $temSlideTexto = $tabela === 'midia_post' && tem_coluna($pdo, $tabela, 'legenda_slide');
    $extras = $temSlideTexto ? ', legenda_slide, conteudo_slide' : '';
    $st = $pdo->prepare("SELECT id_$tabela, caminho_arquivo, tipo$extras FROM $tabela WHERE $colId = ? AND id_empresa = ? ORDER BY $order");
    $st->execute([$id, $empresa ?? id_empresa_da_sessao()]);
    $out = [];
    foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
        $arquivo = $r['caminho_arquivo'];
        $out[] = [
            "id"   => (int)$r["id_$tabela"],
            "data" => $arquivo,
            "type" => $r['tipo'] ?: tipo_midia_por_arquivo($arquivo),
            "name" => $arquivo,
            "caption" => $r['legenda_slide'] ?? null,
            "content" => $r['conteudo_slide'] ?? null,
        ];
    }
    return $out;
}

/** Registros legados podem não ter MIME; use a extensão como fallback. */
function tipo_midia_por_arquivo(string $arquivo): string {
    $ext = strtolower(pathinfo($arquivo, PATHINFO_EXTENSION));
    $mapa = ['mp4' => 'video/mp4', 'mov' => 'video/quicktime', 'webm' => 'video/webm', 'm4v' => 'video/x-m4v'];
    return $mapa[$ext] ?? 'image/' . ($ext ?: 'jpeg');
}

function redes_de(PDO $pdo, string $tabelaPivot, string $colId, int $id): array {
    if (!tem_tabela($pdo, $tabelaPivot)) return [];
    $st = $pdo->prepare(
        "SELECT rs.rede FROM $tabelaPivot p
         JOIN rede_social rs ON rs.id_rede_social = p.id_rede_social
         WHERE p.$colId = ? ORDER BY rs.id_rede_social"
    );
    $st->execute([$id]);
    return array_map(fn($r) => rede_para_front($r['rede']), $st->fetchAll(PDO::FETCH_ASSOC));
}

function montar_post(PDO $pdo, array $p): array {
    $idPost = (int)$p['id_post'];
    $media  = midias_de($pdo, 'midia_post', 'id_post', $idPost);
    return [
        "id"     => "p" . $idPost,
        "cid"    => "c" . (int)$p['id_cliente'],
        "nets"   => redes_de($pdo, 'post_rede_social', 'id_post', $idPost),
        "media"  => $media,
        "img"    => $media[0]['data'] ?? null,
        "cap"    => $p['legenda'] ?? null,
        "content"=> $p['conteudo'] ?? null,
        "hashtags" => $p['hashtags'] ?? null,
        "date"   => $p['data_publicacao'] ?? null,
        "time"   => $p['horario'] ?? null,
        "ap"     => aprovacao_para_front($p['aprovacao'] ?? 'N'),
        "status" => status_para_front($p['status'] ?? null),
        "notes"  => $p['observacao_interna'] ?? null,
        "cms"    => comentarios_de_post($pdo, $idPost),
    ];
}

function montar_story(PDO $pdo, array $s): array {
    $idStory = (int)$s['id_story'];
    return [
        "id"     => "st" . $idStory,
        "cid"    => "c" . (int)$s['id_cliente'],
        "nets"   => redes_de($pdo, 'story_rede_social', 'id_story', $idStory),
        "media"  => midias_de($pdo, 'midia_story', 'id_story', $idStory),
        "date"   => $s['data_publicacao'] ?? null,
        "time"   => $s['horario'] ?? null,
        "status" => status_para_front($s['status'] ?? null),
    ];
}

function montar_relatorio(array $r): array {
    return [
        "id"    => "rel" . (int)$r['id_relatorio'],
        "cid"   => "c" . (int)$r['id_cliente'],
        "resumo" => $r['resumo_resultados'] ?? '',
        "aberto" => !empty($r['aberto_em']),
        "nota"  => isset($r['nota']) ? (int)$r['nota'] : null,
        "type"  => $r['tipo'] ?? 'social',
        "month" => $r['mes'] ?? null,
        "file"  => $r['caminho_arquivo'] ?? null,
        "name"  => $r['nome_arquivo'] ?? $r['caminho_arquivo'] ?? null,
    ];
}

function montar_fatura(array $f): array {
    return [
        "id"     => "inv" . (int)$f['id_fatura'],
        "cid"    => "c" . (int)$f['id_cliente'],
        "month"  => $f['mes'] ?? null,
        "val"    => (float)($f['valor'] ?? 0),
        "due"    => $f['vencimento'] ?? null,
        "notaFiscal" => $f['nota_fiscal'] ?? null,
        "asaas" => $f['asaas_estado'] ?? null,
        "boleto" => $f['boleto'] ?? null,
        "pix" => $f['pix'] ?? null,
        "qr" => $f['qr'] ?? null,
        "status" => fatura_status_para_front($f['status'] ?? null),
    ];
}

/* ----------------------------------------------------------------------------
 * Notificações para a equipe
 * ------------------------------------------------------------------------- */
function escopo_notificacao(PDO $pdo, int $idUsuario): array {
    $ids = ids_clientes_autorizados($pdo);
    $empresa = id_empresa_da_sessao();
    $sql = 'n.id_usuario = ? AND n.id_empresa = ?';
    $params = [$idUsuario, $empresa];

    if (tem_coluna($pdo, 'notificacao', 'id_post')) {
        $sql .= ' AND (n.id_post IS NULL';
        if ($ids) {
            $placeholders = implode(',', array_fill(0, count($ids), '?'));
            $sql .= " OR EXISTS (SELECT 1 FROM post p WHERE p.id_post = n.id_post
                AND p.id_empresa = n.id_empresa AND p.id_cliente IN ($placeholders))";
            $params = array_merge($params, $ids);
        }
        $sql .= ')';
    }
    if (tem_coluna($pdo, 'notificacao', 'id_ticket')) {
        $sql .= ' AND (n.id_ticket IS NULL';
        if ($ids) {
            $placeholders = implode(',', array_fill(0, count($ids), '?'));
            $sql .= " OR EXISTS (SELECT 1 FROM atendimento t WHERE t.id_ticket=n.id_ticket
                AND t.id_empresa=n.id_empresa AND t.id_cliente IN ($placeholders))";
            $params = array_merge($params, $ids);
        }
        $sql .= ')';
    }
    return [$sql, $params];
}

function notificar_equipe(PDO $pdo, string $titulo, string $mensagem, int $idPost, ?int $empresaVerificada = null): void {
    if (!tem_tabela($pdo, 'notificacao')) return;
    $empresa = $empresaVerificada ?? id_empresa_da_sessao();
    $st = $pdo->prepare('SELECT id_cliente FROM post WHERE id_post = ? AND id_empresa = ?');
    $st->execute([$idPost, $empresa]);
    $cliente = $st->fetchColumn();
    if ($cliente === false || $empresa === null) return;

    notificar_cliente_equipe($pdo, $empresa, (int)$cliente, $titulo, $mensagem, $idPost, null);
}

function notificar_cliente_equipe(PDO $pdo, int $empresa, int $cliente, string $titulo, string $mensagem, ?int $idPost, ?int $idTicket): void {
    $temPerfil = tem_tabela($pdo, 'perfil') && tem_coluna($pdo, 'usuario', 'id_perfil');
    $sql = 'SELECT u.id_usuario, u.id_empresa';
    if ($temPerfil) $sql .= ', u.id_perfil, p.nome AS perfil';
    $sql .= ' FROM usuario u';
    if ($temPerfil) $sql .= ' LEFT JOIN perfil p ON p.id_perfil = u.id_perfil';
    $sql .= ' WHERE u.id_empresa = ? AND u.id_cliente IS NULL';
    if (tem_coluna($pdo, 'usuario', 'ativo')) $sql .= " AND u.ativo = 'S'";

    $st = $pdo->prepare($sql);
    $st->execute([$empresa]);
    $dados = ['id_empresa' => $empresa, 'titulo' => $titulo, 'mensagem' => $mensagem, 'lida' => 'N'];
    if (tem_coluna($pdo, 'notificacao', 'id_post')) $dados['id_post'] = $idPost;
    if ($idTicket !== null) $dados['id_ticket'] = $idTicket;

    $permissao = tem_tabela($pdo, 'usuario_cliente_permissao')
        ? $pdo->prepare('SELECT 1 FROM usuario_cliente_permissao WHERE id_usuario = ? AND id_cliente = ?')
        : null;
    foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $destinatario) {
        $idUsuario = (int)$destinatario['id_usuario'];
        if (!in_array(saas_role_from_record($destinatario), ['MASTER_ADMIN', 'EMPRESA_ADMIN'], true)) {
            if (!$permissao) continue;
            $permissao->execute([$idUsuario, $cliente]);
            if (!$permissao->fetchColumn()) continue;
        }
        inserir($pdo, 'notificacao', ['id_usuario' => $idUsuario] + $dados, $empresa);
    }
}
