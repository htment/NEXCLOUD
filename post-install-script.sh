#!/bin/sh
set +e

echo "=== Post-Installation Setup ==="

OCC="/app/www/src/occ"

# Wait for Nextcloud to be installed
echo "Waiting for Nextcloud installation..."
sleep 30

# Check if Nextcloud is installed and ready
for i in 1 2 3 4 5 6 7 8 9 10; do
    echo "Check attempt $i..."
    if [ -f "$OCC" ]; then
        if php $OCC status 2>/dev/null | grep -q "installed: true"; then
            echo "Nextcloud is installed! Applying configurations..."
            
            # Configure Redis for caching
            echo "Configuring Redis..."
            php $OCC config:system:set redis host --value="redis" --type=string 2>/dev/null || true
            php $OCC config:system:set redis port --value=6379 --type=integer 2>/dev/null || true
            php $OCC config:system:set memcache.local --value='\\OC\\Memcache\\Redis' --type=string 2>/dev/null || true
            php $OCC config:system:set memcache.distributed --value='\\OC\\Memcache\\Redis' --type=string 2>/dev/null || true
            php $OCC config:system:set memcache.locking --value='\\OC\\Memcache\\Redis' --type=string 2>/dev/null || true

            # Configure trusted domains
            echo "Configuring trusted domains..."
            php $OCC config:system:set trusted_domains 0 --value="localhost" --type=string 2>/dev/null || true
            php $OCC config:system:set trusted_domains 1 --value="127.0.0.1" --type=string 2>/dev/null || true
            php $OCC config:system:set trusted_domains 2 --value="192.168.31.44" --type=string 2>/dev/null || true

            # Enable cron background jobs
            echo "Enabling cron background jobs..."
            php $OCC config:app:set core backgroundjobs_mode --value="cron" 2>/dev/null || true

            # Install and enable Preview Generator
            echo "Installing Preview Generator..."
            php $OCC app:install previewgenerator --no-interaction 2>/dev/null || true
            php $OCC app:enable previewgenerator --no-interaction 2>/dev/null || true
            
            # Configure Preview Generator for photos
            echo "Configuring Preview Generator for photos..."
            php $OCC config:app:set previewgenerator squareSizes --value="32 256" 2>/dev/null || true
            php $OCC config:app:set previewgenerator widthSizes --value="256 384 512 1024 2048" 2>/dev/null || true
            php $OCC config:app:set previewgenerator heightSizes --value="256 384 512 1024 2048" 2>/dev/null || true
            php $OCC config:app:set previewgenerator jpeg_quality --value="80" 2>/dev/null || true

            # Enable External Storage support
            echo "Enabling External Storage support..."
            php $OCC app:enable files_external --no-interaction 2>/dev/null || true

            # Remove problematic OneDrive external storage app if present
            echo "Checking for problematic OneDrive external storage app..."
            if php $OCC app:list | grep -q "files_external_onedrive"; then
                echo "Disabling and removing files_external_onedrive app..."
                php $OCC app:disable files_external_onedrive --no-interaction 2>/dev/null || true
                php $OCC app:remove files_external_onedrive --no-interaction 2>/dev/null || true
            fi

            # Add global credentials for external storage
            echo "Setting up global credentials for external storage..."
            php $OCC config:app:set files_external global_credentials_username --value="art" 2>/dev/null || true
            php $OCC config:app:set files_external global_credentials_password --value="12345" 2>/dev/null || true

            # Create external storage mount for /mnt directory
            echo "Setting up external storage mount for /mnt directory..."
            sleep 10
            
            # Check if external storage already exists
            if ! php $OCC files_external:list | grep -q "/mnt"; then
                echo "Creating external storage mount for /mnt..."
                php $OCC files_external:create /mnt local null::null -c datadir=/mnt --enable=true 2>/dev/null || echo "External storage creation will be done manually"
            else
                echo "External storage /mnt already exists"
            fi

            echo "=== Post-installation configuration completed! ==="
            # === СОЗДАНИЕ ПОЛЬЗОВАТЕЛЯ И ОТКЛЮЧЕНИЕ ПАРОЛЕЙ ===
            echo "Настройка пользователя art и политик паролей..."
            
            # Отключаем приложение password_policy
            php $OCC app:disable password_policy --no-interaction 2>/dev/null || true
            
            # Создаем пользователя art (если не существует)
            if ! php $OCC user:list | grep -q "art"; then
                export OC_PASS=123
                php $OCC user:add art --password-from-env
                echo "✓ Пользователь art создан"
            else
                echo "✓ Пользователь art уже существует"
            fi
            # ==================================================


            exit 0
        fi
    fi
    sleep 30
done

echo "Post-installation setup completed or timed out"
