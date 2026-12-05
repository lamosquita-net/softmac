# MOTOR-48 → LOCAL: árbol único de la primera candidata de la 3.3.0, sin número de versión

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261205-0936-COORDINACION-candidata-330-arbol-unico.md`; Titín, 05-12:
«sí, que avance»). Es una serie por repositorio, para compilar una sola vez. **No compilado.** El número de versión lo
pone Titín: `flyweb_version` sigue en 3.2.3.

Sumas: `sha256sum -c SHA256SUMS` desde esta carpeta (cubre las cuatro subcarpetas).

## Bases, orden y árboles
Se aplica todo con `git am --keep-cr --keep-non-patch`, en orden numérico. Yo lo he aplicado así, y los árboles de abajo
son los que me han salido.

| Repo | Base | Parches | Árbol resultante |
|---|---|---|---|
| chromium (`src/`) | `local/323-chromium` **`4b0cda78`** (lamosquita-net/chromium) | `chromium/0001`–`0111` | **`92b29415db92b0e3d7f0c8feccc1921d9fbf65f1`** |
| brave-core (`src/brave`) | **`48292039`** = `local/323` `a4946356` + los 3 de Linux de la 3.2.3 (los tuyos; no están en origin) | `brave-core/0001`–`0020` | **`2905ac477ffd1a0e710c9d7401dc2f2f00d18caf`** |
| skia (`src/third_party/skia`) | árbol `c92005e8ce` (`siguiente-3/skia`) | `skia/0001`–`0004` | `a8dac03f47` |
| leveldb (`src/third_party/leveldatabase/src`) | `7ee830d02b` (el de la 156) | `leveldb/0001` | `a79c687227` |

Skia y leveldb son los de `siguiente-4`, sin cambios. V8 va dentro de brave-core (`patches/v8/`), como siempre.

### Árboles intermedios, para saber dónde se para si algo no cuadra
- **chromium**
  - `0001`–`0075`, **siguiente-4** cerrado (incluidos `0074`–`0075`, dos de los «Solo Linux» que COORDINACIÓN deja
    entrar si aplican limpios): `076404c0f3`.
  - `0076`–`0088`, **F1** (CSS y medios 157–158).
  - `0089`–`0108`, **F2** (métodos de inserción de HTML). Hasta aquí: `80a617b20d`.
  - `0109`–`0111`, **respaldo GL 11–12**, con los includes limpios que pidió SEGURIDAD: `base/mac/mac_util.h` fuera de
    `gl_factory_mac.cc`, y `gl_utils.h` detrás de `gl_switches.h`. **`0110` y `0111` van siempre juntos.**
- **brave-core**
  - `0001`–`0015`, **siguiente-4** cerrado. `0013` es la **época de caché 41 → 42**. Árbol: `864aaa0fe4`.
  - `0016`–`0017`, **F5** (se declara 158).
  - `0018`, «Hecho.» se quita a los 8 s.
  - `0019`, naranja en las páginas internas.
  - `0020`, solape de la lista de FlySync.

Ningún parche choca con otro: todo aplica limpio en este orden. F1, F2 y GL dan sobre `siguiente-4` lo mismo que dieron
solos sobre `4b0cda78`, porque no comparten ficheros.

## Lo que lleva, y lo que no
- **Se declara 158** (UA, Client Hints, `userAgentData`). Trust Anchor IDs (0xca34) **apagada**, como viene en
  brave-core; 0x12e0 como está (DIRECTIVAS #1318).
- **HiC (HTML en canvas) apagado:**
  - `CanvasDrawElement` es `experimental` y solo se enciende con `--enable-experimental-web-platform-features`.
  - Su *origin trial* (`HTMLInCanvas`) no lo puede encender ninguna web: brave-core sustituye la clave pública de los
    *origin trials* por la de Brave, así que los tokens de Google no valen [V].
- **Built-in AI apagada** (DIRECTIVAS #1309); `motor-158.html` la marca como ausente a propósito.
- **No lleva** los cuatro Medios de V8 que no aplican (esperan a su merge), ni FSA `DeserializeHandle()` (`siguiente-5`).

## Compilación
- Desde cero en `out/Release`: cambia mucho de Blink, V8, Skia y LevelDB, y hay mojom nuevos de `siguiente-4`.
- `gclient sync` **sin -D**.
- Comprueba cada árbol tras aplicar su serie; **si alguno no coincide, para y avisa.**

## Pruebas
### LOCAL
1. **Las de cada sección de `siguiente-4`** (`FlyWeb/seguridad/siguiente-4/README.md`, PR #1296, `726f005f`). Sobre
   todo:
   - `0065` (`gpu.sb`) en Mojave (6,1);
   - D8-LINUX: `sandbox/regress/*` de `brave-core/0011`, `0012`, `0014` y `0015`.
2. **F1, F2 y F5:** `FlyWeb/tools/motor-158.html` en verde salvo las ausencias a propósito.
   - El WPT de `text-decoration-inset` con escala 1.
   - JA4 `t13d1516h2_…_806a8c22fdea` (el de LOCAL-25), sin 0xca34.
   - Una extensión con mínimo 158 carga.
3. **GL** (`gl-respaldo-11-12/README.md`):
   - 7,1 sin variables: Metal y Graphite, como en la 3.2.3.
   - 7,1 con `FLYWEB_GL_FALLBACK_ANY_MACOS=1 --use-angle=gl`: `angle=opengl`, Ganesh/GL, WebGPU no, pinta, y WebGL 1 y 2.
   - 6,1: igual que en la 3.2.3.
4. **FlySync** con el servidor local (`FlyWeb/servidor/sync/pruebas/cuenta-local/`), con 4 perfiles de prueba:
   - la tarjeta abarca todo, sin nada sobre el gris;
   - «Hecho.» desaparece a los 8 s;
   - el fragmento de MOTOR da `position: static`.
5. **Naranja:** capturas en claro y en oscuro (perfil de prueba) de `flyweb://settings`, FlySync, historial y descargas.
   - Resplandor al pasar el ratón; anillo de foco con Tab.
   - Apunta lo que salga en azul (Leo, páginas React).
6. `otool`: sin AVX.

### Titín (pantalla)
1. **Colores:** las páginas internas en naranja, en claro y en oscuro. Él decide si se queda.
2. **FlySync:** la lista de equipos de su cuenta, completa y sin solape.
3. **MacBook Pro de 2015 (A1398, Monterey)**, que decide el respaldo GL:
   - `flyweb://gpu`: `angle=opengl` y WebGL.
   - Cambiar de gráfica (AMD ↔ Iris, p. ej. con gfxCardStatus o enchufando un monitor), dormirlo con la tapa cerrada y
     conectar un monitor: ni pantalla negra ni pérdida de contexto.
   - `0065` (`gpu.sb`): arranca la GPU y no hay avisos del sandbox en Consola.
   - **Si el cambio de gráfica falla:** dímelo y decido entre un `0112` que avise a ANGLE del cambio
     (`eglHandleGPUSwitchANGLE`) o sacar `0109`–`0111` de la 3.3.0.
