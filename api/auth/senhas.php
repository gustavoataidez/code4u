<?php
function hash_senha(string $senha): string {
    if ($senha === '' || str_contains($senha, "\0")) erro('Senha inválida.');
    if (defined('PASSWORD_ARGON2ID')) return password_hash($senha, PASSWORD_ARGON2ID);
    if (strlen($senha) > 72) erro('Senha excede o limite de 72 bytes do bcrypt.');
    return password_hash($senha, PASSWORD_BCRYPT);
}

function senha_valida(array $usuario, string $senha): bool {
    if ($usuario['senha_hash'] !== null) {
        if (str_starts_with($usuario['senha_hash'], '$2y$') && strlen($senha) > 72) return false;
        return password_verify($senha, $usuario['senha_hash']);
    }
    return $senha !== '' && hash_equals((string)$usuario['senha'], $senha);
}

function migrar_senha_legada(PDO $pdo, array $usuario, string $senha): void {
    if ($usuario['senha_hash'] !== null) return;
    $st = $pdo->prepare("UPDATE usuario SET senha_hash=?, senha=''
        WHERE id_usuario=? AND id_empresa=? AND senha_hash IS NULL AND BINARY senha=BINARY ?");
    $st->execute([hash_senha($senha), $usuario['id_usuario'], $usuario['id_empresa'], $senha]);
    if (!$st->rowCount()) erro('Credencial alterada. Entre novamente.', 401);
}
