<?php
require_once __DIR__.'/../notificacoes/eventos.php';
require_once __DIR__.'/calculo.php';

function gerar_faturas(PDO $pdo, DateTimeImmutable $agora): void {
    $rows = $pdo->query("SELECT r.id_empresa,r.id_cliente,c.fuso_horario FROM fatura_recorrencia r
        JOIN cliente c ON c.id_empresa=r.id_empresa AND c.id_cliente=r.id_cliente AND c.IND_ATIVO='S'
        JOIN empresa e ON e.id_empresa=r.id_empresa AND e.status='ATIVA'
        WHERE r.ativa=1")->fetchAll(PDO::FETCH_ASSOC);
    foreach ($rows as $row) {
        $empresa = (int)$row['id_empresa'];
        $cliente = (int)$row['id_cliente'];
        $local = $agora->setTimezone(new DateTimeZone($row['fuso_horario']));
        $mes = $local->format('Y-m');
        $pdo->beginTransaction();
        try {
            $st = $pdo->prepare('SELECT * FROM fatura_recorrencia WHERE id_empresa=? AND id_cliente=? AND ativa=1
                AND inicio<=? AND (fim IS NULL OR fim>=?) FOR UPDATE');
            $st->execute([$empresa,$cliente,$mes,$mes]);
            $regra = $st->fetch(PDO::FETCH_ASSOC);
            if ($regra) {
                $st = $pdo->prepare('SELECT 1 FROM fatura_recorrencia_emissao WHERE id_empresa=? AND id_cliente=? AND mes=?');
                $st->execute([$empresa,$cliente,$mes]);
                if (!$st->fetchColumn()) {
                    $st = $pdo->prepare('SELECT 1 FROM fatura WHERE id_empresa=? AND id_cliente=? AND mes=?');
                    $st->execute([$empresa,$cliente,$mes]);
                    if (!$st->fetchColumn()) {
                        $dia = min((int)$regra['dia'], (int)$local->format('t'));
                        $vencimento = $mes.'-'.sprintf('%02d',$dia);
                        $pdo->prepare("INSERT INTO fatura (id_empresa,id_cliente,mes,valor,vencimento,status)
                            VALUES (?,?,?,?,?,'PENDENTE')")->execute([$empresa,$cliente,$mes,$regra['valor'],$vencimento]);
                        $id = (int)$pdo->lastInsertId();
                        $pdo->prepare('INSERT INTO fatura_recorrencia_emissao VALUES (?,?,?,?)')->execute([$empresa,$cliente,$mes,$id]);
                        copiar_encargos($pdo,$empresa,$cliente,$id);
                        aviso_fatura($pdo,$empresa,$id);
                    }
                }
            }
            $pdo->commit();
        } catch (Throwable $e) {
            $pdo->rollBack();
            throw $e;
        }
    }
}
