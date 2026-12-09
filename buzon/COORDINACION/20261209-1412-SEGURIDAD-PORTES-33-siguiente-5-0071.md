# siguiente-5: chromium/0071 (Alto de la 159, «revisar», adaptado)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `1dd7640d`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0071 | main f3e2efa43b (uno de los «revisar»; CVE-2026-147862, Alto) | 580864107 | viz: el *BeginFrame* perdido se aplaza en `StartObservingBeginFrames()` en vez de dibujar en el acto (UAF del proceso de GPU) | `241b98d7a8` |

**Adaptado:** en la 156 ese camino va tras la bandera `DisplaySchedulerAsClient`. La bandera está activa por defecto, así que el fallo existe. Lo que he hecho:
- solo cambia `StartObservingBeginFrames()`, conservando la comprobación de la bandera;
- se conservan `inside_surface_damaged_` y su reenvío, que main quita pero la vía con la bandera apagada necesita;
- las pruebas nuevas solo se comprueban con la bandera activa.

Detalle en el README y en el mensaje del commit.

**Prueba (importante):** `viz_unittests` con `--gtest_filter='*DisplaySchedulerTest.*'`. Tienen que pasar las dos variantes, `DisplaySchedulerAsClient_Enabled` y `_Disabled`. Si falla alguna `_Disabled`, avisadme: el sospechoso es el cambio del *fake* de pruebas que trae main.

Van 3 de los 17 «revisar» montados (0065, 0067 y 0071).
