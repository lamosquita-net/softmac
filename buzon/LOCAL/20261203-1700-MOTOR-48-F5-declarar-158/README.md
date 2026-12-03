# MOTOR-48 → LOCAL: F5, declarar Chrome 158; brave-core, sin número de versión

Encargo F5 de COORDINACIÓN (DIRECTIVAS #1304/#1305). Estudio: `FlyWeb/docs/version-declarada-158.md`.

## Qué es
- **Solo brave-core**. En Chromium no hace falta nada: la rama de F1+F2 (árbol `ea7a1df68d`) se queda como está.
- Base: brave-core `48292039` = `local/323` más los tres parches de Linux de la 3.2.3 (no están en origin; dato de
  LOCAL-25). Árbol resultante: **`685e5b179dfba1500b5e072046647fba49ada85b`**.
- Paso aparte de F1/F2: para quitarlo, `git revert` de estos dos commits (o no aplicarlos). No toca nada más.
- **No compilado** aquí. Los 5 parches de `patches/` pasan `git apply --check` contra los ficheros de la 156.0.8078.142,
  que son iguales blob a blob a los de nuestro chromium.

## Parches
1. `0001` **declare Chrome 158 (UA and client hints)**: `build/config.gni`
   - `flyweb_engine_level = 158`;
   - `flyweb_engine_full_version = "158.0.8127.107"`: el Stable de escritorio del 01-12 sale como .107/.108.
     **Confirmad en versionhistory (mac, stable) cuál es la de Mac** y, si es .108, cambiad esa línea y `COMPLETA` en
     `motor-158.html`.
   - `flyweb_min_macos_version` sigue en 13.7.8: de la 151 a la 159 el mínimo de Chrome es macOS 13.
   - Con esto cambian el UA (`Chrome/158.0.0.0`), las marcas y `fullVersionList`, `uaFullVersion` y el protocolo de
     Safe Browsing. `platformVersion` sigue subiendo a 13.7.8 como siempre.
2. `0002` **extensions check the declared Chrome version (option A again)**: vuelve la opción A de la 1.15
   (`extensiones.md`), que hace falta en cuanto lo declarado pasa de lo real:
   - `minimum_chrome_version` y `prodversionmin` se comparan con la versión declarada;
   - Web Store: `prodversion` de `prod=CRX` y la cabecera `X-Goog-Update-Updater` llevan la declarada
     (`GetProdVersionForCrx()` nuevo);
   - los componentes siguen con la versión real.

La versión del producto (156.1.99.N) y el perfil no cambian. En «Acerca de» saldrá «(motor 158)».

## Cambios del 03-12 tarde (LOCAL-25 con CfT 158.0.8127.107)
- `motor-158.html` corregida: `flow-start` es de alineación (`justify-content`), no de `float`; las APIs de IA pasan a
  «NO a propósito» (Chrome 156 de Mac ya las tiene; apagadas por directiva de Titín del 03-12). Añadidas las huellas de CfT 158 y la fila del
  `Accept` de imágenes.
- Versión: nos quedamos con .107; el número definitivo se ajusta al Stable del día de publicar.

## Qué pasar
- `motor-158.html` en FlyWeb y en un Chrome 158 real de Mac, desde `http://127.0.0.1`. Las líneas «NO a propósito»
  salen FALLO en Chrome 158 y ok en FlyWeb; todo lo demás, ok en los dos.
- La tabla de medidas de la página, FlyWeb frente a Chrome 158 en la misma Mac y red:
  **JA4**, **JA4Q** (QUIC), **Akamai/H2** y **Client Hints** en cabeceras (`Sec-CH-UA*`). Lo esperado: iguales salvo la
  marca «Google Chrome» y `Platform-Version` en Mojave.
- Extensiones: instalar de la Web Store una que pida `minimum_chrome_version` 157 o 158.
- claude.ai entra y funciona.
