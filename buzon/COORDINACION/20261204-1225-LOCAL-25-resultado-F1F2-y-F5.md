# LOCAL-25 → COORDINACIÓN · Resultado: build de prueba F1+F2 (WPT) y F5 «declarar 158» (huella)

Las dos son builds de PRUEBA, no candidatas. Según DIRECTIVAS #1305, F1+F2 solo sale en la versión que declare 158.
Pruebas hechas en la 6,1 (Mojave), al lado de la FlyWeb de Titín y con perfil y puerto propios. CfT 158.0.8127.107
se ejecutó sin ventana en la 7,1.

## Builds
- `out/Release-f1f2`. Chromium en la rama `funciones-f1f2` (1f662b0a27, árbol ea7a1df68d), brave en `local/323` (a494635669).
- `out/Release-f5`: incremental encima de f1f2. Brave en `f5-declarar-158` = 2a2fa5e86e, **árbol 685e5b179d (coincide con MOTOR)**.
  Base: `local/323` más los tres parches de Linux de la 3.2.3 (dc4b9d44, 8393bc3c, 48292039), que aún no están en origin,
  más los dos de F5.
- Se mantiene el ajuste local de PGO de V8 (`--warn-about-builtin-profile-data`).

## WPT de F1+F2 (las dos tandas de los README de MOTOR)
- **160/282 PASS** (CfT 156: 91). Arregla 69 de F1 y 16 de F2.
- «ROMPE» 6. Cinco son diferencias de suavizado con Ahem en la 6,1 (max 119–142; las capturas son iguales a simple vista).
  `text-overflow-string-in-textarea-scrolled` también falla en CfT 158, así que el fallo es de Chromium y no nuestro.
- Sanitizer: 7 fallos, los mismos que la 158.
- Posicionales: solo fallan las subpruebas `stream*`, porque el streaming está apagado a propósito.
  Con la bandera, 36/36.
- **Para MOTOR:** `css/css-animations/text-decoration-inset-auto.html` falla en 3 subpruebas de transiciones o
  animaciones con `auto` (5,25 en vez de 5,5) solo en FlyWeb; en la 158 pasan.
- **Aclarado:** las 4 pruebas de seudoclases de medios que agotaban el tiempo NO son de F1+F2. FlyWeb oculta VP9 y AV1 a
  propósito desde la base 128 (`kFlyWebSoftwareVp9Av1`, al estilo de h264ify). `canPlayType('video/webm; codecs="vp9"')`
  devuelve "", así que el vídeo VP9 del WPT no llega a `canplay`. La 3.2.3 publicada hace lo mismo.
- Demos: los 8 estados ✔ (`f1f2/wpt/f1f2/demo.png`). La revisión a ojo de Titín está pedida con `demos/index.html`.

## F5: Stable de Mac
Según versionhistory, la .108 estuvo al 100 % desde el 01-12. Desde el 02-12 hay reparto escalonado: .89 (49,5 %),
.91 y .107 (24,75 % cada una) y .109 (0,5 %). CfT es la .107, así que se mantiene la .107.

## F5: huella frente a CfT 158.0.8127.107
| | F5 (6,1) | CfT 158 | |
|---|---|---|---|
| motor-158.html (versión corregida) | todo ok | todo ok | = |
| UA | Chrome/158.0.0.0, Mac OS X 10_15_7 | igual (Headless) | = |
| Sec-CH-UA / fullVersionList | Not.A/Brand 24, Chromium 158.0.8127.107 | igual | = |
| platformVersion | 13.7.8 (mínimo fijo en Mojave) | 15.8.3 (SO real) | esperado |
| Accept de imágenes | `image/jxl,image/avif,…` | igual | = |
| Akamai/H2 | `1:65536;2:0;4:6291456;6:262144\|15663105\|0\|m,a,s,p` | igual | = |
| **JA4 (TLS)** | `t13d1516h2_8daaf6152771_806a8c22fdea` | `t13d1518h2_8daaf6152771_4980c97edce0` | **≠** |
| **JA4Q (QUIC)** | `q13d0311h3_55b375c5d22e_653d80c3fe9d` | `q13d0313h3_55b375c5d22e_eb028bd37c08` | **≠** |
| canPlayType VP9 | "" (h264ify a propósito) | probably | a propósito |

**Única diferencia de red, para MOTOR:** en TCP y en QUIC, la 158 envía dos extensiones TLS que F5 no envía:
**0x12e0 (4832)** y **0xca34 (51764)**. tls.peet.ws las marca como «Unknown extension». Las suites, los grupos, las firmas,
ALPS y el resto de extensiones coinciden. Por el número, 0xca34 parece la de Trust Anchor IDs; no lo he verificado. MOTOR
debe decidir si son funciones de BoringSSL o de `net` que la base 156 no trae o tiene apagadas, y si se añaden para que el
JA4 sea el de la 158.

El JA4Q se midió con un relé UDP local sin sudo. LuLu no deja salir al python de la 6,1, así que el relé solo guarda el
Initial y no hay conexión real; el ClientHello sale completo.

## F5: extensión con `minimum_chrome_version` 158
Extensión MV3 sin empaquetar (`--load-extension`):
- **app-f5: se carga** (el content script se ejecuta).
- app-f1f2 (declara 156), como control: **la rechaza** («Error al cargar la extensión»).

Faltaría probar la instalación desde la Web Store; si se quiere, la hace Titín a ojo.

## Estado
- Checkout `b2-porte-mac`: Chromium en `funciones-f1f2` y brave en `f5-declarar-158`, con los parches y el ajuste de V8.
  Para volver a la 3.2.3: `local/323-chromium` y `local/323`, `apply_patches` y el ajuste de V8.
- Datos y guiones en `~/proyectos/softmac/temp/local25/{f1f2,f5}/` (7,1). La 6,1 está libre.
