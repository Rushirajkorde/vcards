#!/bin/sh
set -e

# Use Railway's dynamic $PORT, defaulting to 80 if not set
PORT="${PORT:-80}"

# Render the nginx config template with the correct port
sed "s/__PORT__/${PORT}/g" /etc/nginx/sites-available/default.template \
    > /etc/nginx/sites-enabled/default

# Start php-fpm in the background
php-fpm -D

# Start nginx in the foreground (keeps the container alive)
exec nginx -g "daemon off;"
