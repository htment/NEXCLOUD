#!/bin/bash
## Ожидаем запуска Nextcloud
#sleep 30
#
## Проверяем, установлен ли Nextcloud
#if ! php /app/www/public/occ status | grep -q "installed: true"; then
#    echo "Выполняем автоматическую установку Nextcloud..."
#    
#    # Копируем ваш config.php в нужное место
#    cp /config/config.php /config/www/nextcloud/config/config.php
#    
#    # Запускаем установку через OCC
#    php /app/www/public/occ maintenance:install \
#        --database pgsql \
#        --database-name nextcloud \
#        --database-host postgres:5432 \
#        --database-user nextcloud \
#        --database-pass nextcloud \
#        --admin-user admin \
#        --admin-pass admin123 \
#        --data-dir /data
#    
#    # Применяем настройки из вашего config.php
#    php /app/www/public/occ config:import /config/www/nextcloud/config/config.php
#    
#    echo "Установка завершена!"
#fi
##


# Ожидаем полной инициализации Nextcloud
sleep 20

# Проверяем, установлен ли Nextcloud
if php /app/www/public/occ status | grep -q "installed: true"; then
    echo "Настройка внешних хранилищ и приложений..."
    
    # Включаем внешние хранилища
    php /app/www/public/occ app:enable files_external
    echo "✓ Внешние хранилища включены"
    
    # Устанавливаем Preview Generator
    php /app/www/public/occ app:install previewgenerator
    echo "✓ Preview Generator установлен"
    
    # Настраиваем генерацию превью (опционально)
    php /app/www/public/occ config:app:set previewgenerator squareSizes --value="32 256 1024"
    php /app/www/public/occ config:app:set previewgenerator widthSizes --value="256 384 1024"
    php /app/www/public/occ config:app:set previewgenerator heightSizes --value="256 384 1024"
    
    echo "✓ Настройки Preview Generator применены"
    echo "Все приложения настроены!"
fi


# Настройка cron задач
echo "Настройка cron задач..."

# Копируем задачи в системный cron
cat > /etc/crontabs/root << 'CRON'
# do daily/weekly/monthly maintenance
# min   hour    day     month   weekday command
*/15    *       *       *       *       run-parts /etc/periodic/15min
0       *       *       *       *       run-parts /etc/periodic/hourly
0       2       *       *       *       run-parts /etc/periodic/daily
0       3       *       *       6       run-parts /etc/periodic/weekly
0       5       1       *       *       run-parts /etc/periodic/monthly

# Nextcloud оптимизация
*/15 * * * * php -f /app/www/public/occ preview:pre-generate -v >> /config/log/cron-preview.log 2>&1
*/30 * * * * php -f /app/www/public/occ files:scan --all --unscanned >> /config/log/cron-scan.log 2>&1
0 2 * * * php -f /app/www/public/occ preview:repair >> /config/log/cron-repair.log 2>&1
0 3 * * 0 php -f /app/www/public/occ db:optimize >> /config/log/cron-optimize.log 2>&1
0 4 * * * php -f /app/www/public/occ preview:cleanup >> /config/log/cron-cleanup.log 2>&1
CRON

# Перезапускаем cron
pkill cron
crond

echo "✓ Cron задачи настроены"

