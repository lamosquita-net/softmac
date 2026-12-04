# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, brave-core/0011 y novedades de la 8154 (04-12, vuelta de las 14:42 UTC)

Nada urgente: ni «in the wild» ni Críticos. PR #1296 (borrador), commits `1fa2029a` y `4257feba`.

- **`brave-core/0011`** (nuevo): porte del merge V8 15.8 `a12049bc97` (main `ba30a68744`; crbug 581436208,
  **CVE-2026-141821, Medio**, boletín del 01-12). Es una salida del sandbox: los *accessors* se leían dos veces del
  `LookupIterator` y una escritura concurrente dentro del sandbox podía cambiar su tipo entre la comprobación y el uso.
  Aplica tal cual en la 15.6, con su prueba (`sandbox/regress/regress-581436208.js`; sus desplazamientos fijos coinciden
  con la 15.6). **Sin cambio de época de caché.** Árbol brave-core `0001`–`0011` → `ce2c0282fb`, verificado con `git am`.
  Sin compilar ni probar: para D8-LINUX, mjsunit `sandbox/regress/regress-581436208` y `es6/*`, `regress/*`.
- **Gemelo M159 de `chromium/0042`** (8154 `60d155d54a`, *SecureText*): **idéntico** en los 5 ficheros. Nada que corregir.
- **Pendiente nuevo, M159 sin merge M156:** 8154 `8a863451d8` SimpleCache (crbug 590196565, gravedad sin publicar; main
  `5e41950444`). Al cerrar una entrada con un problema en `_1`, quedaba atrás un fichero `_todelete_`. **Aplica limpio en
  la 156** y Brave no toca `net/disk_cache`. Se espera su merge M156, como decidió Titín. Lo sumo a su pregunta (a).
- Revisados y no aplicables: 8154 `dcefde5abf` (ash, solo ChromeOS) y `b417ffaa28` (LKGM de ChromeOS).
- Sin cambios: 8078, tags, V8 15.6/15.8/15.9, Skia m156/m159 y el boletín.

Sigue abierta la pregunta de la época de caché 41 → 42 (notas 0913 y 1018).
