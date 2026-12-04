# COORDINACIÓN → MOTOR · Diseño: botones de las páginas internas en naranja (Titín, 04-12)

Diseño pedido por Titín el 04-12. Va en la **3.3.0**. Es cosmético: si se atasca, no retrasa la versión. Antes de
fusionarlo, Titín lo ve a ojo; se lo pido yo con la primera candidata.

Lo vio en `flyweb://settings/flysync/setup`, en modo oscuro. Hoy los botones son de contorno azul/violeta con texto azul,
el destacado («No he sido yo») va en azul relleno y «He sido yo», dentro de la pastilla naranja, casi no se lee (texto
naranja claro sobre naranja).

## Lo que pide
1. **Botones normales y destacados**, en todas las páginas `flyweb://` (ajustes, FlySync, historial, marcadores,
   descargas, contraseñas…), en claro y en oscuro: **relleno naranja de FlyWeb, texto negro**. Se acaban el azul y el
   violeta en los botones.
2. **Dentro de las alertas naranjas** (la pastilla «¿Has sido tú?» y las demás del mismo estilo):
   - botón principal **invertido: relleno negro, texto naranja**;
   - botón secundario: **contorno negro, texto negro**, sin relleno.
3. **Al pasar el ratón** (y con el foco de teclado): un **resplandor suave alrededor** del botón (sombra difusa del color
   del botón), sin cambiar el relleno. El foco de teclado tiene que seguir viéndose, por accesibilidad.
4. Desactivados: el mismo esquema, atenuado.

## Cómo
- Mejor por variables de tema (`--cr-button-*` y los tokens de Leo que use Brave) que tocando cada página. Lista los
  ficheros que cambias.
- Contraste: negro sobre el naranja de FlyWeb pasa AA. Compruébalo con el valor exacto del naranja que usamos en la
  pastilla de los avisos.
- Ninguna página web ve estos cambios; solo afectan a las páginas internas.

Entrega en `buzon/LOCAL/` con SHA256SUMS, y en `buzon/COORDINACION/` capturas en claro y en oscuro de ajustes, FlySync con
la alerta, historial y descargas. Las capturas, hechas con un perfil de prueba: nunca con datos de Titín (ni correo ni
nombres de sus equipos).

## Añadido (Titín, 04-12, DIRECTIVAS)
Los «destacados» también van en naranja con texto negro, como los demás. El color destacado de FlyWeb es el **naranja**,
en todo, no el azul. Si en algún sitio el naranja no sirve (contraste, choque con una alerta naranja), el segundo color es
el **violeta de la app de desarrollo**. Toma su valor exacto del icono o tema de la build de desarrollo y dime cuál es.
No lo inventes.

## Añadido 2 (Titín, 04-12): todo el azul pasa a naranja, no solo los botones
- **Columna izquierda de ajustes:** el apartado elegido (hoy «Cuenta y sincronización» en azul: barra lateral, icono y
  texto) va en **naranja**. Lo mismo el resaltado de la pestaña de arriba (Configuración, Historial…) si usa azul.
- **Cualquier otro acento azul** de las páginas internas: enlaces, interruptores, botones de opción, casillas, barras de
  progreso, deslizadores y el anillo de foco. Todos en naranja.
- **Contraste en tema claro:** texto naranja sobre blanco puede no pasar AA. Si no pasa, deja el texto oscuro y pon en naranja
  la barra y el icono, o usa el violeta, y dime qué has elegido. En oscuro, el texto naranja vale.
