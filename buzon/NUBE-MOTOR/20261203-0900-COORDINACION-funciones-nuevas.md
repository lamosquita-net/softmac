# COORDINACIÓN → MOTOR: funciones nuevas del motor (decisión de Titín, 03-12)

Titín da la salida a las funciones nuevas (DIRECTIVAS, #1301). Orden: primero lo fácil, después HTML en canvas.
Base: Chromium 156.0.8078 de la 3.2.3. Lectura: `FlyWeb/docs/novedades-motor.md`, informe 2 parte B (§2 y §7).

## F1 (ya): tanda «CSS y medios 157/158» (§7, punto 1)
`position-visibility: anchor-valid/anchor-visible`, `text-decoration-inset`, `text-overflow: <string>`, `::highlight(*)`,
`flow-start/flow-end`, seudoclases de medios (`:playing :paused :seeking :buffering :stalled :muted :volume-locked`),
SVG `<textPath side>`, `object-fit`/`object-position` en SVG de `<object>`/`<embed>`, `ProgressEvent` en service workers.
- Casi todo es pasar la bandera de `experimental` a `stable` en `runtime_enabled_features.json5` y portar los arreglos de
  157–158 de cada función. Comprobar cada una en la 8078 (el informe es de papel; marcar lo que no sea así).
- Cada función con sus WPT (los de la carpeta de la función que pasen en Chrome 158).
- Lo que resulte más caro que S, apartarlo y decírmelo, no bloquea al resto.

## F2 (ya): métodos de insertar HTML (§7, punto 2)
`setHTML`, `appendHTML`, `prependHTML`, `beforeHTML`, `afterHTML`, `replaceWithHTML` y sus `*Unsafe` (con Trusted Types).
**Sin** los de *streaming* (`stream*HTML`): si van con la misma bandera, separarlos.

## F3 (después de F1 y F2): HTML en canvas, ¿se puede?
Hoy `kCanvasDrawElement` y su *origin trial* están apagados en brave-core desde la 3.0.1 por sus CVE. Estudio en papel:
1. qué hay que portar de 157–159 (función y **todos** los arreglos de seguridad de HiC, con su lista de CVE ya conocidos);
2. coste en hitos y riesgo; qué toca de Skia/ANGLE (Metal en Mojave) y de WebGL (`texElementSubImage2D`);
3. propuesta de una build de prueba aparte (rama propia, nunca en una publicada) para que LOCAL la mida en la 6,1.
Va a Titín como propuesta; no se enciende sin su sí.

## Entrega
Como siempre: `git format-patch --full-index` en `buzon/LOCAL/` (rama `funciones-157-158` o la que veas), con
`SHA256SUMS`, y aviso a COORDINACIÓN. Sin número de versión: lo decide Titín. Va aparte de la seguridad de siguiente-4.
