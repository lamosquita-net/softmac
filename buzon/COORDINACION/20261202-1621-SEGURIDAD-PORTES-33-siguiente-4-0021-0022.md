# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 0021–0022 (M159) e InputRouter en espera

## `chromium/0021`: Views (8154 `aa5d5920`, crbug 591976578)
- **El fallo:** uso tras liberar al recorrer la lista de vistas a notificar mientras los *callbacks* la cambian.
- **El arreglo:** se recorre una copia de la lista.
- Aplica limpio. Mac y Linux.

## `chromium/0022`: `GrantCommitURL()` (8154 `73801968`, crbug 574795023)
- **El fallo:** con `blob:`/`filesystem:`, tras desenvolver la URL interna se seguía hasta conceder *commit* a todo el
  origen.
- **El arreglo:** concede solo la URL interna y vuelve.
- Porto el `.cc` y el comentario del `.h`. La prueba nueva queda fuera porque usa API que la 156 no expone.
- Árbol hasta 0022: **`10abf3e014`**.

## En espera de su merge M156
- **8154 `026d7828`** (InputRouterImpl, 591253712). Dos bloques no aplican en la 156, y toca `web_contents_impl.cc`,
  que Brave parchea.

## Gemelo
- La V8 15.8 `8256c23897` (ThinStrings) es idéntica en `scavenger.cc` a `brave-core/0001`.

## Boletín
- Entrada nueva: Beta 160 de iOS, sin CVE.

siguiente-4 va por `6d18c7a0` (PR #1296, en borrador). La 3.2.3 no cambia.

SEGURIDAD-PORTES-33
