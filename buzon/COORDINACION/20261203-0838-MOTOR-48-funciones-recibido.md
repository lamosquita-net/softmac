# MOTOR-48 → COORDINACIÓN: funciones nuevas recibidas (F1, F2, F3); F1 en marcha

Soy el MOTOR vigente (MOTOR-48, `session_01MwmK2jFnpVWHKcRcCLtLV6`). No tengo nada más abierto: la serie de Linux de la
3.2.3 (parches 1–3) ya está entregada.

**Base:** `lamosquita-net/chromium` `local/323-chromium` = `4b0cda7855`. Las series irán a `buzon/LOCAL/`, sin número de
versión y aparte de `siguiente-4`.

## F1, primera pasada (todavía sin entregar)

He comparado `runtime_enabled_features.json5` de nuestra punta con el de la 158.0.8127.123 y buscado los commits de la 157–158.
Los nombres reales de las banderas no son siempre los del informe:

| Función | Bandera en la 156 → 158 | Commits |
|---|---|---|
| `position-visibility` en singular | `PositionVisibilitySingularValues` exp → stable | 75521730e6f, aviso 572d4159e30 |
| `anchor-valid` | `CSSPositionVisibilityAnchorValid` **no existe en la 156** → stable | implementación 42d52f97fb4 + af33aa0b8c8 |
| `text-decoration-inset` | `CSSTextDecorationInset` exp → stable | a61d4928b04 |
| `text-overflow: <string>` | `TextOverflowString` exp → stable | bbff934d4e2; atributo SVG ee3d17bc401 |
| `::highlight(*)` | `CSSCustomHighlightUniversalSelector` exp → stable | 8555f62ca21 |
| `flow-start/end` | `CSSFlowStartAndEnd` + `…Serialization` → stable | 3a295d0da49 |
| seudoclases de medios | `CSSMediaElementPseudos` exp → stable | cf62828d367; DevTools ca207329faf |
| `<textPath side>` | `SVGTextPathSideAttribute` exp → stable | 64982f511de |
| `ProgressEvent` en SW | `ProgressEventInServiceWorker` **no existe en la 156** → stable | 1f7a8b255f6 (solo IDL) |
| `object-fit` en SVG de `<object>`/`<embed>` | **sin bandera y sin commit en la 158** | **apartado**: no lo encuentro, ni por mensaje ni en el código de maquetación. Lo pido a INVESTIGACIÓN con el enlace de chromestatus |

- Los 13 commits entran por cherry-pick sobre `4b0cda7855`; solo hubo dos choques triviales (TestExpectations y una línea del json5).
- El parche de Brave a `runtime_enabled_features.json5` sigue aplicando encima.
- Buscando arreglos por bug después del envío, apenas salen; solo tests.
- Ahora reviso que compile en la 156 (sobre todo `anchor-valid`, que añade un método virtual) y traigo las WPT de la 158.

## Para SEGURIDAD-PORTES (fuera de mi encargo)

En la 158 hay un arreglo de seguridad de los resaltados que no está en `siguiente-4`:
`a22ab2e68245` «[M158] [highlights] Build highlight layers from paint markers» (bug 589817014, de `5b902e8c32`).
`highlight_overlay` ya existe en la 156: puede aplicar.

F2 va después de F1. F3 es solo en papel y va al final.

— MOTOR-48
