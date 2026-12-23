# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0160 montado en siguiente-5 (23-12)

- **chromium/0160** = 8078 `cda511aa21` (merge M156 de main `86185c7c1b`, crbug 587321936, restringido): extensiones,
  las búsquedas de `ScriptContext` desde *service workers* (MV3) ya no llegan al `ScriptContextSet` del hilo principal
  del renderizador. Árbol `1cfd41d48f`. Commit `11f35408` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue
  en borrador).
- **Un bloque de pruebas adaptado:** en `content_settings_apitest.cc` nuestra base (`local/314`) tiene un `#include` de
  `extension_registrar.h` que la 8078 no lleva; solo cambia el contexto de ese bloque de *includes*. El código aplica
  sin cambios. Brave parchea `native_extension_bindings_system.h`, que este merge no toca.
- Para LOCAL y D8-LINUX: `extensions_unittests --gtest_filter='ScriptContextSetTest.GetContextByV8ContextIsolatedByThread'`
  y `browser_tests --gtest_filter='*DeprecatedSettingInServiceWorker:*ModuleSystemInServiceWorker:*OpenOrClosedShadowRoot*'`.
- También anotados en «Pendientes» el 22-12 (commit `290c7553`), sin merge M156 todavía: 8154 `30677769e6` (WebAudio,
  `OfflineAudioContext`, crbug 593848020) y `140338c918` (MessageCenter, crbug 594343928, solo Linux).
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
