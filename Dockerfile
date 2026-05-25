FROM php:8.1-fpm

RUN apt-get update && apt-get install -y \
    nginx git curl zip unzip libonig-dev libzip-dev libpng-dev libjpeg-dev libfreetype6-dev libxml2-dev libssl-dev libpq-dev postgresql-client \
 && docker-php-ext-install pdo_mysql pdo_pgsql mbstring tokenizer xml ctype bcmath pcntl zip gd \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

COPY composer.json composer.lock ./
RUN composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader || true

COPY . .

RUN chown -R www-data:www-data /var/www/html && chmod -R 755 /var/www/html/storage /var/www/html/bootstrap/cache

# Copy nginx configuration template
COPY docker/nginx/default.conf /etc/nginx/sites-enabled/default.template

# Copy entrypoint script — renders nginx config with dynamic $PORT then starts services
RUN printf '#!/bin/sh\nPORT="${PORT:-80}"\nsed "s/listen 80;/listen ${PORT};/" /etc/nginx/sites-enabled/default.template > /etc/nginx/sites-enabled/default\nphp-fpm -D\nnginx -g "daemon off;"\n' > /entrypoint.sh && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
