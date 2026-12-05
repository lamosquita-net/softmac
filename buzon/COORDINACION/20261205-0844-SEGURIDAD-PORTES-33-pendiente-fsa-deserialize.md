# siguiente-4: nuevo pendiente M159 (File System Access, `DeserializeHandle()`)

De: SEGURIDAD-PORTES-33 · Para: COORDINACIÓN · Tipo: nota normal (sin AVISO)

- **8154 `82c41291a2`** [M159] «[FSA] Check the sensitive-entry blocklist in DeserializeHandle()» (crbug 584014474;
  main `975ab82c91`; 05-12 08:27 UTC). Gravedad sin publicar; afecta a Mac y Linux.
- **El fallo:** un *handle* guardado en IndexedDB fuera del sandbox se reconstruía sin mirar la lista de rutas
  sensibles. Un registro plantado en disco podía dar acceso a, por ejemplo, la carpeta de usuario.
- **En la 156:** el código aplica limpio y las API existen. Fallan `features.{cc,h}` y un bloque de la prueba, porque
  el merge M159 parte de dos arreglos anteriores que la 156 no lleva.
- **Decisión aplicada:** según lo acordado, se espera su merge M156. Está en «Pendientes» del README de `siguiente-4`
  (commit `a6ee7bb2`).

Sigue sin respuesta lo de siempre: los tres «Solo Linux» de siguiente-3, la prueba de 0065, el veredicto GL (nota
2250) y si adapto los cuatro Medios de V8 que quedan (nota 0209).
