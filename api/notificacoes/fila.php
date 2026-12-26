<?php
require_once __DIR__.'/eventos.php';
require_once __DIR__.'/push.php';

function horarios_aviso(array $e, array $horas, int $agora): array {
    $inicio = strtotime($e['criado_em'].' UTC');
    $ref = strtotime($e['referencia'].' UTC');
    $datas = [$inicio];
    foreach ($horas as $h) {
        $data = $ref + $h * 3600;
        if ($data < $inicio) {
            if ($e['evento'] !== 'fatura' || $h <= 0) continue;
            $data += (int)ceil(($inicio - $data) / ($h * 3600)) * $h * 3600;
        }
        if ($h > 0 && in_array($e['evento'], ['fatura','briefing','onboarding'], true) && $data <= $agora) {
            $data += intdiv($agora - $data, $h * 3600) * $h * 3600;
        }
        if ($data !== $inicio) $datas[] = $data;
    }
    return array_unique($datas);
}

function preparar_fila(PDO $pdo, int $agora): void {
    $pdo->prepare("UPDATE aviso_fila SET estado='revisar',erro='Envio interrompido'
        WHERE estado='enviando' AND tentar_em < UTC_TIMESTAMP() - INTERVAL 30 MINUTE")->execute();
    $st = $pdo->query("SELECT e.*,r.horas,a.email,a.whatsapp FROM aviso_evento e
        JOIN cliente c ON c.id_cliente=e.id_cliente AND c.id_empresa=e.id_empresa AND c.IND_ATIVO='S'
        JOIN empresa b ON b.id_empresa=e.id_empresa AND b.status='ATIVA'
        LEFT JOIN aviso_regra r ON r.id_empresa=e.id_empresa AND r.evento=e.evento
        LEFT JOIN aviso_contato a ON a.id_empresa=e.id_empresa AND a.id_cliente=e.id_cliente
        WHERE e.ativo=1");
    $ins = $pdo->prepare('INSERT INTO aviso_fila (id_evento,id_empresa,versao,canal,agendado,chave,tentar_em)
        VALUES (?,?,?,?,?,?,?) ON DUPLICATE KEY UPDATE id_fila=id_fila');
    $subs = $pdo->prepare('SELECT id_push,criado_em FROM push_assinatura WHERE id_empresa=? AND id_cliente=?');
    $push = $pdo->prepare("INSERT INTO aviso_fila (id_evento,id_empresa,versao,canal,id_push,agendado,chave,tentar_em)
        VALUES (?,?,?,'push',?,?,?,?) ON DUPLICATE KEY UPDATE id_fila=id_fila");
    foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $e) {
        if (!aviso_ativo($pdo,$e)) {
            $pdo->prepare('UPDATE aviso_evento SET ativo=0 WHERE id_evento=? AND versao=?')
                ->execute([$e['id_evento'],$e['versao']]);
            continue;
        }
        $horas = $e['horas'] === null ? AVISOS[$e['evento']][2] : json_decode($e['horas'],true);
        $datas = horarios_aviso($e,$horas,$agora);
        $subs->execute([$e['id_empresa'],$e['id_cliente']]);
        $devices = $subs->fetchAll(PDO::FETCH_ASSOC);
        foreach ($datas as $data) {
            if ($data > $agora) continue;
            $dt = gmdate('Y-m-d H:i:s',$data);
            foreach ($devices as $device) {
                if ($dt < $device['criado_em']) continue;
                $key = hash('sha256',implode(':',[$e['id_empresa'],$e['id_evento'],$e['versao'],'push',$device['id_push'],$dt]));
                $push->execute([$e['id_evento'],$e['id_empresa'],$e['versao'],$device['id_push'],$dt,$key,$dt]);
            }
            foreach (['email','whatsapp'] as $canal) {
                if (!$e[$canal]) continue;
                $chave = hash('sha256',implode(':',[$e['id_empresa'],$e['id_evento'],$e['versao'],$canal,$dt]));
                $ins->execute([$e['id_evento'],$e['id_empresa'],$e['versao'],$canal,$dt,$chave,$dt]);
            }
        }
    }
}

function processar_fila(PDO $pdo, callable $enviar): void {
    $st = $pdo->query("SELECT f.*,e.evento,e.recurso,e.referencia,e.id_cliente,e.ativo,e.versao AS atual,a.email,a.whatsapp,
        c.IND_ATIVO,b.status AS empresa_status FROM aviso_fila f
        JOIN aviso_evento e ON e.id_evento=f.id_evento AND e.id_empresa=f.id_empresa
        JOIN cliente c ON c.id_cliente=e.id_cliente AND c.id_empresa=e.id_empresa
        JOIN empresa b ON b.id_empresa=e.id_empresa
        LEFT JOIN aviso_contato a ON a.id_empresa=e.id_empresa AND a.id_cliente=e.id_cliente
        WHERE f.estado='pendente' AND f.tentar_em <= UTC_TIMESTAMP() ORDER BY f.tentar_em LIMIT 100");
    $claim = $pdo->prepare("UPDATE aviso_fila SET estado='enviando',tentativas=tentativas+1,tentar_em=UTC_TIMESTAMP() WHERE id_fila=? AND estado='pendente'");
    $finish = $pdo->prepare("UPDATE aviso_fila SET estado=?,erro=?,enviado_em=IF(?='enviado',UTC_TIMESTAMP(),NULL),
        tentar_em=DATE_ADD(UTC_TIMESTAMP(),INTERVAL 15 MINUTE) WHERE id_fila=? AND estado='enviando'");
    foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $f) {
        $claim->execute([$f['id_fila']]);
        if (!$claim->rowCount()) continue;
        $erro = null;
        if (!$f['ativo'] || $f['versao'] !== $f['atual'] || ($f['canal'] !== 'push' && !$f[$f['canal']]) || $f['IND_ATIVO'] !== 'S'
            || $f['empresa_status'] !== 'ATIVA' || !aviso_ativo($pdo,$f)) {
            $estado = 'cancelado';
        } else {
            try {
                $estado = $enviar($f);
                if ($estado === 'pendente' && $f['tentativas'] >= 2) $estado = 'falhou';
                if ($estado === 'falhou') $erro = 'Falha de envio ou configuração incompleta';
            } catch (Throwable $ex) {
                $estado = 'revisar';
                $erro = 'Confirmação de envio indisponível';
            }
        }
        $finish->execute([$estado,$erro,$estado,$f['id_fila']]);
    }
}
