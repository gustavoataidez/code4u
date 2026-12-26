<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_equipe();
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
            "INSERT INTO onboarding_item (id_cliente, indice, concluido, id_empresa)
             VALUES (?, ?, 'S', ?)
             ON DUPLICATE KEY UPDATE concluido = IF(id_empresa = VALUES(id_empresa), 'S', concluido)"
        )->execute([$idCliente, $indice, id_empresa_da_sessao()]);
    } else {
        $pdo->prepare("DELETE FROM onboarding_item WHERE id_cliente = ? AND indice = ? AND id_empresa = ?")
            ->execute([$idCliente, $indice, id_empresa_da_sessao()]);
    }
} catch (Throwable $e) {
    falha($e, "Erro ao salvar onboarding.");
}
responder();
