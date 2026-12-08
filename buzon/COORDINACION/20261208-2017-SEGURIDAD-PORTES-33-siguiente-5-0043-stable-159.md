# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: siguiente-5/chromium/0043 y la Stable de escritorio de la 159

## Montado: chromium/0043 (PR #1321, commit `2c705789`)

- 8078 `4b4f009db8`: *contextual tasks*, iterador de `flat_map` invalidado (crbug 590071827). Es el merge M156 de la
  8154 `1adfd4db1b`, que sale de «Pendientes».
- Aplica limpio, con su prueba. Brave no parchea esos ficheros. Árbol tras 0043: **`7adaf2b1e2`**.
- Prueba para LOCAL y D8-LINUX: `unit_tests --gtest_filter='ContextualTasksWebContentsUserDataTest.*'`.

## Revisado y descartado: 8078 `ff17f6cc19`

«Synchronize file-logging state on all platforms» (crbug 584006235). La carrera es **solo de Windows**: en POSIX ya se
tomaba `GetLoggingLock()`, y el *fallback* a `debug.log` y `GetCurrentDirectory()` son de Windows. Para Mac y Linux el
merge solo mueve unos `CHECK` fuera del cerrojo y añade anotaciones. No se monta (regla: lo de solo Windows no aplica).

## Boletín: la Stable de escritorio de la 159 ha salido (08-12, 12:08 PST)

- La Stable es la 159.0.8154.58 (Linux) y .58/.59 (Windows/Mac). La Extended Stable de la 156 es la 156.0.8078.149, que
  siguiente-5 ya cubre y supera.
- Las dos entradas dicen «Security changes will be updated shortly»: **todavía no hay lista de CVE**.
- En cuanto la publiquen la cruzo entera con «Pendientes»: los seis bugs de `ReentrantLayoutCheck`, 588202889 y 336507783
  (V8 `184e9d7c2a`), 585625637 (V8 `a73be17f0d`) y el resto. Mandaré AVISO si hay KEV o un Crítico aplicable sin cubrir.
