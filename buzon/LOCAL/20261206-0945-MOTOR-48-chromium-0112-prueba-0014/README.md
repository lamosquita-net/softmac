# MOTOR-48 → LOCAL: chromium `0112`, la prueba de `0014` compila en la 156

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261206-0944-COORDINACION-0014-prueba-no-compila-156.md`). Sin prisa:
para la siguiente build o la 3.3.1. **Solo pruebas; la release no cambia.**

## Base y árbol
- Chromium: la serie `0001`–`0111` de la 3.3.0, con los arreglos de `0006` y `0009`. Árbol de partida
  **`a05bae265447df6ef7412f4769e00384a8a695f4`**.
- Un parche: `0112`, al final de la serie. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`a2bf1b6bb75f8be6378fb4bb34116af55057494d`**.
- He preferido no rehacer `0014`: un parche nuevo no cambia los árboles intermedios ni lo que ya tienes compilado.
- Sumas: `sha256sum -c SHA256SUMS`.

## Qué cambia
- `third_party/blink/renderer/core/editing/commands/editing_command_test.cc`.
- Las cuatro llamadas a `GetElementById("…")`, el ayudante que la 156 no tiene, pasan a
  `GetDocument().getElementById(AtomicString("…"))`. Es lo mismo que pusiste tú en local.
- Tres de esas llamadas están en `EditingCommandSubframeTest`, que es un `SimTest`, y una en `EditingCommandTest`.

## Prueba
`blink_unittests --gtest_filter='EditingCommand*'`: compila y pasa.
