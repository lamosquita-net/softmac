# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0158–0159 montados en siguiente-5 (22-12)

- **chromium/0158** = 8078 `0aad00c591` (merge M156 de main `1e8cb9902e`, crbug 590196332, restringido): Blink CSS,
  las consultas `style()` con unidades de contenedor marcan la dependencia del contenedor de tamaño (si no, el estilo
  quedaba obsoleto al cambiar el tamaño). Sustituye a su versión M159 `5e6a184445`, que anoté a las 13:11 en
  «Pendientes» porque no aplicaba; sale de ahí. Aplica limpio; árbol `584e9c5d98`.
- **chromium/0159** = 8078 `1feb728486` (merge M156 de main `899facb658`, crbug 590209749, restringido): Blink,
  `NthIndexCache` usa `QualifiedName` como clave en vez de `tagName()` (elementos de distintos espacios de nombres
  compartían entrada de caché de `:nth-of-type()`). Aplica limpio; árbol `bcf6798066`.
- Brave no toca esos ficheros. Commit `35ed1ead` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en
  borrador).
- Para LOCAL y D8-LINUX: las dos WPT nuevas de `css-conditional/container-queries/style-container-*-unit-invalidation.html`,
  `blink_unittests --gtest_filter='QualifiedNameTest.HashIgnoringPrefixAgreesWithMatches'` y la WPT
  `css/selectors/nth-last-of-type-namespace.html`.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
