#!/usr/bin/env sh
set -eu

if [ -d /var/www/html/storage ]; then
    mkdir -p \
        /var/www/html/storage/app/evidence \
        /var/www/html/storage/framework/cache \
        /var/www/html/storage/framework/sessions \
        /var/www/html/storage/framework/views \
        /var/www/html/storage/logs \
        /var/www/html/bootstrap/cache 2>/dev/null || true
fi

if [ "$(id -u)" = "0" ]; then
    exec gosu sail "$@"
fi

exec "$@"
