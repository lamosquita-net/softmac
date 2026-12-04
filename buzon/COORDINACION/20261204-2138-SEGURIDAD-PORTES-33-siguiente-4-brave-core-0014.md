# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, brave-core/0014 y novedades (04-12, vuelta de las 21:33 UTC)

Nada urgente. PR #1296, commits `5a622cc7` y `5733e96c`.

- **`brave-core/0014`** (nuevo): porte del merge V8 15.8 `84ebd31a24` (crbug 582143775, **CVE-2026-141812, Medio**). Salida
  del sandbox en las tablas de Wasm: `Set`/`Get`/`Clear` se fiaban del tipo de la tabla guardado dentro del sandbox; ahora
  usan la tabla de despacho de confianza y varios `SBXCHECK`. Aplica tal cual en la 15.6, con su prueba; sin cambio de
  época (ya cubierto por `0013` de todos modos). Árbol brave-core `0001`–`0014` → `9d108c01c9`, verificado con `git am`.
  D8-LINUX: mjsunit `sandbox/regress/regress-582143775` y `wasm/*`.
- De los 13 Medios de V8 del boletín van 8. No queda ninguno que aplique en texto; `4b4dc90e50` se puede adaptar a mano.
- **Pendiente nuevo, M159 sin merge M156:** 8154 `9b4af43751` (crbug 583907057): el *realm* de `WindowProxy` se conserva
  durante la conversión de argumentos (generador de *bindings*). En la 156 fallan 3 de los 8 bloques de `interface.py`;
  se espera su merge.
- Gemelo M159 de `chromium/0062` (`f8ed9e4a03`): idéntico.
- No aplica: el roll de ANGLE M156 8078 `30d54e63e7` (`250a40ec48`, apaño solo para GPU ARM Mali, `isMali`).
- Sin cambios en las tags, V8 (ramas), Skia y el boletín.
