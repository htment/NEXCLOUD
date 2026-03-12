<?php
$CONFIG = array (
  'datadirectory' => '/data',
  'instanceid' => 'ocnt5a9xl892',
  'passwordsalt' => '9nC3/Jky34XgAa4vSOeCPQFPI2e4yZ',
  'secret' => 'WZaikU/nNtKNbvWE2V+9f6nnAowa1ZS3LnQVXyw6jd0DaiG5',
  'trusted_domains' => 
  array (
    0 => '192.168.31.44',
  ),
  'dbtype' => 'pgsql',
  'version' => '32.0.1.2',
  'overwrite.cli.url' => 'http://192.168.31.44',
  'dbname' => 'nextcloud',
  'dbhost' => 'postgres',
  'dbtableprefix' => 'oc_',
  'dbuser' => 'oc_admin',
  'dbpassword' => 'FTjKZiZpTXOnGJfgG0x9gfvLK9rZXB',
  'installed' => true,

  // === ОПТИМИЗАЦИЯ КЭШИРОВАНИЯ ===
  // Redis для распределенного кэширования
  'memcache.distributed' => '\OC\Memcache\Redis',
  'memcache.local' => '\OC\Memcache\Redis', // Заменяем APCu на Redis для консистентности
  'memcache.locking' => '\OC\Memcache\Redis',
  'redis' => array(
    'host' => 'redis',
    'port' => 6379,
    'timeout' => 0.0,
  ),

  // === ОПТИМИЗАЦИЯ ПРЕВЬЮ ===
  'enable_previews' => true,
  'preview_max_x' => 1024,
  'preview_max_y' => 1024,
  'preview_max_scale_factor' => 1,
  'preview_max_filesize_image' => 50,
  'jpeg_quality' => 80,
  'preview_concurrency_new' => 4,
  'preview_concurrency_all' => 4,
  
  // Провайдеры превью
  'enabledPreviewProviders' => 
  array (
    0 => 'OC\\Preview\\Image',
    1 => 'OC\\Preview\\Movie',
    2 => 'OC\\Preview\\HEIC',
    3 => 'OC\\Preview\\TIFF',
  ),

  // === ОПТИМИЗАЦИЯ ПРОИЗВОДИТЕЛЬНОСТИ ===
  'filelocking.enabled' => true,
  'upgrade.disable-web' => true,
  
  // Оптимизация для PostgreSQL
  'dbdriveroptions' => array(
    PDO::PGSQL_ATTR_DISABLE_PREPARES => false,
  ),

  // Логирование (можно временно включить для отладки)
  'loglevel' => 1, // 0 = Debug, 1 = Info, 2 = Warning, 3 = Error

  // === НАСТРОЙКИ MEMORIES ===
  'memories.db.triggers.fcu' => true,
  'memories.exiftool' => '/config/www/nextcloud/apps/memories/bin-ext/exiftool-amd64-musl',
  'memories.vod.path' => '/config/www/nextcloud/apps/memories/bin-ext/go-vod-amd64',
  'memories.vod.ffmpeg' => '/usr/bin/ffmpeg',
  'memories.vod.ffprobe' => '/usr/bin/ffprobe',

  // === ДОПОЛНИТЕЛЬНЫЕ ОПТИМИЗАЦИИ ===
  'trashbin_retention_obligation' => 'auto, 30',
  'versions_retention_obligation' => 'auto, 30',
  'activity_expire_days' => 30,
  'simpleSignUpLink.shown' => false,
  
  // Кэширование метаданных
  'filesystem_check_changes' => 0,
  'filesystem_cache_readonly' => false,
);
