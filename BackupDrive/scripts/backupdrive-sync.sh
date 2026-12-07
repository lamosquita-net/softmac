#!/bin/sh
# Sincroniza cada perfil de BackupDrive con Google Drive. Pensado para launchd, pero se puede lanzar a mano.
#
# Diseño (Titín, 26-10): «nunca perder nada». Es `rclone bisync` (1.67) bien configurado, sin reinventarlo:
#   - Cambio por lado contra el estado de la última pasada (listas de bisync), por tamaño + fecha + hash (MD5 de Drive;
#     en local solo para lo que cambió). Nunca se decide por «el más reciente» entre los dos lados.
#     Cambió un lado → se copia; cambiaron los dos y son distintos → conflicto: se conservan LOS DOS
#     (--conflict-resolve none renombra cada uno con sufijo y los copia a los dos lados).
#   - Un borrado deliberado en un lado mueve la copia del otro lado a la carpeta de versiones (--backup-dir1/2);
#     lo que se sobrescribe también va allí. Las versiones caducan a los N días (90 por defecto) por la fecha del nombre.
#   - Freno: si una pasada fuera a borrar más del 10 % de los ficheros de un lado (disco desmontado, carpeta vacía),
#     se detiene sin tocar nada (--max-delete). bisync también se niega a sincronizar con un lado vacío.
#   - Freno de modificaciones masivas (ransomware: cifra, no borra): antes de cada pasada real se hace una en seco; si en un
#     lado cambia el contenido de más del 20 % de los ficheros Y de más de 50 (configurable por perfil), no se sincroniza
#     nada y el perfil queda «blocked». --force lo salta tras revisar.
#   - Estado perdido o corrupto: la pasada siguiente solo copia y nunca borra (un --resync automático, con backup).
#   - Documentos nativos de Google (Docs, Hojas): se saltan (--drive-skip-gdocs).
#
# Configuración en ~/Library/Application Support/BackupDrive/:
#   backupdrive.conf   remotos (se crea con: backupdrive --config <esa ruta> config)
#   sin-enlaces        (opcional, vacío) si existe, los enlaces simbólicos se saltan en vez de subirse como .rclonelink
#   profiles           una línea por perfil:  <carpeta local>|<remoto:ruta>[|<días de versiones>[|<% de cambios>[|<nº de cambios>]]]
#                      (# = comentario; días 0 = las versiones no caducan; el remoto debe llevar una carpeta, no la raíz;
#                      % y nº: umbral del freno de modificaciones masivas, 20 y 50 por defecto)
#   filters.txt        opcional: filtros de rclone comunes a todos los perfiles
#   versions-dir       opcional: una línea con la ruta completa de la carpeta de versiones del Mac (otro disco: en
#                      MacTrash, el USB, fuera de la carpeta sincronizada); se cambia con «backupdrive-ctl.sh versions dir»
# Versiones: en el Mac, <config>/versions/<carpeta>-<id>/ (o <versions-dir>/<carpeta>-<id>/); en Drive, la carpeta «<remoto:ruta> (versiones)» al lado de la
#   sincronizada (bisync exige que no estén dentro). Estado de bisync en <config>/bisync/; resultado por perfil en state/.
#
# Estado para la app de barra de menús: status.json en la misma carpeta (se escribe de forma atómica):
#   {"state":"running|idle","started":…,"finished":…,"result":"ok|error|running|interrupted",
#    "profiles":[{"local":…,"remote":…,"result":…,"exit":N,"finished":…}],"log":…}
# "profiles" lista todos los perfiles del fichero, cada uno con su último resultado (aunque esta ejecución
# no lo haya tocado, p. ej. con --profile): ok | error | skipped (carpeta inexistente o línea incompleta) |
# needs-resync (falta la primera sincronización) | blocked (el freno de borrados se activó) | never (nunca se ha ejecutado) |
# disk-missing (no está el disco de la carpeta o de las versiones; no es un error). El "result" general es disk-missing si
# solo faltaba el disco. «volumes» guarda <nombre>|<Volume UUID> de cada disco externo (ver check_volume).
# Bloqueo: si ya hay una ejecución en curso, esta sale sin hacer nada (código 0).
# Avisos: notificación de macOS si algún perfil falla (BACKUPDRIVE_NOTIFY=0 para desactivarlos).
# Registro: ~/Library/Logs/BackupDrive/backupdrive.log, rotado a 5 MB (se guardan 4 anteriores).
#
# Uso: backupdrive-sync.sh [--resync] [--dry-run] [--force] [--profile <carpeta local>]
#   --resync    primera sincronización de un perfil nuevo (obligatoria la primera vez; sin ella el perfil queda
#               «needs-resync» y no se toca nada). Haz antes --resync --dry-run. Solo copia, nunca borra; si un
#               fichero difiere en los dos lados no hay historia que consultar y se usa el más reciente (--resync-mode
#               newer), pero el perdedor se guarda en versiones.
#   --dry-run   no cambia nada (ni caduca versiones); enseña el plan completo aunque el freno de borrados lo cortaría
#               y lo guarda en state/<id>.plan.log (backupdrive-ctl.sh plan lo resume)
#   --force     salta los frenos de borrados y de modificaciones masivas (solo tras revisar con --dry-run)
#   --profile   solo el perfil de esa carpeta local
set -eu

RESYNC=0
DRY=0
FORCE=0
ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --resync) RESYNC=1 ;;
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    --profile) [ $# -ge 2 ] || { echo "--profile necesita una carpeta" >&2; exit 2; }; ONLY=$2; shift ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
  shift
done

APP_DIR="${BACKUPDRIVE_DIR:-$HOME/Library/Application Support/BackupDrive}"
BIN="${BACKUPDRIVE_BIN:-/usr/local/bin/backupdrive}"
CONF="$APP_DIR/backupdrive.conf"
PROFILES="$APP_DIR/profiles"
FILTERS="$APP_DIR/filters.txt"
STATUS="$APP_DIR/status.json"
STATE_DIR="$APP_DIR/state"
LOCK="$APP_DIR/run.lock"
LOG_DIR="${BACKUPDRIVE_LOG_DIR:-$HOME/Library/Logs/BackupDrive}"
LOG="$LOG_DIR/backupdrive.log"
LOG_MAX=${BACKUPDRIVE_LOG_MAX:-5242880}
DEFAULT_DAYS=90
MAX_DELETE=${BACKUPDRIVE_MAX_DELETE:-10}
# Primera sincronización: «newer» (por defecto) se queda con el más reciente; «path1» con el del Mac, y además las fechas
# del Mac pasan a Drive en los ficheros iguales (si no, los del USB tomarían la fecha de su subida a Drive). El perdedor,
# en los dos casos, queda en versiones.
RESYNC_MODE=${BACKUPDRIVE_RESYNC_MODE:-newer}
case "$RESYNC_MODE" in newer|path1) ;; *) echo "BACKUPDRIVE_RESYNC_MODE: newer o path1" >&2; exit 2 ;; esac
DEFAULT_MOD_PCT=20
DEFAULT_MOD_N=50
BISYNC_DIR="$APP_DIR/bisync"
# Carpeta de versiones del Mac (misma regla en backupdrive-ctl.sh; las pruebas comprueban que coinciden).
VERSIONS_ROOT="$APP_DIR/versions"
if [ -f "$APP_DIR/versions-dir" ]; then
  VERSIONS_ROOT=$(sed -n '1{s:/*$::;p;}' "$APP_DIR/versions-dir")
fi

mkdir -p "$APP_DIR" "$LOG_DIR" "$STATE_DIR" "$BISYNC_DIR"
[ -x "$BIN" ] || { echo "No encuentro $BIN" >&2; exit 1; }
[ -f "$CONF" ] || { echo "Falta $CONF. Créalo con: $BIN --config \"$CONF\" config" >&2; exit 1; }
[ -f "$PROFILES" ] || { echo "Falta $PROFILES (formato: carpeta|remoto:ruta[|días])" >&2; exit 1; }

now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
json_str() { # cadena JSON con comillas; escapa \ y "
  printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"
}

# --- Bloqueo (mkdir es atómico). Un bloqueo de un proceso muerto se recupera. ---
if ! mkdir "$LOCK" 2>/dev/null; then
  pid=$(cat "$LOCK/pid" 2>/dev/null || true)
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
    echo "BackupDrive ya se está ejecutando (pid $pid); no hago nada."
    # También en el registro: si no, una pasada de launchd que coincide con otra larga no deja rastro.
    echo "== $(date '+%Y-%m-%d %H:%M:%S') pasada saltada: ya hay otra en curso (pid $pid)" >> "$LOG" 2>/dev/null || true
    exit 0
  fi
  rm -rf "$LOCK"
  mkdir "$LOCK"
fi
echo $$ > "$LOCK/pid"

# --- Registro rotado: backupdrive.log -> .1 -> … -> .4 ---
if [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt "$LOG_MAX" ]; then
  i=3
  while [ $i -ge 1 ]; do
    [ -f "$LOG.$i" ] && mv -f "$LOG.$i" "$LOG.$((i + 1))"
    i=$((i - 1))
  done
  mv -f "$LOG" "$LOG.1"
fi

TMP_PROFILES=$(mktemp "$APP_DIR/.profiles.XXXXXX")
RUN_LOG=$(mktemp "$APP_DIR/.run-log.XXXXXX")
WORK=$(mktemp -d "$APP_DIR/.work.XXXXXX")
cleanup() { rm -rf "$LOCK" "$TMP_PROFILES" "$RUN_LOG" "$WORK"; }
trap cleanup EXIT

STARTED=$(now)
write_status() { # $1 state, $2 result, $3 finished
  tmp=$(mktemp "$APP_DIR/.status.XXXXXX")
  {
    printf '{"state":%s,"started":%s,"finished":%s,"result":%s,"profiles":[' \
      "$(json_str "$1")" "$(json_str "$STARTED")" "$(json_str "$3")" "$(json_str "$2")"
    paste -sd, "$TMP_PROFILES" 2>/dev/null | tr -d '\n'
    printf '],"log":%s}\n' "$(json_str "$LOG")"
  } > "$tmp"
  mv "$tmp" "$STATUS"
}
profile_id() { # local remote -> identificador numérico del perfil
  printf '%s|%s' "$1" "$2" | cksum | cut -d' ' -f1
}
state_file() { # local remote -> fichero de estado del perfil
  echo "$STATE_DIR/$(profile_id "$1" "$2").json"
}
# Copias en conflicto de una carpeta del Mac (misma regla en backupdrive-sync.sh y backupdrive-ctl.sh). Recorre todo el
# árbol (en MacTrash, ~700 000 ficheros: más de un minuto), así que el número se guarda en state/<id>.conflicts y
# «profile list», que la app pide a menudo, solo lo lee.
count_conflicts() {
  find "$1" -type f \( -name '*.conflict[0-9]*' -o -name '*.conflicto-mac[0-9]*' -o -name '*.conflicto-drive[0-9]*' \) \
    2>/dev/null | wc -l | tr -d ' '
}
save_conflicts() { # carpeta, fichero de caché
  [ -d "$1" ] || return 0
  mkdir -p "$(dirname "$2")"
  count_conflicts "$1" > "$2.tmp" && mv "$2.tmp" "$2"
}
# Actividad (H8): una línea JSON por pasada real en state/<id>.activity (la más nueva al final), sacada del registro
# de bisync: cuántos ficheros subieron y bajaron y, de cada fichero borrado o sobrescrito, en qué lado y con qué nombre
# quedó su copia en versiones (la ruta que «versions restore» acepta). Lo nuevo y lo copiado sin pérdida no se lista
# (Titín, 26-11). Como mucho 200 ficheros por pasada («more» cuenta el resto). Caduca como las versiones del perfil.
# Líneas de bisync 1.67 que se leen: «- PathN  Do queued copies to - PathM» y «Resync is copying files to - PathM»
# (lado de destino), «x: Copied (…)», «x: Moved (server-side) to: y» seguida de «x: Moved into backup dir» (borrado)
# o de «x: Copied» (sobrescrito).
save_activity() { # fichero, resultado, días
  af=$1; res=$2; adays=$3
  awk -v date="$(now)" -v res="$res" -v resync="$([ "$RESYNC" = 1 ] && echo true || echo false)" '
    function esc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/\t/, " ", s); return s }
    function msg(s) { sub(/^[0-9\/]+ [0-9:]+ [A-Z]+ *: /, "", s); return s }
    function flush(kind,   it) {
      if (pend == "") return
      if (n < 200) { it = sprintf("{\"what\":\"%s\",\"side\":\"%s\",\"path\":\"%s\",\"version\":\"%s\"}", kind, side, esc(pend), esc(pver)); items = items (n ? "," : "") it }
      else more++
      n++; pend = ""
    }
    / Do queued copies to +- Path2$/ || /Resync is copying files to +- Path2$/ { flush("overwritten"); side = "drive"; next }
    / Do queued copies to +- Path1$/ || /Resync is copying files to +- Path1$/ { flush("overwritten"); side = "mac"; next }
    side == "" { next }
    /: Moved \(server-side\) to: / { flush("overwritten"); m = msg($0); i = index(m, ": Moved (server-side) to: "); pend = substr(m, 1, i - 1); pver = substr(m, i + 26); next }
    /: Moved into backup dir$/ { if (pend != "") flush("deleted"); next }
    /: Copied \(/ { m = msg($0); f = substr(m, 1, index(m, ": Copied (") - 1)
      if (pend != "" && f == pend) flush("overwritten"); else flush("overwritten")
      if (side == "drive") up++; else down++; next }
    END {
      flush("overwritten")
      printf "{\"date\":\"%s\",\"result\":\"%s\",\"resync\":%s,\"up\":%d,\"down\":%d,\"items\":[%s],\"more\":%d}\n", date, res, resync, up, down, items, more
    }' "$RUN_LOG" >> "$af" 2>/dev/null || return 0
  # Caducidad por la fecha de cada línea (días 0 = nunca).
  if [ "$adays" -gt 0 ]; then
    cut=$(date -u -v-"$adays"d +%Y-%m-%d 2>/dev/null || date -u -d "-$adays days" +%Y-%m-%d)
    tmp=$(mktemp "$STATE_DIR/.activity.XXXXXX") && awk -v cut="$cut" 'substr($0, 10, 10) >= cut' "$af" > "$tmp" && mv "$tmp" "$af"
  fi
  return 0
}
save_profile() { # local remote result exit
  printf '{"local":%s,"remote":%s,"result":%s,"exit":%s,"finished":%s}\n' \
    "$(json_str "$1")" "$(json_str "$2")" "$(json_str "$3")" "$4" "$(json_str "$(now)")" \
    > "$(state_file "$1" "$2")"
  collect_profiles
}
collect_profiles() { # todos los perfiles del fichero, en su orden, con su último resultado
  : > "$TMP_PROFILES"
  while IFS='|' read -r l r d; do
    case "$l" in ''|'#'*) continue ;; esac
    f=$(state_file "$l" "$r")
    if [ -f "$f" ]; then
      cat "$f" >> "$TMP_PROFILES"
    else
      printf '{"local":%s,"remote":%s,"result":"never","exit":0,"finished":""}\n' \
        "$(json_str "$l")" "$(json_str "$r")" >> "$TMP_PROFILES"
    fi
  done < "$PROFILES"
}
notify() {
  [ "${BACKUPDRIVE_NOTIFY:-1}" = "1" ] && command -v osascript >/dev/null || return 0
  osascript -e "display notification \"$1\" with title \"BackupDrive\"" >/dev/null 2>&1 || true
}
log() { echo "$*"; echo "$*" >> "$LOG"; }

rc_() { "$BIN" --config "$CONF" "$@" </dev/null; }

# --- Discos externos (carpetas y versiones en /Volumes/<nombre>/…) ---
# Se anota el Volume UUID de cada disco en «volumes» (<nombre>|<UUID>) la primera vez que se ve montado. Al empezar cada
# pasada: si /Volumes/<nombre> no es ese disco, se busca por UUID. Si está montado con otro nombre (un renombrado sin
# querer en el Finder, 07-12), se le devuelve el suyo con «diskutil rename»: cambiar las rutas cambiaría el id de los
# perfiles y el estado de bisync, y obligaría a otra primera sincronización. Si no está, sus perfiles quedan
# «disk-missing» (no es un error: launchd lo reintenta en la siguiente pasada) y no se toca nada.
VOLUMES_DIR=${BACKUPDRIVE_VOLUMES:-/Volumes}
DISKUTIL=${BACKUPDRIVE_DISKUTIL:-diskutil}
VOLFILE="$APP_DIR/volumes"
MISSING_VOLS="|"
RENAMED_VOLS=""
vol_name() { # ruta -> nombre del disco si está en $VOLUMES_DIR/<nombre>/…
  case "$1" in "$VOLUMES_DIR"/?*) r=${1#"$VOLUMES_DIR"/}; echo "${r%%/*}" ;; esac
}
du_field() { # disco (ruta o UUID), campo de «diskutil info» -> valor
  "$DISKUTIL" info "$1" 2>/dev/null | sed -n "s/^ *$2: *//p" | head -1
}
saved_uuid() { [ -f "$VOLFILE" ] && awk -F'|' -v n="$1" '$1 == n { print $2; exit }' "$VOLFILE"; }
save_uuid() { # nombre, UUID
  t=$(mktemp "$APP_DIR/.volumes.XXXXXX")
  { [ -f "$VOLFILE" ] && awk -F'|' -v n="$1" '$1 != n' "$VOLFILE"; printf '%s|%s\n' "$1" "$2"; } > "$t"
  mv "$t" "$VOLFILE"
}
vol_missing() { case "$MISSING_VOLS" in *"|$1|"*) return 0 ;; esac; return 1; }
check_volume() { # nombre -> 0 si /Volumes/<nombre> es el disco anotado (tras devolverle el nombre si hacía falta)
  n=$1; mp="$VOLUMES_DIR/$n"; u=$(saved_uuid "$n" || true)
  if [ -z "$u" ]; then
    [ -d "$mp" ] || { log "No está el disco «$n» ($mp): ¿desconectado?"; return 1; }
    nu=$(du_field "$mp" "Volume UUID")
    [ -z "$nu" ] || { save_uuid "$n" "$nu"; log "Disco «$n»: anotado su UUID ($nu) para reconocerlo si cambia de nombre"; }
    return 0
  fi
  if [ -d "$mp" ]; then
    [ "$(du_field "$mp" "Volume UUID")" = "$u" ] && return 0
  fi
  rmp=$(du_field "$u" "Mount Point")
  if [ -z "$rmp" ]; then
    log "No está el disco «$n» (UUID $u): ¿desconectado? Se reintenta en la siguiente pasada"
    return 1
  fi
  if [ -d "$mp" ]; then
    # Una carpeta vacía que dejó un desmontaje brusco, u otro disco con el mismo nombre: no se renombra encima.
    log "El disco «$n» está montado en $rmp, pero $mp es otra cosa (otro disco o una carpeta): no sincronizo sus carpetas"
    return 1
  fi
  log "El disco «$n» se llama ahora «${rmp##*/}» ($rmp): le devuelvo su nombre"
  if "$DISKUTIL" rename "$u" "$n" >> "$LOG" 2>&1 && [ -d "$mp" ] && [ "$(du_field "$mp" "Volume UUID")" = "$u" ]; then
    RENAMED_VOLS="$RENAMED_VOLS «${rmp##*/}» → «$n»"
    return 0
  fi
  log "No se pudo devolver el nombre «$n» al disco montado en $rmp: no sincronizo sus carpetas"
  return 1
}
check_volumes() { # todos los discos de los perfiles de esta pasada y el de las versiones del Mac
  seen="|"
  { echo "$VERSIONS_ROOT"; while IFS='|' read -r l r rest; do
      case "$l" in ''|'#'*) continue ;; esac
      [ -z "$ONLY" ] || [ "$l" = "$ONLY" ] || continue
      echo "$l"
    done < "$PROFILES"; } > "$WORK/vol.paths"
  while IFS= read -r p; do
    n=$(vol_name "$p"); [ -n "$n" ] || continue
    case "$seen" in *"|$n|"*) continue ;; esac
    seen="$seen$n|"
    check_volume "$n" </dev/null || MISSING_VOLS="$MISSING_VOLS$n|"
  done < "$WORK/vol.paths"
}
cutoff_date() { # días -> AAAAMMDD de hace N días (BSD date en macOS, GNU en las pruebas)
  date -v-"$1"d +%Y%m%d 2>/dev/null || date -d "-$1 days" +%Y%m%d
}

# Caduca las versiones de $1 (carpeta o remoto) más viejas que $2 días. La fecha sale del NOMBRE
# (…-AAAAMMDD-HHMMSS[.ext], o .tar.gz: rclone conserva las extensiones compuestas), no de la fecha del fichero: rclone conserva la fecha de modificación original al
# mover a la carpeta de versiones, y un fichero viejo sobrescrito hoy no debe caducar hoy. Lo que no
# lleva fecha en el nombre no se toca. Solo borra dentro de la carpeta de versiones.
expire_versions() { # raíz de versiones, días
  [ "$2" -gt 0 ] || return 0
  cut=$(cutoff_date "$2")
  rc_ lsf -R --files-only "$1" > "$WORK/ver.all" 2>/dev/null || return 0
  awk -v cut="$cut" '
    match($0, /-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9](\.[^\/]*)?$/) {
      if (substr($0, RSTART + 1, 8) + 0 < cut + 0) print
    }' "$WORK/ver.all" > "$WORK/ver.old"
  n=$(wc -l < "$WORK/ver.old" | tr -d ' ')
  [ "$n" -gt 0 ] || return 0
  log "Versiones caducadas (más de $2 días): $n en $1"
  [ "$DRY" = 1 ] && return 0
  # En Drive se borran de verdad (no a la papelera): son nuestras versiones y la papelera ocuparía cuota.
  rc_ delete "$1" --files-from-raw "$WORK/ver.old" --rmdirs --drive-use-trash=false \
    --log-file "$RUN_LOG" --log-level INFO || return 1
  rc_ rmdirs "$1" --leave-root --log-file "$RUN_LOG" --log-level INFO 2>/dev/null || true
}

# Carpeta de versiones de Drive: al lado de la sincronizada (nunca dentro: bisync lo prohíbe).
versions_remote() {
  r=${1%/}
  case "$r" in *:|'') return 1 ;; esac
  echo "$r (versiones)"
}

# Cuántos ficheros «modified» (contenido distinto) dice bisync que cambian en un lado, en una pasada en seco ($1 = Path1|Path2).
mod_count() {
  sed -n "s/.*$1: *[0-9]* changes: *[0-9]* new, *\([0-9]*\) modified.*/\1/p" "$2" | tail -1
}

# Pasada en seco del freno ($1 = registro, resto = orden de bisync). Solo hacen falta los recuentos de cambios, que
# bisync escribe antes de «Applying changes»; después, en seco, recorre una a una las copias que haría (con Drive,
# ~1 fichero/s: 36 min con 1858 cambios en la 6,1), así que se corta ahí. Devuelve 0 si llegó a contar los cambios.
pre_dry_run() {
  plog=$1; shift
  "$BIN" "$@" --dry-run --log-file "$plog" </dev/null &
  ppid_=$!
  while kill -0 "$ppid_" 2>/dev/null; do
    if grep -q 'Applying changes' "$plog" 2>/dev/null; then
      kill -INT "$ppid_" 2>/dev/null || true
      wait "$ppid_" 2>/dev/null || true
      return 0
    fi
    sleep 1
  done
  wait "$ppid_"
}

# bisync de un perfil. Devuelve 0 bien, 1 error, 3 falta la primera sincronización, 4 frenado (borrados o modificaciones masivas).
sync_profile() { # local remote días % nº
  ldir=$1; rem=$2; days=$3; mpct=$4; mn=$5
  id=$(profile_id "$ldir" "$rem")
  init="$STATE_DIR/$id.init"
  vm="$VERSIONS_ROOT/$(basename "$ldir")-$id"
  # En otro disco, la carpeta de versiones debe existir ya: si el disco no está, mejor no sincronizar que dejar las
  # versiones en el disco del sistema sin que nadie lo sepa (o en un punto de montaje vacío de /Volumes).
  case "$VERSIONS_ROOT" in
    /?*) ;;
    *) log "La carpeta de versiones del Mac de versions-dir no es una ruta completa: «$VERSIONS_ROOT»"; return 1 ;;
  esac
  if [ "$VERSIONS_ROOT" != "$APP_DIR/versions" ] && [ ! -d "$VERSIONS_ROOT" ]; then
    log "No está la carpeta de versiones del Mac ($VERSIONS_ROOT; ¿disco desconectado?): no sincronizo $ldir"
    return 5
  fi
  case "$vm/" in "${ldir%/}/"*)
    log "La carpeta de versiones del Mac ($VERSIONS_ROOT) está dentro de $ldir: bisync no lo permite"; return 1 ;;
  esac
  vr=$(versions_remote "$rem") || { log "El remoto $rem debe llevar una carpeta (no la raíz): la carpeta de versiones va al lado"; return 1; }
  stamp=$(date +%Y%m%d-%H%M%S)

  if [ "$RESYNC" = 0 ] && [ ! -f "$init" ]; then
    log "Falta la primera sincronización de $ldir (haz antes --resync --dry-run y revisa el registro)"
    return 3
  fi

  # Mismos ajustes en todas las pasadas; la carpeta de versiones de Drive nunca está dentro de la sincronizada.
  set -- --config "$CONF" bisync "$ldir" "$rem" --workdir "$BISYNC_DIR" \
    --compare size,modtime,checksum --slow-hash-sync-only --create-empty-src-dirs \
    --resilient --recover --max-lock 2h --max-delete "$MAX_DELETE" --conflict-resolve none --conflict-suffix conflicto-mac,conflicto-drive \
    --backup-dir1 "$vm" --backup-dir2 "$vr" --suffix "-$stamp" --suffix-keep-extension \
    --drive-skip-gdocs --log-level INFO --modify-window 1s
  # --modify-window 1s: discos locales con precisión de segundo frente a los milisegundos de Drive. Sin él, la copia del
  # --resync da por iguales fechas que difieren en una fracción y la validación final de bisync las rechaza («Modtime not
  # equal in listing», out of sync): pasó en MacTrash con 3 de 697 000 ficheros.
  # Enlaces simbólicos: por defecto viajan como «.rclonelink». Con el fichero «$APP_DIR/sin-enlaces» se saltan sin aviso,
  # como FreeFileSync: mientras los dos convivan, FFS bajaría los .rclonelink como ficheros normales (H9).
  if [ -f "$APP_DIR/sin-enlaces" ]; then set -- "$@" --skip-links; else set -- "$@" --links; fi
  # Listado de Drive por lotes (ListR): en rclone 1.67 bisync solo lo usa con --fast-list (march.go), aunque su
  # documentación diga lo contrario. Sin él, una petición por carpeta: ~8 min por pasada con 1407 carpetas, horas con
  # decenas de miles (drive.md: 10600 carpetas, 22 min -> 58 s). BACKUPDRIVE_FAST_LIST=0 vuelve al listado carpeta a carpeta.
  [ "${BACKUPDRIVE_FAST_LIST:-1}" = 1 ] && set -- "$@" --fast-list
  [ -f "$FILTERS" ] && set -- "$@" --filters-file "$FILTERS"
  # Basura de macOS, de la red y de Office («~$…», bloqueos de Word/Excel) que nunca se sincroniza (como hacía FreeFileSync en MacTrash). «.smbdelete*» lo deja
  # el servidor SMB al borrar un fichero abierto desde otro equipo. BACKUPDRIVE_DEFAULT_EXCLUDES=0 lo desactiva.
  # Los repositorios de git («.git/», a cualquier profundidad) tampoco van (decisión de Titín, 30-11): miles de ficheros
  # internos que llenaban Actividad y Versiones. Al activarlo en un perfil ya sincronizado, bisync los ve «borrados» en los
  # dos lados y solo los quita de sus listados: no se borra nada, y lo que ya subió se queda en Drive. Si son más de la
  # mitad de los ficheros del perfil, el freno de borrados de bisync para esa pasada: se revisa la simulación y se fuerza una vez.
  excl=""
  if [ "${BACKUPDRIVE_DEFAULT_EXCLUDES:-1}" = 1 ]; then
    for x in .DS_Store '._*' '.smbdelete*' '~$*' '.TemporaryItems/**' '.Trashes/**' '.fseventsd/**' '.Spotlight-V100/**' \
             '.DocumentRevisions-V100/**' '.git/**'; do
      set -- "$@" --exclude "$x"; excl="$excl $x"
    done
  fi
  # Exclusiones con las que se hizo la última pasada buena: si cambian, lo que pasa a excluirse sale «borrado» de los dos
  # listados. bisync no toca esos ficheros (borrados en ambos lados = nada que hacer), pero cuentan para el freno de
  # borrados y pararían el perfil (con miles de ficheros en .git, seguro). En esa pasada se mira la simulación: si ningún
  # fichero se borra en un solo lado, no hay borrado real y se fuerza; si hay alguno, el freno actúa como siempre.
  exfile="$STATE_DIR/$id.excludes"
  exchg=0; exforce=0
  [ "$(cat "$exfile" 2>/dev/null)" = "$excl" ] || exchg=1
  # Freno de modificaciones masivas: pasada en seco antes de la real (una más por hora).
  if [ "$RESYNC" = 0 ] && [ "$DRY" = 0 ] && [ "$FORCE" = 0 ] && [ -f "$init" ]; then
    pre="$WORK/pre.log"; : > "$pre"
    # Con exclusiones nuevas, en seco con --force para que el freno de borrados no corte antes de los recuentos.
    if [ "$exchg" = 1 ]; then pre_ok=0; pre_dry_run "$pre" "$@" --force || pre_ok=$?; else pre_ok=0; pre_dry_run "$pre" "$@" || pre_ok=$?; fi
    if [ "$exchg" = 1 ] && grep -q 'Applying changes' "$pre"; then
      for side in Path1 Path2; do
        sed -n "s/.*- $side  *File was deleted  *- //p" "$pre" | sort > "$WORK/del.$side"
      done
      onesided=$(comm -3 "$WORK/del.Path1" "$WORK/del.Path2" | wc -l | tr -d ' ')
      both=$(comm -12 "$WORK/del.Path1" "$WORK/del.Path2" | wc -l | tr -d ' ')
      if [ "$onesided" = 0 ]; then
        exforce=1
        [ "$both" = 0 ] || log "Exclusiones nuevas en $ldir: $both entradas dejan de sincronizarse (no se borra nada)"
      fi
    fi
    if [ "$pre_ok" = 0 ]; then
      for side in Path1 Path2; do
        mods=$(mod_count "$side" "$pre"); mods=${mods:-0}
        [ "$mods" -gt "$mn" ] || continue
        if [ "$side" = Path1 ]; then root=$ldir; else root=$rem; fi
        total=$(rc_ lsf -R --files-only "$root" 2>/dev/null | wc -l | tr -d ' ')
        if [ "$total" -gt 0 ] && [ $((mods * 100 / total)) -gt "$mpct" ]; then
          log "Modificaciones masivas en $side: $mods de $total ficheros cambian de contenido (umbral $mpct % y $mn)"
          cat "$pre" >> "$RUN_LOG"
          return 4
        fi
      done
    fi
  fi
  [ "$exforce" = 1 ] && set -- "$@" --force
  set -- "$@" --log-file "$RUN_LOG"
  # En simulación se pasa --force: no cambia nada y así el freno de borrados de bisync no corta el plan que se quiere ver.
  [ "$DRY" = 1 ] && set -- "$@" --dry-run --force
  [ "$FORCE" = 1 ] && set -- "$@" --force
  if [ "$RESYNC" = 1 ]; then
    # La carpeta de Drive puede no existir aún (perfil nuevo): bisync no la crea y la simulación fallaría con
    # «directory not found». Se crea vacía, también en simulación (es lo único que se toca).
    if ! rc_ lsf --max-depth 1 "$rem" >/dev/null 2>&1; then
      rc_ mkdir "$rem" && log "Creada la carpeta $rem (vacía) para la primera sincronización" \
        || { log "No se pudo crear la carpeta $rem"; return 1; }
    fi
    # Solo copia. Sin historia no se puede decidir de otra forma; el perdedor queda en versiones.
    set -- "$@" --resync --resync-mode "$RESYNC_MODE"
  fi
  : > "$RUN_LOG"
  # </dev/null: que rclone no consuma las líneas restantes del fichero de perfiles.
  prc=0; "$BIN" "$@" </dev/null || prc=$?
  if [ "$prc" -ne 0 ] && [ "$RESYNC" = 0 ] && [ "$DRY" = 0 ] && [ -f "$init" ] \
     && grep -qiE 'cannot find prior Path1 or Path2 listings|must run --resync' "$RUN_LOG"; then
    # Estado perdido o corrupto con el perfil ya iniciado: una pasada que solo copia y no borra nada.
    log "Se perdió el estado de bisync de $ldir: pasada de recuperación (solo copia, nada se borra)"
    cat "$RUN_LOG" >> "$LOG"
    set -- "$@" --resync --resync-mode newer
    : > "$RUN_LOG"
    prc=0; "$BIN" "$@" </dev/null || prc=$?
  fi
  if [ "$prc" -ne 0 ]; then
    grep -qiE 'too many deletes|max-delete|exceeds' "$RUN_LOG" && return 4
    return "$prc"
  fi
  [ "$DRY" = 1 ] && return 0
  [ "$RESYNC" = 0 ] || : > "$init"
  printf '%s' "$excl" > "$exfile"

  expire_versions "$vm" "$days" || return 1
  expire_versions "$vr" "$days" || return 1
  return 0
}

collect_profiles
prev_result=$(sed -n 's/.*"finished":"[^"]*","result":"\([a-z-]*\)".*/\1/p' "$STATUS" 2>/dev/null | head -1 || true)
write_status running running ""
trap 'write_status idle interrupted "$(now)"; exit 130' INT TERM

check_volumes
[ -z "$RENAMED_VOLS" ] || notify "Un disco había cambiado de nombre y se lo he devuelto:$RENAMED_VOLS"

status=0
failed=""
needs_resync=""
blocked=""
dmissing=""
matched=0
while IFS='|' read -r local_dir remote days mod_pct mod_n; do
  case "$local_dir" in ''|'#'*) continue ;; esac
  [ -z "$ONLY" ] || [ "$local_dir" = "$ONLY" ] || continue
  matched=1
  case "$days" in ''|*[!0-9]*) days=$DEFAULT_DAYS ;; esac
  case "$mod_pct" in ''|*[!0-9]*) mod_pct=$DEFAULT_MOD_PCT ;; esac
  case "$mod_n" in ''|*[!0-9]*) mod_n=$DEFAULT_MOD_N ;; esac
  if [ -z "$remote" ]; then
    echo "Perfil incompleto: $local_dir" >&2; status=1; failed="$failed $local_dir"
    save_profile "$local_dir" "" skipped 2; write_status running running ""; continue
  fi
  vn=$(vol_name "$local_dir"); vv=$(vol_name "$VERSIONS_ROOT")
  if { [ -n "$vn" ] && vol_missing "$vn"; } || { [ -n "$vv" ] && vol_missing "$vv"; }; then
    status=1; dmissing="$dmissing $local_dir"
    save_profile "$local_dir" "$remote" disk-missing 5; write_status running running ""; continue
  fi
  if [ ! -d "$local_dir" ]; then
    echo "No existe $local_dir" >&2; status=1; failed="$failed $local_dir"
    save_profile "$local_dir" "$remote" skipped 2; write_status running running ""; continue
  fi

  log "== $(date '+%Y-%m-%d %H:%M:%S') $local_dir <-> $remote (versiones $days días)$([ "$DRY" = 1 ] && echo ', SIMULACIÓN')"
  : > "$RUN_LOG"
  rc=0; sync_profile "$local_dir" "$remote" "$days" "$mod_pct" "$mod_n" || rc=$?
  cat "$RUN_LOG" >> "$LOG"
  # Plan de la simulación, para «Ver qué cambia» (backupdrive-ctl.sh plan). También cuando una pasada real se frena:
  # bisync ya ha listado lo que cambia antes de detenerse, y un plan viejo enseñaría otra cosa.
  if [ "$DRY" = 1 ] || [ "$rc" = 4 ]; then
    # Si la simulación falló (no por el freno), la cabecera lo dice: «plan» no debe enseñar una lista vacía.
    perr=""; case "$rc" in 0|4) ;; *) perr=" error=$rc" ;; esac
    { [ "$RESYNC" = 1 ] && echo "BACKUPDRIVE-PLAN resync$perr" || echo "BACKUPDRIVE-PLAN$perr"; cat "$RUN_LOG"; } \
      > "$STATE_DIR/$(profile_id "$local_dir" "$remote").plan.log"
  fi
  # Recuento de conflictos para la app: si no lo hay, si esta pasada creó alguno o una vez al día (por si se resolvieron
  # a mano en el Finder). Antes de save_profile, que avisa a la app.
  if [ "$DRY" = 0 ]; then
    cf="$STATE_DIR/$(profile_id "$local_dir" "$remote").conflicts"
    if [ ! -f "$cf" ] || grep -q 'New or changed in both paths' "$RUN_LOG" || [ -n "$(find "$cf" -mmin +1440 2>/dev/null)" ]; then
      save_conflicts "$local_dir" "$cf"
    fi
  fi
  if [ "$DRY" = 0 ] && [ "$rc" != 3 ] && [ "$rc" != 5 ]; then
    case "$rc" in 0) ares=ok ;; 4) ares=blocked ;; *) ares=error ;; esac
    save_activity "$STATE_DIR/$(profile_id "$local_dir" "$remote").activity" "$ares" "$days"
  fi
  case "$rc" in
    0) save_profile "$local_dir" "$remote" ok 0 ;;
    3) status=1; needs_resync="$needs_resync $local_dir"
       save_profile "$local_dir" "$remote" needs-resync 3 ;;
    4) status=1; blocked="$blocked $local_dir"
       log "FRENADO: la pasada borraría más del $MAX_DELETE % de los ficheros, o cambiaría el contenido de muchos (¿cifrado?), en $local_dir; no se ha tocado nada. Si es lo que quieres: backupdrive-sync.sh --profile \"$local_dir\" --dry-run y luego --force"
       save_profile "$local_dir" "$remote" blocked 4 ;;
    5) status=1; dmissing="$dmissing $local_dir"
       save_profile "$local_dir" "$remote" disk-missing 5 ;;
    *) status=1; failed="$failed $local_dir"
       save_profile "$local_dir" "$remote" error "$rc" ;;
  esac
  write_status running running ""
done < "$PROFILES"

if [ -n "$ONLY" ] && [ "$matched" = 0 ]; then
  echo "No hay ningún perfil con la carpeta $ONLY" >&2
  write_status idle error "$(now)"
  exit 2
fi

if [ "$status" -eq 0 ]; then
  write_status idle ok "$(now)"
elif [ -z "$failed$blocked$needs_resync" ]; then
  # Solo faltaba el disco: no es un error. Se avisa una vez (no en cada pasada mientras siga desconectado).
  write_status idle disk-missing "$(now)"
  [ "$prev_result" = disk-missing ] || notify "Disco desconectado: no se ha sincronizado$dmissing. Se reintentará solo al conectarlo."
else
  write_status idle error "$(now)"
  [ -z "$failed" ] || notify "Fallo al sincronizar:$failed. Ver $LOG"
  [ -z "$blocked" ] || notify "Frenado por seguridad (borrados o cambios masivos):$blocked. No se ha tocado nada."
  [ -z "$needs_resync" ] || notify "Falta la primera sincronización de:$needs_resync (menú de BackupDrive)"
  [ -z "$dmissing" ] || [ "$prev_result" = disk-missing ] || notify "Disco desconectado: no se ha sincronizado$dmissing."
fi
exit $status
