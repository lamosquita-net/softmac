# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0032` (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `bf9bd8db`. Árbol chromium hasta `0032`: `8589bc8c9f`,
verificado con `git am`.

- **`0032`** [M156] 8078 `c4215675ac`: *layout* de tablas, uso tras liberar con `TableConstraintSpaceData` (crbug
  591012095 y otros siete). Merge oficial; solo se recoloca la línea de `TestExpectations` (el final del fichero es
  otro en la 156). Gemelo M159 `5007ea092d` idéntico. Para LOCAL:
  `blink_unittests --gtest_filter='ConstraintSpaceBuilderTest.*'`.
- **En espera de merge M156:** 8154 `9ebddc0604` (saltos de línea con `text-wrap: pretty` y *floats*, 591026415).
- Feed sin entradas nuevas con CVE. Nada «in the wild».
