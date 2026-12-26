<?php
function copiar_encargos(PDO $pdo, int $empresa, int $cliente, int $fatura): void {
    $st = $pdo->prepare('INSERT INTO fatura_encargos (id_empresa,id_cliente,id_fatura,multa,juros,base_dias,id_usuario,registrado_em)
        SELECT id_empresa,id_cliente,?,multa,juros,base_dias,id_usuario,UTC_TIMESTAMP()
        FROM financeiro_encargos WHERE id_empresa=? AND id_cliente=?');
    $st->execute([$fatura,$empresa,$cliente]);
}

function percentual_valido($valor): bool {
    return (is_string($valor) || is_int($valor) || is_float($valor))
        && preg_match('/^\d{1,3}(?:\.\d{1,4})?$/D',(string)$valor) && (float)$valor <= 100;
}

function calcular_encargos(array $f, DateTimeImmutable $hoje): array {
    $base = (int)round((float)$f['valor'] * 100);
    $dias = 0;
    $multa = $juros = 0;
    if (!empty($f['vencimento']) && $f['status'] !== 'PAGO') {
        $data = DateTimeImmutable::createFromFormat('!Y-m-d',$f['vencimento'],$hoje->getTimezone());
        if ($data) $dias = max(0,(int)$data->diff($hoje->setTime(0,0))->format('%r%a'));
    }
    if ($dias && isset($f['base_dias'])) {
        $multa = (int)round($base * (float)$f['multa'] / 100);
        $juros = (int)round($base * (float)$f['juros'] * $dias / (100 * (int)$f['base_dias']));
    }
    return ['dias'=>$dias,'multa'=>$multa / 100,'juros'=>$juros / 100,'total'=>($base+$multa+$juros) / 100];
}
