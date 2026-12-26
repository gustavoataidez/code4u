<?php
// Executar via stdin no contêiner DEV, com banco sintético e sem rede externa.
require 'api/database.php';
require 'api/notificacoes/fila.php';
if (getenv('DB_NAME') !== 'code4u_synthetic' || getenv('DB_HOST') !== 'db') exit(1);
function check(bool $ok): void {
    if (!$ok) throw new RuntimeException('Falha na fila');
}
$now = time();
$event = ['criado_em'=>'2026-03-01 00:00:00','referencia'=>'2026-03-05 00:00:00','evento'=>'fatura'];
$dates = horarios_aviso($event,[-72,0,72],strtotime('2026-03-11 UTC'));
check(array_values($dates) === array_map('strtotime',['2026-03-01 UTC','2026-03-02 UTC','2026-03-05 UTC','2026-03-11 UTC']));
$pdo->beginTransaction();
preparar_fila($pdo,$now);
preparar_fila($pdo,$now);
check((int)$pdo->query('SELECT COUNT(*) FROM aviso_fila')->fetchColumn() === 4);
$sent = [];
processar_fila($pdo,function ($f) use (&$sent) {
    $sent[] = $f['chave'];
    return $f['canal'] === 'email' ? 'enviado' : 'pendente';
});
processar_fila($pdo,function () { throw new RuntimeException('Duplicado'); });
check(count(array_unique($sent)) === 4);
check((int)$pdo->query("SELECT COUNT(*) FROM aviso_fila WHERE estado='enviado'")->fetchColumn() === 2);
$pdo->exec("UPDATE aviso_fila SET tentar_em=UTC_TIMESTAMP() WHERE estado='pendente'");
cancelar_aviso($pdo,1,'briefing',11);
processar_fila($pdo,fn($f)=>'enviado');
check((int)$pdo->query("SELECT COUNT(*) FROM aviso_fila WHERE estado='cancelado'")->fetchColumn() === 1);
check((int)$pdo->query("SELECT COUNT(*) FROM aviso_fila WHERE estado='enviado' AND tentativas=2")->fetchColumn() === 1);
$pdo->rollBack();
echo "Fila, intervalos, deduplicação, tentativa e cancelamento verificados.\n";
