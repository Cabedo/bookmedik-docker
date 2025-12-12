#!/bin/bash
set -e

echo "Esperando a MariaDB en ${BOOKMEDIK_DB_HOST}..."

until mysql -h "${BOOKMEDIK_DB_HOST}" \
           -u"${BOOKMEDIK_DB_USER}" \
           -p"${BOOKMEDIK_DB_PASSWORD}" \
           -e "SELECT 1" >/dev/null 2>&1; do
  echo "MariaDB todavía no responde, reintentando..."
  sleep 2
done

echo "Comprobando si la base de datos ${BOOKMEDIK_DB_NAME} está inicializada..."

if ! mysql -h "${BOOKMEDIK_DB_HOST}" \
           -u"${BOOKMEDIK_DB_USER}" \
           -p"${BOOKMEDIK_DB_PASSWORD}" \
           "${BOOKMEDIK_DB_NAME}" \
           -e "SHOW TABLES;" | grep -q "user"; then
  echo "Importando schema.sql..."
  mysql -h "${BOOKMEDIK_DB_HOST}" \
        -u"${BOOKMEDIK_DB_USER}" \
        -p"${BOOKMEDIK_DB_PASSWORD}" \
        "${BOOKMEDIK_DB_NAME}" < /var/www/html/schema.sql
  echo "Importación completada."
else
  echo "La base de datos ya está inicializada."
fi

echo "Arrancando Apache..."
apache2-foreground
