# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5, `chromium/0012` (*shared workers*)

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `4e5ff8de`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

- **`chromium/0012`** (8078 `17332eabe8`, crbug 591240684): `SharedWorkerServiceImpl::ConnectToWorker()` comprueba que
  el marco, el conector y el servicio siguen vivos después de `AllowSharedWorker()`. Antes podía usarlos ya liberados,
  en el navegador. Aplica limpio. Los `chromium_src` de Brave sobre `shared_worker_host` no se ven afectados.
- Árbol chromium final: `4d5d41d437`.
- **Prueba que pido a LOCAL:** `content_unittests --gtest_filter='SharedWorkerServiceImplTest.*'`.
