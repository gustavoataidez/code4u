<?php
require_once __DIR__ . '/../notificacoes/eventos.php';
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
$idPost     = id_para_int($_POST['id_post'] ?? null);
$idCliente  = id_para_int($_POST['id_cliente'] ?? null);
$redes      = campo_array('redes');
$legenda    = $_POST['legenda'] ?? '';
$conteudo   = $_POST['conteudo'] ?? null;
$hashtags   = $_POST['hashtags'] ?? null;
$midiasMeta = json_decode($_POST['midias_meta'] ?? '[]', true);
if (!is_array($midiasMeta)) $midiasMeta = [];
$data       = ($_POST['data'] ?? '') !== '' ? $_POST['data'] : null;
$hora       = ($_POST['hora'] ?? '') !== '' ? $_POST['hora'] : null;
$aprovacao  = aprovacao_para_banco($_POST['aprovacao'] ?? 'internal');
$observacoes= $_POST['observacoes'] ?? null;
$statusBanco= status_para_banco($_POST['status'] ?? null);
if ($idCliente === null)   erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
if ($idPost !== null) exigir_acesso_recurso($pdo, 'post', 'id_post', $idPost);
if (!$redes)               erro("Selecione ao menos uma rede.");
if ($statusBanco === null) erro("Status inválido.");
$idUsuario = $_SESSION['usuario']['id_usuario'] ?? null;
try {
    $pdo->beginTransaction();
    $statusAntigo = null;
    $dadosPost = [
        "id_cliente"         => $idCliente,
        "legenda"            => $legenda,
        "conteudo"           => $conteudo,
        "hashtags"           => $hashtags,
        "data_publicacao"    => $data,
        "horario"            => $hora,
        "aprovacao"          => $aprovacao,
        "observacao_interna" => $observacoes,
        "status"             => $statusBanco,
    ];
    if ($idPost === null) {
        if (tem_coluna($pdo, 'post', 'id_usuario')) $dadosPost["id_usuario"] = $idUsuario;
        $idPost = inserir($pdo, 'post', $dadosPost);
    } else {
        $stOld = $pdo->prepare("SELECT status FROM post WHERE id_post = ? AND id_empresa=? FOR UPDATE");
        $stOld->execute([$idPost,id_empresa_da_sessao()]);
        $statusAntigo = $stOld->fetchColumn() ?: null;
        atualizar($pdo, 'post', $dadosPost, 'id_post', $idPost);
    }
    $idsRede = resolver_redes($pdo, $idCliente, $redes);
    if (tem_tabela($pdo, 'post_rede_social'))
        vincular_redes($pdo, 'post_rede_social', 'id_post', $idPost, $idsRede);
    // mídias
    $existentes = campo_array('midias_existentes');
    $atuais = $pdo->prepare("SELECT id_midia_post, caminho_arquivo FROM midia_post WHERE id_post = ? AND id_empresa = ?");
    $atuais->execute([$idPost, id_empresa_da_sessao()]);
    $atuais = $atuais->fetchAll(PDO::FETCH_ASSOC);
    $delMidia = $pdo->prepare("DELETE FROM midia_post WHERE id_midia_post = ? AND id_empresa = ?");
    $mantidas = 0;
    $temOrdem = tem_coluna($pdo, 'midia_post', 'ordem');
    foreach ($atuais as $m) {
        if (in_array($m['caminho_arquivo'], $existentes, true)) {
            $mantidas++;
            $ordemMeta = null;
            foreach ($midiasMeta as $meta) if (($meta['arquivo'] ?? '') === $m['caminho_arquivo']) { $ordemMeta = isset($meta['ordem']) ? (int)$meta['ordem'] : null; break; }
            if (tem_coluna($pdo, 'midia_post', 'legenda_slide')) {
                foreach ($midiasMeta as $meta) if (($meta['arquivo'] ?? '') === $m['caminho_arquivo']) {
                    $slideData = ['legenda_slide' => $meta['caption'] ?? null, 'conteudo_slide' => $meta['content'] ?? null];
                    if ($temOrdem ?? false) $slideData['ordem'] = $ordemMeta;
                    atualizar($pdo, 'midia_post', $slideData, 'id_midia_post', $m['id_midia_post']); break;
                }
            } elseif (($temOrdem ?? false) && $ordemMeta !== null) atualizar($pdo, 'midia_post', ['ordem' => $ordemMeta], 'id_midia_post', $m['id_midia_post']);
        }
        else { $delMidia->execute([$m['id_midia_post'], id_empresa_da_sessao()]); }
    }
    $ordem = $mantidas;
    foreach (arquivos_de('midias') as $arq) {
        $ordem++;
        $nome = salvar_arquivo($arq, "post_{$idPost}_{$ordem}");
        if ($nome) {
            $tipo = $arq['type'] ?? null;
            if (!$tipo || $tipo === 'application/octet-stream') $tipo = tipo_midia_por_arquivo($nome);
            $dadosM = ["id_post" => $idPost, "caminho_arquivo" => $nome, "tipo" => $tipo];
            foreach ($midiasMeta as $meta) if (($meta['pendente'] ?? '') === ($arq['name'] ?? '')) { $dadosM['legenda_slide'] = $meta['caption'] ?? null; $dadosM['conteudo_slide'] = $meta['content'] ?? null; break; }
            if ($temOrdem) { foreach ($midiasMeta as $meta) if (($meta['pendente'] ?? '') === ($arq['name'] ?? '') && isset($meta['ordem'])) { $ordem = (int)$meta['ordem']; break; } $dadosM["ordem"] = $ordem; }
            inserir($pdo, 'midia_post', $dadosM);
        }
    }
    if ($midiasMeta && tem_coluna($pdo, 'midia_post', 'legenda_slide')) {
        foreach ($midiasMeta as $meta) {
            $orig = trim((string)($meta['duplicar_de'] ?? ''));
            if ($orig === '') continue;
            $src = $pdo->prepare('SELECT caminho_arquivo,tipo FROM midia_post WHERE id_post=? AND caminho_arquivo=? AND id_empresa=? LIMIT 1'); $src->execute([$idPost,$orig,id_empresa_da_sessao()]); $row = $src->fetch(PDO::FETCH_ASSOC);
            if (!$row || !is_file(pasta_img().'/'.$row['caminho_arquivo'])) continue;
            if (basename($row['caminho_arquivo']) !== $row['caminho_arquivo'] || is_link(pasta_img().'/'.$row['caminho_arquivo'])) continue;
            $ext = pathinfo($row['caminho_arquivo'], PATHINFO_EXTENSION); $novo = 'post_'.$idPost.'_'.(++$ordem).'_'.bin2hex(random_bytes(16)).($ext ? '.'.$ext : '');
            if (!copy(pasta_img().'/'.$row['caminho_arquivo'], pasta_img().'/'.$novo)) continue;
            $dupData = ['id_post'=>$idPost,'caminho_arquivo'=>$novo,'tipo'=>$row['tipo'],'legenda_slide'=>$meta['caption']??null,'conteudo_slide'=>$meta['content']??null];
            if (!tem_coluna($pdo, 'midia_post', 'ordem')) unset($dupData['ordem']);
            inserir($pdo, 'midia_post', $dupData);
        }
    }
    if ($statusAntigo !== null && $statusAntigo !== $statusBanco && tem_tabela($pdo, 'historico_status')) {
        try {
            inserir($pdo, 'historico_status', [
                "id_post" => $idPost, "status_antigo" => $statusAntigo,
                "status_novo" => $statusBanco, "id_usuario" => $idUsuario,
            ]);
        } catch (Throwable $e) {}
    }
    aviso_post($pdo,$idPost,$statusAntigo);
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, "Erro ao salvar post.");
}
$st = $pdo->prepare("SELECT * FROM post WHERE id_post = ? LIMIT 1");
$st->execute([$idPost]);
responder(["id_post" => "p" . $idPost, "post" => montar_post($pdo, $st->fetch(PDO::FETCH_ASSOC))]);
