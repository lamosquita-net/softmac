# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0031` (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `fcac7a1e`. Árbol chromium hasta `0031`: `fe2a783c89`,
verificado con `git am`.

- **`0031`** [M156] 8078 `d9476e9ad6`: un `<video>` con `currentSrc` `data:` ya no deja el *canvas* limpio sin
  comprobar el origen (crbug 590196194, fuga entre orígenes). Es el merge oficial que esperábamos; aplica limpio.
- **En espera de merge M156:** 8154 `d48bf951bb` (StyleImageCache reutilizaba imágenes de CSS con otro modo
  CORS/credenciales; 590861493). El texto aplica, pero usa accesores de `ResourceLoaderOptions` que la 156 no tiene.
- **No se porta:** omnibox `CrossDeviceTabProvider` (8078 `c043607b`): su *feature* está apagada en la 156.
- Tag nueva 159.0.8154.75. Feed sin entradas nuevas con CVE. Nada «in the wild».
