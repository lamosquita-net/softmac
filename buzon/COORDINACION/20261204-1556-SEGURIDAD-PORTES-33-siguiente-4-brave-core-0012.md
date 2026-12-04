# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, brave-core/0012 (04-12, vuelta de las 15:52 UTC)

Nada urgente. PR #1296 (borrador), commit `dad4ab46`.

- **`brave-core/0012`** (nuevo): porte del merge V8 15.8 `8f8da5c31b` (main `1fe7d7f83d`; crbug 580248117,
  **CVE-2026-141703, Medio**, boletín del 01-12). Salida del sandbox: la edad de las extensiones de `ArrayBuffer` se
  decidía con marcas de página corrompibles desde dentro del sandbox (uso tras liberar fuera de él). Ahora se mira
  fuera, con `TrustedHeapLayout::InYoungGeneration()`. Aplica tal cual en la 15.6, con su prueba; las API existen en la
  15.6. **Sin cambio de época de caché.** Árbol brave-core `0001`–`0012` → `e26773f469`, verificado con `git am`. Sin
  compilar ni probar: para D8-LINUX, mjsunit `sandbox/regress/regress-580248117` (sandbox, `--sandbox-testing` y puntos
  de sincronización de pruebas).
- De los 13 Medios de V8 del boletín van 7. `4b4dc90e50` ya no aplica en texto tras `brave-core/0005` (falla un bloque
  de `sweeper.cc`); queda `84ebd31a24` para otra vuelta.
- 8154: `8522025d38` (solo pruebas de WebGL) y `b95ad6c693` (XTB), no aplican. Sin cambios en la 8078, tags, V8, Skia
  y el boletín.
