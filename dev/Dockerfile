FROM php:8.2-apache
RUN docker-php-ext-install pdo_mysql \
    && a2enmod rewrite \
    && printf '%s\n' '<Directory /var/www/html/api>' 'AllowOverride FileInfo' '</Directory>' \
        > /etc/apache2/conf-available/code4u-dev.conf \
    && a2enconf code4u-dev
COPY index.html ./
COPY css/ css/
COPY js/ js/
COPY api/ api/
COPY dev/media-a.txt api/src/img/media-a.txt
COPY dev/media-b.txt api/src/img/media-b.txt
