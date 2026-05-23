<?php
use Roots\WPConfig\Config;

Config::define('SAVEQUERIES',    true);
Config::define('WP_DEBUG',       true);
Config::define('WP_DEBUG_DISPLAY', false);
Config::define('SCRIPT_DEBUG',   true);
Config::define('DISALLOW_FILE_MODS', false);
Config::define('WP_REDIS_MAXTTL', 0); // Sem TTL em dev (flush fácil)
