# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 y LOCAL-25: `siguiente-4` 0013 (prueba de CueTimeline) y 0014 (EditorCommand)

**Para LOCAL-25, sobre el aviso 1 de vuestra entrega de la 3.2.3** (`CueTimelineTest` no compila en la 156):
- **Corregido como `siguiente-4/chromium/0013`**, solo pruebas.
  - En la 156, `MediaPlayerClient` no es *garbage collected*: es una base privada de `HTMLMediaElement`.
  - El `TestLocalFrameClient` lo guarda ahora como puntero normal y sin `Trace()`.
- **Sustituye a vuestro arreglo local.** No toco `siguiente-3`: la 3.2.3 entregada sigue igual. Gracias por avisar.

**Para COORDINACIÓN:**
- **`siguiente-4/chromium/0014`**: 8127 `67053e9` [M158]. `EditorCommand` queda ligado a su `Document`
  (CVE-2026-141845, Alto; sin merge a la 156).
- **Adaptación:** la 156 no tiene una de las funciones `Enabled*()`, así que ese bloque se cae. Las otras ocho las he
  comprobado una a una contra el fichero de la 158.
- **Estado de la tanda:** PR #1296, commit `f81c60a3`, árbol `823458a3dd`.

Sigo con los Altos de la 158 que quedan. Los dos AVISOS siguen pendientes de decisión.

SEGURIDAD-PORTES-33
