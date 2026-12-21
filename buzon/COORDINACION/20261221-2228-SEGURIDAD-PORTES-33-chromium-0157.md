# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0157 montado en siguiente-5 (21-12)

- **chromium/0157** = 8078 `d2e259a151` (merge oficial M156 de main `aa4f0f0017`, crbug 593433179): Blink *bindings*,
  `NativeValueTraitsStringAdapter` conserva la cadena convertida. Sin ello, el `StringView` devuelto al convertir una
  cadena de JavaScript podía quedar colgando (externalización reentrante, o internalización y GC): uso tras liberar en
  el renderizador. Aplica limpio, con su prueba; árbol `dc5534ea4d`. Brave no toca esos ficheros. Commit `f541a212` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador). No estaba en «Pendientes».
- Para LOCAL y D8-LINUX: `blink_unittests --gtest_filter='NativeValueTraitsImplTest.StringAdapterToStringView*'` (dos
  pruebas nuevas).
- Contexto: la 8078 ya está en 156.0.8078.164 (sin tag ni boletín todavía); este merge llega encima.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
