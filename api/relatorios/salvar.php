<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
$idRelatorio = id_para_int($_POST['id_relatorio'] ?? null);
$idCliente   = id_para_int($_POST['id_cliente'] ?? null);
$tipo        = ($_POST['tipo'] ?? 'social') === 'trafego' ? 'trafego' : 'social';
$mes         = trim($_POST['mes'] ?? '');
if ($idCliente === null) erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
if ($idRelatorio !== null) exigir_acesso_recurso($pdo, 'relatorio', 'id_relatorio', $idRelatorio);
if ($mes === '')         erro("Mês é obrigatório.");
$arquivos = arquivos_de('arquivo');
$nomeArq = null; $nomeOriginal = null;
if ($arquivos) {
    $nomeOriginal = $arquivos[0]['name'] ?? null;
    $nomeArq = salvar_arquivo($arquivos[0], "rel_{$idCliente}_" . time());
    if (!$nomeArq) erro("Falha ao enviar o arquivo.");
}
if ($idRelatorio === null && !$nomeArq) erro("Arquivo é obrigatório.");
try {
    $dados = ["id_cliente" => $idCliente, "tipo" => $tipo, "mes" => $mes];
    if ($nomeArq) { $dados["caminho_arquivo"] = $nomeArq; $dados["nome_arquivo"] = $nomeOriginal; }
    if ($idRelatorio === null) {
        $idRelatorio = inserir($pdo, 'relatorio', $dados);
    } else {
        atualizar($pdo, 'relatorio', $dados, 'id_relatorio', $idRelatorio);
    }
} catch (Throwable $e) { falha($e, "Erro ao salvar relatório."); }
$st = $pdo->prepare("SELECT * FROM relatorio WHERE id_relatorio = ? LIMIT 1");
$st->execute([$idRelatorio]);
responder(["relatorio" => montar_relatorio($st->fetch(PDO::FETCH_ASSOC))]);
