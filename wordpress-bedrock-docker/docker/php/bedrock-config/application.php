<?php
/**
 * Bedrock application configuration — lida do ambiente Docker via variáveis de ambiente
 */

use Roots\WPConfig\Config;
use function Env\env;

// Carrega .env (montado no container via volume)
$root_dir = dirname(__DIR__);
$webroot_dir = $root_dir . '/web';

Dotenv\Dotenv::createUnsafeImmutable($root_dir)->safeLoad();

// URLs
Config::define('WP_HOME',    env('WP_HOME'));
Config::define('WP_SITEURL', env('WP_SITEURL') ?: env('WP_HOME') . '/wp');

// Banco de dados
Config::define('DB_NAME',     env('DB_NAME'));
Config::define('DB_USER',     env('DB_USER'));
Config::define('DB_PASSWORD', env('DB_PASSWORD'));
Config::define('DB_HOST',     env('DB_HOST') ?: 'mysql');
Config::define('DB_CHARSET',  'utf8mb4');
Config::define('DB_COLLATE',  '');
$table_prefix = env('DB_PREFIX') ?: 'wp_';

// Auth keys e salts
Config::define('AUTH_KEY',         env('AUTH_KEY'));
Config::define('SECURE_AUTH_KEY',  env('SECURE_AUTH_KEY'));
Config::define('LOGGED_IN_KEY',    env('LOGGED_IN_KEY'));
Config::define('NONCE_KEY',        env('NONCE_KEY'));
Config::define('AUTH_SALT',        env('AUTH_SALT'));
Config::define('SECURE_AUTH_SALT', env('SECURE_AUTH_SALT'));
Config::define('LOGGED_IN_SALT',   env('LOGGED_IN_SALT'));
Config::define('NONCE_SALT',       env('NONCE_SALT'));

// Paths internos do Bedrock
Config::define('CONTENT_DIR', '/app');
Config::define('WP_CONTENT_DIR', $webroot_dir . '/app');
Config::define('WP_CONTENT_URL', env('WP_HOME') . '/app');

// Redis Object Cache
Config::define('WP_REDIS_HOST',     env('REDIS_HOST') ?: 'redis');
Config::define('WP_REDIS_PORT',     env('REDIS_PORT') ?: 6379);
Config::define('WP_REDIS_DATABASE', env('REDIS_DATABASE') ?: 0);
Config::define('WP_CACHE',          env('WP_CACHE') ?: false);

// SMTP (Mailhog em DEV/HML)
Config::define('SMTP_HOST', env('SMTP_HOST') ?: 'mailhog');
Config::define('SMTP_PORT', env('SMTP_PORT') ?: 1025);

// Ambiente
$env = env('APP_ENV') ?: 'production';
Config::define('WP_ENV', $env);

// Debug (controlado pelo APP_DEBUG no .env)
Config::define('WP_DEBUG',         env('APP_DEBUG') === 'true');
Config::define('WP_DEBUG_DISPLAY', false);
Config::define('WP_DEBUG_LOG',     '/var/log/php/wp-debug.log');
Config::define('SCRIPT_DEBUG',     env('APP_DEBUG') === 'true');
Config::define('WP_DISABLE_FATAL_ERROR_HANDLER', env('APP_DEBUG') === 'true');

// Segurança
Config::define('DISALLOW_FILE_EDIT', true);
Config::define('DISALLOW_FILE_MODS', $env === 'production');

// Performance
Config::define('WP_POST_REVISIONS', 5);
Config::define('EMPTY_TRASH_DAYS',  30);
Config::define('AUTOSAVE_INTERVAL', 120);

// Carrega configurações específicas do ambiente
$env_config = __DIR__ . '/environments/' . $env . '.php';
if (file_exists($env_config)) {
    require_once $env_config;
}

Config::apply();

// Define ABSPATH
if (!defined('ABSPATH')) {
    define('ABSPATH', $webroot_dir . '/wp/');
}
