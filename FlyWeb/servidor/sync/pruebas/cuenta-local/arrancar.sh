#!/bin/bash
# Servidor de FlySync local y desechable, para pruebas con perfiles temporales: base de datos, claves y correo
# en una carpeta temporal que se borra al salir (Ctrl-C). Nada sale del equipo y no toca ns2.
# Uso: FlyWeb/servidor/sync/pruebas/cuenta-local/arrancar.sh [puerto]   (por omisión, 18295)
set -euo pipefail
PUERTO="${1:-18295}"
SMTP=2525
AQUI="$(cd "$(dirname "$0")" && pwd)"
SYNC="$(cd "$AQUI/../.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/flysync-prueba.XXXXXX")"
limpiar() { kill $(jobs -p) 2>/dev/null || true; rm -rf "$TMP"; }
trap limpiar EXIT
trap 'exit 130' INT TERM

(cd "$SYNC" && go build -o "$TMP/flyweb-sync" .)
mkdir -m 700 "$TMP/cred"
echo "1 $(openssl rand -hex 32)" >"$TMP/cred/cuenta-hmac"
echo "1 $(openssl rand -hex 32)" >"$TMP/cred/cuenta-aes"

python3 -I "$AQUI/buzon_smtp.py" "$SMTP" &
sleep 1
CREDENTIALS_DIRECTORY="$TMP/cred" \
FLYWEB_SYNC_DB="$TMP/sync.db" \
FLYWEB_SYNC_LISTEN="127.0.0.1:$PUERTO" \
FLYWEB_SYNC_SMTP="127.0.0.1:$SMTP" \
FLYWEB_SYNC_CORREO_DESDE="flysync@prueba.invalid" \
  "$TMP/flyweb-sync" &
echo "FlySync de prueba: --sync-url=http://127.0.0.1:$PUERTO/v2  (los códigos salen aquí abajo)"
wait
