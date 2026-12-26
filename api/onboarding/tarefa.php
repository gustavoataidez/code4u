<?php
require_once __DIR__ . '/../notificacoes/eventos.php';
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_login();
$body = corpo_json();
$id = id_para_int($body['id_tarefa'] ?? null);
if (!$id) erro('Tarefa obrigatória.');
$cliente = exigir_acesso_recurso($pdo, 'onboarding_tarefa', 'id_tarefa', $id);
$empresa = id_empresa_da_sessao();
if (isset($body['responsavel'])) {
    exigir_admin();
    $prazo = $body['prazo'] ?? null;
    if (!in_array($body['responsavel'], ['cliente','equipe'], true)) erro('Responsável inválido.');
    if ($prazo && (!is_string($prazo) || !preg_match('/\A\d{4}-\d{2}-\d{2}\z/', $prazo)
        || !checkdate((int)substr($prazo, 5, 2), (int)substr($prazo, 8, 2), (int)substr($prazo, 0, 4)))) erro('Prazo inválido.');
    $st = $pdo->prepare("UPDATE onboarding_tarefa SET responsavel=?,prazo=?
        WHERE id_tarefa=? AND id_empresa=? AND id_cliente=? AND ativa='S'");
    $st->execute([$body['responsavel'], $prazo ?: null, $id, $empresa, $cliente]);
} else {
    if (!is_bool($body['concluido'] ?? null)) erro('Estado inválido.');
    $responsavel = id_cliente_da_sessao() ? 'cliente' : 'equipe';
    $st = $pdo->prepare("UPDATE onboarding_tarefa SET concluido=?
        WHERE id_tarefa=? AND id_empresa=? AND id_cliente=? AND ativa='S' AND responsavel=?");
    $st->execute([$body['concluido'] ? 'S' : 'N', $id, $empresa, $cliente, $responsavel]);
    if (!$st->rowCount()) erro('Tarefa indisponível ou sem alteração.', 409);
}
if (($body['concluido'] ?? false) || ($body['responsavel'] ?? '') === 'equipe') {
    cancelar_aviso($pdo,$empresa,'onboarding',$id);
} else {
    agendar_aviso($pdo,$empresa,$cliente,'onboarding',$id);
}
responder();
