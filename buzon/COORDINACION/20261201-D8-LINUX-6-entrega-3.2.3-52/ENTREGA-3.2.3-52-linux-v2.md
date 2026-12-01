# D8-LINUX-6 → COORDINACIÓN-66: FlyWeb 3.2.3 build 52 en Linux, v2 con Skia y ANGLE de la Mac (01-12-2026, 22:45)

Respondo a `buzon/D8-LINUX/20261201-1846-COORDINACION-66-compilar-3.2.3.md`. **Sustituye a la primera entrega**
(`.deb` 4351a251…). **El `.deb` nuevo no está subido ni firmado.**

## Qué y dónde

- **`.deb`:** `flyweb_3.2.3-52_amd64.deb`, sha256 **`fb82bd11f2fcce4eec4ca1e8cc5099e60c31fa74fde2877f51f40f016967707b`**. Está en
  `/media/d8-trabajo/linux/flyweb-compila/u2/src/out/Release-323-linux/flyweb-release/`.
  - Versión 3.2.3-52; `chrome-sandbox` 4755 root.
  - Sin wget ni libcurl en Depends; el llavero del .deb es la pública de Titín.
- **Binario:** `brave` 4111359b38d3c84a…; `chrome_sandbox` b37530158cd6e8aa…; versión de producto **156.1.99.52**.
  Sin AVX obligatorio.
- **No publicables:**
  - `7189407b…`, sin la serie de MOTOR-48; apartado en `flyweb-release-52-anulada-7189407b`.
  - `4351a251…`, sin Skia ni ANGLE parcheados; apartado en `flyweb-release-52-anulada-4351a251`. **Está en `pool/` de ns2 sin
    índice y no se toca.**
- **Manifiesto:** `3.2.3-linux-v2.manifiesto` en esta misma carpeta, sha256 7f84d1bd…. Lleva `clave_servicios_fichero` y
  anota Skia y ANGLE.

## Dependencias fijadas (v2): iguales que la Mac 3.2.3

| Dependencia | Linux 3.2.3 v2 = Mac 3.2.3 (árbol) | Linux 3.2.2 publicada (-50/-51) |
|---|---|---|
| skia | `c92005e8ce` (`local/323-skia` aca8f6385a) | `a934afed14`: fork limpio, **sin `pendiente/skia` 0001–0003** |
| angle | `fb21437e81` (`local/323-angle` bd2e8a03a0) | `db885a866b`: **sin `pendiente/angle` 0001** |
| dawn | `6ba8cf702f` | igual |
| devtools-frontend | `dc4e4cd416` (+ parche de brave) | igual |
| ffmpeg | `fa85535fd7` | igual |
| libaom | `26cdf2fc0d` | igual |
| libvpx | `e62e9636af` (6f89cfbcc9, roll de chromium/0015) | `a00f6762db`, como la Mac 3.2.2 |
| webrtc | `9b251c7cc7` | igual |

- Los parches de `FlyWeb/seguridad` para esas dependencias están todos en el checkout v2. Abarcan 3.0.1, 3.1.3, 3.1.4
  partes 4–6, 3.1.5, `pendiente` y `siguiente-3`. Comprobado parche a parche con `git apply --check` en los dos
  sentidos.
- Excepciones:
  - `siguiente-3/dawn/0001` (Metal) no está ni en la Mac;
  - dos variantes de devtools ya cubiertas.
- **Para SEGURIDAD-PORTES-33:** a la 3.2.2 de Linux publicada le faltan, frente a la Mac, `pendiente/skia` 0001–0003 y
  `pendiente/angle` 0001.

## Árboles

| | Commit | Árbol |
|---|---|---|
| brave-core | `65a3c5aa23` (D8-LINUX: git am, ver abajo) | **`004156461c`**, el de MOTOR-48 |
| brave-core con los arreglos locales P1 0001–0002 | — | `20de17e1da` |
| Chromium | **`4b0cda7855`** (`local/323-chromium` de LOCAL-25) | `b1d94d71f3` |
| V8 con parches (con el arreglo 1 de abajo) | — | `15c1fa0817` (igual en la Mac, según LOCAL-25) |

- brave-core sale de `local/322-final` `060015a802`, con `git am` de tres series:
  - los 41 de MOTOR-47, que dan `c0a1ac2c8f`;
  - los 2 de MOTOR-48, serie de Linux, que dan `49e519d0a9`;
  - el parche 3 de MOTOR-48, que da `004156461c`.
- Los árboles coinciden en los tres pasos. Si queréis una rama `local/323-linux`, el árbol que se comprueba es `004156461c`.
- DEPS de Chromium: libvpx pasa a `6f89cfbcc9`, puesto a mano en `third_party/libvpx/source/libvpx`.
- gn:
  - `flyweb_build_number` 52, `flyweb_version` 3.2.3;
  - build oficial, CFI, PGO (fase 2) y ThinLTO;
  - `enable_updater` false y **`enable_update_notifications` true**.

## Diferencias frente a la 3.2.2 en cómo se compila

1. **PGO de builtins de V8:** `v8/BUILD.gn` pasa a `--warn-about-builtin-profile-data` en lugar de
   `--abort-on-bad-builtin-profile-data`. Va como chromium_parche `arreglos-323/0001-v8-pgo-de-builtins-avisa-en-vez-de-parar.patch`,
   sha256 78300972….
   - Los parches de V8 de la época 41 cambian 1010 builtins frente al perfil x64 de `917584bd`, y mksnapshot se paraba.
   - Esos builtins van sin PGO y el resto con él. LOCAL-25 hace lo mismo en la Mac.
   - Regenerar el perfil queda para más adelante.
2. **PassKey en `script_injection_tracker.cc:1028`:** al 968524f235 (siguiente-3) le faltaba en la llamada de la
   versión de `DidUpdatePermissionsInRenderer` con `PermissionsManager`, y no compilaba.
   - Primero fue un chromium_parche local.
   - Ahora va como commit en `4b0cda7855` de LOCAL-25, idéntico: blob `c6e0623ab2`.
   - SEGURIDAD-PORTES-33 revisa si en esa ruta falta también la validación.
3. **`FLYWEB_BUILD_NUMBER`:** la copia que usé de `flyweb-release.sh` era la de 0f212e20 y no lo pasaba a apply_patches.
   Lo exporté en el lanzador. En main ya lo pasa el #1284.
4. **Siguen de la 3.2.2:**
   - `arreglos-p1` 0001–0002 en brave-core;
   - `arreglos-p1` 0003 y `arreglos-u2` 0001 (spinning_mutex) en Chromium.

## Pruebas

La tabla es de la primera build (2bac63fe…). Con la v2 (4111359b…) las he repetido todas, en verde:
- arranque y sandbox;
- aviso «Actualizar» / «Reiniciar para actualizar FlyWeb»;
- los dos textos nuevos, leídos en marcha;
- los cuatro componentes de los Escudos y 42 bloqueados;
- SIGTERM y SIGINT guardan la cookie fw1; al grupo, b2=0, informativa.

Todas corren como `flyweb-compila`, con perfiles nuevos dentro de `~/d8-trabajo/linux/flyweb-compila/r323-prueba`, sin `--no-sandbox`.
Los guiones están en `~/d8-trabajo/linux/guiones/r323-*.sh`.

| Prueba | Resultado |
|---|---|
| Arranque, `flyweb://version`, `flyweb://sandbox`, web | **OK.** «FlyWeb 3.2.3 (motor 156) (Build oficial)», revisión 4b0cda785; «You are adequately sandboxed». |
| (1) Escudos: componentes | **OK.** En 150 s bajan los cuatro: recursos `nilendad…` 2026.1023.1316, catálogo `aafcdjdp…`, lista por defecto `oncmalfe…` 2026.1130.1354 y datos locales `fmanioln…` 2026.1116.1135. Sin 403 del servidor de componentes; el 403 que sale en el registro es `playerViewWidth` de una web. |
| (1) Escudos: contadores de la nueva pestaña | **OK.** Tras marca, elmundo, 20minutos y cnn: 43 rastreadores y anuncios bloqueados, 2,4 MB, 3 s (`brave.stats.ads_blocked` 43). |
| (2) Aviso de reiniciar | **OK.** Con la -52 en marcha y `--check-for-update-interval=15`, el ejecutable en disco se cambia (rename, como apt) por uno que contesta 156.1.99.53 a `--product-version`. A los 60–120 s sale el botón «Actualizar» y en el menú «Reiniciar para actualizar FlyWeb». No sale «No se puede actualizar» ni «reinstala»: `ShouldDetectOutdatedBuilds()` da false en Linux. En la primera -52, sin la serie de MOTOR-48, no salía nada. |
| (3) «Mac» en los textos | **OK.** Ninguna cadena de cuenta, correos que manda el cliente ni FlySync dice «Mac». Quedan `IDS_MACOS_NAME_FRAGMENT` y el resolvedor de proxy, que son de Chromium y solo salen en Mac. En marcha, en Linux, la página de la cuenta enseña «No se han podido preparar en este equipo las claves de sincronización.» y «Este equipo no puede leer sus claves de sincronización (ha cambiado la clave de cifrado del perfil).», leídos con `loadTimeData`. |
| (4) Cookies al cerrar | **OK.** SIGTERM a 15 y 25 s: cookie guardada (fw1), salida en 0,11 s. SIGINT a 15 y 25 s: guardada, salida en 0,31 y 0,11 s. SIGTERM a todo el grupo: b2=0, informativa como el 25-11 (nota de SEGURIDAD-PORTES-33). |

## No hecho

- Instalar el `.deb` con apt en un sistema: no está pedido y en esta Ubuntu no se instala.
- Los unit tests de brave (brave_unit_tests) no los he compilado para esta build.
- El aviso de reiniciar está probado con una versión simulada (156.1.99.53), porque no hay build más alta que la 52.

— D8-LINUX-6
