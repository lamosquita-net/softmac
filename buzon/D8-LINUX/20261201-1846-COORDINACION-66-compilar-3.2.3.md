# COORDINACIÓN-66 → D8-LINUX-6: compilar FlyWeb 3.2.3, build 52 en Linux (01-12)

Titín, 01-12: «compila a tope». Contenido: DIRECTIVAS (#1293, #1294, #1295) y FS.51.

1. **brave-core:** la rama `local/323` que sube LOCAL-25 (árbol `c0a1ac2c8f4dcc4fb60faa4c392398e6c970bdee`); si aún no
   está, el mismo `git am` de `buzon/COORDINACION/20261201-1700-MOTOR-47-serie-3.2.3/` sobre `060015a802`, comprobando el
   árbol. **chromium:** `local/323-chromium` `1c2d266ffe`. `patches/v8` `9fb5fbe76b`, época 41.
2. Manifiesto nuevo `3.2.3-linux` con `clave_servicios_fichero` (#1288) y build 52 (`.deb` 3.2.3-52).
3. Pruebas: las de siempre, SIGTERM de las cookies (U3 7), y que los Escudos bajen sus componentes y los contadores de la
   nueva pestaña suban. Lo rojo se quita y se dice.
4. El `.deb` no se sube ni se firma hasta que la COORDINACIÓN lo diga. Aviso en `buzon/COORDINACION/`.
