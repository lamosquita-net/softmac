# Programa de genealogía propio, a partir de Gramps

Estudio inicial · 23-12-2026 · Código mirado: Gramps 6.1.0-beta2 (`maintenance/gramps61`, 504c532), comparado en algunos puntos con la 6.0.8.

## Resumen en una página

**Se puede hacer, y es legal.** Gramps es libre (GPL). Puedes cambiarlo y repartirlo, incluso cobrando, si entregas también el código. Conviene otro nombre y otro icono.

**La parte buena de Gramps se puede separar de la fea.** Lo he probado: el núcleo abrió el árbol de ejemplo (2.157 personas) en este Mac sin tener GTK instalado, que es la biblioteca de sus ventanas. Después lo guardé y lo volví a leer: **10.545 fichas de 10.545, idénticas**.

**Recomendación: conservar el núcleo de Gramps y hacer toda la interfaz nueva con Qt.** La idea que se te adelantó aguanta las pruebas. Sirve para Mac Intel, Apple Silicon y Ubuntu con un solo código.

**No haría una bifurcación clásica.** En vez de retocar Gramps entero, metería su núcleo dentro de un programa nuestro, casi sin tocarlo. Así se pueden recibir sus mejoras durante años.

**Mojave es obligatorio (decidido por ti el 23-12-2026).** El Qt actual pide macOS 14, así que el programa se hará sobre un Qt de 2022 (6.4), el último que admite Mojave. Es lo primero que hay que probar en la 6,1, antes de construir nada encima.

**Power Mac G5: no portar esto.** Mejor un visor pequeño en Cocoa que lea los ficheros de Gramps. Es otro programa, más corto, y puede esperar.

**Tu árbol no corre peligro.** El programa trabajaría siempre con una copia y no escribiría nunca en la carpeta de Gramps.

**Primera versión útil:** abrir una copia de un árbol, ver el árbol, ver fichas y fotos, y buscar. Sin editar. Si eso ya te gusta más que Gramps, seguimos.

**Lo que decides tú:** si será solo para ti o público, el nombre, y si editar es imprescindible desde el principio.

**Lo que no he probado:** nada con Qt, nada en Ubuntu, nada en Mojave y nada en Apple Silicon. Eso es la fase 0.

---

## 1. Licencia

No soy abogado; esto es lo que dicen los textos.

| Pieza | Licencia | Qué supone |
|---|---|---|
| Código de Gramps | GPL 2 «o posterior» | Lo que repartamos con él dentro también tiene que ser GPL |
| Dibujos e iconos de Gramps | Muchos CC BY-SA 2.5; algunos GPL 3 (`images/LICENSE`) | Mejor no usarlos: haremos los nuestros |
| Qt para Python (PySide6) | LGPL 3, GPL 2 o GPL 3, a elegir | Compatible. Algunos módulos, como Qt Charts, son solo GPL 3 [1][2] |
| Pillow (imágenes), PyICU (orden alfabético) | MIT o similar | Solo hay que citarlos |
| gramps-gedcom7 (lector de GEDCOM 7) | MIT | Se puede usar |
| Gramps Web | AGPL 3 | **No copiar su código**: obligaría a más cosas |
| Mapas de OpenStreetMap | Normas propias | Su servidor prohíbe descargar mapas para usarlos sin conexión [3] |

**Obliga a:** entregar el código a quien reciba el programa, mantener los avisos de autoría y decir qué se ha cambiado.

**Permite:** cambiarlo todo, cobrar, usarlo en privado sin enseñar nada a nadie.

**No permite:** repartir una versión cerrada.

**Propuesta:** publicar el conjunto como GPL 3 o posterior, y dejar nuestros arreglos al núcleo en «GPL 2 o posterior» para poder ofrecérselos a Gramps.

**Nombre y logotipo.** No he encontrado una norma de Gramps sobre su marca, ni he podido confirmar si está registrada. Por prudencia: nombre e icono propios, y una línea que diga «usa el núcleo de Gramps; no es un producto del proyecto Gramps».

**Tus datos.** La GPL pide avisos de autoría, pero valen con el nombre del proyecto. No hace falta que aparezca el tuyo. Ojo: el certificado «Developer ID» sí enseña el nombre de su titular a quien lo mire.

**Tienda de Apple.** La GPL suele chocar con sus condiciones. Contaría con repartirlo fuera de la tienda. (Esto lo digo de memoria, no lo he comprobado ahora.)

## 2. Cómo está hecho Gramps

He contado las líneas de Python sin las pruebas, y qué ficheros mencionan GTK o la carpeta de la interfaz.

| Parte | Líneas | En ficheros atados a la interfaz | Se aprovecha |
|---|---:|---:|---|
| `gen` (núcleo: personas, fechas, base de datos, filtros) | 117.096 | 3.680 (5 ficheros de 597) | Sí, casi entero |
| `cli` (órdenes sin ventanas) | 3.518 | 765 | Sí |
| `gui` (ventanas) | 98.079 | 87.322 | No |
| `plugins` (complementos) | 161.278 | 71.058 | Algo más de la mitad |
| **Total** | **379.971** | **162.825 (43 %)** | **unas 217.000 líneas limpias (57 %)** |

Por tipo de complemento:

| Limpio, sin interfaz | Se arregla con poco | Hay que rehacerlo |
|---|---|---|
| Base de datos, parentescos (23 idiomas), informes de texto y gráficos, casi toda la importación | Exportar a Gramps y a GEDCOM, web narrativa | Vistas, barras, paneles (*gramplets*), casi todas las herramientas |

**Traducciones:** 57 idiomas. El español está completo (7.667 textos). Sirven para los textos del núcleo; los de nuestra interfaz serían nuevos.

### Qué probé

Todo en una carpeta temporal y con el árbol de ejemplo de Gramps. No abrí tu Gramps ni tu carpeta.

| Prueba | Resultado |
|---|---|
| Abrir el árbol de ejemplo sin GTK | Bien: 2.157 personas, 3.432 hechos, en 4,8 s |
| Exportar a formato Gramps y volver a leer | 10.545 de 10.545 registros idénticos |
| Exportar a GEDCOM 5.5.1 y volver a leer | Personas y familias, todas. **Se pierden** 438 de 1.296 lugares y las 2 etiquetas; las notas pasan de 19 a 36 |
| Exportar sin GTK | Falla tal cual. Con un sustituto de unas pocas líneas, funciona |

### Dónde se cruzan núcleo e interfaz

Son pocos sitios, y habría que ofrecer estos arreglos a Gramps:

- Los exportadores piden una ventana de opciones aunque no se use.
- `gen/db/upgrade.py` puede querer abrir un aviso con GTK al actualizar un árbol antiguo.
- `gen/plug/_gramplet.py` depende de una pieza de `gui`.
- El registro de la vista de mapas falla si no hay GTK. No impide seguir.
- La función `has_display()` deja mal los argumentos del programa si falta GTK. Parece un fallo suyo.

### Velocidad con árboles grandes

Árbol inventado de 50.000 personas, con una ficha sencilla cada una, en este Mac:

| Operación | Tiempo |
|---|---:|
| Buscar recorriendo todas las personas, como hace a menudo Gramps | 2,57 s |
| La misma búsqueda por nombre preguntando a la base de datos | 0,045 s |
| Pedir 100 personas ordenadas de en medio de la lista | 0,067 s |
| Leer 100 fichas completas | 0,007 s |

Conclusión: la base de datos es rápida. La lentitud viene de cómo se usa. Nuestra interfaz debe pedir solo lo que se ve en pantalla. Con fichas reales, más cargadas, los tiempos subirán.

## 3. Quejas de Gramps y qué hacen mejor otros

**Quejas encontradas:**

- Demasiados clics y órdenes escondidas en menús. En el editor se abren ventanas sobre ventanas, con dos botones «Aceptar» a la vista [4].
- Quien llega de nuevo se pierde. Una reseña de 2024 lo puso penúltimo de su lista porque no encontraba las funciones [5]. La escribe un competidor, así que con cuidado.
- Lentitud: un usuario con 186.000 nombres esperaba entre 40 y 90 segundos por búsqueda. El responsable halló un fallo y mejoras para la 6.1 [6].
- Aspecto extraño en Mac. La fuente que lo desarrolla es de 2011 [7]; hoy puede ser distinto.
- GEDCOM 7: el lector es experimental y va aparte; no hay exportador [8].

También hay defensores: usuarios de veinte años que no ven problema en los clics [4]. Y el propio Gramps prepara una vista de persona más compacta.

**Qué copiar de cada uno (la idea, no el código):**

| Programa | Lo que hace bien | Lo que no nos sirve |
|---|---|---|
| MacFamilyTree 11 | Aspecto de Mac, árbol interactivo, informes bonitos. Universal, desde macOS 12 [9] | De pago, cerrado, solo Apple |
| Gramps Web | Tocar y editar en el propio gráfico, línea de tiempo, mapas, buscar en todo el texto, caras en las fotos [10] | Necesita un servidor. AGPL |
| Ancestris | Árbol dinámico, muchas ayudas de control, anuncia GEDCOM 7 [11] | Hecho en Java |
| webtrees | Varias personas a la vez por la web; privacidad fina [12] | Necesita web y base de datos. GPL 3 |

**Una alternativa honrada:** si lo que quieres es solo ver mejor tu árbol, Gramps Web ya existe y se sincroniza con Gramps. Avisan de que esa sincronización no es una copia de seguridad: lo que se borra en un lado se borra en el otro [13].

## 4. Tres formas de hacerlo

| | A. Qt sobre el núcleo | B. Página web local sobre el núcleo | C. Mac nativa |
|---|---|---|---|
| Aspecto en Mac | Bueno, con trabajo: menús, atajos y modo oscuro | Se nota que es una página | El mejor |
| Ubuntu | El mismo código | El mismo código, con otra ventana | Otro programa entero |
| Árboles grandes | Bien: habla directo con el núcleo | Bien, con una capa más por medio | Muy bien, pero hay que reescribir o encajar el núcleo |
| Universal Intel + M | Qt ya viene universal | Fácil | Fácil |
| macOS mínimo | 14 con el Qt de hoy; 13, 12 u 11 con otros anteriores; 10.14 con Qt 6.4 | Podría bajar a Mojave, con un motor web viejo | A elegir |
| Tamaño a descargar | Estimo entre 100 y 200 MB. Gramps ocupa 116–121 MB | El menor de A y B | Pequeño sin Python |
| Mantenimiento | Un solo lenguaje, Python | Dos lenguajes y una comunicación entre ambos | Perdemos lo que mejore Gramps |
| Imprimir y PDF | Incluido en Qt | Peor control | Muy bueno |

**Recomiendo la A.** La C tira lo mejor de Gramps y deja fuera Ubuntu. La B es buena segunda opción: si Qt no va bien en Mojave y Mojave es imprescindible, sería el cambio natural. La maqueta está en HTML porque es la forma rápida de enseñarla, no porque el programa vaya a serlo.

### Qué macOS admite cada Qt

Según las etiquetas de los paquetes oficiales y la documentación de Qt [1][14]:

| Qt para Python | macOS mínimo | Tus Mac |
|---|---|---|
| 6.12 (hoy) | 14 | 7,1 sí |
| 6.10 y 6.11 | 13 | 7,1 sí |
| 6.8 y 6.9 | 12 | 7,1 sí |
| 6.5 a 6.7 | 11 | 7,1 sí |
| **6.4** | **10.14 (Mojave)** | 7,1 y 6,1 |

**Propuesta:** escribir usando solo lo que ya existía en Qt 6.4, y hacer dos paquetes del mismo código: uno moderno y otro «Mojave», con Python 3.11. El coste es probar dos veces y renunciar a novedades. El Qt 6.4 ya no recibe arreglos, así que el paquete Mojave tendría fecha de caducidad. No sé qué sistema tiene la 5,1; dímelo si cuenta.

### Universal, sin tener un Mac con chip M

- Qt para Python ya viene universal. Pillow se publica en dos mitades que hay que unir. PyICU no trae paquete hecho: hay que compilarlo.
- Este Mac puede **fabricar** la parte de Apple Silicon, pero no **ejecutarla**. No la daría por buena sin probarla.
- Salidas: que la pruebe alguien con un Mac M, o usar los Mac M de GitHub cuando exista repositorio. Mientras tanto, solo Intel.

## 5. Power Mac G5

| | Portar Python + GTK + Gramps | Visor propio en Cocoa |
|---|---|---|
| Qué exige | Python 3.10, GTK 3.24 y decenas de bibliotecas en Leopard | Leer un fichero XML comprimido; el sistema ya trae lo necesario |
| Señales | En MacPorts hay fallos abiertos en 2025 al compilar Python 3.13 y GTK 3 en Leopard PowerPC [15] | Ya haces programas Cocoa para el G5 |
| Resultado | Lento, frágil, con aspecto de Linux | Rápido y de Mac |
| Mantenimiento | Pelea continua | Pequeño: el formato cambia poco |

**Recomiendo el visor**, con estas reglas:

1. Lee `.gramps` y `.gpkg` (este lleva también las fotos). GEDCOM, después. Es mejor el formato de Gramps porque GEDCOM pierde datos, como se ve en la prueba.
2. No abre directamente la base de datos de Gramps: cambia de una versión a otra.
3. Al principio **solo lectura**: árbol, ficha, fotos y búsqueda.
4. Si más adelante quieres escribir en el G5, que apunte los cambios en un fichero aparte y se revisen en el Mac moderno.
5. No comparte código con el programa grande: comparte el formato y el árbol de ejemplo para probar.

Referencia de tamaño: el árbol de ejemplo ocupa 2,8 MB en XML. Uno de 50.000 personas rondaría los 65 MB, manejable si el visor lo convierte una vez en un índice propio.

## 6. Cómo seguir recibiendo mejoras de Gramps

En los últimos doce meses, la rama principal tuvo 153 cambios en el código. 74 tocaron el núcleo y 56 la interfaz. Solo 18 tocaron los tipos de datos y 9 la base de datos. Es decir: hay mejoras que merece la pena recibir, y las piezas delicadas se mueven poco.

1. **Núcleo aparte y congelado.** Una copia de una versión concreta, nunca «lo último». Nuestra interfaz va en otra carpeta.
2. **Una sola puerta.** La interfaz no habla con Gramps directamente: pasa por una capa nuestra, pequeña. Si Gramps cambia algo, se arregla ahí.
3. **Pocos parches.** Los de la sección 2, cada uno en su fichero y con explicación. Se ofrecen a Gramps; los que acepten, desaparecen de nuestra lista.
4. **Examen antes de cada subida.** Las pruebas del núcleo de Gramps más la nuestra: abrir, exportar, volver a leer y exigir que todo sea idéntico.
5. **Subir cuando interese.** Correcciones, a menudo; versiones grandes, con calma.

**Con cuál empezar:** la 6.1 cuando sea definitiva; hoy es beta. La 6.0.8 si urge.

## 7. Compatibilidad y cuidado del original

**Atención a las versiones.** La 6.0 usa la base de datos número 21 y la 6.1, la 22. Si se actualiza un árbol con la 6.1, tu Gramps 6.0.5 ya no podrá abrirlo. Por eso no se debe abrir nunca el original.

| Formato | Abrir | Guardar |
|---|---|---|
| Gramps (`.gramps`, `.gpkg`) | Desde el principio | Sí, y es el camino de vuelta a Gramps |
| Árbol ya instalado de Gramps | Copiándolo primero, con Gramps cerrado y con tu permiso | Nunca |
| GEDCOM 5.5.1 | Sí, ya lo hace el núcleo | Sí, avisando de lo que se pierde |
| GEDCOM 7 | Con la biblioteca gramps-gedcom7, marcada como experimental | Más adelante: no existe exportador y hay que hacerlo |

**Reglas para no estropear nada:**

1. Importar siempre es copiar. El programa tiene su propia carpeta.
2. No escribir nunca en la carpeta de Gramps. Se comprueba con una prueba automática.
3. Copia de seguridad fechada antes de cada sesión con cambios.
4. Deshacer siempre disponible, también tras cerrar el programa.
5. Al exportar, volver a leer el fichero y comparar. Si algo falta, decirlo con nombres.
6. Las fotos se enlazan o se copian, según elijas. Nunca se mueven ni se borran.

## 8. Fases

No pongo fechas: dependen de lo que decidas y de lo que salga en la fase 0.

| Fase | Qué sale | Se da por buena si |
|---|---|---|
| **0. Pruebas de riesgo** | Ventana mínima con Qt 6.4 que abre el árbol de ejemplo. Primero en la 6,1 con Mojave | Funciona en la 7,1, la 6,1 con Mojave y Ubuntu; el árbol se mueve suave con 50.000 personas |
| **1. Primera útil** | Árbol, ficha, fotos y búsqueda. **Solo ver** | Con una copia de tu árbol la prefieres a Gramps para consultar |
| **2. Editar** | Cambiar hechos, añadir personas, deshacer, copias, volver a Gramps | Ida y vuelta idéntica; dejas de abrir Gramps para el día a día |
| **3. Tiempo y pruebas** | Línea de tiempo, documentos con transcripción, caras en fotos | |
| **4. Repartir** | Informes, GEDCOM 7, universal probado en un Mac M, paquete para Ubuntu | |
| **G5** | Visor propio, cuando quieras a partir de la 1 | Abre el mismo fichero que el programa grande |

## 9. Riesgos

| Riesgo | Qué haría |
|---|---|
| Qt 6.4 da problemas en Mojave | Se sabe al empezar la fase 0. Como Mojave es obligatorio, se pasaría a la opción B |
| Se hace enorme | La fase 1 no edita. Nada nuevo hasta que uses lo anterior |
| Editar es más difícil de lo que parece | Gramps tiene unos 30 editores. Empezar por los cinco datos que más cambias |
| Gramps cambia su formato | Versión congelada y examen antes de subir. Para la 6.2 ya se discuten cambios en la base de datos [16] |
| La versión para chip M falla sin que lo sepamos | No publicarla hasta que alguien la pruebe |
| Perder datos | Reglas de la sección 7 |

## 10. Lo que te toca decidir

1. **Mojave en la 6,1: decidido, es imprescindible** (23-12-2026).
2. **¿Solo para ti o para publicarlo?** Si es público, habrá que publicar el código.
3. **¿La primera versión puede ser solo para ver?** Recomiendo que sí.
4. **Nombre.**
5. **Fase 0: descarga de Qt aprobada y hecha** (23-12-2026). Falta probar en la 6,1 y en los demás equipos.

## 11. Fase 0: lo hecho el 23-12-2026

Has dado por buena la maqueta y el permiso para descargar Qt. Has pedido árboles grandes con ramas que se ocultan y se muestran, aspecto propio de Mac, más facilidad de uso, guardar bien los datos extra, exportar a GEDCOM y, más adelante, ADN en los perfiles.

### Prototipo

Es una ventana de verdad con Qt 6.4.3, solo para ver: árbol, ramas, buscador y panel de la persona. Trabaja con una copia del árbol y nunca escribe en el original. Está en `aplicaciones/0.0.9/` y lleva dentro todo lo que necesita.

Árbol inventado de 50.000 personas, en este Mac Pro 7,1 (la 6,1 será más lenta):

| Acción | Tiempo |
|---|---|
| Abrir y dibujar | 0,06 s |
| Buscar un nombre | 0,08 s |
| Abrir o cerrar una rama | 0,002 s |
| Mostrar 4.043 personas a la vez | 0,16 s |
| Moverse con esas 4.043 | 0,024 s por imagen |
| Verlas enteras de lejos | 0,11 s por imagen; se nota, hay que mejorarlo |

**Mojave: funciona** (23-12-2026, en la 6,1, sin mostrar la ventana). Se sigue con Qt. **Sin probar todavía:** macOS 26, chip M y Ubuntu.

**Versión 0.0.3, con tus comentarios:** letra más grande y ajustable, generaciones y cuatro vistas a mano, un color por cada abuelo con su explicación, dos apellidos, y abrir GEDCOM.

**Versión 0.0.4:** la rueda del ratón acerca y aleja; el padre y la madre llevan los dos colores de sus padres; un botón por abuelo resalta su rama y te lleva a ella; importar a la vista o soltando el fichero en la ventana; exportar a GEDCOM y a Gramps. 55 pruebas automáticas.

**Versiones 0.0.5 y 0.0.6:** ya se puede editar (nombre, apellidos, sexo, hechos, lugares y datos extra de la persona y de sus familias), con deshacer y rehacer. Antes del primer cambio de cada día guarda sola una copia completa en `~/Library/Application Support/Genealogia-prototipo/copias/`. Los colores salen de la persona principal, los fallecidos llevan una marca pequeña y la barra es solo para mirar el árbol. 89 pruebas automáticas. En 50.000 personas, el primer guardado del día tarda unos 19 s por esa copia.

**Versión 0.0.7:** cada persona tiene un «+» para añadir un pariente (padre, madre, hermano o medio hermano, pareja o nuevas nupcias, hijo). Se elige el parentesco y se rellena la misma ficha de editar, con los apellidos ya propuestos. Padres y hermanos se despliegan con un solo mando por persona. 140 pruebas automáticas.

**Versión 0.0.8:** al añadir un pariente se puede unir a alguien que ya está en el árbol. Si no puede ser (sería su propio antepasado, ya tiene padres, ya son pareja…) lo dice y no deja. Los medios hermanos salen junto a los demás, con la línea a trazos. 181 pruebas automáticas (`prueba.py`, `prueba_parientes.py`, `prueba_unir.py`). 

**Versión 0.0.9, ya como Alcurnia** (nombre elegido por el autor el 23-12-2026): se puede separar a dos personas sin borrar a nadie, o quitar a una; antes explica qué va a pasar. Los datos pasan solos de `Genealogia-prototipo` a `~/Library/Application Support/Alcurnia` al abrirla por primera vez; queda un enlace con el nombre viejo. 224 pruebas automáticas en cinco ficheros. La carpeta del proyecto sigue llamándose `genealogia`.

**Versión 0.0.10:** notas y fuentes. Se ven en la ficha y se añaden con «+ Fuente» y «+ Nota» debajo del nombre, de cada hecho, de la persona y de cada familia. Una fuente lleva título (se reutiliza la que ya hay), página o enlace, fiabilidad y si es privada. Si una nota o fuente se usa en otros sitios, lo que se cambia aquí no cambia allí. Icono del autor (`empaquetar/icono/`). 261 pruebas automáticas en seis ficheros. Falta: notas y fuentes de los datos extra y de los lugares.

**Versión 0.0.11:** fotos y lista de fuentes. Las fotos se quedan donde están; se apunta la ruta y se guarda una copia pequeña en `cache/fotos`, así el árbol va rápido aunque estén en un disco de red o no esté montado. El recorte se guarda como lo hace Gramps, sobre la foto sin enderezar. «Fuentes del árbol…» permite corregirlas, ver quién las usa y unir las repetidas. 315 pruebas automáticas en siete ficheros (`prueba_fotos.py` es nueva). Falta: transcripción de una cita, documentos que no son fotos, fotos en hechos y familias.

**Versión 0.0.12:** vista de abanico (`trazado.abanico`, `ventana.Celda`), con sus propias generaciones (hasta 10), huecos para añadir a quien falta y flechas para seguir por una rama. 347 pruebas automáticas en ocho ficheros (`prueba_abanico.py` es nueva). Con 7 generaciones llenas, pintar tarda 0,23 s y el zoom usa un dibujo ligero de 0,06 s. Idea: guardar o imprimir la vista en PDF.

**Versión 0.0.13:** guardar cualquier vista en PDF (`papel.py`, Archivo → «Guardar en PDF o imprimir…», Cmd+P): de A4 a A0 o a medida, repartida en hojas A4 para pegarlas, con lo que se cuenta de las personas vivas a elegir. 438 pruebas automáticas en nueve ficheros (`prueba_papel.py` es nueva y lee los PDF con macOS).

**Versión 0.0.14:** ADN en los perfiles (`genes.py`, los datos; `adn.py`, las ventanas; botón «ADN…» de la ficha, Cmd+D). Varias pruebas por persona, de cualquier empresa, y también ADN reconstruido, siempre marcado como tal. Orígenes (escritos o pegados de la web), grupos paterno y materno, y parientes por ADN: a mano o de un CSV, con las columnas reconocidas y corregibles. Calcula qué parentesco puede ser y, si el pariente está en el árbol, si la cantidad encaja. Avisa del fichero bruto y no lo importa. 517 pruebas automáticas en diez ficheros (`prueba_adn.py`, 79).

- **Dónde se guarda:** cada prueba es un dato extra «Prueba de ADN» con una nota legible; los parientes sin colocar, en otra nota («Parientes por ADN»); los que están en el árbol, una asociación «ADN». Todo son campos de Gramps. Las asociaciones «DNA» con tramos, de otros programas, se leen y no se tocan.
- **Formatos de las empresas:** ninguna publica el suyo, y no los he podido comprobar con ficheros reales. Las columnas se reconocen por su nombre y quien importa las confirma.
- **Tabla de parentescos:** Shared cM Project 4.0, de Blaine T. Bettinger (marzo de 2020, CC BY 4.0), en la versión de Jonny Perl: <https://dnapainter.com/tools/sharedcmv4>. El orden de «Puede ser» es nuestro, por cercanía a la media: no son probabilidades.
- **Para más adelante:** comparar listas de varias pruebas y agrupar parientes por rama.

**Versión 0.0.15:** tras probarla el autor. El botón «Importar fichero…» está siempre a la vista, cada empresa dice qué sirve y qué no, y al elegir el ADN en bruto se explica por qué no vale y se ofrece pegar orígenes o apuntar parientes. El ADN en bruto no se lee ni se compara: al intentarlo, un filtro de seguridad del asistente cortó el trabajo. 523 pruebas (`prueba_adn.py`, 85).

**Versión 0.0.16:** también se reconoce el ADN en bruto cuando le falta la línea de títulos (antes se tomaba por una lista). Al importar una lista, las columnas se eligen solas y quedan recogidas tras «Cambiar columnas…»; si el fichero no parece una lista, se dice. 526 pruebas (`prueba_adn.py`, 88).

### Cómo se trae Gramps

El motor de Gramps ya está entero dentro. No se copia función a función: se usa el suyo y se hace la pantalla de cada cosa. Exportar ha sido la primera. El exportador de Gramps, sin filtros, escribe la ruta completa de cada foto y todas las notas sueltas, también las de personas que se han quitado; aquí se filtra antes.

### Datos extra y ADN

Prueba con dos personas inventadas, guardando y volviendo a leer:

| Dato | Formato de Gramps | GEDCOM 5.5.1 |
|---|---|---|
| Dato extra de una persona («Color de ojos») | Se conserva | Se conserva |
| Dato extra de una familia («Casa familiar») | Se conserva | Sale en el fichero, pero Gramps **lo pierde al volver a leerlo**. Nuestro programa sí lo lee desde la 0.0.5 |
| Relación por ADN entre dos personas | Se conserva | Se conserva |
| Tramos de ADN compartidos | Se conservan | Se conservan, pero la nota pierde su tipo |

**Propuesta:**

1. Guardar siempre en el formato del núcleo. Los datos extra usan los campos libres que Gramps ya tiene, así el árbol se sigue abriendo en Gramps.
2. GEDCOM es para compartir, no para guardar. Antes de exportar, la aplicación dirá qué se va a perder.
3. ADN: resultado, empresa, haplogrupos y parientes con el ADN compartido, en esos mismos campos. El fichero bruto del laboratorio no se importa al árbol.
4. **El ADN no sale nunca en un GEDCOM si no se marca a propósito.** Gramps lo exporta sin avisar. **Hecho en la 0.0.4**, también con las personas vivas y lo privado.

5. **Permiso persona a persona. Hecho en la 0.0.17.** El ADN sigue apagado al exportar a GEDCOM. Al encenderlo no hay nadie marcado: se marca de quién sale y se confirma que consta su permiso, cada vez. Lo que es de dos personas solo sale con el permiso de las dos. Los parientes que no están en el árbol van aparte, también apagados.
6. **Sin internet. Hecho en la 0.0.17.** El programa corta cualquier intento de conexión de su código Python, y la parte de red de Qt no va dentro de la aplicación. Un enlace pulsado por el usuario se abre en su navegador. «Ayuda → Privacidad…» lo explica.

7. **Comparar en local el ADN en bruto de dos personas. PENDIENTE, bloqueado el 25-12-2026.**
   - **Qué se quiere:** que Alcurnia lea los ficheros en bruto que dan Ancestry, MyHeritage, 23andMe o FamilyTreeDNA y compare dos personas en el propio Mac: cuánto ADN comparten y qué parentesco puede ser. Hoy eso solo lo hacen webs a las que hay que subir los ficheros. El fin es solo genealogía: nada de salud ni de rasgos.
   - **Por qué no está hecho:** los ayudantes de IA de este grupo no pueden escribir esa parte. Sus filtros automáticos de biología cortan la respuesta. Ha pasado dos veces: con Fable 5.2 el 24-12 y con Opus 5.6 el 25-12.
   - **Qué dice el aviso:** que esas salvaguardas son amplias a propósito y que a veces marcan trabajos legítimos de biología. No da más explicación, y el ayudante no ve la regla concreta ni puede cambiarla. No es un juicio sobre la petición, que es legítima.
   - **Qué no hay que hacer:** pedirlo otra vez con otras palabras o a trozos para colarlo. Es rodear el filtro y se corta igual.
   - **Qué hay hecho:** el programa reconoce el fichero en bruto, con o sin línea de títulos, y lo rechaza explicándolo. Orígenes, parientes con sus cM y el parentesco probable por cM sí funcionan (`genes.py`, `adn.py`).
   - **Qué falta:** un módulo sin Qt, por ejemplo `prototipo/comparar.py`, que dé el total de cM, el tramo mayor y el número de tramos. La ventana de ADN ya sabe guardar un pariente con esos datos, así que unirlo es poco trabajo.
   - **Caminos posibles, a decidir:** (a) avisar a Anthropic del falso positivo desde la página de ayuda que cita el aviso; (b) que esa parte la escriba una persona, o partir de un programa libre que ya lo haga, respetando su licencia; (c) dejarlo para más adelante.

### Documentos y lo que dice cada fuente (0.0.18)

- **Documentos de una persona:** en «Fotos y documentos…» entra cualquier fichero (PDF, texto…), no solo fotos. Se ve qué clase de fichero es y se abre con «Abrir original». La foto del árbol sigue siendo la primera foto.
- **En cada fuente:** una casilla para copiar lo que dice el documento, y «+ Documento» para adjuntar la partida escaneada o un PDF. En la ficha salen «Dice: …» y un enlace «Abrir» por fichero.
- **Dónde se guarda:** el texto, en una nota de la cita de clase «texto de la fuente», que es donde lo ponen Gramps y GEDCOM. Los ficheros, como objetos de la cita. El árbol se sigue abriendo en Gramps.
- **Los ficheros no se tocan ni se copian:** solo se apunta dónde están. El mismo fichero no se repite en el árbol. Al quitarlo de una fuente no se borra.
- **GEDCOM:** el texto sale con la fuente; los ficheros, solo si se marcan las fotos.

## Resultados de ADN de un vistazo (0.0.25)

Pedido el 31-12-2026, tras ver la maqueta (`maqueta/resultados/`): las dos formas, y que se elija.

- **Pantalla «ADN»** (por defecto): botón «ADN» arriba y menú Visualización. A la izquierda, las personas con datos de ADN; a la derecha, los de la elegida. La ficha se esconde mientras tanto y el botón pasa a «Volver al árbol».
- **Ventana aparte**, con pestañas (Resumen, Orígenes, Orígenes antiguos, Líneas, Parientes). Se elige en Preferencias: «Resultados de ADN».
- Las dos usan las mismas piezas (`resultados.py`): rosca o tira de orígenes, las dos líneas, las poblaciones más parecidas por orden y los parientes con una barra por los cM.
- **Sin datos:** se ofrece soltar o elegir el fichero de ADN. **Calculando:** los pasos a la vista (las dos líneas y luego los orígenes) y se puede parar. **Hecho:** se guarda solo en la prueba «Alcurnia (calculado aquí)» y con Cmd+Z se deshace.
- Aquí no se calcula nada: se llama a `haplo.haplogrupos` y a `ancestria.analiza`, sin tocarlos. Del fichero no se guarda nada más que el resultado.
- Solo se enseña lo que está guardado en el árbol. Las poblaciones salen por orden, sin barra: para la barra y la línea del tiempo hacen falta los datos que pide `maqueta/resultados/FORMATO-resultados.md`.
- Los orígenes que no llegan al 1 % se juntan en «Otros» en la gráfica (en «Apuntar o corregir…» siguen todos). Ocho colores como mucho, elegidos para que se distingan con daltonismo, en claro y en oscuro.
- Prueba: `prueba_resultados.py`.

## Fuentes

1. Paquetes de Qt para Python: <https://pypi.org/project/PySide6-Essentials/>
2. Licencias de Qt: <https://www.qt.io/development/open-source-lgpl-obligations>
3. Normas de OpenStreetMap: <https://operations.osmfoundation.org/policies/tiles/>
4. Foro de Gramps, lo más complicado (2026; leída la primera página): <https://gramps.discourse.group/t/what-do-did-you-find-to-be-the-most-complicated-parts-of-gramps/9392>
5. Foro de Gramps, reseña de Tonfotos (2024): <https://gramps.discourse.group/t/gramps-reviewed-in-tonfotos-blog/6493>
6. Foro de Gramps, árboles grandes (2026; leída la primera página): <https://gramps.discourse.group/t/performance-problems-with-large-datasets/9271>
7. Reseña en Mac (2011): <https://bloodandfrogs.com/2011/06/another-look-at-gramps.html>
8. GEDCOM 7 en Gramps: <https://gramps.discourse.group/t/gedcom7-export-status/8598> y <https://gramps.discourse.group/t/gedcom-7-library-future-basis-of-a-new-gedcom-7-import-addon/7781>
9. MacFamilyTree: <https://www.syniumsoftware.com/macfamilytree>
10. Gramps Web: <https://www.grampsweb.org/features/>
11. Ancestris: <https://docs.ancestris.org/books/user-guide/page/gedcom> (sus páginas no coinciden del todo sobre GEDCOM 7)
12. webtrees: <https://webtrees.net/>
13. Sincronización de Gramps Web: <https://www.grampsweb.org/administration/sync/>
14. Qt 6.4 y Mojave: <https://doc.qt.io/qt-6.4/supported-platforms.html>
15. MacPorts en Leopard PowerPC: <https://lists.macports.org/pipermail/macports-tickets/2025-July/357166.html> y <https://lists.macports.org/pipermail/macports-tickets/2025-April/355279.html>
16. Planes de Gramps 6.2: <https://gramps.discourse.group/t/whats-in-development-for-gramps-6-2/9641>

De las fuentes 3, 7, 8, 11, 14, 15 y 16 he leído el resumen del buscador, no la página entera. Los números del código, los tamaños, las etiquetas de los paquetes y el ritmo de cambios los he sacado yo de Gramps, PyPI y GitHub.

### Firmar y publicar (0.0.19)

Decidido el 25-12-2026: Alcurnia se publica en GitHub y en los servidores del autor, como el resto de sus aplicaciones. La tienda de Apple queda descartada: sus condiciones chocan con la GPL, y la licencia se hereda de Gramps y no se cambia.

La 0.0.19 no cambia nada de lo que ve quien la usa. Cambia el guion `empaquetar/crear_app.sh`:

1. Lo propio de cada máquina (la carpeta de copias, el certificado) ya no va escrito en el guion. Va en `empaquetar/local.conf`, que no se publica, o en el entorno.
2. Sin nada, hace lo de siempre: firma local, que solo vale en el Mac donde se crea.
3. Con `FIRMA` (el certificado «Developer ID Application») firma todas las piezas con sello de tiempo y con la protección que pide Apple («hardened runtime»).
4. Con `NOTARIA` (un perfil de `notarytool` guardado en el llavero) la manda a certificar a Apple y le pega el sello, para que abra con doble clic en cualquier Mac sin avisos.
5. Con `DMG=1` hace además la imagen de disco, con el acceso a Aplicaciones y la licencia.

Probado: la aplicación arranca y escribe el PDF con la protección de Apple puesta y sin permisos especiales (`permisos.plist` va vacío). Sin probar: la firma con certificado de verdad y el envío a Apple; eso lo ordena el autor cuando haya una versión más completa.

### Comparar dos ADN en el propio ordenador (0.0.20)

Lo que quedaba pendiente en el punto 7 de «Datos extra y ADN» ya está. El cálculo (`prototipo/comparar.py` y `comparar_mapa.py`, con sus 118 pruebas y sus notas en `COMPARAR-notas.md`) lo ha escrito el autor con otra herramienta. Aquí solo se ha unido a la ventana.

1. En la ventana de ADN, hoja «Parientes por ADN», hay un botón «Comparar dos ADN…». Se eligen (o se sueltan) los dos ficheros en bruto, tal como los da la empresa, y se comparan solos.
2. La comparación va aparte (`adn._Hilo`), para que la ventana no se quede parada los segundos que tarda.
3. Sale cuánto comparten, en cuántos tramos, el tramo mayor y qué parentesco puede ser. Con el nombre de la otra persona, «Apuntar en la lista» la deja como un pariente más, con la nota «Comparado en este ordenador». Si ya estaba, se pone al día; no se repite.
4. Por encima de 3.200 cM se dice «padre, madre o hijo; la misma persona, o un gemelo» (`adn.puede_ser`): al comparar así solo se ve si coinciden por un lado, y un hermano no llega a tanto.
5. Si alguien mete el fichero en bruto en «Importar fichero…», el aviso ya ofrece compararlo.
6. Privacidad: los ficheros se leen y no se copian ni se guardan, ni tampoco su ruta. En el árbol solo queda el resultado. Sigue cerrada la red.

Pruebas: `prueba_adn_comparar.py` (27), con ficheros inventados. Sin probar por esta parte: ficheros reales, que solo ha probado el autor por su cuenta.

### Grupos paterno y materno, en el propio ordenador (0.0.21)

El cálculo (`prototipo/haplo.py`, con sus árboles de referencia `haplo_y.py` y `haplo_mt.py`, sus 220 pruebas y sus notas en `HAPLO-notas.md`) lo ha escrito el autor con otra herramienta, igual que el de comparar. Aquí solo se ha unido a la ventana.

1. En la ventana de ADN, bajo las casillas «Grupo paterno» y «Grupo materno», hay un botón «Sacar los grupos del fichero de ADN…». Se elige (o se suelta) el fichero en bruto y se mira solo.
2. Va aparte (`adn._Hilo`, el mismo de comparar: con dos ficheros compara, con uno saca los grupos), para que la ventana no se quede parada.
3. Sale la línea paterna y la materna, con lo seguro que es cada resultado en palabras llanas («bastante seguro», «probable», «poco seguro: no lo des por definitivo»), la explicación de la rama y los avisos del módulo tal cual. La que no se puede saber se dice.
4. «Poner en la ficha» rellena las dos casillas. La línea que no ha salido no se borra, y lo que ya estaba escrito a mano no se cambia sin preguntar: puede ser más fino que lo que sale de aquí.
5. Si alguien mete el fichero en bruto en «Importar fichero…», el aviso ya ofrece también sacar los grupos.
6. Privacidad: el fichero se lee y no se copia ni se guarda, ni tampoco su ruta. En el árbol solo quedan los dos nombres. Sigue cerrada la red.
7. Observación para el autor del módulo, sin tocarlo: un fichero de texto que no es de ADN no da error; contesta que no trae cromosoma Y ni línea materna. No hace daño (no hay nada que poner en la ficha), pero el mensaje no es el más claro.

Pruebas: `prueba_adn_haplo.py` (24), con ficheros inventados a partir del propio árbol de referencia. Sin probar por esta parte: ficheros reales.

Empaquetado: la imagen de disco se hace ahora antes que el zip y fuera de la carpeta, así que lleva solo la aplicación, la licencia y el enlace a Aplicaciones, también cuando no hay carpeta de copias.

### Orígenes calculados en el propio ordenador (0.0.23 y 0.0.24)

El cálculo (`prototipo/ancestria.py`, con su catálogo `ancestria_paneles.py`, sus 315 pruebas y sus notas en `ANCESTRIA-notas.md`) lo ha escrito el autor con otra herramienta, igual que los de comparar y de los grupos. Aquí solo se ha unido a la ventana. Todavía no hay paneles de poblaciones de verdad: hasta que el autor los fabrique, la ventana dice que faltan y deja poner uno a mano.

1. En la ventana de ADN, en «Orígenes», hay un botón «Calcular aquí con el fichero de ADN…» (y otro igual cuando la persona aún no tiene ninguna prueba). Abre la ventanita «Orígenes calculados aquí»: se elige o se suelta el fichero en bruto y se calcula solo.
2. Va aparte (`adn._Tarea`), con una barra que avanza, y se puede cerrar a medias: el cálculo se para.
3. Sale el reparto por zonas del mundo con su barra de colores, las poblaciones de hoy más parecidas y, si hay panel antiguo, las antiguas con su época. Los avisos del módulo salen tal cual, y siempre se dice que es una estimación orientativa.
4. «Guardar en la ficha» lo apunta como una prueba aparte, «Alcurnia (calculado aquí)», para no mezclarlo con lo que da cada empresa. Si se calcula otra vez, esa prueba se pone al día: no se repite.
5. Paneles (`prototipo/paneles.py`): vienen dentro de la aplicación (`prototipo/paneles/`). Si en la carpeta de datos (`paneles/`) hay uno propio que no es más viejo, se usa ese. «Elegir panel…» guarda como propio un `.zip` elegido a mano, después de comprobar que es un panel. El que hubiera se aparta a `paneles/anteriores/`: no se borra.
6. «Buscar actualizaciones de paneles» es lo único de Alcurnia que toca internet, y solo al pulsarlo y decir que sí. Pide una lista (`indice.json`) a la dirección `paneles.DE_FABRICA`, baja lo que sea más nuevo, comprueba su huella SHA-256 contra la de la lista y que es un panel de la clase que toca, y solo entonces lo instala. No envía nada. Usa el `curl` del propio Mac, que ya trae los certificados. Nunca se conecta al abrir la ventana ni al calcular.
7. Lista que espera en el servidor, `indice.json`: `{"actual": {"fichero": "….zip", "version": "…", "fecha": "AAAA-MM-DD", "sha256": "…"}, "antiguo": {…}}`. «Más nuevo» se decide por la fecha de la cabecera del panel. Desde la 0.0.24 los `.zip` se piden en la carpeta `descargas/`, al lado de la lista, y su nombre publicado empieza por letra o número y acaba en `-<versión>.zip` (por ejemplo `paneles-actual-1.0.zip`); al instalarlo se guarda con el nombre de dentro.
8. Privacidad: el fichero de ADN se lee y no se copia ni se guarda, ni tampoco su ruta. En el árbol solo quedan los porcentajes y una nota con el panel usado y las poblaciones más parecidas.

Pruebas: `prueba_adn_ancestria.py` (76), con paneles y ADN inventados y un servidor de mentira. Sin probar: paneles de verdad (no existen aún), ficheros de ADN reales y la descarga desde el servidor de verdad (no existe aún).
