# Notas de entrega: `comparar.py`

Módulo local en Python 3.11 (solo biblioteca estándar) para comparar dos ficheros de ADN en bruto y calcular cuántos centimorgans (cM) y tramos comparten dos personas.

## Ficheros creados

- `prototipo/comparar.py`: lectura en memoria, detección de tramos compartidos y función principal `compara`.
- `prototipo/comparar_mapa.py`: mapa genético local GRCh37 (cromosomas 1 a 22) con interpolación lineal mediante `bisect`.
- `prototipo/prueba_comparar.py`: pruebas automáticas 100 % sintéticas, sin red y sin dejar ficheros en disco.
- `prototipo/COMPARAR-notas.md`: estas notas.

No se ha modificado ni borrado ningún otro fichero del proyecto.

## Cómo se llama a la función

```python
import comparar

resultado = comparar.compara(ruta_a, ruta_b)
# También admite ajustar los umbrales sin cambiar la firma básica:
# comparar.compara(ruta_a, ruta_b, min_cm=7.0, min_marcadores=500)
```

`ruta_a` y `ruta_b` pueden ser `str` o `pathlib.Path`.

Devuelve un diccionario con estas claves:

- `"cm_total"`: `float` redondeado a 2 decimales (centimorgans totales compartidos).
- `"tramo_mayor"`: `float` redondeado a 2 decimales (tramo más largo en cM).
- `"tramos"`: `int` (cuántos tramos cumplen el mínimo).
- `"detalle"`: lista de diccionarios por tramo, cada uno con:
  - `"cromosoma"`: `int` (1 a 22)
  - `"inicio"`: `int` (posición inicial en pares de bases)
  - `"fin"`: `int` (posición final en pares de bases)
  - `"cm"`: `float` redondeado a 2 decimales
  - `"marcadores"`: `int` (número de marcadores comunes en el tramo)

El parentesco probable no se recalcula aquí: ya lo hace `genes.py` a partir de `cm_total` (por ejemplo, `genes.podria(resultado["cm_total"])`).

## Errores

Al igual que el manejo de errores de `adn.py` (que captura `(ValueError, OSError)`), `comparar.py` lanza `ValueError` estándar con mensajes claros en castellano si:

- no se indica la ruta, no existe o es una carpeta,
- el archivo está vacío o no tiene permisos de lectura,
- es un archivo binario no válido (PDF, imagen, etc.) o un comprimido dañado o con contraseña,
- es un `.zip` sin ningún fichero de texto válido (descarta `__MACOSX` y ficheros ocultos),
- parece una lista de parientes (CSV con columnas como `Match Name` o `Total cM`) en vez de ADN en bruto,
- tiene menos de 10.000 marcadores autosómicos válidos.

En ningún mensaje de error se incluyen rutas locales, identificadores `rs`, genotipos ni texto interior de los ficheros.

## Formatos de fichero admitidos

- Texto plano (`.txt`, `.csv`, `.tsv` u otra extensión de texto), `.gz` y `.zip`, siempre abiertos en memoria con `encoding="utf-8-sig"` y `errors="replace"` (limpia el BOM `\ufeff` de ficheros reales de MyHeritage/FTDNA).
- En `.zip` nunca se extrae nada a disco: se lee en memoria el fichero de texto útil de mayor tamaño (ignorando `__MACOSX` y nombres que empiecen por `.`).
- Ignora líneas vacías, comentarios que empiezan por `#` y cabeceras (`rsid`, `RSID`, etc.).
- Formatos por línea (con o sin comillas dobles):
  - **AncestryDNA**: tabulador, 5 columnas (`rsid, chromosome, position, allele1, allele2`).
  - **23andMe**: tabulador, 4 columnas (`rsid, chromosome, position, genotype`).
  - **MyHeritage / FamilyTreeDNA**: coma, 4 columnas (`RSID, CHROMOSOME, POSITION, RESULT`).
  - **Living DNA / otros TSV estándar**: tabulador (o coma/punto y coma), 4 columnas (`rsid, chr, pos, genotype`).
- Solo procesa cromosomas autosómicos del 1 al 22 (acepta `"1".."22"`, `"chr1".."chr22"` y `"CHR1".."CHR22"`). Ignora sin fallar X, Y, MT, XY, 23, 24, 25, 26, PAR y 0.
- Solo acepta pares de dos letras formadas por `A`, `C`, `G`, `T` (en mayúsculas); ignora `--`, `00`, `II`, `DD`, `DI`, `ID`, `-`, `0`, `N`, `NN` y vacíos.

## Algoritmo y mapa genético

- **Codificación compacta**: cada homocigoto se guarda como potencia de 2 (`AA=1, CC=2, GG=4, TT=8`) y cualquier heterocigoto como `0`. Dos personas tienen un choque opuesto (IBS0) si y solo si `cod_a != 0 and cod_b != 0 and cod_a != cod_b`.
- **Tramos HIR con tolerancia a errores de chip**:
  - Se salta un cromosoma si tiene menos de 500 (o `min_marcadores`) posiciones comunes.
  - Un choque opuesto IBS0 se considera ruido aislado y no corta el tramo si dista al menos 250 marcadores comunes tanto del IBS0 anterior como del siguiente.
  - Se recortan las puntas si caen en un IBS0 y se conservan los tramos con `cm >= 7.0` y `marcadores >= 500` (por defecto).
- **Mapa genético (`comparar_mapa.py`)**:
  - Fuente: longitudes genéticas promediadas por sexo basadas en **HapMap Phase II / Rutgers Map v3 (GRCh37 / hg19)**, datos científicos públicos compatibles con la licencia GPL-2 o posterior.
  - Suma total autosómica: `3.545,2 cM` (con meseta casi plana en los centrómeros y mayor pendiente en los extremos).
  - En los cromosomas acrocéntricos (13, 14, 15, 21 y 22), el primer punto `(posicion_bp, 0.0)` parte cerca del inicio habitual de marcadores reales (`14,3M–20M bp`) y satura a `0.0 cM` cualquier posición anterior para evitar valores negativos.
  - Por encima del último punto de la tabla (por ejemplo, en ficheros GRCh38), satura al máximo cM de ese cromosoma sin lanzar errores.

## Privacidad y requisitos técnicos

- Python 3.11 puro, solo biblioteca estándar (`bisect`, `gzip`, `io`, `pathlib`, `zipfile`).
- Sin internet, sin paquetes compilados (apto para macOS Mojave 10.14, Intel sin AVX y Apple Silicon).
- Todo se procesa en memoria: no se escriben ficheros temporales ni copias de los ficheros de ADN.

## Qué se ha probado

Ejecutado desde `prototipo/` con:

```sh
../entorno/bin/python prueba_comparar.py
```

Resultado: **`PRUEBAS BIEN: 118`**, con la red bloqueada (`socket.connect` y `socket.getaddrinfo`) y comprobando que no se crea ningún fichero extra:

- **Mapa genético**: suma `3.545,2 cM`, saturación a `0.0` antes del inicio en los 5 acrocéntricos (13, 14, 15, 21 y 22), saturación al máximo por encima de GRCh37, meseta centromérica en el cromosoma 1 y monotonía no decreciente en los 22 cromosomas.
- **Gemelos / misma persona** (Ancestry TSV 5 col `.txt` vs MyHeritage CSV entrecomillado con BOM en `.zip`, con `__MACOSX` y `LEEME.txt`): `3534.69 cM`, `22` tramos (`0.30 s` con 106.356 marcadores).
- **Madre e hija** (23andMe TSV 4 col vs FamilyTreeDNA CSV 4 col con BOM y 3 errores aislados IBS0 en chr1, chr5 y chr12): `3534.69 cM`, `22` tramos sin cortes (`0.26 s`).
- **Hermanas sintéticas** (recombinación independiente de padre y madre, ~1 cruce por 100 cM por meiosis): `2690.84 cM`, `32` tramos (`0.27 s`).
- **No emparentados** (Living DNA con `chr1..chr22` vs Ancestry): `0.0 cM`, `0` tramos.
- **Primo lejano** (FTDNA `.csv.gz` con BOM y un tramo inyectado en el cromosoma 4): `35.25 cM`, `1` tramo en chr4 (>800 marcadores).
- **Ficheros inválidos** (inexistente, carpeta, vacío, basura, PDF falso, PNG camuflado, `.zip` sin ficheros útiles, `.zip` roto, `.gz` roto, `.gz` sin comprimir, menos de 10.000 marcadores, lista de parientes CSV): todos lanzan `ValueError` claro en castellano y sin filtrar `rs`, genotipos ni rutas.
- **Rendimiento con ficheros grandes**: prueba puntual en memoria con dos ficheros sintéticos de 649.989 líneas cada uno (Ancestry frente a 23andMe): `3535.63 cM`, `22` tramos en **`1.72 s`**.

## Qué NO se ha probado

- Ficheros reales descargados de Ancestry, MyHeritage, 23andMe, FamilyTreeDNA o Living DNA (pueden traer variantes raras de cabecera, codificación UTF-16/Latin-1 o líneas de formato particular).
- Comparación real entre dos ficheros de distinta versión del genoma (uno en GRCh37 y otro en GRCh38): en ese caso las posiciones no coincidirán y dará menos marcadores comunes o `0 cM`.
- Fichero `.zip` cifrado con contraseña real (la lógica comprueba `flag_bits & 0x1` y captura `RuntimeError`, pero no se ha generado un zip cifrado en la prueba porque `zipfile` de Python no crea zips cifrados).
- Ejecución real en macOS Mojave 10.14 ni en un Mac Intel sin AVX.
- Integración visual con la ventana de Alcurnia (`adn.py` / `ventana.py`).

## Qué habría que cambiar fuera de estos ficheros (para Claude)

1. **`prototipo/adn.py`**: si se quiere ofrecer la comparación directa desde la ventana (por ejemplo, en el aviso de `genes.Bruto` o en un botón «Comparar dos ficheros de ADN…»), llamar a `comparar.compara(ruta_a, ruta_b)` capturando `(ValueError, OSError)` igual que ya hace `importa()`. Como la comparación con ficheros reales tarda ~1–2 s, conviene mostrar cursor de espera o lanzarla en un hilo de fondo para no congelar la ventana.
2. **`prototipo/adn.py` / `prototipo/genes.py`**: mostrar el parentesco probable reutilizando `genes.podria(resultado["cm_total"])` y, si se quiere guardar el resultado, crear o actualizar una entrada con `cm`, `seg = resultado["tramos"]` y `mayor = resultado["tramo_mayor"]`. No hace falta tocar `genes.Bruto`: sigue teniendo sentido cuando alguien intenta importar un ADN en bruto como si fuera una lista de parientes.
3. **Empaquetado (`empaquetar/`)**: asegurarse de incluir `comparar.py` y `comparar_mapa.py` junto al resto de módulos de `prototipo/` cuando se genere la aplicación.
4. **Avisos al usuario en la ventana**: explicar que ambos ficheros deberían ser de la misma versión de referencia (casi todos los comerciales actuales usan GRCh37) y que el resultado es orientativo y nunca sale del ordenador.
