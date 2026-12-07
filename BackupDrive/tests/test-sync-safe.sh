#!/bin/sh
# Pruebas de backupdrive-sync.sh (bisync 1.67 configurado para «nunca perder nada») con un remoto local de rclone
# (dos carpetas), sin Drive. Uso: BACKUPDRIVE_BIN=/ruta/a/rclone tests/test-sync-safe.sh   (en CI, el rclone de Linux)
# Cubre: primera sincronización, borrado deliberado en cada lado (borrado blando), editar en un lado, editar en los
# dos, el caso de la 5,1 (fichero viejo con fecha nueva), carpeta vacía/desmontada, freno de borrados, estado
# perdido y caducidad de versiones.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
SYNC="$HERE/../scripts/backupdrive-sync.sh"
BACKUPDRIVE_BIN=${BACKUPDRIVE_BIN:?define BACKUPDRIVE_BIN con el binario de rclone}
export BACKUPDRIVE_BIN

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
MAC="$T/mac"; DRIVE="$T/drive"; VD="$T/drive (versiones)"; VM_ROOT="$T/app/versions"
export BACKUPDRIVE_DIR="$T/app" BACKUPDRIVE_LOG_DIR="$T/logs" BACKUPDRIVE_NOTIFY=0 HOME="$T/home"
mkdir -p "$MAC" "$DRIVE" "$BACKUPDRIVE_DIR" "$HOME"
printf '[fake]\ntype = local\n' > "$BACKUPDRIVE_DIR/backupdrive.conf"
printf '%s\n' "$MAC|fake:$DRIVE|90|20|5" > "$BACKUPDRIVE_DIR/profiles"
printf -- '- .DS_Store\n' > "$BACKUPDRIVE_DIR/filters.txt"

n=0; fails=0
ok()   { n=$((n + 1)); echo "ok   $n $*"; }
fail() { n=$((n + 1)); fails=$((fails + 1)); echo "FAIL $n $*"; }
has()  { [ -e "$1" ] && ok "existe $2" || fail "falta $2"; }
hasnt(){ [ ! -e "$1" ] && ok "no existe $2" || fail "sobra $2"; }
content() { [ "$(cat "$1" 2>/dev/null)" = "$2" ] && ok "$3" || fail "$3 (hay: $(cat "$1" 2>/dev/null))"; }
count() { find "$1" -type f 2>/dev/null | wc -l | tr -d ' '; }
run() { sleep 1; sh "$SYNC" "$@" >"$T/out" 2>&1 || true; }
result() { sed -n 's/.*"result":"\([a-z-]*\)","exit".*/\1/p' "$BACKUPDRIVE_DIR/status.json" | head -1; }
# versión guardada: carpeta, subruta sin extensión, extensión
version_of() { for f in "$1"/"$2"-[0-9]*"$3"; do [ -f "$f" ] && cat "$f" && return; done; }
vm() { ls -d "$VM_ROOT"/*/ 2>/dev/null | head -1; }

# --- 1. Sin primera sincronización no se toca nada ---
i=1; while [ $i -le 30 ]; do echo "f$i" > "$MAC/f$i.txt"; i=$((i + 1)); done
echo base > "$MAC/doc.docx"; echo junk > "$MAC/.DS_Store"; echo d > "$DRIVE/d.txt"
touch -d 2026-01-01 "$MAC"/* "$DRIVE/d.txt"
run
hasnt "$DRIVE/f1.txt" "f1.txt en Drive antes de la primera sincronización"
[ "$(result)" = needs-resync ] && ok "perfil en needs-resync" || fail "perfil en needs-resync ($(result))"

# --- 2. Primera sincronización: simulación y real ---
run --resync --dry-run
hasnt "$DRIVE/f1.txt" "f1.txt tras la simulación"
run
hasnt "$DRIVE/f1.txt" "la simulación no marca el perfil como iniciado"
run --resync
has "$DRIVE/f1.txt" "f1.txt subido"; has "$MAC/d.txt" "d.txt bajado"; hasnt "$DRIVE/.DS_Store" ".DS_Store filtrado"
[ "$(result)" = ok ] && ok "resultado ok" || fail "resultado ok ($(result))"
hasnt "$DRIVE/doc.docx (versiones)" "sin carpeta de versiones dentro de Drive"
run
[ "$(result)" = ok ] && ok "segunda pasada sin cambios: ok" || fail "segunda pasada ($(result))"
[ "$(count "$VD")" = 0 ] && [ "$(count "$VM_ROOT")" = 0 ] && ok "sin cambios no se crean versiones" || fail "se crearon versiones sin cambios"

# --- 3. Borrado deliberado: borrado blando en el otro lado, y no vuelve ---
rm "$MAC/f1.txt"; rm "$DRIVE/f2.txt"
run; run
hasnt "$DRIVE/f1.txt" "f1.txt borrado en el Mac se quita de Drive"
[ "$(version_of "$VD" f1 .txt)" = f1 ] && ok "copia de Drive de f1.txt en versiones (borrado blando)" || fail "copia de f1.txt en versiones de Drive"
hasnt "$MAC/f1.txt" "f1.txt no vuelve al Mac"
hasnt "$MAC/f2.txt" "f2.txt borrado en Drive se quita del Mac"
[ "$(version_of "$(vm)" f2 .txt)" = f2 ] && ok "copia del Mac de f2.txt en versiones (borrado blando)" || fail "copia de f2.txt en versiones del Mac"
hasnt "$DRIVE/f2.txt" "f2.txt no vuelve a Drive"

# --- 4. Editar en un lado: se copia y la versión anterior se guarda ---
echo c-mac > "$MAC/doc.docx"; touch -d 2026-04-01 "$MAC/doc.docx"
run
content "$DRIVE/doc.docx" c-mac "edición del Mac sube a Drive"
[ "$(version_of "$VD" doc .docx)" = base ] && ok "versión anterior en Drive conserva la extensión" || fail "versión anterior en Drive"
echo f3-drive > "$DRIVE/f3.txt"; touch -d 2026-05-01 "$DRIVE/f3.txt"
run
content "$MAC/f3.txt" f3-drive "edición de Drive baja al Mac"
[ "$(version_of "$(vm)" f3 .txt)" = f3 ] && ok "versión anterior en el Mac" || fail "versión anterior en el Mac"

# --- 5. Editar en los dos lados: se conservan los dos, en los dos lados ---
echo x-mac > "$MAC/f4.txt"; touch -d 2026-06-01 "$MAC/f4.txt"
echo x-drive > "$DRIVE/f4.txt"; touch -d 2026-06-02 "$DRIVE/f4.txt"
run
all_mac=$(cat "$MAC"/f4* | sort | tr '\n' ' '); all_drive=$(cat "$DRIVE"/f4* | sort | tr '\n' ' ')
[ "$all_mac" = "x-drive x-mac " ] && ok "conflicto: el Mac conserva las dos versiones" || fail "conflicto en el Mac ($all_mac)"
[ "$all_drive" = "x-drive x-mac " ] && ok "conflicto: Drive conserva las dos versiones" || fail "conflicto en Drive ($all_drive)"

# --- 6. Caso de la 5,1: copia vieja con fecha nueva ---
# a) el Mac cambió también (la fecha de Drive es posterior pero no manda): conflicto, se conservan los dos
echo good-mac > "$MAC/f5.txt"; touch -d 2026-07-01 "$MAC/f5.txt"
echo old-stale > "$DRIVE/f5.txt"; touch -d 2030-01-01 "$DRIVE/f5.txt"
run
all=$(cat "$MAC"/f5* | sort | tr '\n' ' ')
[ "$all" = "good-mac old-stale " ] && ok "5,1 con cambio en los dos: ninguno se pierde, no gana la fecha" || fail "5,1 conflicto ($all)"
# b) el Mac no cambió: la de Drive baja, pero la buena del Mac queda en versiones (recuperable)
echo stale > "$DRIVE/f6.txt"; touch -d 2030-01-01 "$DRIVE/f6.txt"
run
content "$MAC/f6.txt" stale "5,1 sin cambio en el Mac: baja la de Drive"
[ "$(version_of "$(vm)" f6 .txt)" = f6 ] && ok "5,1: la versión buena del Mac queda recuperable" || fail "5,1: versión del Mac"

# --- 7. Carpeta vacía o desmontada: no se toca nada ---
before=$(count "$DRIVE")
mv "$MAC" "$T/mac-off"; mkdir "$MAC"
run
[ "$(count "$DRIVE")" = "$before" ] && ok "Mac vacío: Drive intacto" || fail "Mac vacío: Drive cambió ($before -> $(count "$DRIVE"))"
[ "$(result)" != ok ] && ok "Mac vacío: la pasada falla" || fail "Mac vacío: la pasada no falló"
rmdir "$MAC"; mv "$T/mac-off" "$MAC"
run
[ "$(result)" = ok ] && ok "al volver la carpeta, se reanuda" || fail "al volver la carpeta ($(result))"

# --- 8. Freno de borrados masivos ---
before=$(count "$DRIVE")
i=10; while [ $i -le 17 ]; do rm "$MAC/f$i.txt"; i=$((i + 1)); done
run
[ "$(result)" = blocked ] && ok "freno: resultado blocked" || fail "freno ($(result))"
[ "$(count "$DRIVE")" = "$before" ] && ok "freno: Drive intacto" || fail "freno: Drive cambió"
run --dry-run
[ "$(result)" = ok ] && ok "--dry-run enseña el plan sin que lo corte el freno" || fail "--dry-run con borrados masivos ($(result))"
[ "$(count "$DRIVE")" = "$before" ] && ok "--dry-run no cambia Drive" || fail "--dry-run cambió Drive"
run --force
[ "$(result)" = ok ] && ok "con --force sigue" || fail "con --force ($(result))"
hasnt "$DRIVE/f10.txt" "con --force el borrado llega a Drive"
[ "$(version_of "$VD" f10 .txt)" = f10 ] && ok "y su copia queda en versiones" || fail "copia de f10.txt en versiones"

# --- 9. Estado perdido: la pasada siguiente solo copia, nunca borra ---
find "$BACKUPDRIVE_DIR/bisync" -type f -delete
rm "$MAC/f20.txt"; echo nuevo > "$MAC/nuevo.txt"; echo r > "$DRIVE/solo-drive.txt"
before=$(count "$DRIVE")
run
[ "$(result)" = ok ] && ok "estado perdido: se recupera solo" || fail "estado perdido ($(result))"
has "$DRIVE/nuevo.txt" "estado perdido: lo nuevo del Mac sube"; has "$MAC/solo-drive.txt" "estado perdido: lo nuevo de Drive baja"
has "$DRIVE/f20.txt" "estado perdido: f20.txt (borrado en el Mac) NO se borra en Drive"
[ "$(count "$DRIVE")" -ge "$before" ] && ok "estado perdido: Drive no pierde ficheros" || fail "estado perdido: Drive perdió ficheros"

# --- 9b. Modificaciones masivas (cifrado): el 50 % de un lado cambia de contenido ---
run
k=0
for f in "$MAC"/*.txt; do
  [ $((k % 2)) -eq 0 ] && echo "CIFRADO-$k" > "$f"
  k=$((k + 1))
done
run
[ "$(result)" = blocked ] && ok "cifrado del 50 %: resultado blocked" || fail "cifrado del 50 % ($(result))"
grep -rl CIFRADO "$DRIVE" >/dev/null 2>&1 && fail "cifrado: Drive recibió ficheros cifrados" || ok "cifrado: Drive intacto"
grep -rl CIFRADO "$VD" >/dev/null 2>&1 && fail "cifrado: se movieron versiones" || ok "cifrado: ninguna versión movida"
run --profile "$MAC" --force
[ "$(result)" = ok ] && ok "con --force sigue" || fail "cifrado con --force ($(result))"
grep -rl CIFRADO "$DRIVE" >/dev/null 2>&1 && ok "con --force sube" || fail "con --force no sube"
# el contenido bueno quedó en versiones de Drive
good=$(grep -rL CIFRADO "$VD" 2>/dev/null | grep -c 'f[0-9]*-[0-9]' || true)
[ "$good" -ge 1 ] && ok "los originales quedan en versiones" || fail "originales en versiones"

# --- 10. Caducidad: por la fecha del nombre, y solo dentro de las versiones ---
MV=$(vm); mkdir -p "$VD/dir"
touch -d 2020-01-01 "$VD/dir/viejo-20200101-000000.txt" "$MV/viejo-20200101-000000.txt" "$VD/dir/copia-20200101-000000.tar.gz"
recent=$(date +%Y%m%d)
echo r > "$VD/dir/reciente-$recent-000000.txt"; touch -d 2020-01-01 "$VD/dir/reciente-$recent-000000.txt"
echo s > "$VD/sin-fecha.txt"
echo k > "$DRIVE/viejo-20200101-000000.txt"
run
hasnt "$VD/dir/viejo-20200101-000000.txt" "versión vieja caducada en Drive"
hasnt "$MV/viejo-20200101-000000.txt" "versión vieja caducada en el Mac"
hasnt "$VD/dir/copia-20200101-000000.tar.gz" "versión vieja con extensión compuesta (.tar.gz) caducada"
has "$VD/dir/reciente-$recent-000000.txt" "versión reciente (con fichero antiguo) se conserva"
has "$VD/sin-fecha.txt" "fichero sin fecha en el nombre no se toca"
[ "$(result)" = ok ] || fail "tras caducar ($(result))"
# el fichero normal con nombre parecido viaja al Mac como cualquier otro y no se borra
has "$DRIVE/viejo-20200101-000000.txt" "fichero normal con nombre parecido no se toca"

# --- 11. Enlaces simbólicos: se guardan como enlaces (.rclonelink en Drive), no se pierden en silencio ---
ln -s f5.txt "$MAC/enlace-f5"
run
[ -L "$DRIVE/enlace-f5" ] && [ "$(readlink "$DRIVE/enlace-f5")" = f5.txt ] && ok "el enlace simbólico llega como enlace" \
  || fail "el enlace simbólico no llega ($(ls -la "$DRIVE" | grep enlace))"
[ "$(result)" = ok ] && ok "con un enlace simbólico, resultado ok" || fail "con un enlace simbólico ($(result))"

# --- 12. Perfil nuevo con la carpeta de Drive aún sin crear: la simulación funciona y la crea vacía ---
MAC2="$T/mac2"; DRIVE2="$T/drive2-nueva"; mkdir -p "$MAC2"; echo n > "$MAC2/n.txt"
printf '%s\n' "$MAC2|fake:$DRIVE2|90|20|5" >> "$BACKUPDRIVE_DIR/profiles"
run --profile "$MAC2" --resync --dry-run
grep -q "Bisync critical error" "$T/out" && fail "la simulación falla sin la carpeta de Drive" || ok "simulación sin la carpeta de Drive"
[ -d "$DRIVE2" ] && [ "$(count "$DRIVE2")" = 0 ] && ok "la carpeta de Drive se crea vacía" || fail "carpeta de Drive tras la simulación"
run --profile "$MAC2" --resync
has "$DRIVE2/n.txt" "primera sincronización en una carpeta de Drive nueva"

# --- 13. Con «sin-enlaces» los enlaces simbólicos se saltan sin aviso (convivencia con FreeFileSync) ---
MAC3="$T/mac3"; DRIVE3="$T/drive3"; mkdir -p "$MAC3"; echo e > "$MAC3/e.txt"; ln -s e.txt "$MAC3/enlace-e"
printf '%s\n' "$MAC3|fake:$DRIVE3|90|20|5" >> "$BACKUPDRIVE_DIR/profiles"
touch "$BACKUPDRIVE_DIR/sin-enlaces"
run --profile "$MAC3" --resync
has "$DRIVE3/e.txt" "con sin-enlaces, los ficheros normales suben"
[ ! -e "$DRIVE3/enlace-e" ] && [ ! -L "$DRIVE3/enlace-e" ] && ok "con sin-enlaces, el enlace no sube" || fail "con sin-enlaces, el enlace sube"
run --profile "$MAC3"
[ "$(result)" = ok ] && ok "con sin-enlaces, la pasada siguiente: ok" || fail "con sin-enlaces, pasada siguiente ($(result))"
[ -L "$MAC3/enlace-e" ] && ok "con sin-enlaces, el enlace sigue en el Mac" || fail "con sin-enlaces, el enlace desaparece del Mac"
rm -f "$BACKUPDRIVE_DIR/sin-enlaces"

# --- 14. Basura de macOS y de SMB excluida por defecto, también en un perfil que ya la había subido ---
MAC4="$T/mac4"; DRIVE4="$T/drive4"; mkdir -p "$MAC4"
i=1; while [ $i -le 20 ]; do echo "g$i" > "$MAC4/g$i.txt"; i=$((i + 1)); done
echo ds > "$MAC4/.DS_Store"; echo rf > "$MAC4/._g1.txt"
mkdir -p "$MAC4/proyecto/.git/objects"; echo ref > "$MAC4/proyecto/.git/HEAD"; echo o1 > "$MAC4/proyecto/.git/objects/o1"
printf '%s\n' "$MAC4|fake:$DRIVE4|90|20|5" >> "$BACKUPDRIVE_DIR/profiles"
# En un subshell: con /bin/sh de macOS (bash POSIX), «VAR=x función» deja VAR puesta después de la llamada.
(BACKUPDRIVE_DEFAULT_EXCLUDES=0; export BACKUPDRIVE_DEFAULT_EXCLUDES; run --profile "$MAC4" --resync)
has "$DRIVE4/._g1.txt" "sin exclusiones por defecto, ._g1.txt sube (preparación)"
has "$DRIVE4/proyecto/.git/HEAD" "sin exclusiones por defecto, .git sube (preparación)"
echo sd > "$MAC4/.smbdeleteAAA1"; echo lk > "$MAC4/~\$g2.docx"; echo o2 > "$MAC4/proyecto/.git/objects/o2"
run --profile "$MAC4"
[ "$(result)" = ok ] && ok "al activar las exclusiones, pasada ok" || fail "al activar las exclusiones ($(result))"
has "$MAC4/._g1.txt" "al activar las exclusiones, ._g1.txt sigue en el Mac"
has "$DRIVE4/._g1.txt" "al activar las exclusiones, ._g1.txt sigue en Drive (no se borra)"
hasnt "$DRIVE4/.smbdeleteAAA1" ".smbdelete no sube"
has "$MAC4/.smbdeleteAAA1" ".smbdelete sigue en el Mac"
hasnt "$DRIVE4/~\$g2.docx" "el bloqueo de Word (~\$…) no sube"
hasnt "$DRIVE4/proyecto/.git/objects/o2" "un fichero nuevo de .git no sube"
has "$DRIVE4/proyecto/.git/HEAD" "el .git que ya había subido sigue en Drive (no se borra)"
has "$MAC4/proyecto/.git/objects/o1" "el .git sigue entero en el Mac"
run --profile "$MAC4"
[ "$(result)" = ok ] && ok "con .git excluido, la pasada siguiente: ok" || fail "con .git excluido, pasada siguiente ($(result))"
# Exclusiones cambiadas y además borrados reales en el Mac: el freno de borrados sigue actuando.
rm -f "$BACKUPDRIVE_DIR"/state/*.excludes; mkdir -p "$T/aparte"; mv "$MAC4"/g1[0-9].txt "$T/aparte/"
run --profile "$MAC4"
[ "$(result)" = blocked ] && ok "exclusiones cambiadas con borrados reales: frenado" || fail "exclusiones cambiadas con borrados reales ($(result))"
has "$DRIVE4/g15.txt" "frenado: Drive no pierde nada"
mv "$T/aparte"/g1[0-9].txt "$MAC4/"
run --profile "$MAC4"
[ "$(result)" = ok ] && ok "tras devolver los ficheros, pasada ok" || fail "tras devolver los ficheros ($(result))"

# --- 15. Primera sincronización «path1»: gana el Mac y sus fechas pasan a Drive; lo de Drive queda en versiones ---
MAC5="$T/mac5"; DRIVE5="$T/drive5"; mkdir -p "$MAC5/sub" "$DRIVE5/sub"
i=1; while [ $i -le 20 ]; do echo "h$i" > "$MAC5/sub/h$i.txt"; echo "h$i" > "$DRIVE5/sub/h$i.txt"; i=$((i + 1)); done
echo solo-drive > "$DRIVE5/sub/d.txt"
touch -t 202001011200 "$MAC5"/sub/*.txt; touch -t 202501011200 "$DRIVE5"/sub/*.txt
echo nuevo > "$MAC5/sub/h1.txt"; touch -t 202003011200 "$MAC5/sub/h1.txt"
printf '%s\n' "$MAC5|fake:$DRIVE5|90|20|5" >> "$BACKUPDRIVE_DIR/profiles"
yr() { date -r "$1" +%Y 2>/dev/null || stat -f %Sm -t %Y "$1"; }
(BACKUPDRIVE_RESYNC_MODE=path1; export BACKUPDRIVE_RESYNC_MODE; run --profile "$MAC5" --resync)
[ "$(result)" = ok ] && ok "resync path1: ok" || fail "resync path1 ($(result))"
[ "$(yr "$MAC5/sub/h2.txt")" = 2020 ] && ok "resync path1: la fecha del Mac se conserva" || fail "resync path1: la fecha del Mac cambia"
[ "$(yr "$DRIVE5/sub/h2.txt")" = 2020 ] && ok "resync path1: Drive toma la fecha del Mac" || fail "resync path1: Drive no toma la fecha del Mac"
content "$DRIVE5/sub/h1.txt" nuevo "resync path1: contenido distinto, gana el Mac aunque Drive sea más reciente"
[ "$(version_of "$T/drive5 (versiones)/sub" h1 .txt)" = h1 ] && ok "resync path1: lo de Drive queda en versiones" \
  || fail "resync path1: lo de Drive no está en versiones"
content "$MAC5/sub/d.txt" solo-drive "resync path1: lo que solo está en Drive baja"
run --profile "$MAC5"
[ "$(result)" = ok ] && ok "tras el resync path1, pasada normal ok" || fail "tras el resync path1, pasada normal ($(result))"

# --- 16. Disco externo: renombrado sin querer (se le devuelve el nombre) y desconectado (disk-missing, no error) ---
# /Volumes falso y un diskutil falso: cada disco montado es una carpeta con su UUID en .uuid.
VOLS="$T/Volumes"; mkdir -p "$VOLS/USB" "$T/bin"
cat > "$T/bin/diskutil" <<'EOF'
#!/bin/sh
V=$BACKUPDRIVE_VOLUMES
case "$1" in
  info)
    case "$2" in
      "$V"/?*) r=${2#"$V"/}; mp="$V/${r%%/*}"
               if [ -f "$mp/.uuid" ]; then printf '   Volume UUID:  %s\n   Mount Point:  %s\n' "$(cat "$mp/.uuid")" "$mp"
               else printf '   Volume UUID:  ARRANQUE\n   Mount Point:  /\n'; fi ;;
      /*) printf '   Volume UUID:  ARRANQUE\n   Mount Point:  /\n' ;;
      *) for u in "$V"/*/.uuid; do
           [ -f "$u" ] && [ "$(cat "$u")" = "$2" ] && { printf '   Volume UUID:  %s\n   Mount Point:  %s\n' "$2" "${u%/.uuid}"; exit 0; }
         done
         echo "Could not find disk: $2" >&2; exit 1 ;;
    esac ;;
  rename)
    for u in "$V"/*/.uuid; do
      [ -f "$u" ] && [ "$(cat "$u")" = "$2" ] && { mv "${u%/.uuid}" "$V/$3"; exit 0; }
    done
    exit 1 ;;
esac
EOF
chmod +x "$T/bin/diskutil"
export BACKUPDRIVE_VOLUMES="$VOLS" BACKUPDRIVE_DISKUTIL="$T/bin/diskutil"
echo UUID-USB-1 > "$VOLS/USB/.uuid"
MAC6="$VOLS/USB/mac6"; DRIVE6="$T/drive6"; mkdir -p "$MAC6"
i=1; while [ $i -le 20 ]; do echo "k$i" > "$MAC6/k$i.txt"; i=$((i + 1)); done
printf '%s\n' "$MAC6|fake:$DRIVE6|90|20|5" >> "$BACKUPDRIVE_DIR/profiles"
gresult() { sed -n 's/.*"finished":"[^"]*","result":"\([a-z-]*\)".*/\1/p' "$BACKUPDRIVE_DIR/status.json"; }
presult() { tr '{' '\n' < "$BACKUPDRIVE_DIR/status.json" | grep -F "\"local\":\"$1\"" | sed -n 's/.*"result":"\([a-z-]*\)".*/\1/p'; }
run --profile "$MAC6" --resync
[ "$(presult "$MAC6")" = ok ] && ok "disco externo: primera sincronización ok" || fail "disco externo: primera sincronización ($(presult "$MAC6"))"
grep -qx 'USB|UUID-USB-1' "$BACKUPDRIVE_DIR/volumes" && ok "disco externo: UUID anotado" || fail "disco externo: UUID sin anotar"
# Renombrado en el Finder: /Volumes/USB pasa a /Volumes/U
mv "$VOLS/USB" "$VOLS/U"; echo nuevo > "$VOLS/U/mac6/k21.txt"
run --profile "$MAC6"
[ "$(presult "$MAC6")" = ok ] && ok "renombrado: la pasada sale ok" || fail "renombrado: pasada ($(presult "$MAC6"))"
[ -d "$VOLS/USB" ] && [ ! -e "$VOLS/U" ] && ok "renombrado: el disco recupera su nombre" || fail "renombrado: el disco no recupera su nombre"
content "$DRIVE6/k21.txt" nuevo "renombrado: lo nuevo sube a Drive"
grep -q 'le devuelvo su nombre' "$BACKUPDRIVE_LOG_DIR/backupdrive.log" && ok "renombrado: queda en el registro" || fail "renombrado: no está en el registro"
# Desconectado
mv "$VOLS/USB" "$T/usb-fuera"
run --profile "$MAC6"
[ "$(presult "$MAC6")" = disk-missing ] && ok "desconectado: perfil disk-missing" || fail "desconectado: perfil ($(presult "$MAC6"))"
[ "$(gresult)" = disk-missing ] && ok "desconectado: resultado general disk-missing (no error)" || fail "desconectado: resultado general ($(gresult))"
[ "$(count "$DRIVE6")" = 21 ] && ok "desconectado: Drive no pierde nada" || fail "desconectado: Drive tiene $(count "$DRIVE6") ficheros"
[ ! -e "$VOLS/USB" ] && ok "desconectado: no se crea /Volumes/USB" || fail "desconectado: se ha creado /Volumes/USB"
# Carpeta vacía con el nombre del disco (desmontaje brusco) y el disco montado como «USB 1»: no se toca nada
mkdir "$VOLS/USB"; mv "$T/usb-fuera" "$VOLS/USB 1"
run --profile "$MAC6"
[ "$(presult "$MAC6")" = disk-missing ] && ok "carpeta impostora: disk-missing" || fail "carpeta impostora ($(presult "$MAC6"))"
[ -d "$VOLS/USB 1/mac6" ] && [ "$(count "$DRIVE6")" = 21 ] && ok "carpeta impostora: no renombra ni borra" || fail "carpeta impostora: ha tocado algo"
rmdir "$VOLS/USB"
run --profile "$MAC6"
[ "$(presult "$MAC6")" = ok ] && [ -d "$VOLS/USB/mac6" ] && ok "sin la carpeta impostora, recupera el nombre y sincroniza" \
  || fail "sin la carpeta impostora ($(presult "$MAC6"))"
unset BACKUPDRIVE_VOLUMES BACKUPDRIVE_DISKUTIL

[ -n "${KEEP_LOG:-}" ] && cp "$BACKUPDRIVE_LOG_DIR/backupdrive.log" "$KEEP_LOG"
echo "$((n - fails))/$n correctas"
[ "$fails" -eq 0 ]
