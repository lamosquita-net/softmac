# FontFly · versión 0.11 (beta)

Editor de tipografías para Mac, en castellano. Abre, convierte, **dibuja** y ajusta el **kerning**.

**[Descargar FontFly 0.11](https://github.com/lamosquita-net/softmac/releases/tag/fontfly-0.11)** (DMG firmado y revisado por Apple)

![La tabla de letras](capturas/tabla.png)

![Editar una letra](capturas/editor.png)

![Kerning entre parejas](capturas/kerning.png)

En las capturas, la fuente libre Linux Libertine.

## Qué hace

- **Archivo → Abrir…** enseña la tabla de letras de una fuente. Abre Type 1 de Mac y de PC, Type 3 de Fontographer 2 y 3, TrueType de Mac, OTF, TTF, WOFF, WOFF2 y UFO. Si abres solo la maleta, busca el dibujo a su lado.
- **Archivo → Convertir fuente…** convierte una fuente, varias o una carpeta entera a OTF, TTF, WOFF2 o UFO.
- **Archivo → Fuente nueva…** crea una fuente vacía, con el alfabeto latino preparado.
- **Archivo → Guardar** guarda el trabajo como proyecto UFO, un formato abierto que leen otros editores.
- **Archivo → Exportar…** saca la fuente abierta en otro formato.
- Si sueltas un fichero sobre el icono, lo abre. Si sueltas varios o una carpeta, los convierte.

Al convertir, los contornos que se cruzan se funden solos, porque macOS puede dejar huecos blancos en ellos. El dibujo no cambia, salvo en las letras que traían una pieza girada al revés, que dejaba un hueco: esa se endereza. En el proyecto UFO se guardan como estaban, para poder editarlos por separado.

Algunas Type 3 antiguas se pintaban con una línea o por capas: letras huecas, con sombra, con filete, de neón. Al abrirlas se calcula la forma final, con su grosor, y eso es lo que se ve, se guarda y se convierte. Una fuente solo tiene negro y blanco, así que el gris claro pasa a blanco y el oscuro a negro. Las líneas sin grosor (la más fina que diera la impresora) llevan una centésima del tamaño de la letra. El programa avisa en los dos casos. Las de filete doble («Contour») pueden tardar cerca de un minuto en abrirse.

En la tabla, escribir una letra lleva hasta ella, y las flechas pasan a la de al lado. «Edición → Buscar letra o signo…» (⌘F) busca por el propio signo, por su nombre en castellano («acento abierto», «eñe», «euro»), por su nombre interno o por su código (U+20AC). Intro pasa a la siguiente.

## Editar una letra

Doble clic en la letra, o elígela y pulsa Intro.

**Pegar de Illustrator.** En Illustrator elige la letra y cópiala con ⌘C. En FontFly pulsa ⌘V. Entra a su tamaño, apoyada en la línea base y ya elegida. La primera letra decide el tamaño y las demás entran con el mismo, así conservan la proporción. Si agrandas lo recién pegado sin deformarlo, las siguientes entran también más grandes. El número se puede cambiar en «Al pegar de Illustrator». Los huecos se reconocen solos, también si en Illustrator quedaron sin cerrar; si alguno saliera relleno, está «Letra → Corregir los huecos rellenos». También hay «Letra → Traer dibujo de un fichero…» para SVG, PDF e Illustrator.

| Herramienta | Tecla | Para qué |
|---|---|---|
| Mover | V | Mover piezas enteras y cambiarles el tamaño por las esquinas |
| Puntos | A | Mover puntos y manejadores, o tirar de la curva. Doble clic en un punto: de curva a esquina |
| Pluma | P | Dibujar punto a punto. Un clic sobre una línea añade un punto |

- **Mayúsculas** mantiene la proporción al escalar y la dirección al mover. **Opción** suelta un manejador del otro, o escala desde el centro. **Control** evita que se pegue a las líneas de guía.
- Las flechas mueven una unidad, y con Mayúsculas, diez. ⌘ y la rueda acercan. Con la barra espaciadora se arrastra la vista.
- **Espacios:** arrastra las dos líneas azules o escribe los números. Abajo se ve la letra entre otras. En «Texto de prueba» puedes escribir una palabra o una frase; se recuerda para cada fuente. Lo que aún no está dibujado sale en gris.
- **Líneas de altura:** mayúsculas, altura de x, ascendente y descendente son de toda la fuente y no se mueven al editar una letra. Se cambian en «Letra → Líneas de altura…».
- Todo se deshace con ⌘Z, también lo hecho en otra letra.
- Las letras con acento de las Type 1 suelen estar hechas con otras dos. Cambian solas al cambiar esas. «Editar suelta» las separa.

Al editar una letra se quitan sus hints, que eran del dibujo anterior. Un OTF o TTF editado conserva el kerning y las ligaduras fi y fl, pero pierde las demás funciones OpenType y los hints. El programa lo avisa al abrirlo.

## Letras con acento

Dibuja las letras sin acento y los signos sueltos: ´ ` ˆ ˜ ¨ ¸ y, si los usas, ˚ ˇ. Después, «Letra → Montar las letras con acento» (⇧⌘M) hace á, ñ, ü, ç y las demás. Solo monta las que están vacías, y dice qué falta por dibujar. Se puede repetir cuando haya más letras.

- Las montadas cambian solas cuando cambias la letra o el signo.
- **La altura la marca el signo suelto.** Dibújalo por encima de la altura de x, donde lo quieras en las minúsculas; en las mayúsculas sube solo.
- Para ajustar una, ábrela y mueve el acento, que sale en azul, con el ratón o las flechas. «Editar suelta» la separa del todo.
- La i sin punto sale de la i. Si falta ˇ, usa ˆ con media vuelta. Si falta ˚, usa °.

## Signos de puntuación

Los signos y los acentos sueltos entran con un grosor propio: el 85 % del de las letras. Se cambia en «Signos (%)»; en blanco, entran como vienen. El punto, la coma o las comillas menguan enteros; el guion, solo de alto; «!», «?» o los paréntesis conservan su altura. Un ⌘Z después de pegar deja el signo como venía. En los que ya estaban, «Ajustar al 85 %».

## Otros pesos

«Letra → Crear otro peso…» (⇧⌘B) saca una Light, una Bold o la que haga falta a partir de la fuente abierta. Se ve debajo de la actual mientras se mueven el grosor, la anchura y los trazos horizontales. Crea una fuente aparte, sin guardar; la de partida no cambia.

- Conserva las alturas, los puntos de cada letra, el kerning y las letras montadas con acento.
- Al acabar dice qué letras conviene repasar: huecos casi cerrados o trazos demasiado finos.

## Nombre y autor

«Archivo → Datos de la fuente…» (⌘D) cambia el nombre, el estilo, el autor y el copyright. Es el nombre que se ve en Illustrator y en los demás programas. El fichero del proyecto conserva el suyo.

## Otras versiones de una letra

«Letra → Añadir otra versión de la letra» (⇧⌘A) crea otra «A» dentro de la misma fuente; empieza igual que la normal y se cambia a gusto. En la tabla sale detrás de su letra: «A 2», «A 3»…

- Al escribir se turnan solas: cada letra mira cuál de sus versiones salió la última vez entre las seis anteriores, y pone la siguiente. Se apaga en «Letra → Turnar las versiones al escribir».
- En Illustrator e InDesign también se eligen a mano, como alternativas o conjuntos estilísticos.
- Heredan el kerning de la normal. Las letras con acento no tienen versiones propias, salvo que se añadan.

## Ligaduras

«Letra → Nueva ligadura…» (⇧⌘L): se escriben las letras que se unen (LL, fi…) y se crea con ellas puestas seguidas, listas para retocar o para pegar encima otro dibujo. Van en OTF, TTF y WOFF2. «Quitar la versión o la ligadura» las retira.

## Kerning

«Letra → Kerning entre parejas…» (⌘K), o el botón «Kerning…» de la ventana de la fuente.

- Escribe un texto o elige uno en «Ejemplos». Pulsa entre dos letras y arrastra: a la izquierda se juntan, a la derecha se separan. También con las flechas ← → (con Mayúsculas, de diez en diez) o escribiendo el número. ↑ ↓ cambian de pareja, y la tecla de borrar quita el kerning.
- **También en las letras con acento:** si cambias «AV», cambian igual «ÁV», «ÀV»… No toca las que ya tenían un valor distinto, ni las que por ese lado tienen otra forma, como la «ď». Si cambias «ÁV», cambia solo esa.
- A la derecha está la lista de parejas. Busca «A» o «AV», y pulsa una para verla.
- Se deshace con ⌘Z, igual que el dibujo.

## Qué no toca

Los originales solo se leen. Las convertidas van a una carpeta nueva, «Convertidas», con las mismas subcarpetas y un `informe.txt`. Si ya existe, crea «Convertidas 2». Nunca escribe encima. Guardar solo sustituye el proyecto UFO que tenías abierto.

## Copia automática

Unos diez segundos después de cada cambio, FontFly guarda una copia aparte de lo que aún no has guardado. Si se cierra de golpe, al volver a abrirlo ofrece recuperarla. Tu fichero no cambia hasta que guardas tú. Al guardar o cerrar bien, la copia se quita. Está en `~/Library/Application Support/FontFly/Sin guardar`.

## Dónde funciona

Pide macOS 10.14.4 (Mojave) o posterior, con procesador Intel o de Apple. Probada en Mojave y en macOS 15 Sequoia, con Intel. **En los Mac con chip de Apple debería funcionar, pero todavía no se ha probado.**

## Qué falta

- Kerning por grupos: se leen y se respetan los que haga otro programa, pero aquí se cambia pareja a pareja.
- Que en un OTF o TTF la «á» siga a la «a»: ahí cada letra va suelta.
- Multiple Master, `.fog`, `.ttc` y Type 3 hechas con otros programas.
- Pasar de TTF a OTF y de OTF moderna a TTF desde «Convertir». Sí se puede abriéndola, guardándola como UFO y exportando.
- Fuentes variables, con todos los pesos en un solo fichero.

## Cómo se monta

```bash
./construir.sh ~/carpeta-nueva
```

Necesita Xcode y Python 3.11 de python.org con fontTools y brotli. El programa montado ya lleva todo dentro y no necesita nada. Las variables `BROTLI` y `FIRMA` se explican al principio de `construir.sh`.

La ventana está en `fuentes/` (Swift) y el motor en `motor/` (Python). El motor también funciona solo:

```bash
python3 motor/motor.py convertir --formatos otf --salida ~/Desktop/Convertidas CARPETA
```

Pruebas sin abrir ventanas: `FontFly --prueba CARPETA_DE_IMAGENES FUENTE COSAS_PARA_CONVERTIR` y `FontFly --prueba-letra CARPETA [FUENTE]`, que maneja el editor con un ratón simulado. La copia automática se prueba con `FontFly --prueba-copia CARPETA parar` y después `volver`.

## Licencias

Copyright (c) 2026 lamosquita.net.

FontFly es software libre, con licencia [GPL-3.0](LICENSE) o posterior: puedes usarlo, estudiarlo, cambiarlo y repartirlo, también cobrando, pero quien reparta una copia, cambiada o no, tiene que dar también su código completo con esta misma licencia. La versión 0.11 se publicó con licencia MIT y la conserva; el cambio vale para todo lo posterior.

Con tres condiciones más, que están en [AVISO.md](AVISO.md): decir a la vista que el programa está basado en FontFly, de lamosquita.net; ponerle otro nombre y otro icono si lo has cambiado; y no usar los nuestros como marca.

Dentro del programa van Python (licencia PSF), [fontTools](https://github.com/fonttools/fonttools) (MIT) y [brotli](https://github.com/google/brotli) (MIT), sin modificar; sus licencias están en `Contents/Resources/licencias`.

Las fuentes que hagas con FontFly son tuyas. Antes de modificar o convertir una fuente ajena, mira si su licencia lo permite.
