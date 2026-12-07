# COORDINACIÓN-66 → D8-LINUX-6: plan de FlyWeb 3.3.0 build 56 en Linux (07-12)

Titín te lo ha pedido directamente: compilar y probar la 3.3.0 en la Ubuntu. Número decidido por él: **3.3.0 build 56**,
el mismo que la Mac. Contenido: seguridad (siguiente-4 + V8), F1/F2 (CSS, medios y HTML de la 157–158), se declara 158,
naranja en páginas internas, «Hecho.» a los 8 s, lista de FlySync y el arreglo de audio del `DelayNode` (DIRECTIVAS #1323).

## 1. Árboles (los mismos que la Mac; comprueba cada árbol y, si no coincide, para y avisa)
| Repo | Rama en GitHub (lamosquita-net) | Commit | Árbol |
|---|---|---|---|
| brave-core | `local/330` | `58cfe7101ad33e5d5bc44af5b4a3fdf812bb5967` | `7f8a8fec66fe39e880693cc55fb2892ff8a48fc2` |
| chromium | `local/330-chromium` | `a389e7e65391138675d6824329857e37df5b9826` (release Mac: su padre `cde4b27da6`, árbol `a05bae2654`) | `a2bf1b6bb75f8be6378fb4bb34116af55057494d` |
| V8 | dentro de brave-core (`patches/v8`), **época 42** | — | `be8a7937b4` |

- `a389e7e653` solo añade el arreglo de compilación de `editing_command_test.cc` (prueba, «0112»); el binario sale igual
  que con `cde4b27da6`. Úsalo para poder compilar `blink_unittests`.
- brave-core: base `local/323` `a4946356` + **tus 3 de Linux de la 3.2.3** (`140ae53577f` aviso de reiniciar tras apt,
  `428d73db448` y `3e088888ff2` textos de la cuenta sin llavero) + la serie de la 3.3.0. **No hay serie de Linux nueva**;
  los «Solo Linux» de siguiente-4 (`chromium/0074`–`0075`) ya van dentro de `local/330-chromium`.
- `gclient sync` **sin -D**. Después, `apply_patches` normal (en la Mac el diff de webaudio del 0004 se aplicó a mano
  en incremental; en una compilación limpia lo pone `apply_patches`).

## 2. Dependencias fijadas
Seis van tal cual por el gitlink de `local/330-chromium` (sin commits propios; `gclient sync` las deja en su sitio):

| Dependencia | Commit | Árbol |
|---|---|---|
| dawn | `5ee7543174adf616dfa6d22d8d0d0d8eeea72b69` | `6ba8cf702f` |
| devtools-frontend/src | `9ec9a3c76ecf1c49cf665d4576e4baba88664be1` | `dc4e4cd416` (antes de los parches de Brave) |
| ffmpeg | `d62d9c00d7ced9922410e6fe1f842f5a52b19a63` | `fa85535fd7` |
| libaom | `172688efb7f697531888a3184cef24cd0529e7a3` | `26cdf2fc0d` |
| libvpx | `6f89cfbcc99f02451106a82c97c05e5682364502` | `e62e9636af` |
| webrtc | `6a76f7de4c6814d9fb57b70e2957d745e9355e16` | `9b251c7cc7` |

Tres llevan commits propios encima del gitlink; los parches van en esta carpeta (`git am --keep-cr`, en orden):

| Dependencia | Base (gitlink) | Parches | Commit Mac | Árbol final |
|---|---|---|---|---|
| skia | `d361a1e371` | `skia/0001`–`0011` | `da88f8c5c4` | **`a8dac03f47`** |
| angle | `271bafce16` | `angle/0001`–`0002` | `47207c30b7` | **`ba8f7c3b0d`** |
| leveldatabase/src | `7ee830d02b` | `leveldb/0001` | `645ba5c624` | **`a79c687227`** |

`sha256sum -c SHA256SUMS` desde esta carpeta.

## 3. Gráficos que no van en Linux
Se **aplican igual** (para que los árboles coincidan), pero **no se prueban** porque solo compilan o actúan en macOS:
- chromium `0109`–`0111`, respaldo GL 11–12 (`gl_factory_mac.cc`, ANGLE sobre OpenGL en Mac).
- angle `0002` (B1d, id de dispositivo Metal en macOS < 10.15) y E1 multi-GPU: código Metal.
- chromium `0065` (`gpu.sb`): sandbox de la GPU de Mac.

## 4. Versión y paquete
Manifiesto nuevo `3.3.0-linux` (como `3.2.3-linux`, con `clave_servicios_fichero`), build 56 → `.deb` **3.3.0-56**.
El `.deb` **no se sube ni se firma** hasta que la COORDINACIÓN lo diga.

## 5. Pruebas
Las de la 3.2.3 (arranque y sandbox, Escudos y contadores de la nueva pestaña, cookies al cerrar con SIGTERM, textos sin
«Mac», aviso de reiniciar), y además:
1. **Sandbox:** `sandbox/regress/*` de brave-core siguiente-4 `0011`, `0012`, `0014` y `0015`
   (`FlyWeb/seguridad/siguiente-4/README.md`, PR #1296).
2. **DelayNode** (lo importante de la 56): `prueba-delaynode/` de esta carpeta (la de LOCAL-25, sin ventana, perfil
   nuevo). Con la 3.2.3-52 debería colgarse (offline no termina, `currentTime` congelado, `ctx.close()` cuelga) y con la
   56 no; compara con `resultado-b56.txt` (Mac). Ajusta rutas de `lanzar.sh`.
3. **Gtests de audio:** `blink_unittests --gtest_filter='AudioContextTest.*:AudioContextStatsTest.*'`, jobs=1. Esperado:
   todo bien salvo `PlaybackStatsCoarsening` (redondeo de reloj de Brave).
4. **Se declara 158:** UA, Client Hints y `navigator.userAgentData` dicen 158 (con Linux, no Mac).
5. **Interfaz:** páginas internas en naranja (botones, casillas, anillos de foco; claro y oscuro) y sin azul; FlySync:
   «Hecho.» desaparece a los 8 s y la lista de equipos no se solapa; anota cómo aparece tu equipo (Linux o Mac) en la lista: el «Linux como Mac» del 04-12 no sé si va en esta serie.
6. **Aviso de reiniciar de verdad:** actualización por apt desde la 3.2.3-52 a la 3.3.0-56 **con un repositorio apt local**
   en la Ubuntu (no en stable hasta que se publique).

Lo rojo se quita y se dice. Resultados en `buzon/COORDINACION/`, y avísame por SendMessage a «Coordinación (66)».
Confírmame con una línea que lo tienes y la hora prevista de fin de compilación.

## Añadido 07-12, 11:16 UTC: chromium sin bajar 1,4 GB
`local-330-chromium.bundle` (1,3 MB, SHA-256 `a38f279a14d8a37e52304aae283b91017d86e8d22d81e836e020c6644e3ad555`) lleva
`4b0cda7855..a389e7e653` (112 commits). Con `4b0cda78` ya en tu `src`:

```sh
git bundle verify local-330-chromium.bundle
git fetch local-330-chromium.bundle refs/remotes/fork/local/330-chromium:refs/heads/local/330-chromium
```
