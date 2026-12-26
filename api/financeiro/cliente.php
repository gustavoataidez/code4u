<?php
require_once __DIR__.'/../database.php';
require_once __DIR__.'/../helpers.php';
require_once __DIR__.'/asaas.php';
exigir_metodo('POST');
exigir_admin();
$b = corpo_json();
$id = id_para_int($b['id_cliente'] ?? null);
$customer = $b['customer'] ?? '';
if (!$id || !is_string($customer) || !preg_match('/^cus_[a-zA-Z0-9_]+$/D',$customer)) erro('Identificador do cliente inválido.');
exigir_acesso_cliente($pdo,$id);
try {
    $dados = asaas_requisicao('/customers/'.$customer);
    if (($dados['id'] ?? '') !== $customer || !empty($dados['deleted'])) erro('Cadastro indisponível.',409);
    $pdo->prepare('INSERT INTO asaas_cliente (id_empresa,id_cliente,customer) VALUES (?,?,?)')
        ->execute([id_empresa_da_sessao(),$id,$customer]);
} catch (PDOException $e) {
    erro('Já existe um vínculo para o cliente ou cadastro Asaas.',409);
} catch (Throwable $e) {
    erro('Asaas indisponível.',503);
}
responder();
