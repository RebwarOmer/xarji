# Build the React/Inertia assets into Laravel's public directory.
FROM node:22-alpine AS frontend-builder
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./frontend/
COPY backend/public ./backend/public
WORKDIR /app/frontend
RUN npm ci
COPY frontend ./
RUN npm run build

# Install production PHP dependencies without development tooling.
FROM composer:2 AS vendor-builder
WORKDIR /app/backend
COPY backend/composer.json backend/composer.lock ./
RUN composer install --no-dev --prefer-dist --no-interaction --no-scripts --optimize-autoloader

# Run Laravel behind Nginx and PHP-FPM in a single Render web service.
FROM php:8.3-fpm-alpine
RUN apk add --no-cache nginx supervisor gettext postgresql-dev \
    && docker-php-ext-install pdo_pgsql

WORKDIR /var/www/html/backend
COPY backend ./
COPY --from=vendor-builder /app/backend/vendor ./vendor
COPY --from=frontend-builder /app/backend/public/build ./public/build
COPY docker/nginx.conf.template /etc/nginx/http.d/default.conf.template
COPY docker/supervisord.conf /etc/supervisord.conf
COPY docker/start.sh /usr/local/bin/xarji-start

RUN chmod +x /usr/local/bin/xarji-start \
    && mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 10000
CMD ["/usr/local/bin/xarji-start"]
