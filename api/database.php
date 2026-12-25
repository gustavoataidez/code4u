<?php
$configFile = __DIR__ . '/config.local.php';
$config = is_file($configFile) ? require $configFile : [
    'host' => getenv('DB_HOST') ?: 'localhost',
    'db'   => getenv('DB_NAME') ?: '',
    'user' => getenv('DB_USER') ?: '',
    'pass' => getenv('DB_PASS') ?: '',
];
$host = $config['host'] ?? 'localhost';
$db   = $config['db'] ?? '';
$user = $config['user'] ?? '';
$pass = $config['pass'] ?? '';
$pdo = null;
try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$db;charset=utf8mb4",
        $user,
        $pass
    );
    $pdo->setAttribute(
        PDO::ATTR_ERRMODE,
        PDO::ERRMODE_EXCEPTION
    );
    define('DATABASE_DISPONIVEL', true);
} catch (Throwable $e) {
    error_log('[DATABASE] ' . $e->getMessage());
    define('DATABASE_DISPONIVEL', false);
}
?>
