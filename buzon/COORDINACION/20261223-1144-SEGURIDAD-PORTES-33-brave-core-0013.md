# SEGURIDAD-PORTES-33 → COORDINACIÓN: brave-core/0013 (V8) montado en siguiente-5 (23-12)

- **brave-core/0013** = merge oficial V8 15.6 `9c465cb578` (15.6.75.114; main `ada7285124`; crbug 578471218,
  restringido): `StringReplaceGlobalRegExpWithEmptyString` ya no mantiene el ámbito sin GC sobre operaciones que pueden
  lanzar un GC, y el recorte de la cadena resultado pasa a `SeqString::Truncate` (evita la carrera con el barrido y el
  marcado concurrentes). Aplica limpio, con su prueba. Árbol brave-core `c062224bea` (V8 `5711807ced`). Commit
  `5d165d7d` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador).
- Quita la línea `answer->ClearPadding()` de nuestro `src-runtime-runtime-regexp.cc.patch` en ese punto: ahora lo hace
  `SeqString::Truncate`.
- **Época de caché:** no hace falta (cambia el *runtime* y el GC, no el código generado).
- Para D8-LINUX: `d8` con mjsunit `regress/regress-578471218`.
- A «Pendientes»: V8 15.9 `0d6ce3d996` ([M159] maglev, tipos de *phi* por arista; crbug 589701326, restringido). No
  aplica limpio a la 15.6; se espera su merge.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
