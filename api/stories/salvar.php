<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
$idStory    = id_para_int($_POST['id_story'] ?? null);
$idCliente  = id_para_int($_POST['id_cliente'] ?? null);
$redes      = campo_array('redes');
$data       = ($_POST['data'] ?? '') !== '' ? $_POST['data'] : null;
$hora       = ($_POST['hora'] ?? '') !== '' ? $_POST['hora'] : null;
$statusBanco= status_para_banco($_POST['status'] ?? null);
if ($idCliente === null)   erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
if ($idStory !== null) exigir_acesso_recurso($pdo, 'story', 'id_story', $idStory);
if (!$redes)               erro("Selecione ao menos uma rede.");
if ($statusBanco === null) erro("Status inválido.");
try {
    $pdo->beginTransaction();
    $dados = ["id_cliente"=>$idCliente,"data_publicacao"=>$data,"horario"=>$hora,"status"=>$statusBanco];
    if ($idStory === null) $idStory = inserir($pdo, 'story', $dados);
    else atualizar($pdo, 'story', $dados, 'id_story', $idStory);

    $idsRede = resolver_redes($pdo, $idCliente, $redes);
    if (tem_tabela($pdo,'story_rede_social'))
        vincular_redes($pdo, 'story_rede_social', 'id_story', $idStory, $idsRede);

    $existentes = campo_array('midias_existentes');
    $atuais = $pdo->prepare("SELECT id_midia_story, caminho_arquivo FROM midia_story WHERE id_story = ? AND id_empresa = ?");
    $atuais->execute([$idStory, id_empresa_da_sessao()]);
    $atuais = $atuais->fetchAll(PDO::FETCH_ASSOC);
    $delMidia = $pdo->prepare("DELETE FROM midia_story WHERE id_midia_story = ? AND id_empresa = ?");
    $mantidas = 0;
    foreach ($atuais as $m) {
        if (in_array($m['caminho_arquivo'], $existentes, true)) $mantidas++;
        else { $delMidia->execute([$m['id_midia_story'], id_empresa_da_sessao()]); }
    }
    $temOrdem = tem_coluna($pdo, 'midia_story', 'ordem');
    $ordem = $mantidas;
    foreach (arquivos_de('midias') as $arq) {
        $ordem++;
        $nome = salvar_arquivo($arq, "story_{$idStory}_{$ordem}");
        if ($nome) {
            $tipo = $arq['type'] ?? null;
            if (!$tipo || $tipo === 'application/octet-stream') $tipo = tipo_midia_por_arquivo($nome);
            $dadosM = ["id_story"=>$idStory,"caminho_arquivo"=>$nome,"tipo"=>$tipo];
            if ($temOrdem) $dadosM["ordem"] = $ordem;
            inserir($pdo, 'midia_story', $dadosM);
        }
    }
    $pdo->commit();
} catch (Throwable $e) { if ($pdo->inTransaction()) $pdo->rollBack(); falha($e,"Erro ao salvar story."); }
$st = $pdo->prepare("SELECT * FROM story WHERE id_story = ? LIMIT 1");
$st->execute([$idStory]);
responder(["id_story" => "st" . $idStory, "story" => montar_story($pdo, $st->fetch(PDO::FETCH_ASSOC))]);
