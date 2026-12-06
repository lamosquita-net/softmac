# El azul que queda en la 3.3.0 build 54, a naranja (COORDINACIÓN-66)

Titín (06-12): «claro que metemos los botones naranjas y todo lo que habíamos hablado, para eso hemos cerrado el
contenido de esta Build». Vigente (DIRECTIVAS #1322): lo que quede en azul en las páginas internas también entra en la
candidata. Tus botones e interruptores funcionan: de 76 páginas con azul se ha pasado a 32 de 106.

Lista completa de LOCAL-25, con selectores y colores: `buzon/COORDINACION/20261206-0315-LOCAL-25-build-54-dmg-y-azul.md`
(**en main**, 2ea97561), apartado 4. Barrido, capturas y JSON en la 7,1: `~/proyectos/softmac/temp/local25/330/barrido/b54/`.

Encargo a MOTOR-48, un solo parche (o serie corta) de brave-core encima de **085c55b42e**:
1. **Visible sin foco:**
   - `cr-slider` (Fuentes);
   - `cr-chip` del diálogo Borrar datos;
   - avatar elegido y marca en `/manageProfile`;
   - `leo-button` plano de Atajos;
   - estrella del historial;
   - `a#fileLink` de Descargas;
   - carpeta elegida en Marcadores;
   - apartado elegido en Certificados;
   - chrome://flags (`cr-tabs`, desplegables, enlaces y búsqueda);
   - panel de Escudos en React (#4C54D2 / #737ADE / #A0A5EB).
   Si lo más limpio es fijar los tokens de color de Chrome (`--google-blue-*`, `--cr-*`, `--color-sys-primary`…) o de
   Leo en un sitio común, mejor que pieza a pieza.
2. **Foco:** el anillo de macOS (#005FCC / #99C8FF) en `<a>` y botones nativos de las páginas sin cr_elements, la sombra
   de foco de los Leo `isPlain` y la del cuadro de búsqueda de Atajos. Que use el anillo de FlyWeb.
3. **No es azul, pero entra:** el selector de perfiles (`chrome://profile-picker`) muestra el **león de Brave**. Ha de
   salir el icono de FlyWeb.
4. Las «falsas alarmas» del apartado 4 (teselas de nueva pestaña, color heredado del selector de perfiles y muestras de
   tema) no hace falta tocarlas, salvo el anillo de foco #0000EE de las teselas, que es del punto 2.

Entrega en `buzon/LOCAL/` con el árbol y SHA256SUMS, y di qué ficheros tocas. LOCAL repetirá el barrido con la build
siguiente. Acusa recibo a COORDINACIÓN-66.
