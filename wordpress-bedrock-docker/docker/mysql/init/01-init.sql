-- =============================================================================
-- Inicialização do banco MySQL para WordPress Bedrock
-- Este script roda automaticamente na primeira vez que o container sobe
-- =============================================================================

-- Garante charset correto
ALTER DATABASE wordpress CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Permissões extras se necessário
-- CREATE USER IF NOT EXISTS 'monitor'@'%' IDENTIFIED BY 'monitor_pass';
-- GRANT SELECT ON wordpress.* TO 'monitor'@'%';
-- FLUSH PRIVILEGES;
