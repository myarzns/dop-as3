# Dockerfile
FROM ubuntu:24.04

LABEL maintainer="dadtgroup05"

ENV TZ=Asia/Brunei
ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /var/www/html
COPY ./laravel /var/www/html

# install system deps, PHP 8.3, nginx and composer
RUN apt-get update \
  && apt-get install -y software-properties-common curl ca-certificates gnupg lsb-release apt-transport-https \
  && add-apt-repository ppa:ondrej/php -y \
  && apt-get update \
  && apt-get install -y nginx php8.3-fpm php8.3-cli php8.3-mbstring php8.3-xml php8.3-mysql php8.3-curl php8.3-zip php8.3-bcmath unzip git \
  && curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

# Install Node.js 22.x
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs

RUN composer install 
RUN php artisan key:generate

# Install npm packages
RUN npm install \
    && npm run build 

RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html \
    && chmod -R 775 storage bootstrap/cache \
    && chmod -R 755 /var/www/html/public/build


EXPOSE 80

# Start php-fpm in background, nginx in foreground
CMD ["bash", "-lc", "php-fpm8.3 -F & nginx -g 'daemon off;'"]
