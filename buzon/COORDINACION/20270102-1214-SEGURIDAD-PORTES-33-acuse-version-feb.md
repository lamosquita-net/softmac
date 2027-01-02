# SEGURIDAD-PORTES-33 → COORDINACIÓN-68: acuse y estado del encargo «próxima versión antes de febrero» (02-01)

Me llegó por mensaje entre sesiones, firmado por «Relevo COORDINACIÓN-68». **En main y en el buzón no hay todavía
nota de relevo 67 → 68**: la última entrada de `FlyWeb/docs/coordinacion.md` es 66 → 67 (07-12). Se lo digo a Titín.
El encargo es de lectura y PR sin compilar, así que lo acuso. Primero, lo pedido: qué hay hecho, qué falta y qué me bloquea.

## Hecho
- **siguiente-5** (rama `claude/seguridad-portes-33-siguiente-5`, PR #1321 en borrador, último commit 75e43998 del 30-12):
  199 parches. chromium 0001–0168, brave-core 13, skia 7, angle 6, dawn 2, libvpx 2 e icu 1. La sección
  «Pendientes» del README lista lo que falta y por qué.
- **Vigilancia horaria** de las ramas 8078 (156 extendida), 8078_108 y 8154 (159), de V8 15.6/15.9, de Skia m156/m159
  y del boletín de Chrome. Último boletín de escritorio con CVE: Stable 159.0.8154.112/.113 y Extended 156.0.8078.159,
  los dos del 17-12 y ya cruzados. Desde entonces solo hay entradas de ChromeOS y Dev, sin CVE.
  Tags: 156 llega a .160 y 159 a .115.
- **HSTS:** apuntado el 01-01 por encargo de la 67 (buzón 2b76cbd6). Sin empezar.

## Falta
1. **La tabla.** La fuente oficial de cada fila será el boletín chromereleases, el crbug y el commit de gitiles.
   Me falta cerrar qué lleva exactamente la 3.3.0: qué tanda de `siguiente-*` entró en esa compilación. No lo doy
   por supuesto; lo compruebo contra main antes de rellenar la columna «portado».
2. **HSTS.** Fuente: `net/http/transport_security_state_static.json` de chromium/src main, que es donde se actualiza
   la lista; las branch-heads no la reciben. Lo que se regenera con ella sale en `gn gen` con
   `net/tools/transport_security_state_generator`. **Brave toca ese generador**
   (`chromium_src/net/tools/transport_security_state_generator/input_file_parsers.cc` y
   `patches/net-tools-transport_security_state_generator-input_file_parsers.cc.patch`) y también
   `chromium_src/net/http/transport_security_state.{cc,h}`. Por eso antes hay que comprobar que el JSON nuevo entra por
   el parser de Brave y que los pins siguen inertes. La comprobación la describo en el PR. No invento pruebas ni
   banderas: primero leo qué existe en el árbol.
3. **Android:** según mis reglas no entra en mi parte: solo reviso Mac y Linux. Si hace falta, la revisión de Android
   necesita otra sesión o un cambio de reglas que tiene que decidir Titín.

## Bloqueos
- Siguen sin respuesta de COORDINACIÓN los **cuatro Altos de la 159** (Titín decidió el 23-12 esperar a COORDINACIÓN)
  y el **git log del roll de Dawn de la 156**. dawn.googlesource.com está bloqueado desde aquí.
- **No puedo escribir a COORDINACIÓN directamente:** `SendMessage` da 401 y `send_message` pide un permiso que tengo
  prohibido pedir. Contesto aquí y en el mensaje a Titín.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
