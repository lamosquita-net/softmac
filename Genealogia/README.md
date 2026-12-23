# Genealogía (nombre provisional)

Programa de genealogía para Mac y Linux con una interfaz nueva sobre el núcleo de [Gramps](https://gramps-project.org).

- **Estado:** estudio y maqueta. Todavía no hay programa ni código de Gramps en esta carpeta.
- **Objetivo:** macOS 10.14 Mojave, Mac Intel de 64 bits, sin exigir AVX. Después, macOS actuales (Intel y Apple Silicon) y Ubuntu.
- **PowerPC:** más adelante, un visor propio y ligero en Cocoa que lea los mismos ficheros.

## De dónde parte

Gramps es un programa libre, muy completo y con muchos años de trabajo. La idea es conservar lo que hace bien (personas, fechas, fuentes, base de datos, importar y exportar, informes) y hacer toda la interfaz nueva con Qt.

El programa trabajará siempre con una copia: nunca escribirá en los árboles de Gramps.

Este proyecto no pertenece al proyecto Gramps ni cuenta con su respaldo.

## Qué hay aquí

- [`docs/ESTUDIO.md`](docs/ESTUDIO.md): licencia, medidas del código de Gramps, comparación con otros programas, arquitectura, riesgos y fases.
- [`maqueta/`](maqueta/): cinco pantallas navegables (árbol, ficha, línea de tiempo, fotos y documentos, y búsqueda). Se abre `maqueta/index.html` con doble clic; no usa la red ni guarda nada. **Todas las personas, los lugares y los documentos son inventados.**

## Fases

| Fase | Qué sale |
|---|---|
| 0. Pruebas de riesgo | Ventana mínima con Qt 6.4 que abre el árbol de ejemplo, primero en Mojave |
| 1. Primera útil | Árbol, ficha, fotos y búsqueda, solo para ver |
| 2. Editar | Cambiar y añadir datos, deshacer, copias y vuelta a Gramps |
| 3. Tiempo y pruebas | Línea de tiempo, documentos con transcripción y caras en las fotos |
| 4. Repartir | Informes, GEDCOM 7 y paquetes para Apple Silicon y Ubuntu |

## Licencia

[GPL-3.0](LICENSE) o posterior. El núcleo de Gramps es GPL-2.0 o posterior, compatible con esta.
