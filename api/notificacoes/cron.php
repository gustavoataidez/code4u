<?php
if (PHP_SAPI !== 'cli') { http_response_code(404); exit; }
require_once __DIR__.'/../database.php';
require_once __DIR__.'/fila.php';
require_once __DIR__.'/canais.php';
require_once __DIR__.'/../financeiro/gerar.php';
if (!DATABASE_DISPONIVEL) exit(1);
if (!$pdo->query("SELECT GET_LOCK('code4u_aviso_cron',0)")->fetchColumn()) exit;
try {
    gerar_faturas($pdo,new DateTimeImmutable('now'));
    preparar_fila($pdo,time());
    if (getenv('CODE4U_ENVIO') === 'ativo') processar_fila($pdo,fn($f) => $f['canal'] === 'push' ? enviar_push($pdo,$f) : enviar_aviso($f));
} finally {
    $pdo->query("SELECT RELEASE_LOCK('code4u_aviso_cron')");
}
