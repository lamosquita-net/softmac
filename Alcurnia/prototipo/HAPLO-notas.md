# Notas de entrega: `haplo.py`

Módulo local en Python 3.11 (solo biblioteca estándar) para estimar el grupo paterno (cromosoma Y) y el grupo materno (ADN mitocondrial) a partir de un fichero de ADN en bruto, sin internet y sin escribir nada en disco.

## 1. Qué hace y qué no hace

**Qué hace:**
- Lee únicamente los cromosomas Y y MT de un fichero `.txt`, `.csv`, `.tsv`, `.gz` o `.zip` directamente en memoria (reutilizando las validaciones de `comparar.py`, sin modificarlo).
- Estima la rama paterna (`paterno`) y la rama materna (`materno`) recorriendo los árboles de referencia de forma conservadora: «mejor quedarse corto que inventar».
- Devuelve una explicación breve y llana en castellano, el camino seguido en el árbol, el nivel de fiabilidad (`"alta"`, `"media"` o `"baja"`) y avisos claros cuando falta información o los datos no son concluyentes.
- Se llama con `haplo.haplogrupos(ruta)` (o con `haplo.analiza(ruta)`, que devuelve exactamente lo mismo).

**Qué no hace:**
- No calcula parentescos ni compara a dos personas entre sí (eso lo hacen `comparar.py` y `genes.py`).
- No calcula orígenes étnicos ni porcentajes geográficos.
- No deduce subramas muy recientes ni sustituye una prueba específica de laboratorio de cromosoma Y (tipo Big Y) o de ADN mitocondrial completo.
- No se conecta a internet, no guarda copias temporales en disco y no incluye datos de ADN ni rutas en los mensajes de error.

## 2. Límites conocidos

- **MyHeritage**: normalmente solo incluye marcadores autosómicos (1–22 y X) y no suele traer cromosoma Y ni ADN mitocondrial. En ese caso devuelve ambos como `None` con avisos claros.
- **AncestryDNA**: suele traer marcadores del cromosoma Y (en varones), pero muy pocos o ninguno de ADN mitocondrial en muchas versiones de chip.
- **23andMe**: suele ser el más completo para esto (trae tanto Y en varones como MT en ambos sexos), aunque no cubre todas las subramas finas.
- **FamilyTreeDNA / Living DNA**: la cobertura varía mucho según la versión del chip y si la prueba es solo autosómica o incluye un paquete específico de Y/MT.
- **Nivel habitual**: con ficheros comerciales autosómicos se suele llegar de forma fiable a ramas grandes (por ejemplo `R1b`, `R1a`, `I1`, `I2`, `J1`, `J2`, `E-M35`, `G2a` en paterno; `H`, `V`, `U5`, `U6`, `K`, `J`, `T` en materno) y, solo cuando el chip incluye el marcador concreto, a subramas como `R1b-P312`, `R1b-U106`, `R1b-DF27`, `R1b-U152` o `R1b-L21`.
- **Diferencias de versión del genoma**: el árbol Y usa coordenadas GRCh37 / hg19. Se busca primero por identificador `rsid` y solo después por posición, lo que ayuda cuando hay diferencias de versión, pero si un fichero trae un SNP sin `rsid` en coordenadas GRCh38 puede no coincidir.
- **Marcadores que son deleciones/inserciones**: por ejemplo, el marcador clásico `M175` del haplogrupo `O` es una deleción de 5 bases (`delTTCTC`), no una letra simple `A/C/G/T`, por lo que `O` aparece en el árbol con una nota explicativa en lugar de un SNP de una letra.

## 3. Datos de referencia

- **`prototipo/haplo_y.py`** (13 KB): árbol simplificado de cromosoma Y basado en la nomenclatura pública **ISOGG / Y-DNA Haplogroup Tree** y coordenadas de referencia **GRCh37 / hg19** (conocimiento científico abierto, compatible con GPL-2 o posterior).
  - Ramas incluidas: `A`, `B`, `C`, `D`, `E`, `E-M35`, `F`, `G`, `G2a`, `H`, `I`, `I1`, `I2`, `J`, `J1`, `J2`, `L`, `N`, `O`, `Q`, `R`, `R1a`, `R1b`, `R1b-P312`, `R1b-U106`, `R1b-DF27`, `R1b-U152`, `R1b-L21`, `T` (más los nodos puente `CT`, `P`, `R1`).
- **`prototipo/haplo_mt.py`** (11 KB): árbol simplificado de ADN mitocondrial basado en **PhyloTree Build 17** y la referencia **rCRS** (conocimiento científico abierto, compatible con GPL-2 o posterior).
  - Ramas incluidas: `L0`, `L1`, `L2`, `L3`, `M`, `N`, `R`, `U`, `U5`, `U6`, `K`, `H`, `V`, `HV`, `J`, `T`, `X`, `W`, `I`, `A`, `B`, `C`, `D`.

**Cómo ampliarlos o regenerarlos**:
Ambos ficheros son diccionarios de Python sencillos (`ARBOL_Y` y `ARBOL_MT`) editables a mano. Cada entrada sigue el mismo formato:

- `"nombre"`: etiqueta visible del haplogrupo.
- `"padre"`: nombre del nodo padre (o `None` en la raíz virtual).
- `"snps"`: lista de tuplas `(rsid, posicion, ancestral, derivado)` en sentido filogenético (de padre a hijo, con `rsid` en texto o `None`).
- `"explica"`: 1–2 frases sencillas en castellano.
- `"fina"` (opcional en `haplo_y.py`): `True` en subramas finas donde se mantiene fiabilidad `"baja"` si solo hay un marcador propio sin respaldo suficiente.

Al añadir o actualizar SNPs, conviene contrastar siempre la posición y la hebra con ISOGG / PhyloTree Build 17 (rCRS) y volver a pasar `prueba_haplo.py`.

## 4. Resultado de la prueba

Ejecutado desde `prototipo/` con:

```sh
../entorno/bin/python prueba_haplo.py
```

- Resultado actual (incluyendo la comprobación explícita de `haplo.haplogrupos(ruta)`): **`PRUEBAS BIEN: 220`**, **`700.000 líneas analizadas en 0.33 s`**.
- Red bloqueada (`socket.connect` y `socket.getaddrinfo`) durante toda la prueba.
- Se comprueba explícitamente que no se crea ni se modifica ningún fichero fuera de la carpeta temporal.
- Casos probados: varón `R1b` + `H` (Ancestry `.txt` y 23andMe `.txt`), subrama `R1b-DF27` por posición sin `rsid` en `.zip` con BOM y `__MACOSX`, mujer sin `Y` (`U5` y `K` en `.gz`), fichero estilo MyHeritage solo autosómico, caso con un solo SNP positivo de `R1b` (`fiabilidad = "baja"`), contradicción que bloquea bajar a `DF27`, ficheros inválidos (inexistente, carpeta, vacío, PDF falso, `.zip` y `.gz` rotos) y rendimiento con 700.000 líneas.

## 5. Qué tener en cuenta al enseñarlo en la ventana (para Claude)

- **Llamada y errores**: invocar `haplo.haplogrupos(ruta)` capturando `(ValueError, OSError)` (igual que `importa()` en `adn.py`). Como un fichero de 700.000 líneas tarda ~0,3 s, es rápido, aunque en discos lentos o `.zip` grandes sigue siendo buena idea mostrar cursor de espera.
- **Presentación clara**:
  - Recordar siempre al usuario que es una **estimación orientativa** hecha en su propio Mac y que no sale del ordenador.
  - Enseñar la **fiabilidad** con palabras sencillas (por ejemplo, si es `"baja"`, aclarar que solo se ha encontrado un marcador o alguna contradicción y que no conviene darlo por definitivo).
  - Mostrar los mensajes de `"avisos"` tal cual cuando `paterno` o `materno` sean `None` (especialmente en ficheros de mujeres o de empresas como MyHeritage).
- **Guardado en la ficha**: si el usuario decide guardarlo, se pueden rellenar los campos ya existentes `paterno` y `materno` de la prueba en `genes.py` (avisando antes de sobrescribir si ya estaban escritos a mano).
- **Empaquetado**: incluir `haplo.py`, `haplo_y.py` y `haplo_mt.py` en `empaquetar/` junto a `comparar.py` y `comparar_mapa.py`.
