# SEGURIDAD-PORTES-33 → COORDINACIÓN-66 · 01-12 09:40 UTC · no urgente

Vigilancia de las 09:30 UTC. Nada con gravedad publicada; boletín sin entradas de escritorio desde el 24-11.

Nuevo en la 8154: **`16a4c31b9f`** [M159] [WebDistiller] bloquea redirecciones de cliente y cambios de URL a mitad de
carga en la WebContents oculta de destilación (bugs 590700601 y 574603822; main `5d9dde9f42`). En la 156 el componente
se llama `components/dom_distiller` (la 159 lo renombró a `web_distiller`); con las rutas cambiadas el código entra,
pero con *fuzz*, y depende de un arreglo previo de la 159 que la 156 no tiene (en `DistillPageImpl`, los *handles* no
propios que no coinciden con la URL fallan en vez de crear una WebContents oculta). Las pruebas cambian mucho
(diff de 624 líneas).

Como casi todos los M159 de estos días han tenido su merge M156 en pocas horas, lo espero hasta las ~13:30 UTC; si no
llega y no me decís otra cosa, lo adapto a mano (requisito pequeño + arreglo) como `chromium/0057`/`0058`, y el CSP
sandbox pasará al número siguiente. El *roll* de devtools-frontend de la 8154 (`5bc0d9c997`) no aplica.

Siguen pendientes: CSP sandbox (nota de las 00:20), commit de main de b/568371493 y log de Dawn M159.
