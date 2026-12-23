# Programa de genealogía propio, a partir de Gramps

Estudio inicial · 23-12-2026 · Código mirado: Gramps 6.1.0-beta2 (`maintenance/gramps61`, 504c532), comparado en algunos puntos con la 6.0.8.

## Resumen

**Es viable y la licencia lo permite.** Gramps es libre (GPL). Se puede cambiar y repartir, incluso cobrando, si se entrega también el código. Conviene otro nombre y otro icono.

**El núcleo de Gramps se puede separar de sus ventanas.** Comprobado: abrió el árbol de ejemplo (2.157 personas) sin tener instalado GTK, la biblioteca de sus ventanas. Al guardarlo y volver a leerlo, **10.545 registros de 10.545 salieron idénticos**.

**Recomendación: conservar el núcleo de Gramps y hacer toda la interfaz nueva con Qt.** Un solo código sirve para Mac Intel, Apple Silicon y Ubuntu.

**No como bifurcación clásica.** En vez de retocar Gramps entero, su núcleo va dentro de un programa propio, casi sin tocarlo. Así se pueden seguir recibiendo sus mejoras.

**macOS 10.14 Mojave es obligatorio**, como en el resto de softmac. El Qt actual pide macOS 14, así que la base será Qt 6.4 (2022), el último que admite Mojave. Es lo primero que hay que probar.

**PowerPC: no portar esto.** Mejor un visor pequeño en Cocoa que lea los ficheros de Gramps. Es otro programa, más corto, y puede esperar.

**Los árboles existentes no corren peligro.** El programa trabajará siempre con una copia y no escribirá nunca en la carpeta de Gramps.

**Primera versión útil:** abrir una copia de un árbol, verlo, ver fichas y fotos, y buscar. Sin editar.

**Sin probar todavía:** nada con Qt, nada en Ubuntu, nada en Mojave y nada en Apple Silicon. Eso es la fase 0.

---

## 1. Licencia

Es una lectura de los textos, no un consejo legal.

| Pieza | Licencia | Qué supone |
|---|---|---|
| Código de Gramps | GPL 2 «o posterior» | Lo que se reparta con él dentro también tiene que ser GPL |
| Dibujos e iconos de Gramps | Muchos CC BY-SA 2.5; algunos GPL 3 (`images/LICENSE`) | No se usan: los de este proyecto serán propios |
| Qt para Python (PySide6) | LGPL 3, GPL 2 o GPL 3, a elegir | Compatible. Algunos módulos, como Qt Charts, son solo GPL 3 [1][2] |
| Pillow (imágenes), PyICU (orden alfabético) | MIT o similar | Solo hay que citarlos |
| gramps-gedcom7 (lector de GEDCOM 7) | MIT | Se puede usar |
| Gramps Web | AGPL 3 | **No copiar su código**: obligaría a más cosas |
| Mapas de OpenStreetMap | Normas propias | Su servidor prohíbe descargar mapas para usarlos sin conexión [3] |

**Obliga a:** entregar el código a quien reciba el programa, mantener los avisos de autoría y decir qué se ha cambiado.

**Permite:** cambiarlo todo, cobrar, usarlo en privado sin enseñar nada a nadie.

**No permite:** repartir una versión cerrada.

**Propuesta:** publicar el conjunto como GPL 3 o posterior, y dejar los arreglos propios al núcleo en «GPL 2 o posterior» para poder ofrecérselos a Gramps.

**Nombre y logotipo.** No se ha encontrado una norma de Gramps sobre su marca, ni se ha podido confirmar si está registrada. Por prudencia: nombre e icono propios, y una línea que diga «usa el núcleo de Gramps; no es un producto del proyecto Gramps».

**Autoría.** Los avisos que pide la GPL pueden ir a nombre del proyecto.

**Tienda de Apple.** La GPL suele chocar con sus condiciones. Lo previsible es repartirlo fuera de la tienda. (Dato sin comprobar para este estudio.)

## 2. Cómo está hecho Gramps

Líneas de Python, sin contar las pruebas, y ficheros que mencionan GTK o la carpeta de la interfaz.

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

**Traducciones:** 57 idiomas. El español está completo (7.667 textos). Sirven para los textos del núcleo; los de la interfaz propia serían nuevos.

### Pruebas hechas

Todas en una carpeta temporal y con el árbol de ejemplo de Gramps, en un Mac Pro Intel con macOS 15.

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

Árbol inventado de 50.000 personas, con una ficha sencilla cada una, en el mismo equipo:

| Operación | Tiempo |
|---|---:|
| Buscar recorriendo todas las personas, como hace a menudo Gramps | 2,57 s |
| La misma búsqueda por nombre preguntando a la base de datos | 0,045 s |
| Pedir 100 personas ordenadas de en medio de la lista | 0,067 s |
| Leer 100 fichas completas | 0,007 s |

Conclusión: la base de datos es rápida. La lentitud viene de cómo se usa. La interfaz debe pedir solo lo que se ve en pantalla. Con fichas reales, más cargadas, los tiempos subirán.

## 3. Quejas de usuarios de Gramps y qué hacen mejor otros

**Quejas encontradas:**

- Demasiados clics y órdenes escondidas en menús. En el editor se abren ventanas sobre ventanas, con dos botones «Aceptar» a la vista [4].
- Quien llega de nuevo se pierde. Una reseña de 2024 lo puso penúltimo de su lista porque no encontraba las funciones [5]. La escribe un competidor, así que con cuidado.
- Lentitud: un usuario con 186.000 nombres esperaba entre 40 y 90 segundos por búsqueda. El responsable halló un fallo y mejoras para la 6.1 [6].
- Aspecto extraño en Mac. La fuente que lo desarrolla es de 2011 [7]; hoy puede ser distinto.
- GEDCOM 7: el lector es experimental y va aparte; no hay exportador [8].

También hay defensores: usuarios de veinte años que no ven problema en los clics [4]. Y el propio Gramps prepara una vista de persona más compacta.

**Qué copiar de cada uno (la idea, no el código):**

| Programa | Lo que hace bien | Lo que no encaja aquí |
|---|---|---|
| MacFamilyTree 11 | Aspecto de Mac, árbol interactivo, informes bonitos. Universal, desde macOS 12 [9] | De pago, cerrado, solo Apple |
| Gramps Web | Tocar y editar en el propio gráfico, línea de tiempo, mapas, buscar en todo el texto, caras en las fotos [10] | Necesita un servidor. AGPL |
| Ancestris | Árbol dinámico, muchas ayudas de control, anuncia GEDCOM 7 [11] | Hecho en Java |
| webtrees | Varias personas a la vez por la web; privacidad fina [12] | Necesita web y base de datos. GPL 3 |

**Alternativa ya hecha:** para quien solo quiera ver mejor su árbol, Gramps Web ya existe y se sincroniza con Gramps. Avisan de que esa sincronización no es una copia de seguridad: lo que se borra en un lado se borra en el otro [13].

## 4. Tres formas de hacerlo

| | A. Qt sobre el núcleo | B. Página web local sobre el núcleo | C. Mac nativa |
|---|---|---|---|
| Aspecto en Mac | Bueno, con trabajo: menús, atajos y modo oscuro | Se nota que es una página | El mejor |
| Ubuntu | El mismo código | El mismo código, con otra ventana | Otro programa entero |
| Árboles grandes | Bien: habla directo con el núcleo | Bien, con una capa más por medio | Muy bien, pero hay que reescribir o encajar el núcleo |
| Universal Intel + M | Qt ya viene universal | Fácil | Fácil |
| macOS mínimo | 14 con el Qt de hoy; 13, 12 u 11 con otros anteriores; 10.14 con Qt 6.4 | Podría bajar a Mojave, con un motor web viejo | A elegir |
| Tamaño a descargar | Estimación: entre 100 y 200 MB. Gramps ocupa 116–121 MB | El menor de A y B | Pequeño sin Python |
| Mantenimiento | Un solo lenguaje, Python | Dos lenguajes y una comunicación entre ambos | Se pierde lo que mejore Gramps |
| Imprimir y PDF | Incluido en Qt | Peor control | Muy bueno |

**Se recomienda la A.** La C descarta lo mejor de Gramps y deja fuera Ubuntu. La B es la segunda opción: si Qt no va bien en Mojave, que es obligatorio, sería el cambio natural. La maqueta está en HTML porque es la forma rápida de enseñarla, no porque el programa vaya a serlo.

### Qué macOS admite cada Qt

Según las etiquetas de los paquetes oficiales y la documentación de Qt [1][14]:

| Qt para Python | macOS mínimo |
|---|---|
| 6.12 (hoy) | 14 |
| 6.10 y 6.11 | 13 |
| 6.8 y 6.9 | 12 |
| 6.5 a 6.7 | 11 |
| **6.4** | **10.14 (Mojave)** |

**Propuesta:** escribir usando solo lo que ya existía en Qt 6.4, y hacer dos paquetes del mismo código: uno para Mojave, con Python 3.11, y otro moderno. El coste es probar dos veces y renunciar a novedades. El Qt 6.4 ya no recibe arreglos, así que el paquete de Mojave tendría fecha de caducidad.

**Procesadores sin AVX:** softmac no admite programas que lo exijan. Falta comprobar que Qt 6.4 y las demás bibliotecas funcionan sin él; va en la fase 0.

### Universal: Intel y Apple Silicon

- Qt para Python ya viene universal. Pillow se publica en dos mitades que hay que unir. PyICU no trae paquete hecho: hay que compilarlo.
- En un Mac Intel se puede **fabricar** la parte de Apple Silicon, pero no **ejecutarla**. No se dará por buena sin probarla.
- Salidas: que la pruebe alguien con un Mac M, o usar los Mac M de GitHub Actions. Mientras tanto, solo Intel.

## 5. PowerPC (Leopard)

| | Portar Python + GTK + Gramps | Visor propio en Cocoa |
|---|---|---|
| Qué exige | Python 3.10, GTK 3.24 y decenas de bibliotecas en Leopard | Leer un fichero XML comprimido; el sistema ya trae lo necesario |
| Señales | En MacPorts hay fallos abiertos en 2025 al compilar Python 3.13 y GTK 3 en Leopard PowerPC [15] | softmac ya tiene programas Cocoa para PowerPC ([`PowerPC/`](../../PowerPC/)) |
| Resultado | Lento, frágil, con aspecto de Linux | Rápido y de Mac |
| Mantenimiento | Pelea continua | Pequeño: el formato cambia poco |

**Se recomienda el visor**, con estas reglas:

1. Lee `.gramps` y `.gpkg` (este lleva también las fotos). GEDCOM, después. Es mejor el formato de Gramps porque GEDCOM pierde datos, como se ve en la prueba.
2. No abre directamente la base de datos de Gramps: cambia de una versión a otra.
3. Al principio **solo lectura**: árbol, ficha, fotos y búsqueda.
4. Si más adelante se quiere escribir desde PowerPC, que apunte los cambios en un fichero aparte y se revisen en el Mac moderno.
5. No comparte código con el programa grande: comparte el formato y el árbol de ejemplo para probar.

Referencia de tamaño: el árbol de ejemplo ocupa 2,8 MB en XML. Uno de 50.000 personas rondaría los 65 MB, manejable si el visor lo convierte una vez en un índice propio.

## 6. Cómo seguir recibiendo mejoras de Gramps

En los últimos doce meses, la rama principal tuvo 153 cambios en el código. 74 tocaron el núcleo y 56 la interfaz. Solo 18 tocaron los tipos de datos y 9 la base de datos. Es decir: hay mejoras que merece la pena recibir, y las piezas delicadas se mueven poco.

1. **Núcleo aparte y congelado.** Una copia de una versión concreta, nunca «lo último». La interfaz propia va en otra carpeta.
2. **Una sola puerta.** La interfaz no habla con Gramps directamente: pasa por una capa propia, pequeña. Si Gramps cambia algo, se arregla ahí.
3. **Pocos parches.** Los de la sección 2, cada uno en su fichero y con explicación. Se ofrecen a Gramps; los que acepten, desaparecen de la lista.
4. **Examen antes de cada subida.** Las pruebas del núcleo de Gramps más una propia: abrir, exportar, volver a leer y exigir que todo sea idéntico.
5. **Subir cuando interese.** Correcciones, a menudo; versiones grandes, con calma.

**Con cuál empezar:** la 6.1 cuando sea definitiva; hoy es beta. La 6.0.8 si urge.

## 7. Compatibilidad y cuidado del original

**Atención a las versiones.** La 6.0 usa la base de datos número 21 y la 6.1, la 22. Si se actualiza un árbol con la 6.1, un Gramps 6.0 ya no podrá abrirlo. Por eso no se debe abrir nunca el original.

| Formato | Abrir | Guardar |
|---|---|---|
| Gramps (`.gramps`, `.gpkg`) | Desde el principio | Sí, y es el camino de vuelta a Gramps |
| Árbol ya instalado de Gramps | Copiándolo primero, con Gramps cerrado y con permiso del usuario | Nunca |
| GEDCOM 5.5.1 | Sí, ya lo hace el núcleo | Sí, avisando de lo que se pierde |
| GEDCOM 7 | Con la biblioteca gramps-gedcom7, marcada como experimental | Más adelante: no existe exportador y hay que hacerlo |

**Reglas para no estropear nada:**

1. Importar siempre es copiar. El programa tiene su propia carpeta.
2. No escribir nunca en la carpeta de Gramps. Se comprueba con una prueba automática.
3. Copia de seguridad fechada antes de cada sesión con cambios.
4. Deshacer siempre disponible, también tras cerrar el programa.
5. Al exportar, volver a leer el fichero y comparar. Si algo falta, decirlo con nombres.
6. Las fotos se enlazan o se copian, según elija el usuario. Nunca se mueven ni se borran.

## 8. Fases

Sin fechas: dependen de lo que salga en la fase 0.

| Fase | Qué sale | Se da por buena si |
|---|---|---|
| **0. Pruebas de riesgo** | Ventana mínima con Qt 6.4 que abre el árbol de ejemplo. Primero en Mojave | Funciona en Mojave, en un macOS actual y en Ubuntu, también sin AVX; el árbol se mueve suave con 50.000 personas |
| **1. Primera útil** | Árbol, ficha, fotos y búsqueda. **Solo ver** | Para consultar un árbol real resulta mejor que Gramps |
| **2. Editar** | Cambiar hechos, añadir personas, deshacer, copias, volver a Gramps | Ida y vuelta idéntica; no hace falta Gramps para el día a día |
| **3. Tiempo y pruebas** | Línea de tiempo, documentos con transcripción, caras en fotos | |
| **4. Repartir** | Informes, GEDCOM 7, universal probado en un Mac M, paquete para Ubuntu | |
| **PowerPC** | Visor propio, a partir de la fase 1 | Abre el mismo fichero que el programa grande |

## 9. Riesgos

| Riesgo | Respuesta |
|---|---|
| Qt 6.4 da problemas en Mojave | Se sabe al empezar la fase 0. Como Mojave es obligatorio, se pasaría a la opción B |
| Se hace enorme | La fase 1 no edita. Nada nuevo hasta que se use lo anterior |
| Editar es más difícil de lo que parece | Gramps tiene unos 30 editores. Empezar por los datos que más se cambian |
| Gramps cambia su formato | Versión congelada y examen antes de subir. Para la 6.2 ya se discuten cambios en la base de datos [16] |
| La versión para chip M falla sin que se sepa | No publicarla hasta que alguien la pruebe |
| Perder datos | Reglas de la sección 7 |

## 10. Decisiones

- **Tomada:** Mojave es obligatorio.
- **Pendientes:** el nombre, y si la primera versión será solo para ver, como se recomienda.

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

De las fuentes 3, 7, 8, 11, 14, 15 y 16 solo se ha leído el resumen del buscador, no la página entera. Los números del código, los tamaños, las etiquetas de los paquetes y el ritmo de cambios salen directamente de Gramps, PyPI y GitHub.
