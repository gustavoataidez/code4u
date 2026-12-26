<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
require_once __DIR__ . '/modelos.php';
exigir_admin();
$empresa = id_empresa_da_sessao();
exigir_empresa_ativa($pdo, $empresa);
if ($_SERVER['REQUEST_METHOD'] === 'GET') responder(['modelos' => modelos_onboarding($pdo, $empresa)]);
exigir_metodo('POST');
$body = corpo_json();
$servico = $body['servico'] ?? '';
$itens = $body['itens'] ?? [];
if (!is_string($servico) || !isset(modelos_onboarding($pdo, $empresa)[$servico]) || !is_array($itens) || !$itens) {
    erro('Modelo inválido.');
}
foreach ($itens as $item) {
    if (!is_string($item) || trim($item) === '' || strlen($item) > 255) erro('Item inválido.');
}
$itens = array_values(array_unique(array_map('trim', $itens)));
$pdo->prepare('INSERT INTO onboarding_modelo (id_empresa,servico,itens) VALUES (?,?,?)
    ON DUPLICATE KEY UPDATE itens=VALUES(itens)')->execute([$empresa, $servico, json_encode($itens)]);
responder();
