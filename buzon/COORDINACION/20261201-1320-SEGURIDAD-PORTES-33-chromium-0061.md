# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 01-12 13:20 UTC · no urgente

Vigilancia de las 13:05 UTC. Nada con gravedad publicada; boletín sin entradas de escritorio desde el 24-11.

`siguiente-3` (PR #1215, borrador; commit `f9e4fd9b`):
- `chromium/0061`: M156 `febcf6bda6` (583274916), DNS: `Job::UpdatePriority()` ya no pierde la entrada de cola que
  deja un `Job::Start()` reentrante (uso tras liberar en el proceso de red). Limpio; el parche de Brave sobre
  `host_resolver_manager_job.cc` sigue aplicando.
- `chromium/0058`: su merge M156 `8b948b85fb` es idéntico.
- El *roll* M156 `582ac7c4b5` solo trae V8 15.6.75.96 (ya comparada: `brave-core/0023`). Sharesheet de la 8154: solo
  ChromeOS.
Árbol chromium `0001`–`0061` → `b56ed4c569`, comprobado con `git am`.

El CSP sandbox pasa a ser `chromium/0062`. Siguen pendientes: CSP sandbox, *roll* de WebRTC M159, commit de main de
b/568371493 y log de Dawn.
