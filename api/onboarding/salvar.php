<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
$dados      = corpo_json();
$idCliente  = id_para_int($dados['id_cliente'] ?? null);
$indice     = isset($dados['indice']) ? (int)$dados['indice'] : null;
$concluido  = !empty($dados['concluido']);
if ($idCliente === null) erro("id_cliente é obrigatório.");
exigir_acesso_cliente($pdo, $idCliente);
if ($indice === null)    erro("indice é obrigatório.");
try {
    if ($concluido) {
        $pdo->prepare(
            "INSERT INTO onboarding_item (id_cliente, indice, concluido)
             VALUES (?, ?, 'S')
             ON DUPLICATE KEY UPDATE concluido = 'S'"
        )->execute([$idCliente, $indice]);
    } else {
        $pdo->prepare("DELETE FROM onboarding_item WHERE id_cliente = ? AND indice = ?")
            ->execute([$idCliente, $indice]);
    }
} catch (Throwable $e) {
    falha($e, "Erro ao salvar onboarding.");
}
responder();
