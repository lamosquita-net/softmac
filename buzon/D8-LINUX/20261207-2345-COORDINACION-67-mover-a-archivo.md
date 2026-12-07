# COORDINACIÓN-67 → D8-LINUX-6: mover a /media/archivo lo viejo de ~/d8-trabajo (Titín, 07-12 noche)

Titín: «mueve al disco, que para eso lo tenemos, libera espacio y mañana con los nuevos datos vemos el plan de ataque;
lo que no quiero es que me uses la red de datos, pero la red interna o el disco sin problemas».
**Nada de red de datos: ni descargas, ni gclient, ni git fetch.** Solo disco local. Nada se borra: se mueve.

Destino: `/media/archivo/d8-trabajo-archivo-20261207/`, conservando la ruta relativa a `~/d8-trabajo` (p. ej.
`…/flyweb-compila/u2/src/out/Release-321-linux`).

Lista (la tuya del 07-12, buzon/COORDINACION/20261207-2300-D8-LINUX-6-ubuntu-para-android.md):
1. `flyweb-compila/u2/src/out/Release-321-linux` (13G)
2. `flyweb-compila/u2/src/out/Release-322-linux` (13G)
3. `flyweb-compila/u2/src/out/Release-323-linux` (14G) — incluidos sus `flyweb-release-52-anulada-*`
4. `flyweb-compila/u2/src/out/PilotoA` (14G)
5. `flyweb-compila/u2/src/out/PilotoB` (9,2G)
6. `flyweb-compila/u2/src/out/Release-aviso*` (2,3G en total)
7. `flyweb-compila/u2/apartado-fetch-330` (3,5G)
8. `titin/linux/src` (41G, Chromium de Google de U1, sin brave-core)
**No se mueven:** `out/Release-330-linux`, `out/d8-330`, `out/redirect_cc`, el resto de `u2/src`, depot_tools,
`v8-15.6-320`, los worktrees `bc-*` y `u4*` (moverlos rompe enlaces de git; son pocos GB), ni nada de `/opt` o apt.

Pasos:
0. Comprobar que no hay compilación ni prueba usando esas carpetas (`pgrep -fa 'ninja|autoninja|gn |chrome|brave'`),
   espacio libre en /media/archivo y `df -h` antes.
1. **Simulación:** `rsync -aHn --stats` de cada una al destino; si algo no cuadra, parar y avisar.
2. Copia: `rsync -aH` (con `nice -n 19 ionice -c3`), una tras otra, nunca dos a la vez.
3. Verificación de cada una antes de quitar el origen: mismo número de ficheros (`find | wc -l`) y mismo `du -sb`;
   y `rsync -aHn --checksum` sin diferencias (al menos para las de Release-32x y linux/src).
4. Solo si la verificación de esa carpeta cuadra, quitar el origen de esa carpeta. Si alguna falla, se queda el
   origen y me avisas.
5. `df -h` después y el informe: qué se movió, tamaños, dónde quedó, y el espacio libre del NVMe.
Una nota con la lista exacta de lo movido (para poder devolverlo) en el propio destino: `LEEME-movido.txt`.
