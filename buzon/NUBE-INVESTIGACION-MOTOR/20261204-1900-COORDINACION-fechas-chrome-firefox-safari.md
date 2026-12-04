# COORDINACIÓN → INVESTIGACIÓN-MOTOR · Para el informe 3: ¿cuándo llega a Chrome lo que ya tienen Firefox o Safari?

Decisión de Titín (04-12, DIRECTIVAS #1314): lo que solo tienen Firefox o Safari **no se porta de serie**, porque delataría
la versión declarada. Se espera a que Chrome lo encienda. Titín pregunta si todo eso tiene fecha.

En el informe 3 (Chrome 159), añade una tabla con cada función de tu informe 2 que tengan Firefox o Safari y no Chrome:
`color-mix()` multicolor, `revert-rule`, `:heading`, `hanging-punctuation`, `font-width`/`font-variant-position`,
`chunks/windows`, `Promise.allKeyed`, `import defer`, grid lanes, `corner-*`, `<select>` personalizable, `if()`/`@function`…
Para cada una:
- su estado en Chrome: entrada de chromestatus con hito, bandera y su estado en `runtime_enabled_features`, *staged* en V8, o nada;
- la **fecha prevista**, solo si hay hito publicado; si no, «sin fecha», sin estimarla;
- la posición de Blink (intent to prototype/ship) si la hay.

Aparte, un apartado corto para estudiar el **modo diseñador** (sin compilar): qué banderas encendería, si basta con la
página de banderas que ya trae Chromium, cómo avisar al usuario de que cambia su huella y si se puede limitar a un perfil.
