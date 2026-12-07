# FlyWeb

Navegador de lamosquita.net para los Mac Intel que se quedaron en **macOS 10.14 Mojave**, y también para Linux.
Criterio de aceptación de cada versión: **claude.ai** y la web actual funcionan por completo.

- **Descarga, novedades y ayuda:** [flyweb.lamosquita.net](https://flyweb.lamosquita.net/).
- **Mac:** macOS 10.14 Mojave o superior, Intel x86_64. DMG firmado y notarizado por Apple; se actualiza desde la app.
  Solo Mojave está garantizado; de 10.15 a 12 funciona sin garantía.
- **Linux:** Ubuntu 22.04 o superior y Debian 12 o superior, amd64. Paquete `.deb` con repositorio apt propio.

## Base

- **Brave 1.98.63 sobre Chromium 156**, con los cambios propios de FlyWeb encima, entre ellos portes de funciones de
  versiones posteriores de Chrome.
- **Versión actual: 3.3.0** en Mac, con el motor web al nivel de Chrome 158 (se declara Chrome 158). En Linux, la 3.2.3
  (nivel 156) hasta que salga su 3.3.0. HTML en canvas y la inteligencia artificial integrada, apagados.
- **Mojave:** Chromium dejó de soportar 10.14 hace años. FlyWeb lleva una capa propia que lo devuelve a 10.14:
  API de macOS sustituidas, ANGLE sobre Metal y respaldo con OpenGL para Mac antiguos, y reparto del trabajo entre las
  dos gráficas en los Mac con dos GPU iguales ([`docs/multihilo-multigpu.md`](docs/multihilo-multigpu.md)).
- **Seguridad:** en cada versión se portan los arreglos de seguridad de Chromium, V8, Skia, ANGLE y demás dependencias
  ([`seguridad/`](seguridad/)). Los explotados activamente y los críticos se publican en cuanto se pueden portar.
- **Sin servicios de Brave:** fuera Rewards, Wallet, News, Talk, VPN, Leo y estadísticas. Ninguna petición va a Brave.
  - Las actualizaciones, los componentes, las listas de Escudos y la sincronización (FlySync, con cuenta y cifrado en
    el cliente) van a servidores propios de lamosquita.net.
- Versiones: el segundo dígito (3.1, 3.2, 3.3…) son avances propios; el tercero (3.2.1, 3.2.2…), tandas de seguridad y
  arreglos ([`docs/plan-3x.md`](docs/plan-3x.md)).

## Dónde vive el código

El árbol completo (Chromium más dependencias) ocupa más de 100 GB con la compilación y no cabe en este repositorio.

| Qué | Dónde |
|---|---|
| Cambios sobre Brave | fork [`lamosquita-net/brave-core`](https://github.com/lamosquita-net/brave-core), rama `local/<versión>` (por ejemplo, `local/330`) |
| Cambios sobre Chromium | fork [`lamosquita-net/chromium`](https://github.com/lamosquita-net/chromium), rama `local/<versión>-chromium` |
| V8 | parches en `patches/v8/` de brave-core |
| Skia, ANGLE, LevelDB y otras dependencias | commits propios sobre la revisión que fija Chromium, entregados como series de parches con cada versión |
| Esta carpeta | documentación ([`docs/`](docs/)), herramientas de compilación, pruebas y publicación ([`tools/`](tools/)), seguridad ([`seguridad/`](seguridad/)), marca ([`branding/`](branding/)), web ([`web/`](web/)) y servidor ([`servidor/`](servidor/)) |

Las ramas `flyweb` de `brave-core` y `brave-browser` son las de las versiones 1.x y 2.x, sobre Brave 1.57 y 1.69; ya no
se usan.

## Compilación y publicación

- **Mac:** se compila en un MacPro7,1 con macOS 15 Sequoia, con el SDK de Xcode 26 y destino mínimo 10.14. Los shaders
  de Metal de ANGLE, con Xcode 15.4.
- **Pruebas en Mojave:** MacPro6,1 y MacPro5,1.
- **Linux:** se compila y se prueba en una máquina Ubuntu ([`docs/pruebas-linux.md`](docs/pruebas-linux.md)).
- **Un solo guion para las dos plataformas:**
  [`tools/release-3x/flyweb-release.sh`](tools/release-3x/README.md) `<manifiesto> <paso>`. Comprueba árboles y
  argumentos y compila. Firmar, empaquetar y publicar son pasos aparte.

```sh
flyweb-release.sh 3.3.0-mac.manifiesto comprobar   # solo lee: commits, árboles, disco y RAM
flyweb-release.sh 3.3.0-mac.manifiesto todo        # parches, gn, compilar y revisar, parando al primer fallo
```

## Licencia de esta carpeta

[MPL-2.0](LICENSE), la misma que `brave-core`. Los parches sobre ficheros de Chromium conservan
además la BSD-3 de Chromium.
