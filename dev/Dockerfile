FROM php:8.2-apache
RUN apt-get update && apt-get install -y --no-install-recommends libzip-dev \
    && docker-php-ext-install pdo_mysql zip \
    && a2enmod rewrite \
    && printf '%s\n' '<Directory /var/www/html/api>' 'AllowOverride FileInfo' '</Directory>' \
        > /etc/apache2/conf-available/code4u-dev.conf \
    && a2enconf code4u-dev
COPY vendor/ vendor/
COPY index.html ./
COPY manifest.webmanifest sw.js ./
COPY brand/ brand/
COPY css/ css/
COPY js/ js/
COPY api/ api/
COPY dev/media-a.txt api/src/img/media-a.txt
COPY dev/media-b.txt api/src/img/media-b.txt

COPY dev/approval.txt api/src/img/approval.txt
COPY dev/approval-card2.txt api/src/img/approval-card2.txt
RUN chown www-data:www-data api/src/img
