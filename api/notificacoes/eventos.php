<?php
const AVISOS = [
    'aprovacao' => ['Aprovação pendente', 'aprovacao', [24,48]],
    'ajuste' => ['Nova versão disponível', 'aprovacao', [24]],
    'fatura' => ['Fatura em aberto', 'financeiro', [-72,0,72]],
    'relatorio' => ['Relatório disponível', 'relatorios', [72]],
    'contrato' => ['Contrato aguardando assinatura', 'contratos', [48]],
    'briefing' => ['Briefing pendente', 'briefing', [72]],
    'onboarding' => ['Onboarding pendente', 'onboarding', [72]],
    'reuniao' => ['Reunião agendada', 'home', [-24,-1]],
];

function agendar_aviso(PDO $pdo, int $empresa, int $cliente, string $evento, int $recurso, ?string $referencia = null): void {
    $st = $pdo->prepare('INSERT INTO aviso_evento (id_empresa,id_cliente,evento,recurso,referencia,criado_em)
        VALUES (?,?,?,?,COALESCE(?,UTC_TIMESTAMP()),UTC_TIMESTAMP())
        ON DUPLICATE KEY UPDATE id_cliente=VALUES(id_cliente), referencia=VALUES(referencia),
        criado_em=VALUES(criado_em), versao=versao+1, ativo=1');
    $st->execute([$empresa,$cliente,$evento,$recurso,$referencia]);
}

function cancelar_aviso(PDO $pdo, int $empresa, string $evento, int $recurso): void {
    $pdo->prepare('UPDATE aviso_evento SET ativo=0 WHERE id_empresa=? AND evento=? AND recurso=?')
        ->execute([$empresa,$evento,$recurso]);
}

function aviso_post(PDO $pdo, int $id, ?string $anterior): void {
    $empresa = id_empresa_da_sessao();
    $st = $pdo->prepare('SELECT id_cliente,status,aprovacao FROM post WHERE id_post=? AND id_empresa=?');
    $st->execute([$id,$empresa]);
    $post = $st->fetch(PDO::FETCH_ASSOC);
    if (!$post) return;
    cancelar_aviso($pdo,$empresa,'aprovacao',$id);
    cancelar_aviso($pdo,$empresa,'ajuste',$id);
    if ($post['status'] === 'AGUARDANDO_APROVACAO' && $post['aprovacao'] === 'S') {
        agendar_aviso($pdo,$empresa,(int)$post['id_cliente'],
            $anterior === 'ALTERACAO_SOLICITADA' ? 'ajuste' : 'aprovacao',$id);
    }
}

function aviso_fatura(PDO $pdo, int $empresa, int $id): void {
    $st = $pdo->prepare('SELECT f.id_cliente,f.status,f.vencimento,c.fuso_horario FROM fatura f
        JOIN cliente c ON c.id_cliente=f.id_cliente AND c.id_empresa=f.id_empresa
        WHERE f.id_empresa=? AND f.id_fatura=?');
    $st->execute([$empresa,$id]);
    $f = $st->fetch(PDO::FETCH_ASSOC);
    if (!$f || $f['status'] === 'PAGO') {
        cancelar_aviso($pdo,$empresa,'fatura',$id);
        return;
    }
    $ref = $f['vencimento'] ? (new DateTimeImmutable($f['vencimento'],new DateTimeZone($f['fuso_horario'])))
        ->setTimezone(new DateTimeZone('UTC'))->format('Y-m-d H:i:s') : null;
    agendar_aviso($pdo,$empresa,(int)$f['id_cliente'],'fatura',$id,$ref);
}

function aviso_ativo(PDO $pdo, array $e): bool {
    $condicoes = [
        'aprovacao' => "post WHERE id_post=? AND status='AGUARDANDO_APROVACAO' AND aprovacao='S'",
        'ajuste' => "post WHERE id_post=? AND status='AGUARDANDO_APROVACAO' AND aprovacao='S'",
        'fatura' => "fatura WHERE id_fatura=? AND status<>'PAGO'",
        'relatorio' => 'relatorio r WHERE id_relatorio=? AND NOT EXISTS (SELECT 1 FROM relatorio_leitura l WHERE l.id_relatorio=r.id_relatorio AND l.id_empresa=r.id_empresa AND l.id_cliente=r.id_cliente)',
        'onboarding' => "onboarding_tarefa WHERE id_tarefa=? AND ativa='S' AND responsavel='cliente' AND concluido='N'",
    ];
    if ($e['evento'] === 'contrato' && $e['recurso'] > 0) {
        $condicoes['contrato'] = "contrato_cliente WHERE id_contrato=? AND status='pendente'";
    }
    if (!isset($condicoes[$e['evento']])) return $e['evento'] !== 'reuniao' || strtotime($e['referencia'].' UTC') > time();
    $st = $pdo->prepare('SELECT 1 FROM '.$condicoes[$e['evento']].' AND id_empresa=? AND id_cliente=?');
    $st->execute([$e['recurso'],$e['id_empresa'],$e['id_cliente']]);
    return (bool)$st->fetchColumn();
}
