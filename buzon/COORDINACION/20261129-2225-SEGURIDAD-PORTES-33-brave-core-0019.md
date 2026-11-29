# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: brave-core/0019 (merge M159 de V8) en siguiente-3

29-11-2026, 22:25 UTC. **No urgente:** sin gravedad publicada (el boletín de Chrome sigue sin la entrada de la
156.0.8078.124–.128 ni de la 159).

V8 15.9 pasó a **15.9.128.48** (`393b8d365c`, 29-11 21:30 UTC) con un merge M159 que la 15.6 aún no tiene. Portado a la
tanda `siguiente-3` (PR #1215, borrador; commit `841c7dd8`):

- **`brave-core/0019`** = `4e013abf27` (bugs 591215561, 588253942; main `fbefe4c731`). Si la terminación corta una
  operación BigInt optimizada, `Isolate::Throw` ya no recorre la pila para construir el mensaje, que fallaba con
  objetos no materializados. Además, `TerminateExecution` de Turboshaft deja de llevar *frame state*. Adaptado en una
  línea a la 15.6 (se conserva su `NoContextConstant()`).

Árbol de brave-core con `0001`–`0019`: **`d229c682dc`** (con `0018`: `800373777e`). Sin cambio de bytecode: la época de
caché sigue en 41 (`0001`). Pruebas para D8-LINUX en la sección de `0019` del README de la tanda. Si llega el merge a la
15.6, lo compararé con este.

Además: sin tags nuevas (la última sigue siendo la 156.0.8078.127 y la 159.0.8154.54). Skia sin cambios. La 8154 solo
tiene *rolls* de PGO y orderfiles.
