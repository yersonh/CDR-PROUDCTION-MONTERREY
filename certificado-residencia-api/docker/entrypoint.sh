#!/bin/sh
set -e

# APP_KEY debe existir antes de arrancar; en Railway se define como variable
# de entorno persistente (no se regenera en cada deploy).
if [ -z "$APP_KEY" ]; then
    echo "ERROR: la variable de entorno APP_KEY no está definida." >&2
    exit 1
fi

php artisan migrate --force

php artisan config:cache
php artisan route:cache
php artisan view:cache

# Datos iniciales (roles, sectores, cuentas y ejemplos). Solo para instalaciones
# nuevas o de demostración: en un servidor con datos reales no definir la variable.
# Necesita que Core responda; si falla, la aplicación arranca igual.
if [ "$SEED_ON_DEPLOY" = "true" ]; then
    php artisan db:seed --force || echo "AVISO: no se pudieron cargar los datos iniciales." >&2
fi

# Procesa la cola: envío de solicitudes a VUR, avisos de estado y validación con IA.
# Se vuelve a levantar si termina.
(
    while true; do
        php artisan queue:work --sleep=3 --max-time=3600 || true
        sleep 2
    done
) &

# Varios procesos para atender a la vez: CDR y VUR se llaman entre sí.
# artisan serve solo respeta PHP_CLI_SERVER_WORKERS con --no-reload.
export PHP_CLI_SERVER_WORKERS="${PHP_CLI_SERVER_WORKERS:-4}"
exec php artisan serve --host 0.0.0.0 --port "${PORT:-8000}" --no-reload
