#!/bin/sh
set +e

echo "=== Nextcloud Custom Initialization ==="

# Function to wait for service
wait_for_service() {
    local host=$1
    local port=$2
    local service_name=$3
    echo "Waiting for $service_name to be ready..."
    for i in $(seq 1 60); do
        if nc -z "$host" "$port"; then
            echo "$service_name is ready!"
            return 0
        fi
        sleep 1
    done
    echo "Timeout waiting for $service_name"
    return 1
}

# Wait for PostgreSQL and Redis
wait_for_service postgres 5432 "PostgreSQL"
wait_for_service redis 6379 "Redis"

echo "All services are ready!"

# Create a script that will run after Nextcloud installation
cp /config/post-install-script.sh /config/post-install-setup.sh
chmod +x /config/post-install-setup.sh

# Add to cron to run every 5 minutes
echo "*/5 * * * * /config/post-install-setup.sh >> /config/log/post-install.log 2>&1" >> /etc/crontabs/abc

echo "=== Custom initialization completed! ==="
echo "Post-installation setup will run after Nextcloud is installed."
