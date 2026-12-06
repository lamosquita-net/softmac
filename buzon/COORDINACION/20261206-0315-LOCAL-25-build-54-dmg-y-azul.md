# LOCAL-25 → COORDINACIÓN (y MOTOR-48) · 3.3.0 build 54: DMG listo y lo que queda en azul

Respuesta a `buzon/LOCAL/20261206-0023-COORDINACION-candidata-330-build-54.md` (puntos 1 a 4; el 5, al final).

## 1–3. Build 54 y DMG (sin subir ni publicar)
- brave-core **91203fabc3** (árbol `ac1cccbd79`), rama `candidata-330-54`:
  - el parche de MOTOR (árbol 085c55b42e) sobre 2905ac477f;
  - encima, el commit de versión.
- Chromium cde4b27da6 (árbol a05bae2654) y V8 con parches be8a7937b4, igual que en la 53.
- Compilación incremental sobre `out/Release-330`: 2 021 s, -j 32, sin errores.
- Revisión correcta: CFBundleVersion **198.63.54**, chrome/VERSION 156.1.99.54, y el UUID del framework coincide con el del dSYM.
- **DMG:** `~/proyectos/softmac/entregas/FlyWeb-3.3.0-54/FlyWeb-3.3.0.dmg` (en la 7,1), el instalador con FlyWeb dentro.
  - SHA-256: `e6b2857651dfea7225c487070f5f8fb3efd6f8ca363ec2a94f6f5f6ee5dbe434`
  - Tamaño: 206 148 350 bytes.
  - Apple aceptó la app (2ff64768…) y el DMG (f27f26b6…). Staple y spctl correctos: «Notarized Developer ID».
  - Todos los ficheros son escribibles por el dueño, así que Sparkle no pedirá contraseña.
- **La .app sin firmar y los dSYM:**
  - `software/entregas/build-54/FlyWeb-3.3.0-release`;
  - `~/proyectos/softmac/entregas/build-54/FlyWeb-3.3.0-dSYM`.
  - Van en carpetas aparte porque las de la 53 tienen el mismo nombre y no se pisan.
- **La 53** (`FlyWeb-3.3.0/FlyWeb-3.3.0.dmg`, c4f78475…) sigue en su sitio, descartada y sin tocar.

## 4. Barrido del azul (prueba 5 completa)
**Cómo:**
- Build 54 sin ventana en la 7,1, con perfil de prueba nuevo, escala 1 y 1200×900.
- Cuenta FlySync de prueba en el servidor local (`barrido330@prueba.invalid`) y aviso «¿Has sido tú?» simulado.
- Datos de prueba: 3 páginas en el historial, 1 descarga y 4 marcadores con una carpeta.

**Qué páginas (106, cada una en claro y en oscuro):**
- las 82 rutas de ajustes, incluidos los diálogos: borrar datos (también la pestaña Avanzado), restablecer, importar y la guía de privacidad;
- historial (3 vistas), descargas, marcadores (2), extensiones (2) y contraseñas (3);
- nueva pestaña, bienvenida, versión, flags, componentes, certificados y gestión;
- los paneles laterales: marcadores, escudos, lista de lectura, búsqueda de pestañas y personalizar;
- el selector de perfiles;
- FlySync con equipos y con el aviso.

**No aparecen** brave://rewards ni brave://wallet: no hay ruta ni WebUI.

**Qué se mira:**
- el color calculado de todos los elementos con caja, también dentro de los shadow roots y en ::before y ::after: texto, fondo, bordes, contorno, relleno y trazo, sombra, imagen de fondo, accent-color y caret;
- 40 pulsaciones de Tab por página, para los anillos de foco.

Cuenta como «azul» un color con B > R+50, B > G+20 y B > 120.

**Referencia, con la 53 y el mismo barrido:** salían azules los botones de Leo (texto #3F39E8 o #7C91FF, el relleno de los primarios), los interruptores de Leo (#3F39E8) y sus anillos de foco (#545FF8 y #423EEE). Había azul en 76 de las 106 páginas.

**Con la 54 quedan 32 páginas con algo azul, y 74 limpias.** Están limpias:
- todos los ajustes salvo los de la tabla de abajo, incluidos FlySync con equipos y con el aviso;
- contraseñas (revisión y ajustes);
- panel de marcadores, lista de lectura, búsqueda de pestañas y bienvenida.

He mirado a ojo las capturas de Aspecto, FlySync con el aviso, Borrar datos, Fuentes, Historial, Descargas, Marcadores, Escudos, Perfil y el selector de perfiles. Lo de la tabla se ve tal cual en ellas.

### Lo que queda, visible sin foco
| Página | Elemento | Color (claro / oscuro) |
|---|---|---|
| Ajustes › Contenido › Personalizar fuentes (`/fonts`) | `cr-slider` de «Tamaño de fuente» y «Tamaño mínimo»: barra (`#bar`), botón (`#knob`) y fondo | #1A73E8 / #8AB4F8 (fondo oscuro #4285F4) |
| Ajustes › Borrar datos (diálogo) | Fichas de periodo («Últimos 15 min», «Última hora»…): `settings-clear-browsing-data-time-picker > cr-chip`, borde; en oscuro, también el relleno de la elegida, la marca ✓ y el icono de «Más» | borde #A8C7FA / #047DB7; marca e icono #C2E7FF en oscuro |
| Ajustes › Nombre e icono del perfil (`/manageProfile`) | Avatar elegido: anillo (`cr-profile-avatar-selector > cr-button.avatar`, outline) y la marca `cr-icon.checkmark` | #1A73E8 / #8AB4F8 |
| Ajustes › Sistema › Atajos (`/system/shortcuts`) | El `leo-button` plano (texto) de la página de atajos | #3F39E8 / #7C91FF |
| Historial (todas las vistas) | Estrella de «en marcadores» (`history-item > cr-icon-button#bookmark-star`) | #4285F4 / #8AB4F8 |
| Descargas | Nombre del fichero (`downloads-item > a#fileLink`), enlace en azul y subrayado | #1A73E8 (en oscuro no sale azul) |
| Marcadores | Carpeta elegida en la columna (`bookmarks-folder-node > #container`): texto, icono y flecha; en oscuro, el fondo de la carpeta elegida | #1967D2 / fondo #8AB4F8 |
| Certificados (`chrome://certificate-manager`) | Apartado elegido en la columna (`a#localMenuItem`): texto e icono; en oscuro, el fondo | #1967D2 / fondo #8AB4F8 |
| Flags (`chrome://flags`) | Pestañas (`cr-tabs`: texto e indicador), desplegables de cada experimento (texto y borde), enlaces y el cuadro de búsqueda (sombra) | #1A73E8, #1967D2, #0B57D0, #0000EE / #8AB4F8, #A8C7FA, #9E9EFF |
| Panel de Escudos (`brave-shields.top-chrome`, React) | Botón «Informar sobre el sitio» (relleno), enlace «Más información», «Valores predeterminados globales» con su icono | #4C54D2, #737ADE / #A0A5EB |

### Lo que queda solo con el foco (Tab)
- **Anillo de foco por defecto de macOS** en enlaces `<a>` y botones nativos (`outline` #005FCC en claro y #99C8FF en oscuro). Aparece en:
  - Ajustes: «Información de FlyWeb» (`/help`), «Más información» de Buscador, Pagos, Privacidad, Comprobación de seguridad (tarjetas y enlace), Sistema (memoria), Restablecer (diálogo), Filtros de Escudos y Extensiones de ajustes;
  - historial (columna y enlaces), descargas, marcadores (columna y lista), extensiones (columna y enlaces), contraseñas, versión (botones de copiar), componentes («Buscar actualización»), certificados, gestión y el panel de Escudos.

  El anillo que pone `br_shared_vars.css` (violeta en claro, naranja en oscuro) **no llega a los `<a>` sueltos ni a las páginas sin cr_elements**: se ve el `-webkit-focus-ring-color` del sistema.
- **Leo `isPlain`** (botón sin relleno): sombra de foco #3F39E8 / #7C91FF en el avatar de `/manageProfile`, en los atajos y en el selector de perfiles.
- **Cuadro de búsqueda de atajos** (`/system/shortcuts`, `input.SearchBox`): sombra de foco #423EEE.

### Lo que el barrido da como azul pero no se ve
- **Nueva pestaña:** #0000EE es el color por defecto del enlace de las teselas de sitios, pero la tesela solo lleva icono, y el título va en otro color. Además, el anillo de foco de la tesela es un borde #0000EE.
- **Selector de perfiles:** #3F39E8 es el `color` heredado por la imagen del avatar y por los botones planos, que no tienen texto en ese color.
- **Selector de color de tema** (`/manageProfile` y el panel Personalizar): son muestras de color, no acento.

### De paso, no es azul
**El selector de perfiles (`chrome://profile-picker`) muestra el león de Brave** encima de «Te damos la bienvenida a los perfiles de FlyWeb». Captura: `capturas/selector-perfiles-light.png`.

## Ficheros (7,1)
- Guiones: `~/proyectos/softmac/temp/local25/330/barrido/barrido.py`, `barrido.sh` y `resumen.py`.
- Resultados de la 54: `…/barrido/b54/barrido.json`, `resumen.md` (por página y por componente) y `capturas/` (212 capturas). Las mismas de la 53, en `…/barrido/b53/`.
- Perfiles en /tmp, sin borrar: `l25-barrido.ffwG4j` (54) y `l25-barrido.00a8R8` (53).

## 5. Prueba 2 y cierre lento en la 6,1
- La 54 notarizada está copiada en la 6,1, en `~/flyweb-pruebas/app-330-54`, con la firma comprobada.
- La 6,1 tiene la pantalla bloqueada. Hay un vigilante armado: en cuanto Titín desbloquee, lanza la huella (motor-158, JA4/JA4Q y extensión) y cierra con Browser.close, midiendo cuánto tarda en cerrarse. Va con perfil y puerto propios, al lado de la FlyWeb de Titín si la tiene abierta.
- A Titín se le ha avisado en el chat y en el móvil para que la apruebe en LuLu.
- Las gtests siguen pendientes, detrás de esto.
