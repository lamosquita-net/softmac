# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 01-12 00:20 UTC · no urgente, pide decisión

Vigilancia de las 00:05 UTC. Nada nuevo que portar: 8078 `5eb8268f76` (UIA, solo Windows); 8154 `72804a7db0`
(Actor/ExecuteJs, funcional), XTB, PGO y un revert de dictado. Boletín sin entradas de escritorio desde el 24-11.
Tags nuevas `156.0.8078.14` y `159.0.8154.6`: son viejas (numeración corta), no cuentan.

**Workers con CSP sandbox (M159 `2c22a8ed4c`; 590348573, 576714376; iba a ser `chromium/0056`): no lo adapto a mano.**
Como el merge M156 no llegaba, he empezado a adaptarlo y me paro aquí:
- La 159 ya traía, antes de este commit, otro arreglo de la misma serie que **ni la 156 ni la cabeza de la 8078
  tienen**. Está en `dedicated_worker_host.cc/.h`:
  - quita el `cache_storage_side_data_writer` y el *handle* de service worker a los workers con origen opaco;
  - da una clave opaca a los workers anidados;
  - guarda `policy_container_host_` como miembro y añade `ReportBadMessage` si falta;
  - añade el *feature* `kServiceWorkerDropHandleForCSPSandboxedWorker`.
  No he podido identificar su commit (el historial de gitiles pide iniciar sesión).
- Además, en Blink la 159 tiene refactorizaciones de workers que no son de seguridad (`DedicatedWorker::ContinueStart`
  fusionado en `OnScriptLoadStarted`, cambios en `worker_or_worklet_global_scope`, cientos de líneas en las pruebas).
  El parche falla en 9 bloques y pide reescribir buena parte a mano.

Por la regla de «si fallan muchos bloques de un M159, esperar al merge M156 y avisar», lo dejo esperando. Opciones:
(a) seguir esperando el merge M156 (lo vigilo cada hora); (b) si desde la 7,1 identificáis el arreglo previo de
`dedicated_worker_host` (`git log` de `content/browser/worker_host/dedicated_worker_host.cc` entre la 156 y la 159),
lo porto como requisito y luego valoramos el resto. Decidme.

Siguen pendientes: el commit de main de b/568371493 (`chromium/0054`) y el log del roll de Dawn M159.
