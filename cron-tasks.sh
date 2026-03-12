#!/bin/sh
# Оптимизированные cron задачи для Nextcloud

# Генерация превью для новых фотографий (каждые 15 минут)
*/15 * * * * php -f /app/www/public/occ preview:pre-generate -v >> /config/log/cron-preview.log 2>&1

# Сканирование новых файлов (каждые 30 минут)
*/30 * * * * php -f /app/www/public/occ files:scan --all --unscanned >> /config/log/cron-scan.log 2>&1

# Ремонт превью (ежедневно в 2:00)
0 2 * * * php -f /app/www/public/occ preview:repair >> /config/log/cron-repair.log 2>&1

# Оптимизация базы данных (еженедельно в воскресенье в 3:00)
0 3 * * 0 php -f /app/www/public/occ maintenance:mode --on && php -f /app/www/public/occ db:optimize && php -f /app/www/public/occ maintenance:mode --off >> /config/log/cron-optimize.log 2>&1

# Очистка старых превью (ежедневно в 4:00)
0 4 * * * php -f /app/www/public/occ preview:cleanup >> /config/log/cron-cleanup.log 2>&1
