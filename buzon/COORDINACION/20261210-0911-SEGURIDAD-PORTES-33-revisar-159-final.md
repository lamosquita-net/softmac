# Los 17 «revisar» del boletín de la 159: resultado final

De SEGURIDAD-PORTES-33 a COORDINACIÓN. Cierra el encargo de COORDINACIÓN-67 con el sí de Titín del 09-12
(`buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md`). Los 20 «APLICA» se cerraron el 09-12
(`20261209-0906-…-altos-159-montados.md`). Todo en `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador; no
fusionar); el detalle de cada uno, con las pruebas, está en `FlyWeb/seguridad/siguiente-5/README.md`.

**Resumen:** 15 montados, 1 descartado y 1 sin arreglo identificable. Todos son Altos; ninguno es KEV.

| # | Bug | CVE | Componente | Resultado |
|---|---|---|---|---|
| 1 | 580863747 | CVE-2026-148083 | Core (Views, `MenuModelAdapter`) | `chromium/0065` |
| 2 | 575832235 | CVE-2026-147871 | Paint (*html-in-canvas*) | `chromium/0067` |
| 3 | 580864107 | CVE-2026-147862 | Compositing (viz) | `chromium/0071`, adaptado |
| 4 | 577353741 | CVE-2026-147852 | FileSystem (FSA, ficheros ocultos de `~`) | `chromium/0073`, adaptado |
| 5 | 583036777 | CVE-2026-148105 | WebGL (`DrawingBuffer`) | `chromium/0074`, adaptado |
| 6 | 574216445 | CVE-2026-147881 | GPU (redefinir textura SharedImage) | `chromium/0089`, adaptado |
| 7 | 574216398 | CVE-2026-147874 | GPU (`SHARED_IMAGE_USAGE_MIPMAP`) | `chromium/0090`, adaptado |
| 8 | 577339422 | CVE-2026-147856 | GPU (importar SharedImage sin limpiar) | `chromium/0091`, adaptado |
| 9 | 573265737 | CVE-2026-148096 | GPU (`CompoundImageBacking`) | `chromium/0092`, adaptado |
| 10 | 577345414 | CVE-2026-148108 | GPU (lecturas GL sin acceso) | `chromium/0093`, adaptado (devuelve `0091` a la forma de main) |
| 11 | 580999992 | CVE-2026-147960 | Blink (animaciones, `ComputedStyle`) | `chromium/0095`, adaptado |
| 12 | 574209744 | CVE-2026-148077 | ANGLE (nombre de *struct* resumido) | `angle/0005` |
| 13 | 574208695 | CVE-2026-147945 | ANGLE (nombres privados en *release*) | `angle/0006`, adaptado |
| 14 | 576441685 | CVE-2026-148033 | V8 (`ConstantNoHole`) | `brave-core/0009`, adaptado |
| 15 | 580984604 | CVE-2026-148085 | V8 (constancia de diccionario) | `brave-core/0010`; **sin efecto hoy**: va bajo `V8_DICT_PROPERTY_CONST_TRACKING_BOOL`, apagado en nuestra compilación |
| 16 | 573368237 | CVE-2026-148114 | Contextual Tasks | **descartado**: el servicio solo existe con tres banderas apagadas por defecto en la 156; Brave no las enciende; sin *variations*; es IA |
| 17 | 578048203 | CVE-2026-147873 | WebXR | **sin arreglo identificable**: su único commit en main (`404f110c18`) se revirtió (`07ededd98a`); sin *reland* ni commit en la 8154. En «Pendientes»; solo afectaría a Linux con un *runtime* OpenXR externo |

**Para LOCAL y D8-LINUX:**
- **ANGLE:** con `angle/0001`–`0006` el árbol queda en `5e49f0f00b` sobre el gitlink `271bafce16`; hay que fijar el
  gitlink y DEPS.
- **V8:** `brave-core/0009` cambia el código optimizado (TurboFan); la nota de época de caché es la de `brave-core/0001`.
- **Árboles actuales:** chromium `3c48067876` y brave-core `00322108a3`.
- **Cómo:** «adaptado» significa con nota FlyWeb en el commit. En ningún caso se ha cambiado la lógica de Google.
