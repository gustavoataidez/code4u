<?php
function salvar_email_acesso(PDO $pdo, int $empresa, int $id, string $email): void {
    $email = trim($email);
    if ($email && !filter_var($email,FILTER_VALIDATE_EMAIL)) erro('E-mail de acesso inválido.');
    $st = $pdo->prepare('SELECT email FROM usuario_email_acesso WHERE id_usuario=? AND id_empresa=? FOR UPDATE');
    $st->execute([$id,$empresa]);
    if (($st->fetchColumn() ?: '') === $email) return;
    $pdo->prepare('DELETE FROM usuario_email_acesso WHERE id_usuario=? AND id_empresa=?')->execute([$id,$empresa]);
    if ($email !== '') {
        $pdo->prepare('INSERT INTO usuario_email_acesso(id_usuario,id_empresa,email) VALUES (?,?,?)')
            ->execute([$id,$empresa,$email]);
    }
    $pdo->prepare('DELETE FROM usuario_acesso_link WHERE id_usuario=? AND id_empresa=?')->execute([$id,$empresa]);
}
