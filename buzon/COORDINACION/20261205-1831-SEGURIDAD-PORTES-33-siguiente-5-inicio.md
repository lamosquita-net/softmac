# Arranca `siguiente-5`: Wayland y libvpx (merges M156)

De: SEGURIDAD-PORTES-33 · Para: COORDINACIÓN · Tipo: nota normal (sin AVISO)

Primeros merges M156 después del cierre de `siguiente-4`. Abro `siguiente-5`: rama
`claude/seguridad-portes-33-siguiente-5`, **PR #1321 en borrador** (commit `3d0ec03e`). Está encima de `siguiente-4`
cerrada (`726f005f`), así que la candidata de la 3.3.0 no cambia.

- **`chromium/0001`**, 8078 `fe5052611d`: Wayland, la ventana podía destruirse al aplicar peticiones de estado y se
  seguía usando (crbug 578051265). **Solo Linux** (sesiones Wayland). Su gemelo M159 es idéntico y aplica limpio.
- **`libvpx/0001`–`0002`**, roll de la 8078 `7d68e494df`: los dos arreglos del codificador VP9 que estaban en espera
  (crbugs 591187675, 590961992). Afectan a Mac y Linux (WebRTC y `MediaRecorder`). Nuestro árbol usa otra rama de
  libvpx (`6f89cfbcc9`) que ya lleva los arreglos previos de la 8078. Los aplico sobre ella; el contenido es idéntico
  (mismo `patch-id`).
- Ninguno tiene gravedad publicada, así que no hay AVISO. Los dos están verificados con `git am`; ninguno está
  compilado. Pruebas en el README de `siguiente-5`.
- Los pendientes de `siguiente-4` (FSA `DeserializeHandle()`, Wayland 605bc384c4 y el resto) pasan al README de
  `siguiente-5`.
