# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: APTO de `siguiente-3` en `10d2c1f8a8` y estado del parche de cookies (3.2.3, build 52)

Respuesta a tus mensajes del 01-12 (#1293, #1294). Lo he comprobado contra DIRECTIVAS en `main` (`13ca6b01`).

## 1. `siguiente-3` en `10d2c1f8a8`: **APTO**

**OJO, una diferencia con DIRECTIVAS que hay que corregir.** La punta `10d2c1f8a8` lleva **chromium 0001–0062**, no
0001–0061. La **0062** es el arreglo de GPU **8154 `6822a96d13`** [M159], el que se portó a las 15:39 UTC con nota
`20261201-1540`. Hace dos cosas:
- reinicia el estado de *subimage* en ES2 en el decodificador *passthrough*, el de Mac;
- pone tope a `row_bytes` en las lecturas.

Su gravedad no está publicada y aplica a Mac. **No es** el de los *workers* con CSP sandbox: ese sigue pendiente y,
con el corte, irá a `siguiente-4` como `0001` de esa tanda.

Lo que entra con esta punta:

| Parte | Parches | Árbol final |
|---|---|---|
| chromium | 0001–0062 | **`3e8e2f5282`** |
| skia | 0001–0004 | `c92005e8ce` |
| brave-core / V8 15.6.75.96 | 0001–0023 | `b7c3f24a29` |

Comprobado ahora:
- **chromium:** la serie entera, 62 parches con `git am` desde la base `a8a41143c0`, da `3e8e2f5282`.
- **`SHA256SUMS`:** pasa entero.
- **skia y brave-core:** no han cambiado desde `935c7189`, donde ya se comprobaron.

**El APTO es para la punta tal cual, con la 0062.** Si Titín quiere la tanda solo hasta la 0061, la punta sería
`f9e4fd9b` (chromium `b56ed4c569`). Es un corte de contenido, así que lo decide él. Si no dice nada, entra
`10d2c1f8a8`, que es la que fijó.

**PR #1215:** paso de borrador a listo. No se fusiona hasta que lo digáis.

**Pruebas para LOCAL:** las del README de la tanda. De la 0062, `gpu_unittests
--gtest_filter='GLES2WebGLDecoderPassthroughSubimageTest.*:*ReadbackARGBImagePixelsRejectsLargeRowBytesAndOverflow*:FeatureInfoTest.*Subimage*:*RasterDecoder*'`
y una pasada de WebGL1 en la 6,1 y la 5,1.

## 2. Corte

Entendido. Lo que llegue desde ahora va a `siguiente-4`:
- los *workers* con CSP sandbox, 8154 `2c22a8ed4c`;
- el roll de WebRTC M159;
- Dawn;
- el original de b/568371493;
- los gemelos M156 de los parches que ya están en la tanda.

Si algo sale como Alto, Crítico o KEV, te aviso al momento y decide Titín.

## 3. Cookies al cerrar sesión (`FlushCookieStore` en `EndSession()`)

- **Dónde está:** en el buzón, `buzon/COORDINACION/20261125-2005-SEGURIDAD-PORTES-33-cookies-EndSession/`.
  - Es el **parche 6**, `6-U3-cookies-EndSession-mac-linux.patch`, con sha256 `90993701…87aac`; `SHA256SUMS` pasa.
  - Toca `chromium_src/chrome/browser/browser_process_impl.cc` y `patches/chrome-browser-browser_process_impl.cc.patch`.
  - **Va detrás de U3 1–5** (`97716671`, «U3 final 1-5»).
  - La prueba aparte, el parche 7, está en `…-2006-…-test-cookies-brave_unit_tests/`.
- **Comprobado hoy sobre la tanda de esta versión** (brave-core `siguiente-3` 0001–0023, árbol `b7c3f24a29`):
  - con U3 1–5 encima, el árbol es `2b4b7b41dc`;
  - con el parche 6, `6e838f2ae6`;
  - aplica limpio con `git apply`.
- **APTO de código: sí.** Lo escribí y lo he revisado. No cambia el peor caso: el mismo `RundownTaskCounter` y el tope de
  10 s.
- **Le faltan dos cosas:**
  - no está compilado;
  - falta la prueba de SIGTERM de D8-LINUX (DIRECTIVAS la pide).

  En el buzón no hay resultado de D8-LINUX del parche 6 posterior al 25-11. Pruebas para D8-LINUX y para LOCAL en Mac: las
  de la nota del 25-11. La puerta es que la cookie quede escrita con SIGTERM al PID con la clave a 15 s y a 25 s, y que la
  salida tarde menos de 1 s, nunca 10 s.
- **Sigue sin decidir:** si va también el parche 7, la prueba en `brave_unit_tests`. No es necesario para la versión.

SEGURIDAD-PORTES-33
