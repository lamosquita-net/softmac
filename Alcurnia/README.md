# Alcurnia

Programa de genealogía para Mac con una interfaz propia sobre el núcleo de [Gramps](https://gramps-project.org). Antes se llamaba «Genealogía» (nombre provisional).

- **Estado:** versión de desarrollo, la 0.0.25. No es una versión acabada y todavía no hay descarga pública de la aplicación.
- **Lo que hay que saber antes de usarla:**
  - **Los orígenes por ADN todavía no se pueden calcular.** Hace falta un panel de poblaciones de referencia y esos paneles aún no existen. Sin panel, el programa saca solo la línea paterna y la materna, y lo dice.
  - **No se ha probado con ficheros de ADN reales.** Todas las pruebas son con datos inventados.
- **Dónde funciona:** macOS 10.14 Mojave en adelante, Mac Intel de 64 bits. Sin probar todavía en macOS 26, en Apple Silicon ni en Ubuntu.
- **Con qué está hecho:** Python 3.11 y Qt (PySide6 6.4), con el núcleo de Gramps 6.0 sin modificar y sin GTK.

Este proyecto no pertenece al proyecto Gramps ni cuenta con su respaldo.

## Privacidad

Es la prioridad del programa:

- **Los datos no salen del ordenador de quien lo usa.** El programa solo se conecta a internet si pulsas «Buscar actualizaciones de paneles», en la ventana de orígenes: pide un fichero público con las poblaciones de referencia y no envía nada, ni del árbol ni del ADN.
- **El ADN no sale en un GEDCOM si no se marca a propósito.** Viene apagado, y se pide el permiso persona a persona.
- **Nunca escribe en los árboles de Gramps:** trabaja siempre con una copia.
- Las fotos y los documentos se quedan donde están: solo se apunta el sitio.

## Qué hace hoy

- Árbol, abanico y fichas, con fotos, documentos, notas y fuentes.
- Añadir, unir y quitar personas; deshacer; copia diaria automática.
- Abrir árboles de Gramps y GEDCOM. Exportar, avisando de lo que se pierde.
- PDF para imprimir.
- En cada fuente: lo que dice el documento, copiado, y los ficheros adjuntos.
- Resultados de ADN de un vistazo, por persona: orígenes en una gráfica, línea paterna y materna, poblaciones más parecidas y parientes de ADN. Se ven en la pantalla «ADN» o en una ventana aparte; se elige en Preferencias.
- ADN: pruebas de varias empresas, orígenes, listas de parientes con sus cM y parentesco probable. Y, con los ficheros de ADN en bruto, aquí mismo y sin subirlos a ninguna web: comparar los de dos personas, sacar el grupo paterno y el materno (haplogrupos) de cada una y, cuando haya paneles de poblaciones, calcular sus orígenes comparándolo con poblaciones de referencia de hoy y antiguas.

## Qué falta

- Probar la comparación de ADN en bruto y los grupos paterno y materno con ficheros reales de cada empresa.
- Fabricar los paneles de poblaciones de referencia, con datos de acceso libre (1000 Genomes, HGDP y AADR). Hasta entonces, el cálculo de orígenes solo funciona con un panel puesto a mano, y los que hay son de prueba, con datos inventados.
- En la pantalla de resultados: la barra de parecido y la línea del tiempo de las poblaciones, y el camino de ramas de cada línea. Lo que hace falta está en [`maqueta/resultados/FORMATO-resultados.md`](maqueta/resultados/FORMATO-resultados.md).
- Probar con listas reales de parientes de cada empresa: las pruebas son con datos inventados.
- Firmar la aplicación y certificarla con Apple: el paso está preparado en `empaquetar/crear_app.sh`, sin usar todavía.
- Probarla en Apple Silicon (la aplicación ya es universal) y el paquete para Ubuntu.

## Qué hay aquí

- [`docs/ESTUDIO.md`](docs/ESTUDIO.md): licencia, medidas del código de Gramps, comparación con otros programas, arquitectura, riesgos, fases y lo hecho en cada versión.
- [`prototipo/`](prototipo/): el programa. `puente.py` es la única puerta al núcleo de Gramps; `ventana.py` es la interfaz. `resultados.py` es la pantalla de resultados de ADN. Los `prueba_*.py` son las pruebas (1.404 comprobaciones en 19 ficheros), que no enseñan ventana.
- [`empaquetar/`](empaquetar/): el guion que crea `Alcurnia.app` y el icono.
- [`maqueta/`](maqueta/): la maqueta inicial, cinco pantallas navegables. Se abre `maqueta/index.html` con doble clic. En `maqueta/resultados/`, la maqueta de la pantalla de resultados de ADN.

**Todas las personas, los lugares y los documentos de los ejemplos y de las pruebas son inventados.**

Para ejecutarlo hace falta, además, el código de Gramps 6.0 en una carpeta `nucleo/` junto a `prototipo/` (o en la variable `GENEA_NUCLEO`) y un Python 3.11 con PySide6 6.4.

## Licencia

[GPL-3.0](LICENSE) o posterior. El núcleo de Gramps es GPL-2.0 o posterior, compatible con esta.
