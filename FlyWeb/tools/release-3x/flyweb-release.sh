#!/usr/bin/env bash
# F1 de FlyWeb/docs/plataformas.md: guion único de la Release de la 3.x (Mac y Linux). Borrador de D8-LINUX (22-11-2026),
# estrenado en Linux con la 3.2.2 (F1, 24-11-2026). Parte de FlyWeb/tools/release-f1.sh (2.7.0) y de brave-core de la 3.2.1.
#
# Uso: flyweb-release.sh <manifiesto> comprobar|parches|gn|compilar|revisar|todo|entregar|empaquetar
#   comprobar  solo lee: commits y árboles, estado de brave-core, perfil PGO, RAM, intercambio y disco
#   parches    apply_patches y árbol de V8 resultante
#   gn         gn gen sin compilar, valores efectivos y diferencia con los args de referencia
#   compilar   Release con registro sin claves
#   revisar    salida, AVX, build-info y sumas
#   entregar   (Mac) copia la .app a entregas/FlyWeb-<versión>-release y los dSYM a entregas_dsym; no publica
#   empaquetar (Linux, U4) el .deb flyweb_<versión>-<build>_amd64.deb en out/<out>/flyweb-release, con
#              empaquetar-deb.py; con llavero_apt= (la clave pública del repositorio, en binario) o, para pruebas,
#              deb_prueba=1 (sin clave: no sirve para publicar). Ni firma ni sube
#   todo       los cinco primeros, en ese orden, parando al primer fallo (entregar y empaquetar van aparte)
#
# Parches locales del manifiesto (una línea por parche, en orden; «<ruta> <sha256>»):
#   core_parche=      se aplican en src/brave antes de apply_patches; con ellos, core_arbol_trabajo= es obligatorio
#   chromium_parche=  se aplican en src después de apply_patches (lo que brave-core no parchea)
# Si un parche ya está aplicado, se deja; si no aplica ni está, para.
# No baja fuentes, no hace checkout, no firma, no sube y no publica; solo empaqueta en el paso empaquetar. Vale en el
# bash 3.2 de macOS.
#
# Entorno (también como claves del manifiesto; la variable manda):
#   FLYWEB_DEPOT_TOOLS / depot_tools=   carpeta de depot_tools que se pone delante en el PATH (autoninja, ninja, gn)
#   clave_servicios_fichero=            fichero con la clave de servicios (BraveServiceKey), que el servidor de
#                                       componentes exige; sin él la clave se queda en «flyweb» y gn y compilar paran
#   BAJA=1 / baja=1                     prioridad baja al compilar: taskpolicy -b + nice 19 (Mac) o nice 19 (Linux), y
#                                       trabajos_baja (24 por defecto). Sin BAJA, al máximo: trabajos (32 Mac, 12 Linux).
set -u -o pipefail

paro() { echo "PARO: $*" >&2; exit 1; }
paso() { echo "== $* $(date '+%T')"; }
M=${1:-}; PASO=${2:-}
[ -f "$M" ] && [ -n "$PASO" ] || paro "uso: $0 <manifiesto> comprobar|parches|gn|compilar|revisar|todo"
# El manifiesto se lee, no se ejecuta: una clave=valor por línea, sin comillas.
de() { sed -n "s/^$1=//p" "$M" | tail -1; }
todas() { sed -n "s/^$1=//p" "$M"; }
pide() { [ -n "$(de "$1")" ] || paro "falta $1 en $M"; }
for k in version build src out softmac chromium_commit chromium_arbol core_commit core_arbol v8_arbol; do pide $k; done
[ -z "$(todas core_parche)" ] || pide core_arbol_trabajo

VERSION=$(de version); BUILD=$(de build); SRC=$(de src); NOMBRE=$(de out); SM=$(de softmac)
case "$NOMBRE" in */*|.*) paro "out es un nombre dentro de src/out, sin barras";; esac
OUT=$SRC/out/$NOMBRE; CORE=$SRC/brave; L=$OUT/flyweb-release
case "$(uname -s)" in
  Darwin) SO=mac; GN=$SRC/buildtools/mac/gn;;
  Linux)  SO=linux; GN=$SRC/buildtools/linux64/gn;;
  *) paro "sistema sin receta: $(uname -s)";;
esac
J=$(de trabajos); [ -n "$J" ] || { if [ $SO = linux ]; then J=12; else J=32; fi; }
BAJA=${BAJA:-$(de baja)}
if [ "$BAJA" = 1 ]; then J=$(de trabajos_baja); J=${J:-24}; fi
DT=${FLYWEB_DEPOT_TOOLS:-$(de depot_tools)}
if [ -n "$DT" ]; then
  [ -x "$DT/autoninja" ] || paro "depot_tools sin autoninja: $DT"
  PATH=$DT:$PATH; export PATH
fi
export DEPOT_TOOLS_METRICS=0 DEPOT_TOOLS_UPDATE=0
unset NODE_ENV
CLAVE=flyweb; F=$(de clave_servicios_fichero)
if [ -n "$F" ]; then [ -r "$F" ] || paro "no puedo leer clave_servicios_fichero"; CLAVE=$(tr -d ' \t\r\n' < "$F"); fi

tapar() {  # la clave de servicios no llega a ningún registro
  local l
  while IFS= read -r l || [ -n "$l" ]; do
    [ "$CLAVE" = flyweb ] || l=${l//"$CLAVE"/***}
    printf '%s\n' "$l"
  done
}
suma() { if command -v sha256sum > /dev/null; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }
igual() {  # <qué> <real> <esperado, completo o prefijo de 10 o más>
  [ ${#3} -ge 10 ] || paro "$1: el valor esperado necesita 10 caracteres o más"
  case "$2" in "$3"*) echo "  $1 $3 OK";; *) paro "$1 es $2, se esperaba $3";; esac
}
identidad() {
  igual "chromium commit" "$(git -C "$SRC" rev-parse HEAD)" "$(de chromium_commit)"
  igual "chromium árbol" "$(git -C "$SRC" rev-parse 'HEAD^{tree}')" "$(de chromium_arbol)"
  igual "brave-core commit" "$(git -C "$CORE" rev-parse HEAD)" "$(de core_commit)"
  igual "brave-core árbol" "$(git -C "$CORE" rev-parse 'HEAD^{tree}')" "$(de core_arbol)"
  [ "${1:-}" = base ] && return 0
  if [ -n "$(todas core_parche)" ]; then
    igual "brave-core con parches locales" "$(arbol_trabajo "$CORE")" "$(de core_arbol_trabajo)"
  else
    [ -z "$(git -C "$CORE" status --porcelain)" ] || paro "src/brave con cambios locales"
  fi
}
arbol_trabajo() {  # árbol del checkout con sus cambios, en un índice aparte
  local i t
  i=$(mktemp "${TMPDIR:-/tmp}/flyweb-arbol.XXXXXX") || paro "mktemp"
  t=$(export GIT_INDEX_FILE="$i.idx"; git -C "$1" read-tree HEAD && git -C "$1" add -A && git -C "$1" write-tree)
  rm -f "$i" "$i.idx"
  echo "$t"
}
aplicar() {  # <repo> <ruta> <sha256>
  [ -r "$2" ] || paro "no puedo leer el parche $2"
  [ "$(suma "$2" | cut -d' ' -f1)" = "$3" ] || paro "sha256 de $2 no es $3"
  if git -C "$1" apply --check "$2" 2> /dev/null; then
    git -C "$1" apply "$2" 2> /dev/null || paro "git apply $2"; echo "  aplicado $(basename "$2")"
  elif git -C "$1" apply -R --check "$2" 2> /dev/null; then echo "  ya estaba $(basename "$2")"
  else paro "$(basename "$2") no aplica ni está aplicado"
  fi
}
arbol_v8() {  # índice aparte: no toca el del checkout
  local i t
  i=$(mktemp "${TMPDIR:-/tmp}/flyweb-v8.XXXXXX") || paro "mktemp"
  t=$(export GIT_INDEX_FILE="$i.idx"; git -C "$SRC/v8" read-tree HEAD && git -C "$SRC/v8" add -A && git -C "$SRC/v8" write-tree)
  rm -f "$i" "$i.idx"
  echo "$t"
}

fecha_cambio() {  # la fecha que dará LASTCHANGE.committime: la del commit de Flynk del manifiesto
  local t d a
  t=$(git -C "$SRC" log -1 --format=%ct HEAD); d=$(( ( $(date +%s) - t ) / 86400 ))
  echo "  fecha del commit de Flynk: $(git -C "$SRC" log -1 --format=%ci HEAD) ($d días)"
  [ "$d" -le 30 ] || echo "  AVISO: más de 30 días; a los 70 Chromium deja de aplicar los pines estáticos (base::GetBuildTime)"
  a=$(cat "$SRC/build/util/LASTCHANGE.committime" 2> /dev/null)
  [ "$a" = "$t" ] || echo "  (LASTCHANGE.committime actual: ${a:-no existe}; compilar lo regenera)"
}

ultimo_cambio() {  # build/util/LASTCHANGE y .committime desde el commit de Flynk (el hook brave_lastchange no se ejecuta
  local t h          # y, en un clon nuevo, daba un commit de versión de brave-core de 2023)
  python3 "$SRC/build/util/lastchange.py" --source-dir "$SRC" --filter "" --output "$SRC/build/util/LASTCHANGE" \
    || paro "lastchange.py"
  t=$(git -C "$SRC" log -1 --format=%ct HEAD)
  [ "$(cat "$SRC/build/util/LASTCHANGE.committime")" = "$t" ] || printf '%s' "$t" > "$SRC/build/util/LASTCHANGE.committime"
  h=$(sed -n 's/^LASTCHANGE=\([0-9a-f]*\).*/\1/p' "$SRC/build/util/LASTCHANGE")
  igual "LASTCHANGE" "$h" "$(de chromium_commit)"
  echo "  LASTCHANGE.committime $t ($(date -r "$t" '+%F' 2> /dev/null || date -d "@$t" '+%F'))"
}

comprobar() {
  paso comprobar
  local c p mem swap min libre
  for c in git node npm python3 ninja autoninja; do command -v $c > /dev/null || paro "falta $c en el PATH"; done
  [ -x "$GN" ] || paro "falta $GN"
  identidad
  fecha_cambio
  p=$SRC/chrome/build/$SO.pgo.txt
  [ -s "$p" ] || paro "falta $p"
  [ -s "$SRC/chrome/build/pgo_profiles/$(cat "$p")" ] || paro "falta el perfil PGO (checkout_pgo_profiles y runhooks)"
  if [ $SO = linux ]; then
    mem=$(awk '/^MemTotal:/{print int($2/1048576)}' "${FLYWEB_MEMINFO:-/proc/meminfo}")
    swap=$(awk '/^SwapTotal:/{print int($2/1048576)}' "${FLYWEB_MEMINFO:-/proc/meminfo}")
    min=$(de intercambio_min_gb); min=${min:-32}
    echo "  RAM ${mem} GiB, intercambio ${swap} GiB"
    [ "$swap" -ge "$min" ] || paro "hacen falta $min GiB de intercambio: un enlace ThinLTO de Linux pide hasta 30 GB"
  fi
  libre=$(df -Pk "$SRC" | awk 'NR==2{print int($4/1048576)}'); min=$(de disco_min_gb); min=${min:-60}
  [ "$libre" -ge "$min" ] || paro "quedan ${libre} GiB de disco y hacen falta $min"
  echo "  comprobar OK (disco libre ${libre} GiB)"
}

parches() {
  paso parches; mkdir -p "$L"; identidad base
  local r s
  while read -r r s; do [ -z "$r" ] || aplicar "$CORE" "$r" "$s"; done <<< "$(todas core_parche)"
  identidad
  # FLYWEB_BUILD_NUMBER: chrome/VERSION = 156.1.99.$BUILD (parches/3.2-version-producto; aviso de reiniciar en Linux).
  (cd "$CORE" && FLYWEB_BUILD_NUMBER="$BUILD" npm run apply_patches) > "$L/parches.log" 2>&1 || { tail -20 "$L/parches.log" >&2; paro "apply_patches"; }
  while read -r r s; do [ -z "$r" ] || aplicar "$SRC" "$r" "$s"; done <<< "$(todas chromium_parche)"
  igual "V8 con parches" "$(arbol_v8)" "$(de v8_arbol)"
  # Enums numerados de Blink (MOTOR-41; build.sh lo hace tras apply_patches): corta antes de horas de compilación.
  python3 "$SM/FlyWeb/scripts/comprobar-enums.py" "$SRC" > "$L/enums.log" 2>&1 || { tail -20 "$L/enums.log" >&2; paro "comprobar-enums"; }
}

fecha_compilacion() {  # base::GetBuildTime() sale de LASTCHANGE.committime
  local c; c=$(cat "$SRC/build/util/LASTCHANGE.committime" 2> /dev/null)
  [ -n "$c" ] && [ $(( $(date +%s) - c )) -lt $(( 30 * 86400 )) ] || paro "LASTCHANGE.committime ($c) tiene más de 30 días o falta"
  echo "  LASTCHANGE $(head -1 "$SRC/build/util/LASTCHANGE" | cut -c1-21), fecha $(date -u -d "@$c" +%F 2> /dev/null || date -u -r "$c" +%F)"
}

args_de_gn() {
  local inerte=https://flyweb.invalid c=https://components.flyweb.lamosquita.net/extensions a ed
  A=(
    "flyweb_source_commit:$(git -C "$CORE" rev-parse HEAD)" "flyweb_build_number:$BUILD" symbol_level:0
    dcheck_always_on:false treat_warnings_as_errors:false enable_precompiled_headers:false
    v8_deprecation_warnings:false v8_imminent_deprecation_warnings:false v8_enable_temporal_support:false
    "updater_prod_endpoint:$c" "updater_dev_endpoint:$c" safebrowsing_api_endpoint:proxy.flyweb.lamosquita.net
    brave_sync_endpoint:https://sync.flyweb.lamosquita.net/v2 "brave_services_key:$CLAVE"
    brave_services_key_id:flyweb service_key_aichat:flyweb brave_ai_chat_endpoint:flyweb.invalid
    enable_updater:false brave_p3a_enabled:false enable_ai_chat:false enable_brave_vpn:false
    enable_brave_vpn_panel:false enable_gemini_wallet:false
  )
  for a in brave_stats_updater_url brave_variations_server_url webcompat_report_api_endpoint rewards_grant_dev_endpoint \
    rewards_grant_staging_endpoint rewards_grant_prod_endpoint; do A+=("$a:$inerte"); done
  for a in brave_zero_ex_api_key sardine_client_id sardine_client_secret; do A+=("$a:flyweb"); done
  # bitflyer, gemini, uphold y zebpay: en la 156 no tienen efecto y la 3.x no los pasa (args_generated los deja en "").
  if [ $SO = mac ]; then
    ed=$(tr -d ' \t\r\n' < "$SM/FlyWeb/servidor/actualizaciones/clave-publica.txt")
    printf '%s' "$ed" | grep -Eq '^[A-Za-z0-9+/]{43}=$' || paro "clave pública de Sparkle no válida"
    A+=('mac_deployment_target:"10.14"' 'mac_min_system_version:"10.14"' enable_sparkle:true "sparkle_eddsa_public_key:$ed")
    # 3.x (156): SDK por defecto (mac_sdk_official_version 26.5) y sin flyweb_metal_bin_path. Solo si el manifiesto los pide.
    [ -z "$(de mac_sdk)" ] || A+=("mac_sdk_path:$(de mac_sdk)")
    [ -z "$(de metal_bin)" ] || A+=("flyweb_metal_bin_path:$(de metal_bin)")
  else
    A+=(enable_sparkle:false)
  fi
}

brave_build() {  # <registro> [opciones de npm run build]
  local log=$1 a; shift
  # Con «flyweb» components.flyweb.lamosquita.net/extensions da 403 y Shields no baja listas (3.2.2-51 en Linux).
  [ -n "$CLAVE" ] && [ "$CLAVE" != flyweb ] || paro "sin clave de servicios: falta clave_servicios_fichero o está vacío"
  args_de_gn
  local orden=(npm run build -- Release -C "$NOMBRE" --target_arch=x64)
  for a in "${A[@]}"; do orden+=(--gn "$a"); done
  orden+=("$@")
  if [ "$BAJA" = 1 ]; then
    if [ $SO = mac ]; then orden=(taskpolicy -b nice -n 19 "${orden[@]}"); else orden=(nice -n 19 "${orden[@]}"); fi
  fi
  if [ $SO = linux ] && [ -n "$(de memoria_tope)" ]; then
    orden=(systemd-run --user --scope -q -p "MemoryHigh=$(de memoria_tope)" "${orden[@]}")
  fi
  (cd "$CORE" && "${orden[@]}") 2>&1 | tapar > "$log"
}

efectivo() {  # <arg> <valor esperado>: gn args da también los que nadie pasa, como chrome_pgo_phase
  local v
  v=$("$GN" args "$OUT" "--root=$SRC" "--list=$1" --short | sed -n "s/^$1 = //p")
  [ "$v" = "$2" ] || paro "$1 vale '$v', se esperaba '$2'"
  echo "  $1 = $v OK"
}

generar() {
  paso gn; mkdir -p "$L"; identidad
  # brave-core compila antes out/redirect_cc: si falla, el error es de ese paso, no de gn.
  brave_build "$L/gn.log" --force_gn_gen --target build.ninja || { tail -20 "$L/gn.log" >&2; paro "gn gen (o redirect_cc, antes)"; }
  efectivo is_official_build true
  efectivo is_component_build false
  efectivo dcheck_always_on false
  efectivo chrome_pgo_phase 2
  efectivo use_thin_lto true
  efectivo enable_updater false
  efectivo flyweb_build_number "$BUILD"
  local fv; fv=$(sed -n 's/^flyweb_version = "\(.*\)"$/\1/p' "$CORE/build/config.gni")
  [ "$fv" = "$VERSION" ] || paro "flyweb_version de brave-core es '$fv', se esperaba '$VERSION'"
  echo "  flyweb_version (brave/build/config.gni) = $fv OK"
  [ $SO = mac ] || efectivo is_cfi true
  grep -vE '_key *=|_secret *=|password|private' "$OUT/args_generated.gni" > "$L/args.gni"
  local r d; r=$(de args_referencia)
  if [ -n "$r" ]; then
    [ -r "$r" ] || paro "no puedo leer args_referencia"
    d=$(diff <(grep -vE '_key *=|_secret *=|password|private|flyweb_source_commit|flyweb_build_number|chrome_version_string' "$r" | sort) \
      <(grep -vE 'flyweb_source_commit|flyweb_build_number|chrome_version_string' "$L/args.gni" | sort)) \
      || { echo "$d" >&2; paro "los args cambian frente a args_referencia"; }
    echo "  args iguales a los de referencia"
  fi
}

compilar() {
  paso compilar
  identidad
  igual "V8 con parches" "$(arbol_v8)" "$(de v8_arbol)"
  [ -f "$L/args.gni" ] || paro "antes va el paso gn"
  ultimo_cambio
  fecha_compilacion  # parada: con más de 30 días no se compila
  rm -f "$L/compilado"
  local s t=brave; s=$(date +%s)
  [ $SO = mac ] || t=brave,chrome_sandbox  # sin chrome_sandbox no hay sandbox de respaldo en Linux
  brave_build "$L/build.log" --ninja "j:$J" --target "$t" || { grep -E ' error: |^FAILED|undefined symbol|Killed|out of memory' "$L/build.log" | sort -u | head -30 >&2; paro "la compilación (registro: $L/build.log)"; }
  echo "$(git -C "$SRC" rev-parse HEAD) $(git -C "$CORE" rev-parse HEAD) $(arbol_v8) $BUILD" > "$L/compilado"
  echo "  segundos: $(( $(date +%s) - s )) (-j $J$([ "$BAJA" = 1 ] && echo ', prioridad baja'))"
}

revisar() {
  paso revisar
  local hecho bin
  hecho="$(git -C "$SRC" rev-parse HEAD) $(git -C "$CORE" rev-parse HEAD) $(arbol_v8) $BUILD"
  [ "$(cat "$L/compilado" 2> /dev/null)" = "$hecho" ] || paro "out/$NOMBRE no es una compilación terminada de este manifiesto"
  if [ $SO = mac ]; then
    local p=$OUT/FlyWeb.app/Contents/Info.plist
    plist() { /usr/libexec/PlistBuddy -c "Print :$1" "$p"; }
    case "$(plist CFBundleVersion)" in *".$BUILD") ;; *) paro "CFBundleVersion no acaba en .$BUILD";; esac
    [ "$(plist CFBundleIdentifier)" = net.lamosquita.flyweb ] || paro "bundle id"
    [ "$(plist LSMinimumSystemVersion)" = 10.14 ] || paro "LSMinimumSystemVersion"
    bin=$OUT/FlyWeb.app/Contents/MacOS/FlyWeb
    [ "$(lipo -archs "$bin")" = x86_64 ] || paro "arquitectura"
    local fw="$OUT/FlyWeb.app/Contents/Frameworks/FlyWeb Framework.framework/Versions/Current/FlyWeb Framework" u1 u2 s
    u1=$(dwarfdump --uuid "$fw" | awk 'NR==1{print $2}'); u2=$(dwarfdump --uuid "$OUT/FlyWeb Framework.dSYM" | awk 'NR==1{print $2}')
    [ -n "$u1" ] && [ "$u1" = "$u2" ] || paro "el dSYM del framework no casa ($u1 / $u2)"
    echo "  UUID del framework y del dSYM: $u1 OK"
    s=$(de sdk_1015)  # .tbd del SDK 10.15: importes que no existen en Catalina (FlyWeb/parches/3.1.1-catalina)
    if [ -n "$s" ]; then
      python3 "$SM/FlyWeb/parches/3.1.1-catalina/comprobar-importes-1015.py" "$fw" "$s" > "$L/importes-1015.txt" || paro "comprobar-importes-1015"
      ! grep -q FUERTE "$L/importes-1015.txt" || { grep FUERTE "$L/importes-1015.txt" >&2; paro "importes FUERTES que no existen en 10.15"; }
      head -1 "$L/importes-1015.txt"
    else
      echo "  AVISO: sin sdk_1015 en el manifiesto, no se miran los importes de 10.15"
    fi
    strings "$fw" | grep -E '^156\.0\.[0-9]+\.[0-9]+$' | sort | uniq -c > "$L/strings-version.txt"
  else
    bin=$OUT/brave
    for f in brave chrome_sandbox chrome_crashpad_handler resources.pak brave_resources.pak icudtl.dat; do
      [ -s "$OUT/$f" ] || paro "falta out/$NOMBRE/$f"
    done
  fi
  sh "$SM/FlyWeb/scripts/check-no-avx.sh" "$OUT" brave > "$L/avx.log" 2>&1 || { tail -6 "$L/avx.log" >&2; paro "AVX"; }
  cat > "$OUT/flyweb-build-info.txt" <<INFO
FlyWeb $VERSION build $BUILD (Release, $SO x64)
brave-core:      $(git -C "$CORE" rev-parse HEAD)
Chromium:        $(git -C "$SRC" rev-parse HEAD)
V8 con parches:  $(arbol_v8)
Compilado:       $(date -u +%Y-%m-%dT%H:%M:%SZ)
INFO
  local mas=; [ $SO = mac ] || mas=chrome_sandbox
  (cd "$OUT" && suma "${bin#"$OUT"/}" $mas flyweb-build-info.txt) > "$L/SHA256SUMS" || paro "sumas"
  cat "$OUT/flyweb-build-info.txt"
  paso "FIN: sin firmar, sin empaquetar y sin publicar"
}

entregar() {  # solo Mac: deja la .app y los dSYM donde los dejaba la 3.x; ni firma ni publica
  paso entregar
  [ $SO = mac ] || paro "entregar es solo de Mac"
  [ -f "$L/SHA256SUMS" ] || paro "antes va el paso revisar"
  local e d; e=$(de entregas)/FlyWeb-$VERSION-release; d=$(de entregas_dsym)/FlyWeb-$VERSION-dSYM
  [ -n "$(de entregas)" ] && [ -n "$(de entregas_dsym)" ] || paro "faltan entregas o entregas_dsym en $M"
  [ ! -e "$e" ] && [ ! -e "$d" ] || paro "ya existe $e o $d: no piso una entrega"
  mkdir -p "$e" "$d"
  ditto "$OUT/FlyWeb.app" "$e/FlyWeb.app" || paro "copia de la .app"
  for f in "$OUT"/FlyWeb*.dSYM; do ditto "$f" "$d/$(basename "$f")" || paro "copia de $f"; done
  cp "$OUT/flyweb-build-info.txt" "$L/SHA256SUMS" "$e/"
  for f in importes-1015.txt strings-version.txt; do [ ! -f "$L/$f" ] || cp "$L/$f" "$e/"; done
  echo "  .app en $e; dSYM en $d"
}

empaquetar() {  # solo Linux (U4): dependencias de upstream sobre el sysroot y el .deb de empaquetar-deb.py
  paso empaquetar
  [ $SO = linux ] || paro "empaquetar es solo de Linux"
  [ -f "$L/SHA256SUMS" ] || paro "antes va el paso revisar"
  local hecho k deb
  hecho="$(git -C "$SRC" rev-parse HEAD) $(git -C "$CORE" rev-parse HEAD) $(arbol_v8) $BUILD"
  [ "$(cat "$L/compilado" 2> /dev/null)" = "$hecho" ] || paro "out/$NOMBRE no es una compilación terminada de este manifiesto"
  if [ -n "$(de llavero_apt)" ]; then
    [ -r "$(de llavero_apt)" ] || paro "no puedo leer llavero_apt"; k=(--llavero "$(de llavero_apt)")
  elif [ "$(de deb_prueba)" = 1 ]; then
    k=(--prueba)
  else
    paro "falta llavero_apt (o deb_prueba=1) en $M"
  fi
  # Los .stripped y deb_common.deps (dpkg-shlibdeps sobre el sysroot más additional_deps); el .deb de upstream no.
  (cd "$SRC" && nice -n 19 autoninja -C "out/$NOMBRE" -j "$J" chrome/installer/linux:installer_deps \
    chrome/installer/linux:merge_deb_dependencies) > "$L/empaquetar-ninja.log" 2>&1 \
    || { grep -E '^FAILED|Error' "$L/empaquetar-ninja.log" | head -10 >&2; paro "dependencias del .deb (registro: $L/empaquetar-ninja.log)"; }
  deb=$L/flyweb_$VERSION-${BUILD}_amd64.deb
  [ ! -e "$deb" ] || paro "ya existe $deb: no piso un paquete"
  python3 "$SM/FlyWeb/tools/release-3x/empaquetar-deb.py" --out "$OUT" --version "$VERSION" --build "$BUILD" \
    --salida "$L" "${k[@]}" || paro "empaquetar-deb.py"
  # A fichero y luego grep: con pipefail, «dpkg-deb … | grep -q» da un falso fallo cuando grep cierra la tubería antes
  # de que dpkg-deb termine (SIGPIPE), como pasó al empaquetar la 3.2.2-50.
  dpkg-deb -I "$deb" > "$L/deb-info.txt" && dpkg-deb -c "$deb" > "$L/deb-contenido.txt" || paro "dpkg-deb no lee $deb"
  sed -n '/^ Package:/,/^ Depends:/p' "$L/deb-info.txt" | cut -c1-120
  ! grep -qE '^ Depends:.*\b(wget|libcurl)' "$L/deb-info.txt" || paro "wget o libcurl en Depends"
  grep -q '^-rwsr-xr-x root/root .*/opt/lamosquita/flyweb/chrome-sandbox$' "$L/deb-contenido.txt" || paro "chrome-sandbox sin 4755"
  if command -v lintian > /dev/null; then lintian "$deb" > "$L/lintian.txt" 2>&1 || true; echo "  lintian (aviso): $(grep -c '^E:' "$L/lintian.txt") E, $(grep -c '^W:' "$L/lintian.txt") W"
  else echo "  AVISO: sin lintian"; fi
  paso "FIN: .deb sin firmar y sin publicar"
}

if [ "$PASO" != comprobar ]; then
  mkdir -p "$SRC/out"
  CERROJO=$SRC/out/.flyweb-release.lock
  mkdir "$CERROJO" 2> /dev/null || paro "cerrojo puesto: $CERROJO"
  trap 'rmdir "$CERROJO"' EXIT
  ! pgrep -f 'ninja -C|autoninja|npm run build|build\.sh' > /dev/null || paro "hay otra compilación en marcha"
fi
case "$PASO" in
  comprobar) comprobar;;
  parches) parches;;
  gn) generar;;
  compilar) compilar;;
  revisar) revisar;;
  todo) comprobar; parches; generar; compilar; revisar;;
  entregar) entregar;;
  empaquetar) empaquetar;;
  *) paro "paso desconocido: $PASO";;
esac
