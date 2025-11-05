FROM php:8.2-apache

# 1️⃣ Installer Node.js et dépendances système
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

RUN apt-get update && apt-get install -y \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    git \
    curl \
    libpq-dev \
    && docker-php-ext-install pdo_mysql pdo_pgsql mbstring exif pcntl bcmath gd

RUN a2enmod rewrite

# 2️⃣ Copier le projet
COPY . /var/www/html
WORKDIR /var/www/html

# 3️⃣ Installer Composer
COPY --from=composer:2.5 /usr/bin/composer /usr/bin/composer

# 4️⃣ Installer les dépendances PHP AVANT le build front
RUN composer install --no-dev --optimize-autoloader

# 5️⃣ Installer ziggy-js et builder le front
# ⚠️ Assure-toi d’avoir `import route from 'ziggy-js';` dans app.js
RUN npm install ziggy-js && npm install && npm run build

# 6️⃣ Droits et configurations Apache
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

RUN sed -i "s/80/8080/g" /etc/apache2/ports.conf /etc/apache2/sites-available/000-default.conf

RUN sed -i 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf

RUN chmod -R 755 /var/www/html/public
RUN chown -R www-data:www-data /var/www/html/public

EXPOSE 8080

# 7️⃣ Commande finale
CMD php artisan migrate --force && php artisan storage:link && apache2-foreground
