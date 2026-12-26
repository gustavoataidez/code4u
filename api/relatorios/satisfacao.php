<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_login();
$body = corpo_json();
$id = id_para_int($body['id_relatorio'] ?? null);
$nota = $body['nota'] ?? null;
if (!is_int($nota) || $nota < 0 || $nota > 10 || !$id) erro('Informe uma nota de 0 a 10.');
if (!id_cliente_da_sessao()) erro('Apenas clientes podem avaliar.', 403);
$cliente = exigir_acesso_recurso($pdo, 'relatorio', 'id_relatorio', $id);
$pdo->prepare('INSERT INTO satisfacao_relatorio (id_empresa,id_cliente,id_relatorio,nota,criado_em)
    VALUES (?,?,?,?,UTC_TIMESTAMP()) ON DUPLICATE KEY UPDATE nota=VALUES(nota), criado_em=UTC_TIMESTAMP()')
    ->execute([id_empresa_da_sessao(), $cliente, $id, $nota]);
responder();
