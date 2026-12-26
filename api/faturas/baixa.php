<?php
function registrar_status_fatura(PDO $pdo, int $id, string $status): bool {
    $empresa = id_empresa_da_sessao();
    $st = $pdo->prepare('SELECT id_cliente, status FROM fatura WHERE id_fatura=? AND id_empresa=? FOR UPDATE');
    $st->execute([$id, $empresa]);
    $fatura = $st->fetch(PDO::FETCH_ASSOC);
    if (!$fatura) erro('Fatura não encontrada.', 404);
    if ($fatura['status'] === $status) return false;
    $st = $pdo->prepare('SELECT 1 FROM asaas_cobranca WHERE id_empresa=? AND id_fatura=?');
    $st->execute([$empresa,$id]);
    if ($st->fetchColumn()) erro('Esta fatura é gerenciada pelo Asaas.',409);
    $pdo->prepare('UPDATE fatura SET status=? WHERE id_fatura=? AND id_empresa=?')
        ->execute([$status, $id, $empresa]);
    $pdo->prepare('INSERT INTO fatura_evento (id_empresa,id_cliente,id_fatura,id_usuario,status,criado_em)
        VALUES (?,?,?,?,?,UTC_TIMESTAMP())')->execute([
            $empresa, $fatura['id_cliente'], $id, exigir_login()['id_usuario'], $status,
        ]);
    if ($status === 'PAGO') notificar_cliente_equipe($pdo,$empresa,(int)$fatura['id_cliente'],
        'Financeiro','Fatura marcada como paga.',null,null);
    return true;
}
