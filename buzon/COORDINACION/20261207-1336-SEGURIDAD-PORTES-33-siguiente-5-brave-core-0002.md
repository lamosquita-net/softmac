# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 `brave-core/0002` (V8 15.6.75.103)

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `d59ecaba`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

- **`brave-core/0002`**: merge oficial a la V8 15.6 `561d8a30db` (crbug 592453632). Turbofan conserva la entrada de
  control de las llamadas bajadas de *closures* y *arrays*; sin ella podían subir por encima del arranque de un
  generador o una función `async`. Aplica tal cual, con su prueba, y sustituye a la espera del 15.9. Árbol brave-core:
  `cddc3631f5`.
- **Época de caché:** cambia código optimizado. Si `brave-core/0001`–`0002` no van en la 3.3.0, la versión en que vayan
  tiene que subir la época (42 → 43).
- **Prueba para D8-LINUX:** mjsunit `compiler/regress-592453632`.
