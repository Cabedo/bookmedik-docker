FROM php:8.4-apache

# Cliente de MariaDB + extensión mysqli
RUN apt-get update && apt-get install -y \
    mariadb-client \
    && docker-php-ext-install mysqli \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

# Copiamos todo el código de BookMedik (incluye schema.sql y script.sh)
COPY build/ /var/www/html/

# Variables de entorno por defecto para la conexión
ENV BOOKMEDIK_DB_HOST=db \
    BOOKMEDIK_DB_NAME=bookmedik \
    BOOKMEDIK_DB_USER=bookmedik \
    BOOKMEDIK_DB_PASSWORD=medikpass

# Copiamos el script de entrada a una ruta estándar y damos permisos
COPY build/script.sh /usr/local/bin/script.sh
RUN chmod +x /usr/local/bin/script.sh

EXPOSE 80

ENTRYPOINT ["/usr/local/bin/script.sh"]
