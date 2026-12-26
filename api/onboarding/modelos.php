<?php
require_once __DIR__ . '/../notificacoes/eventos.php';
function modelos_onboarding(PDO $pdo, int $empresa): array {
    $comum = ['Preencher briefing', 'Enviar logo e materiais da marca'];
    $meta = 'No Meta Business, abra Configurações, Parceiros e conceda acesso aos ativos ao ID da agência.';
    $google = 'No Google Ads, abra Acesso e segurança, Administradores e aceite o convite da agência.';
    $modelos = [
        'Social Media' => [...$comum, $meta, 'Enviar fotos e vídeos'],
        'Tráfego Pago' => [...$comum, $meta, $google],
        'Site' => [...$comum, 'Conceder acesso ao domínio e à hospedagem'],
        'Landing Page' => [...$comum, 'Conceder acesso ao domínio e à hospedagem', 'Enviar a oferta e o formulário'],
        'E-commerce' => [...$comum, 'Conceder acesso ao domínio e à hospedagem', 'Enviar catálogo de produtos'],
        'Identidade Visual' => ['Preencher briefing', 'Enviar referências visuais'],
    ];
    $st = $pdo->prepare('SELECT servico,itens FROM onboarding_modelo WHERE id_empresa=?');
    $st->execute([$empresa]);
    foreach ($st as $row) $modelos[$row['servico']] = json_decode($row['itens'], true);
    return $modelos;
}

function configurar_onboarding(PDO $pdo, int $empresa, int $cliente, array $servicos): void {
    $modelos = modelos_onboarding($pdo, $empresa);
    $servicos = array_unique($servicos);
    if (array_diff($servicos, array_keys($modelos))) erro('Serviço inválido.');
    $pdo->prepare('DELETE FROM cliente_servico WHERE id_empresa=? AND id_cliente=?')->execute([$empresa, $cliente]);

    $servico = $pdo->prepare('INSERT INTO cliente_servico (id_empresa,id_cliente,servico) VALUES (?,?,?)');
    $tarefa = $pdo->prepare("INSERT INTO onboarding_tarefa (id_empresa,id_cliente,descricao,chave,responsavel)
        VALUES (?,?,?,?,'cliente') ON DUPLICATE KEY UPDATE ativa='S'");
    $st = $pdo->prepare("SELECT id_tarefa FROM onboarding_tarefa WHERE id_empresa=? AND id_cliente=? AND ativa='S'");
    $st->execute([$empresa,$cliente]);
    $antigas = $st->fetchAll(PDO::FETCH_COLUMN);
    $pdo->prepare("UPDATE onboarding_tarefa SET ativa='N' WHERE id_empresa=? AND id_cliente=?")->execute([$empresa, $cliente]);
    foreach ($servicos as $nome) {
        $servico->execute([$empresa, $cliente, $nome]);
        foreach ($modelos[$nome] as $descricao) {
            $tarefa->execute([$empresa, $cliente, $descricao, hash('sha256', trim($descricao), true)]);
        }
    }
    $st->execute([$empresa,$cliente]);
    foreach (array_diff($st->fetchAll(PDO::FETCH_COLUMN),$antigas) as $id) {
        agendar_aviso($pdo,$empresa,$cliente,'onboarding',(int)$id);
    }
}
