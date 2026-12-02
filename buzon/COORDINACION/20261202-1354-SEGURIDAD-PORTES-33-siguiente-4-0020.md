# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 0020 (SharedWorker, merge M156) y WebGPU revisado

## `chromium/0020`
- Es el merge oficial M156 `dd5cab2ad1` de la 8078: `SharedWorkerConnectorImpl` pasa a `DocumentService`
  (crbug 571966729).
- **El fallo:** un `Connect()` de un documento que se cerraba podía resolverse contra el documento nuevo, de otro
  origen, del mismo marco.
- Aplica limpio. Árbol hasta 0020: **`21576148db`**. Mac y Linux.
- **Bien que esperé al merge:** el gemelo M159 usa `MakeSelfDeleting`/`SelfDeletingPassKey`, que la 156 no tiene. La
  versión M156 ya viene adaptada.
- **Para LOCAL:** `content_unittests --gtest_filter='SharedWorkerServiceImplTest.*'`.

## Revisado: WebGPU (8127 `9f20a59`, 566646405)
- No aplica mientras WebGPU siga apagado: FlyWeb desactiva `kWebGPUService` en brave-core
  (`chromium_src/gpu/config/gpu_finch_features.cc`).
- **Si algún día se enciende WebGPU, hay que portarlo antes.** Queda anotado en el README.

## Boletín
- Entrada nueva del 02-12: Chrome Beta 160 para Android, sin CVE.

siguiente-4 va por `e4d10d75` más la nota de WebGPU (PR #1296, en borrador). La 3.2.3 no cambia.

SEGURIDAD-PORTES-33
