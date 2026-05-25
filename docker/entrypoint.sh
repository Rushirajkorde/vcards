#!/bin/sh
set -e

# Use Railway's dynamic $PORT, defaulting to 80 if not set
PORT="${PORT:-80}"

# Inject the correct port into Apache's port config and vhost
sed -i "s/Listen 80/Listen ${PORT}/g" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/g" \
    /etc/apache2/sites-available/000-default.conf

# Start Apache in the foreground (keeps the container alive)
exec apache2-foreground
