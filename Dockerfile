FROM php:8.1-fpm

RUN apt-get update && apt-get install -y \
    nginx git curl zip unzip libonig-dev libzip-dev libpng-dev libjpeg-dev libfreetype6-dev libxml2-dev libssl-dev postgresql-client \
 && docker-php-ext-install pdo_mysql pdo_pgsql mbstring tokenizer xml ctype bcmath json pcntl zip gd \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

COPY composer.json composer.lock ./
RUN composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader || true

COPY . .

RUN chown -R www-data:www-data /var/www/html && chmod -R 755 /var/www/html/storage /var/www/html/bootstrap/cache

# Copy nginx configuration
COPY docker/nginx/default.conf /etc/nginx/sites-enabled/default

# Copy entrypoint script
RUN echo '#!/bin/sh\n\
php-fpm -D\n\
nginx -g "daemon off;"\n\
' > /entrypoint.sh && chmod +x /entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/entrypoint.sh"]
