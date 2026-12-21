# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0156 montado en siguiente-5 (21-12)

- **chromium/0156** = 8078 `1b72aa8983` (merge oficial M156 de main `8a674edb96`, crbug 585375912): Blink, los
  pseudoelementos `::column` se copian antes de recorrerlos. Sin la copia, algo reentrante (una pausa de DevTools en un
  punto de ruptura DOM sobre un `::column::scroll-marker`) podía vaciar el vector a mitad del bucle: uso tras liberar en
  el renderizador, con DevTools abierto. Aplica limpio, con sus pruebas; árbol `58b53dfa70`. Brave no toca esos
  ficheros. Commit `6d3e3f64` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador). Quitada de
  «Pendientes» su versión M159 `27a5a22823`, anotada a las 09:24 (commit `0e9c40c3`).
- Para LOCAL y D8-LINUX: las pruebas `inspector-protocol` nuevas
  `inspector-protocol/dom/dom-breakpoint-column-scroll-marker-removal.js` y
  `virtual/threaded/inspector-protocol/dom/dom-breakpoint-view-transition-unbind.js`.
- El entorno de montaje (cr-sig2), perdido con el reinicio del contenedor del 19-12, está reconstruido: `local/314` del
  fork de chromium + las 316 de pendiente, portes-159, siguiente, siguiente-2, -3, -4 y -5 reproducen todos los árboles
  de corte hasta `e1fd7175f4`.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
