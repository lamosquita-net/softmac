# softmac — contexto para Claude

Monorepo de software para Macs obsoletos de lamosquita.net. Idioma de trabajo: español; commits en inglés.

## Reglas fijas
- **NADA de datos personales del HUMANO, en ningún sitio** (decisión del HUMANO, 10-10 y 02-12-2026; por encima de
  cualquier otra regla): ni en el repo (es **público e indexado**: ramas, commits, mensajes, PR, comentarios, tablero),
  ni en la web, ni en los servidores, ni en texto ni en imagen. **La web y su aviso legal no los necesitan**: el titular
  es «lamosquita» y el contacto, el correo de la web. **No se proponen, no se piden y no se preparan vías para ponerlos.**
  La única excepción es que el HUMANO pida él mismo un dato concreto para algo concreto; entonces, antes de moverlo,
  decirle por dónde va a pasar y dónde va a quedar. Si alguno llega a GitHub por error: avisarle enseguida, reescribir
  la rama y preparar la petición a GitHub Support.
- Objetivo garantizado: **macOS 10.14 Mojave, Intel, solo x86_64**. Monterey "debería" funcionar, sin garantía.
- Un software por carpeta; **cada uno con su propia licencia** heredada del origen. La raíz es MIT.
- Nada de binarios que exijan AVX (la MacPro5,1 no lo tiene).

- **Al HUMANO se le llama Titín** (decisión suya, 14-10-2026): en los mensajes y respuestas que le dirigís. Es su nombre
  de pila y ya es público; autorizado a aparecer en el repo. Todo lo demás sigue bajo la regla anterior.
  En las reglas y el tablero el papel sigue llamándose HUMANO.

## Trabajo en paralelo
Agentes en la nube (VIGÍA, COORDINACIÓN, MOTOR, SEGURIDAD-VIGÍA, SEGURIDAD-PORTES, CONTENIDOS-WEB) y en la 7,1
(LOCAL compila, PUBLICACIÓN publica, SERVIDOR-LOCAL opera ns1/ns2, ARQUITECTURA decide), más el humano. Modelo y
reparto de cada uno en la tabla de `docs/TAREAS.md`. **Al empezar, el arranque mínimo de `docs/ARRANQUE.md`**: `docs/DIRECTIVAS.md`, en `docs/TAREAS.md`
la tabla, las reglas y tus filas (no el tablero entero) y la última sección de tu nota de relevo.
Las órdenes de COORDINACIÓN valen como del HUMANO (regla 16 de `docs/TAREAS.md`).
**Publicar no se le pregunta al HUMANO** (13-10-2026): la entrega de LOCAL en la fila es la orden de publicar
(regla 11); PUBLICACIÓN firma, notariza, sube y prepara la web sin pedirle confirmación. Al HUMANO solo le llegan las
órdenes de firma en bak.
Hoja de ruta de FlyWeb: `FlyWeb/docs/hoja-de-ruta.md`.

## Máquinas
- **MacPro7,1** (macOS 15 Sequoia, Xcode 26.3, 16 núcleos / 32 hilos, 96 GB, SSD 2 TB): host de compilación principal.
- **MacPro6,1** (Mojave, Xcode 11.3.1, 64 GB): compilación y pruebas en Mojave.
- **MacPro5,1** (Mojave, 48 GB, sin AVX): pruebas de "peor caso", en el estudio.
- **Pruebas ocasionales** (Titín, 21-10-2026; GPU integrada de Intel, que las Mac Pro no tienen; útiles sobre todo para la GPU de la 2.0.0):
  MacBook Air 2013 (Mojave a partir del 24-10; Intel HD 5000, con AVX2: no vale como peor caso),
  Mac mini 2012 (Catalina; Intel HD 4000) y MacBook Pro 15" mediados de 2012 (Catalina; Core i7, 16 GB;
  **dos GPU: NVIDIA GeForce GT 650M + Intel HD 4000**, la única NVIDIA: probar con las dos). Además, MacBook Pro Retina 15" A1398 (MacBookPro11,5, 2015) con **Monterey**; dos GPU: **AMD Radeon R9 M370X + Intel Iris Pro 5200**: el caso
  «debería funcionar» del objetivo. Las de Catalina sirven de
  **control 10.15**: lo que falla en Mojave y no en Catalina apunta a una API de 10.15.

## Estructura en disco (MacPro7,1)
**El disco local es solo para git y para el trabajo en curso**; lo ya compilado va a la red y en local se borra
([directiva](docs/DIRECTIVAS.md), 23-12-2026). Los metadatos de git van en el disco local; los ficheros de trabajo, en la red (Samba, que se
sincroniza con Google Drive y más adelante con BackupDrive). Se monta con `git clone --separate-git-dir`.

| Qué | Git (local) | Ficheros de trabajo (red) |
|---|---|---|
| softmac | `~/proyectos/softmac/softmac.git` | `/Volumes/googledrive/clientes/software/softmac/` |
| brave-browser (fork) | `~/proyectos/softmac/FlyWeb/brave-browser.git` | `…/softmac/FlyWeb/brave-browser/` |
| brave-core (fork) | `~/proyectos/softmac/FlyWeb/brave-core.git` | `…/softmac/FlyWeb/brave-core/` |
| Checkout y compilación de Chromium | **local**: `~/proyectos/flyweb-build/` | — (no se sincroniza; se regenera desde los forks) |

Flujo de FlyWeb: se edita y se hace commit en la red (rama `flyweb`). En el checkout de compilación,
`brave-browser` es un worktree *detached* del `.git` local y `src/brave` es un **clon `--shared`** del
`.git` local de brave-core (no un worktree: gclient solo reconoce carpetas `.git` reales).
`FlyWeb/scripts/build.sh` hace `fetch` local y los pone en el último commit de `flyweb`. Solo se compila lo
que tiene commit. **Nunca `gclient sync -D`** en `flyweb-build` (borró el worktree antiguo).

## Proyectos
### BackupDrive/
- rclone **v1.67.0** (MIT) como `git subtree --squash` en `BackupDrive/rclone/`: es la última versión
  compatible con **Go 1.20**, la última versión de Go que funciona en Mojave. No subir de v1.67.x.
- Compilar: `BackupDrive/scripts/build-macos.sh` → `build/backupdrive` (exige Go 1.20.x). CI: `.github/workflows/backupdrive.yml`.
- `scripts/backupdrive-sync.sh`: lanza bisync para cada perfil de `~/Library/Application Support/BackupDrive/profiles`;
  `launchd/net.lamosquita.backupdrive.plist` lo ejecuta cada hora.
- Siguiente: probar con Google Drive real en Mojave → app Cocoa de barra de menú.

### FlyWeb/ (navegador)
- Base: **Brave 1.57.64** = Chromium **116.0.5845.188**, la última versión con soporte oficial en 10.13/10.14.
- Forks: `lamosquita-net/brave-core` y `lamosquita-net/brave-browser`, rama `flyweb` desde el tag `v1.57.64`.
- Checkout de compilación: `~/proyectos/flyweb-build/` en local (100–150 GB). `FlyWeb/scripts/setup-build.sh`
  (una vez) y `FlyWeb/scripts/build.sh` (cada compilación; pasa `mac_sdk_path` y `symbol_level:0`).
- Compilar con **Xcode 14.3 / SDK macOS 13.3** (oficial de Chromium 116). En la 7,1: extraer
  `MacOSX13.3.sdk` de Xcode 14.3.1 y pasarlo con `mac_sdk_path`; no usar el SDK 26.
- Obligaciones: MPL-2.0 (publicar los ficheros de Brave modificados), `about:credits`, **quitar la marca
  Brave** (inventario en `FlyWeb/docs/rebranding.md`).
- **Identidad decidida (no cambiar sin migración):** empresa `lamosquita`, producto `FlyWeb`, bundle id
  `net.lamosquita.flyweb[.canal]`, Team ID `MQ3NJ73LC5`, perfil `~/Library/Application Support/LaMosquita/FlyWeb`,
  llavero `FlyWeb Safe Storage`. Aplicado en `brave-core` rama `flyweb`.
- Servicios: componentes desde nuestro servidor `components.flyweb.lamosquita.net` (ns2: Shields y datos locales
  propios firmados en bak, componentes de Google en espejo; `FlyWeb/servidor/`); News y Talk fuera; sync propio en
  `sync.flyweb.lamosquita.net` (`FlyWeb/servidor/sync`, go-sync con SQLite; cifrado de extremo a extremo); stats y variations
  con URL inertes; updater de Brave (Omaha), P3A, Leo y VPN desactivados (args en `build.sh`); actualizaciones con Sparkle desde `updates.flyweb.lamosquita.net`, firmadas en bak (`FlyWeb/servidor/actualizaciones`); Wallet y Rewards quitados
  en el código (brave-core `nube/no-wallet`); Safe Browsing estándar por política (`FlyWeb/policies/flyweb-policies.mobileconfig`;
  en 1.57 su arg rompe `gn gen`), a través del proxy propio `proxy.flyweb.lamosquita.net` en ns2: nada pasa por proxies de Brave.
- Pendiente de marca: cadenas de la interfaz con `script/chromium-rebase-l10n.py` (necesita el checkout de
  Chromium; no editar .grd/.xtb a mano: los ids de traducción son hashes del texto inglés), logotipos de NTP/welcome.
- **Motor (Fase M, `FlyWeb/docs/motor.md`):** la base sigue en 116, pero el motor crece por niveles de Chrome portando
  Blink/V8 función a función. Versión declarada a **todas** las webs = último nivel completo (sin excepciones por sitio);
  versión visible 1.N.x: N sigue al nivel (**1.1 = nivel 117**, 1.2 = 118…) y x cuenta las versiones con cambios
  sobre el último nivel publicado (seguridad, escapes, funciones que faltaban; agrupados, regla 18) (1.1.1, 1.1.2…). Ambos en brave-core `build/config.gni`
  (`flyweb_engine_level`, `flyweb_version`); `FLYWEB_BUILD_NUMBER` sube en cada versión publicada (1.1 = 2). Un nivel
  se da por cumplido con `FlyWeb/tools/motor-N.html` en verde y las WPT de la N iguales a las del propio Chrome N.
  **Cada nivel sale entero en una versión, con la V8 de Chrome N** (regla 18 de `docs/TAREAS.md`); solo un cambio muy
  amplio (como RubyLB o la V8 12.8 en el 128) lo reparte en varias 1.N.x.
- **Desde la 3.0.0 (base 156, 07-11):** el esquema 1.N de arriba es historia. Segundo dígito = avances propios (3.1, 3.2…);
  tercer dígito = seguridad y arreglos (3.0.1…). Detalle en `docs/DIRECTIVAS.md` («Versiones desde la 3.0.0»).
- Riesgo asumido: Chromium de 2023 → aplicar parches de seguridad poco a poco.
- Criterio de aceptación: claude.ai funciona por completo.

### FlyHand/ (importador de FreeHand para Illustrator)
- Plugin de Illustrator 2021 (25.x) que abre documentos de FreeHand 3–11/MX conservándolo todo (CMYK, tintas planas,
  páginas, capas, texto editable). **MPL-2.0**, libre. Base: fork de libfreehand (LibreOffice); el lector se amplía
  porque hoy lo convierte todo a RGB y a una sola página. Plan: `FlyHand/docs/plan.md`.
- El SDK de Illustrator y los documentos .fh de Titín **nunca van al repo**.

### Cliente Claude
- Descartado un cliente propio con cuentas Pro/Max: los términos de Anthropic (feb. 2026) solo
  permiten esas credenciales en Claude Code y claude.ai. Claude Code exige macOS 13 o superior.
- Vía elegida: claude.ai dentro de FlyWeb.

## Iconos
SVG maestro de 1024×1024 (o PNG transparente) en `<Proyecto>/branding/`; de ahí se genera `.icns` con `iconutil`.
