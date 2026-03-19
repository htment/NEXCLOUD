#!/bin/bash

sleep 30

OCC="php /app/www/public/occ"

# Установка
if ! $OCC status | grep -q "installed: true"; then
    echo "Устанавливаем Nextcloud..."

    $OCC maintenance:install \
        --database pgsql \
        --database-name nextcloud \
        --database-host postgres:5432 \
        --database-user nextcloud \
        --database-pass nextcloud \
        --admin-user admin \
        --admin-pass admin123 \
        --data-dir /data

    echo "✓ Установка завершена"
fi

# Конфиг
if $OCC status | grep -q "installed: true"; then
    echo "Применяем конфиг..."

    $OCC config:system:set trusted_domains 0 --value="localhost"
    $OCC config:system:set trusted_domains 1 --value="192.168.31.44"

    $OCC config:system:set redis host --value="redis"
    $OCC config:system:set redis port --value=6379 --type=integer

    $OCC config:system:set memcache.local --value='\OC\Memcache\Redis'
    $OCC config:system:set memcache.distributed --value='\OC\Memcache\Redis'
    $OCC config:system:set memcache.locking --value='\OC\Memcache\Redis'

    $OCC config:system:set enable_previews --value=true --type=boolean
    $OCC config:system:set jpeg_quality --value=80 --type=integer

    echo "✓ Конфиг применён"
fi

sleep 20

# Приложения
if $OCC status | grep -q "installed: true"; then
    echo "Настройка приложений..."

    $OCC app:enable files_external
    $OCC app:install previewgenerator

    $OCC config:app:set previewgenerator squareSizes --value="32 256 1024"
    $OCC config:app:set previewgenerator widthSizes --value="256 384 1024"
    $OCC config:app:set previewgenerator heightSizes --value="256 384 1024"

    echo "✓ Приложения настроены"

    echo "Настройка пользователя и политики паролей..."

    # Отключаем password_policy (если есть)
    $OCC app:disable password_policy 2>/dev/null || true

    # Дополнительно (на всякий случай через config)
    $OCC config:system:set password_policy.enabled --value=false --type=boolean || true

    # Создаем пользователя art если нет
    if ! $OCC user:list | grep -q "^  - art:"; then
        export OC_PASS=123
        $OCC user:add art --password-from-env
        echo "✓ Пользователь art создан"
    else
        echo "✓ Пользователь art уже существует"
    fi
	echo "Настройка внешних хранилищ..."
	$OCC app:enable files_external 2>/dev/null || true
	$OCC config:app:set files_external allow_user_mounting --value="yes"
	# Автомонтирование /mnt (если нужно)
	$OCC files_external:create /mnt local null::null -c datadir=/mnt --enable=true 2>/dev/null || true
	echo "✓ Внешние хранилища готовы"
fi

# Cron
echo "Настройка cron..."

cat > /etc/crontabs/root << 'CRON'
*/15 * * * * php -f /app/www/public/occ preview:pre-generate -v >> /config/log/cron-preview.log 2>&1
*/30 * * * * php -f /app/www/public/occ files:scan --all --unscanned >> /config/log/cron-scan.log 2>&1
0 2 * * * php -f /app/www/public/occ preview:repair >> /config/log/cron-repair.log 2>&1
0 4 * * * php -f /app/www/public/occ preview:cleanup >> /config/log/cron-cleanup.log 2>&1
CRON

pkill cron
crond

echo "✓ Cron настроен"
