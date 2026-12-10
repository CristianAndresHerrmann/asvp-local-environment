FROM php:8.5.13-cli-trixie@sha256:e33c9c494e41d56e18c4e9609b98dbdeac68682916cd7d2917582492a6e15618

ARG WWWUSER=1000
ARG WWWGROUP=1000
ARG COMPOSER_VERSION=2.11.4
ARG COMPOSER_SHA256=564e8ef1c09f08d3e3244b652e61379ee5153a8ea014debce0490ac9f81ec8de
ARG XDEBUG_VERSION=3.5.3

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=UTC \
    COMPOSER_ALLOW_SUPERUSER=0 \
    XDEBUG_MODE=off

WORKDIR /var/www/html

RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        gosu \
        libicu76 \
        libonig5 \
        libpq5 \
        libzip5 \
        postgresql-client \
        unzip \
    && apt-get install -y --no-install-recommends \
        $PHPIZE_DEPS \
        libicu-dev \
        libonig-dev \
        libpq-dev \
        libzip-dev \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath \
        intl \
        pcntl \
        pdo_pgsql \
        pgsql \
        zip \
    && pecl install "xdebug-${XDEBUG_VERSION}" \
    && docker-php-ext-enable xdebug \
    && apt-get purge -y --auto-remove \
        $PHPIZE_DEPS \
        libicu-dev \
        libonig-dev \
        libpq-dev \
        libzip-dev \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN curl -fsSL "https://getcomposer.org/download/${COMPOSER_VERSION}/composer.phar" -o /usr/local/bin/composer \
    && echo "${COMPOSER_SHA256}  /usr/local/bin/composer" | sha256sum -c - \
    && chmod 0755 /usr/local/bin/composer

RUN groupadd --force -g "${WWWGROUP}" sail \
    && useradd -ms /bin/bash --no-user-group -g "${WWWGROUP}" -u "${WWWUSER}" sail \
    && mkdir -p /var/www/html/vendor /var/www/html/storage/app/evidence /var/www/html/storage/framework/vite /var/www/html/public/build \
    && chown -R sail:sail /var/www/html \
    && git config --system --add safe.directory /var/www/html

COPY php.ini /usr/local/etc/php/conf.d/99-asvp.ini
COPY entrypoint.sh /usr/local/bin/asvp-entrypoint
RUN sed -i 's/\r$//' /usr/local/bin/asvp-entrypoint && chmod 0755 /usr/local/bin/asvp-entrypoint

USER sail
EXPOSE 8080

ENTRYPOINT ["asvp-entrypoint"]
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8080"]
