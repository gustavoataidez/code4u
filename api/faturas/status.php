<?php
require_once __DIR__ . '/../notificacoes/eventos.php';
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
require_once __DIR__ . '/baixa.php';
exigir_metodo('POST');
exigir_admin();
$body = corpo_json();
$id = id_para_int($body['id_fatura'] ?? null);
if (!$id || !in_array($body['status'] ?? '', ['pago', 'pendente', 'PAGO', 'PENDENTE'], true)) {
    erro('Fatura ou status inválido.');
}
exigir_acesso_recurso($pdo, 'fatura', 'id_fatura', $id);
try {
    $pdo->beginTransaction();
    $status = fatura_status_para_banco($body['status']);
    if (registrar_status_fatura($pdo, $id, $status)) {
        if ($status === 'PAGO') cancelar_aviso($pdo,id_empresa_da_sessao(),'fatura',$id);
        else aviso_fatura($pdo,id_empresa_da_sessao(),$id);
    }
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    falha($e, 'Erro ao atualizar a fatura.');
}
responder();
