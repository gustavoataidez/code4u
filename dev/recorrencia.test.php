<?php
if (getenv('DB_NAME') !== 'code4u_synthetic' || getenv('DB_HOST') !== 'db') exit(1);
require 'api/database.php';
require 'api/financeiro/gerar.php';
$pdo->exec("INSERT INTO fatura_recorrencia VALUES(1,12,123.45,31,'2028-02','2028-02',1)");
$now = new DateTimeImmutable('2028-02-01T12:00:00Z');
gerar_faturas($pdo,$now);
gerar_faturas($pdo,$now);
gerar_faturas($pdo,$now->modify('+1 month'));
$rows = $pdo->query('SELECT mes,valor,vencimento FROM fatura WHERE id_cliente=12')->fetchAll(PDO::FETCH_ASSOC);
if ($rows !== [['mes'=>'2028-02','valor'=>'123.45','vencimento'=>'2028-02-29']]) throw new RuntimeException('Recorrência inválida');
$pdo->exec("UPDATE fatura_recorrencia SET ativa=0 WHERE id_cliente=12 AND id_empresa=1");
echo "Recorrência, fim de vigência, fevereiro bissexto e deduplicação verificados.\n";
