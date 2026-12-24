<?php
require_once __DIR__ . '/../database.php';
require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST');
exigir_admin();
$body=corpo_json();
$idFatura=id_para_int($body['id_fatura'] ?? null);
$status=fatura_status_para_banco($body['status'] ?? null);
if ($idFatura === null) erro("id_fatura é obrigatório.");
exigir_acesso_recurso($pdo, 'fatura', 'id_fatura', $idFatura);
$pdo->prepare("UPDATE fatura SET status = ? WHERE id_fatura = ? AND id_empresa = ?")->execute([$status,$idFatura, id_empresa_da_sessao()]);
responder();
