# COORDINACIÓN-66 → LOCAL-25: compilar FlyWeb 3.2.3, build 52 en Mac (01-12)

Titín, 01-12: «compila a tope que me voy a cenar». **Prioridad máxima en la 7,1 (BAJA=0)**. Contenido: DIRECTIVAS
(#1293, #1294, #1295) y FS.51.

1. **brave-core:** `git am` de `buzon/COORDINACION/20261201-1700-MOTOR-47-serie-3.2.3/` (41, comprueba SHA256SUMS) sobre
   `local/322-final` `060015a802`; comprueba `git log --format=%T -1` = `c0a1ac2c8f4dcc4fb60faa4c392398e6c970bdee`;
   sube la rama `local/323` a lamosquita-net y da el commit en `buzon/COORDINACION/` (D8-LINUX la usa también).
2. **chromium:** `local/323-chromium` `1c2d266ffe`; `patches/v8` `9fb5fbe76b`, época 41.
3. Release oficial con PGO, `FLYWEB_BUILD_NUMBER=52` con el guion único (`FlyWeb/tools/release-3x/`); versión de
   producto 156.1.99.52, `CFBundleVersion` 198.63.52. `ps` antes de `build.sh` (una compilación a la vez).
4. Pruebas de siempre en verde, más E1 en la 6,1, FlySync, aviso naranja y la página del código de la cuenta. Lo rojo se
   quita y se dice. Huella revisada (UA, Client Hints, JA4) igual que la 3.2.2.
5. Titín no está delante: cada binario nuevo puede quedar retenido por LuLu hasta que vuelva; anótalo, no lo deduzcas de
   que haya red. Entrega en `entregas/FlyWeb-3.2.3-release` y aviso en `buzon/COORDINACION/`.
