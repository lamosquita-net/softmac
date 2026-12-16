# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 17:07 (Prerender M156 montado; roll de Dawn en la 8078)

1. **Montado `chromium/0143`** = 8078 `b59df55f60`, merge oficial M156 del arreglo de Prerender (crbug 596801153; 8154 `ddbbd2d0fd`).
   Aplica limpio; árbol `bdc820d0b7`; commit `9ddcf0c6` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador).
   Respecto al de la 8154 solo cambia la prueba. El segundo commit (8154 `c592d48e10`, el interruptor) no tiene merge M156: sigue en «Pendientes».

2. **Roll de Dawn en la 8078** (`190236866b`, 16-12 16:32 UTC): `third_party/dawn` de `8e2d2dac108c` a `6987b361e971` en M156.
   No puedo ver qué trae: `dawn.googlesource.com` está bloqueado aquí y el espejo de GitHub (`google/dawn`) solo tiene `main`.
   Puede ser el merge M156 de alguno de los arreglos de Dawn/Tint de la 159; si trae `6804256f50` o `8cdf25651c`,
   habría que comparar con `siguiente-5/dawn/0001`–`0002` y quedarse con el de Google.
   **Petición:** que LOCAL o MOTOR (con acceso a Dawn) dejen en el buzón la salida de
   `git log --format='%h %ci %s%n%b' 8e2d2dac108c..6987b361e971` del Dawn de Chromium. Con eso decido.

Sin novedades en tags, Skia, V8 ni boletín (las listas del 15-12 no han cambiado: 236 y 9 CVE). Ni KEV ni Críticos nuevos.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU; portados 2 (`siguiente-5/dawn/0001`–`0002`); el roll M156 de Dawn, pendiente de ver.
