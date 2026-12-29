# Fase 1: Estudio y diseño de `ancestria.py`

> Estado: **FASE 2 terminada (motor completo y probado con paneles sintéticos)**. Todavía no se han descargado datasets reales ni se ha empezado la Fase 3 (`ancestria_construir.py`). Pendiente de revisión antes de pasar a la Fase 3.

---

## 1. Verificación de fuentes públicas, licencias y citas

| Fuente | URL oficial | Versión revisada | Licencia / términos exactos | Citación obligatoria / recomendada |
| :--- | :--- | :--- | :--- | :--- |
| **gnomAD HGDP + 1KG** | `https://gnomad.broadinstitute.org/` · `gs://gcp-public-data--gnomad/release/3.1.2/vcf/genomes/` | v3.1.2 (4.094 genomas en GRCh38). También existe gnomAD v4.1 general (76.215 genomas + 730.947 exomas). | **CC0 1.0 Public Domain Dedication** (texto oficial: *"The data released by gnomAD are available free of restrictions under the Creative Commons Zero Public Domain Dedication. This means that you can use it for any purpose without legally having to give attribution. However, we request that you actively acknowledge and give attribution to the gnomAD project..."*). | Karczewski et al. (2020), *Nature* 581, 434–443 (para v3.1); Chen et al. (2024), *Nature* 625, 92–100 (para v4.1). Para el subconjunto HGDP+1KG, citar también Bergström et al. (2020) y 1000 Genomes Project Consortium (2015). |
| **1000 Genomes Fase 3 (IGSR)** | `https://www.internationalgenome.org/` | Fase 3 (2.504 individuos, 26 poblaciones, GRCh37) | **Acceso abierto** bajo principios del **Acuerdo de Fort Lauderdale** y términos generales de EMBL-EBI (sin acceso controlado ni embargo; uso científico y redistribución abierta con atribución). | Fairley et al. (2020), *Nucleic Acids Research* 48(D1), D941–D947 (`doi:10.1093/nar/gkz836`); 1000 Genomes Project Consortium (2015), *Nature* 526, 68–74. |
| **HGDP (Bergström 2020 / IGSR)** | `https://www.internationalgenome.org/data-portal/data-collection/hgdp` | 929 genomas de alta cobertura (54 poblaciones) | **Acceso abierto** vía IGSR / EMBL-EBI bajo principios del **Acuerdo de Fort Lauderdale** (sin embargo ni barreras de acceso controlado). | Fairley et al. (2020) (IGSR) y Bergström et al. (2020), *Science* 367(6484), eaay5012 (`doi:10.1126/science.aay5012`). |
| **SGDP (Mallick 2016)** | ENA / publicación original en *Nature* (2016) | 300 genomas (142 poblaciones; ~277–279 públicos, el resto con consentimiento restringido) | **Mixta / riesgo legal**: los genomas públicos siguen el **Acuerdo de Fort Lauderdale** / términos de uso académico; el resto exige carta firmada al laboratorio con **prohibición expresa de redistribución secundaria**. | **Decisión: EXCLUIR SGDP** para no arriesgar la redistribución GPL de Alcurnia ni mezclar por error individuos restringidos. |
| **AADR (Allen Ancient DNA Resource)** | `https://doi.org/10.7910/DVN/FFIDCW` · `https://reich.hms.harvard.edu/` | Releases continuos (hasta `v62.0` / `v66.p1` en 2025–2026; comprobar la última exacta al iniciar la Fase 3). | **CC0 1.0 Public Domain Dedication** para los datos empaquetados en Harvard Dataverse. Los artículos/preprints asociados (*Scientific Data* 2024, bioRxiv) llevan **CC BY 4.0**. | **Doble citación obligatoria + estudios originales**: (1) versión exacta del Dataverse + `doi:10.7910/DVN/FFIDCW`; (2) Mallick et al. (2024), *Scientific Data* 11, 182; (3) los artículos originales de cada muestra usada (listados en el fichero `.anno`). |

### Aclaración clave sobre licencias y compatibilidad GPL-2+

- **gnomAD HGDP+1KG (CC0)** y **AADR (CC0 en Dataverse)**: compatibles sin fricción con GPL-2 o posterior. Aun así, incluiremos atribución completa y citas dentro de `cabecera.json` y en la documentación de Alcurnia.
- **CC0 vs. CC BY 4.0 en AADR**: los **datos** de Dataverse están bajo **CC0 1.0**; la **licencia CC BY 4.0** corresponde al texto del artículo descriptivo y preprints asociados. Citar los estudios originales listados en `.anno` es una obligación ética y de buenas prácticas científicas que respetaremos guardando la referencia de cada grupo en los metadatos del panel antiguo.
- **Del AADR se usarán únicamente muestras antiguas** (filtradas por fecha/edad en `.anno`) y solo se distribuirán **frecuencias agregadas por grupo**, nunca genotipos individuales.
- **SGDP queda fuera** por prudencia de licencia.
- **Prohibido**: Eurogenes K13/K15, G25 u otras hojas de cálculo de terceros sin licencia libre explícita.

### Nota sobre GRCh38 (gnomAD) frente a GRCh37 (chips comerciales)

- Los chips comerciales de Ancestry, MyHeritage, 23andMe y FTDNA entregan casi todos los ficheros en **GRCh37 / hg19**.
- **1000G Fase 3** y **AADR (1240K / HO)** ya están en **GRCh37**.
- Si en Fase 3 se incorpora algún dato de **gnomAD v3.1.2 (GRCh38)**, `ancestria_construir.py` deberá:
  1. Emparejar por `rsid` (no por posición directa entre GRCh38 y GRCh37).
  2. Comprobar que el par de alelos `{ref, alt}` coincida exactamente (o sea complementario si hay inversión de hebra).
  3. **Descartar todos los SNPs ambiguos `A/T` y `C/G`** (palindrómicos) para evitar inversiones silenciosas de hebra entre empresas.

---

## 2. Qué ficheros concretos descargar en la Fase 3 y cuánto ocupan

Para evitar descargas de **100–400 GB** de genomas completos, la estrategia más ligera y limpia es:

### Panel principal (poblaciones actuales)
1. **1000 Genomes Fase 3 en formato PLINK 2 (GRCh37)** — 2.504 individuos, 26 poblaciones:
   - `all_phase3.pgen.zst` (~**1,5–2,5 GB** comprimido)
   - `all_phase3.pvar.zst` (~**150–300 MB** comprimido)
   - `all_phase3.psam` (~**100 KB**)
2. **HGDP (Bergström 2020 / IGSR)** — 929 genomas, 54 poblaciones:
   - Los VCF completos por cromosoma ocupan **~15–35 GB** en total comprimidos.
   - *Vía ligera recomendada*: en la Fase 3, usar `bcftools view -R sitios_objetivo.bed` directamente por streaming sobre los VCF indexados (`.vcf.gz` + `.tbi`) para extraer **solo los ~60.000–120.000 SNPs candidatos** (descarga efectiva de pocos cientos de MB en vez de 30 GB), o descargarlos uno a uno en disco externo y borrar los crudos tras extraer la tabla de frecuencias.
   - *Alternativa*: si en la Fase 3 preferimos máxima sencillez de script sin `bcftools` remoto, se pueden bajar los 22 cromosomas de HGDP a un disco externo (**~35 GB**) y procesarlos localmente.
3. *(Opcional)* **gnomAD v3.1.2 HGDP+1KG**: **NO bajar el callset completo de VCFs individuales** (supera **100–200 GB**). Solo tendría sentido consultar por regiones si faltara alguna población muy concreta que ya no esté en 1000G + HGDP.

### Panel opcional de ADN antiguo
4. **AADR (Harvard Dataverse, `doi:10.7910/DVN/FFIDCW`)**:
   - Paquete **`1240k_public`** (y opcionalmente **`HO_public`** para comprobar solape con chips comerciales): ficheros `.geno`, `.snp`, `.ind` y `.anno` en **GRCh37**.
   - Tamaño aproximado comprimido: **de varios cientos de MB a ~2–4 GB** (varía según la versión exacta en Dataverse; verificar en la página web de Dataverse justo antes de descargar en Fase 3).
   - Del AADR **solo** se extraerán muestras antiguas (`Date mean > 0` y marcadas como antiguas en `.anno`) agrupadas por cultura/región y época.

### Resumen de espacio y herramientas para construir el panel (solo máquina de desarrollo)
- **Descarga recomendada (modo ligero)**: **~3–7 GB** (1000G PLINK2 + AADR + extracción remota de HGDP).
- **Descarga alternativa (sin streaming remoto)**: **~25–40 GB** (si se bajan todos los cromosomas de HGDP a disco externo).
- **Espacio temporal de trabajo**: **~15–50 GB** en disco externo.
- **Herramientas solo en desarrollo (`ancestria_construir.py`)**: Python 3.11 + `numpy` / `scipy` (o `plink2` / `bcftools` para filtrar los ficheros crudos). **La aplicación final (`ancestria.py`) no usará ninguna de ellas**: solo biblioteca estándar de Python 3.11.

> **Nota honesta**: los tamaños exactos de `v62.0` / `v66.p1` de Dataverse no aparecen en los resúmenes públicos indexados; conviene confirmar el tamaño exacto en la página de Dataverse al iniciar la Fase 3.

---

## 3. Diseño del formato del fichero de panel (5 a 30 MB)

Se propone un **único fichero contenedor `.zip` estándar** (por ejemplo `panel_actual.alcurnia.zip` o `.zip`), leído 100 % en memoria con `zipfile` (biblioteca estándar):

1. **`cabecera.json`** (UTF-8, ~15–40 KB sin comprimir / ~5 KB comprimido):
   - `nombre`, `version`, `fecha`, `antiguo` (`bool`), `marcadores` (`int`), `componentes` (lista de nombres claros en castellano), `poblaciones` (lista de objetos con `nombre`, `zona`, `epoca` si antiguo, `individuos`, `cobertura` media), `fuentes` (`[{"nombre", "version", "licencia", "cita"}]`).
   - `panel(ruta_panel)` abre el `.zip` y lee **solo** `cabecera.json` -> tarda **< 3–5 ms** sin tocar ni descomprimir `datos.bin`.
2. **`datos.bin`** (empaquetado con `struct` / `array`, comprimido con DEFLATE dentro del `.zip`):
   - Cabecera binaria fija (16 bytes): firma mágica (`b"ALCP"`), versión de formato, `M` (n.º de marcadores), `K` (n.º de componentes), `N` (n.º de poblaciones), `bytes_por_frec` (`1` = `uint8` o `2` = `uint16`).
   - **Tabla de marcadores** (`M` × 10 bytes):
     - `rsid_num` (`uint32`, 4 bytes; sin el prefijo `"rs"`),
     - `crom` (`uint8`, 1 byte, valores 1–22),
     - `pos_grch37` (`uint32`, 4 bytes, respaldo si algún fichero no trae `rsid`),
     - `alelos` (`uint8`, 1 byte: 4 bits `ref` + 4 bits `alt`; nunca SNPs ambiguos `A/T` ni `C/G`).
   - **Matriz de componentes $F_{m,k}$** (`M × K`, `uint8` o `uint16`, cuantizada de 0.0 a 1.0). En `uint8` se reserva `255` como «sin dato» y `0..254` para `[0.0, 1.0]` (resolución `≈ 0,0039`).
   - **Matriz de poblaciones $P_{m,n}$** (`M × N`, `uint8`, con `255` = «sin dato», muy útil para el ADN antiguo).

### Cálculo exacto de tamaño

| Panel | Marcadores (`M`) | Comp. (`K`) | Pob. (`N`) | Precisión | `datos.bin` sin comprimir | `.zip` estimado |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Principal (ligero)** | 60.000 | 14 | 75 | `uint8` | 5,94 MB | **~3,5–5,0 MB** |
| **Principal (alta precisión)** | 60.000 | 14 | 75 | `uint16` | 11,28 MB | **~7–9 MB** |
| **Principal (amplio)** | 80.000 | 14 | 80 | `uint8` | 8,32 MB | **~5–7 MB** |
| **Antiguo (opcional)** | 60.000 | 0 | 150 | `uint8` | 9,60 MB | **~5–7 MB** |
| **Antiguo (más grupos)** | 60.000 | 0 | 200 | `uint8` | 12,60 MB | **~7–10 MB** |

En todos los casos queda cómodamente dentro del objetivo de **5 a 30 MB**, y con **margen de sobra** para usar `uint16` en los `K` componentes (resolución `0,000015`) manteniendo `uint8` en las `N` poblaciones.

*(Además, los ~60.000 SNPs se seleccionarán como marcadores informativos de ancestría —AIMs— presentes en los chips habituales de Ancestry, 23andMe, MyHeritage y FamilyTreeDNA, priorizando los no ambiguos y bien separados para evitar exceso de ligamiento).*

---

## 4. Diseño matemático del motor en Python 3.11 puro

### a) Porcentajes por componente ancestral (modelo de mezcla supervisada)

Para los $M_{\text{obs}}$ marcadores que están tanto en el fichero del usuario como en el panel, con dosis $g_m \in \{0, 1, 2\}$ del alelo alternativo y frecuencias $F_{m,k}$ de los $K$ componentes:

$$p_m(q) = \sum_{k=1}^{K} q_k F_{m,k}, \qquad \ell(q) = \sum_{m=1}^{M_{\text{obs}}} \left[ g_m \log p_m(q) + (2 - g_m) \log(1 - p_m(q)) \right]$$

sujeto a $q_k \ge 0$ y $\sum_{k=1}^{K} q_k = 1$.

Se resolverá con **EM (*Expectation-Maximization*)** —que mantiene automáticamente $q_k \ge 0$ y suma 1 sin proyecciones delicadas— acelerado en dos etapas:

1. **Etapa rápida (calentamiento)**: ~15 iteraciones sobre una submuestra repartida de **10.000 AIMs** -> aproxima $q$ en menos de 1 segundo.
2. **Etapa de refinamiento**: ~10–15 iteraciones sobre todos los $M_{\text{obs}}$ marcadores (con un pequeño paso de aceleración SQUAREM/Aitken si reduce el error y mejora la verosimilitud) hasta $|\Delta q| < 10^{-4}$.

**Estimación realista de tiempo (sin `numpy`)**:
- `50.000` marcadores × `14` componentes = `700.000` operaciones por iteración.
- Con ~10–15 iteraciones finas + calentamiento en Python 3.11:
  - En Apple Silicon (M1–M3): **~1–3 segundos**.
  - En Mac Pro de 2010 (Intel Xeon ~2,8–3,3 GHz sin AVX): **~4–8 segundos**, más ~1–2 segundos de lectura del ADN -> **~6–10 segundos totales** (muy por debajo del tope de 1 minuto).
- En cada iteración se llamará a `avance(progreso)`; si devuelve `False`, se cancelará de inmediato lanzando `InterruptedError`.

### b) Distancia a poblaciones actuales (`cercanas`) y antiguas (`antiguas`)

En lugar de comparar solo los vectores de $K$ componentes (que pueden ocultar diferencias finas entre poblaciones reales y distorsionarse en ADN antiguo incompleto), se comparará **directamente sobre las frecuencias alélicas $P_{m,n}$** usando la **entropía cruzada / log-verosimilitud negativa media** por marcador común:

$$D(n) = -\frac{1}{M_n} \sum_{m \in \text{comunes}(n)} \left[ g_m \log(\tilde{p}_{m,n}) + (2 - g_m) \log(1 - \tilde{p}_{m,n}) \right]$$

con un suavizado ligero $\tilde{p}_{m,n} = (1 - 2\epsilon) p_{m,n} + \epsilon$ ($\epsilon = 0.01$) para que un alelo raro en un grupo pequeño no dispare la distancia.

Ventajas:
- Maneja de forma natural los datos faltantes del ADN antiguo (promedia solo sobre los marcadores presentes en ambos).
- Se calcula en **una sola pasada** con una tabla precalculada de `log(p)` y `log(1 - p)` para los 255 valores de `uint8`: **~0,5–1,5 segundos** en un Mac Pro de 2010.
- **Filtros de calidad para grupos antiguos**: en la construcción del panel (`ancestria_construir.py`), exigir al menos **2–3 individuos** por grupo (o marcar explícitamente si un grupo es un individuo famoso aislado) y cobertura $\ge 40\%$ de los SNPs del panel; en `analiza()`, exigir un mínimo de **15.000 marcadores comunes** con el usuario para puntuar a una población antigua.
- Cada población antigua incluirá una descripción legible de época en castellano (ej. *«Edad del Bronce, hace unos 4.000 años»*, *«Neolítico temprano, hace unos 7.000 años»*), sin siglas arqueológicas oscuras.

### c) Umbral mínimo de marcadores y niveles de `fiabilidad`

| Marcadores en común con el panel | Comportamiento | `fiabilidad` |
| :--- | :--- | :--- |
| `< 5.000` (o fichero no válido / `< 10.000` autosómicos) | Rechazo con `ValueError` claro en castellano, sin porcentajes ni rutas | — |
| `5.000 – 14.999` | Calcula con aviso destacado de cobertura escasa | `"baja"` |
| `15.000 – 29.999` | Calcula con aviso suave de estimación aproximada | `"media"` |
| `>= 30.000` | Calcula normalmente, con aviso orientativo estándar | `"alta"` |

### d) Validación estricta y privacidad (para Fase 2)

- `ancestria.py` no importará `socket`, `urllib` ni ningún módulo de red.
- Sin copias ni cachés en disco.
- A diferencia de `haplo.py`, un fichero de texto cualquiera que no tenga al menos 10.000 marcadores autosómicos válidos **lanzará `ValueError`** claro en castellano.
- Ningún mensaje de error contendrá genotipos, `rsid` ni rutas locales.

### Ajustes implementados en la Fase 2

1. **Separación entre `ValueError` y pocos marcadores comunes**:
   - Fichero inexistente, vacío, binario/PDF, texto cualquiera, comprimido dañado/con contraseña o `< 10.000` marcadores autosómicos válidos -> lanza `ValueError` claro en castellano, sin genotipos, `rsid` ni rutas.
   - Fichero válido (`>= 10.000` autosómicos) pero `< 5.000` marcadores en común con el panel principal -> **no lanza error**; devuelve `"componentes": []`, `"cercanas": []`, `"antiguas": None` (o `[]` si se pasó `ruta_antiguo` y tampoco alcanza el mínimo), `"fiabilidad": "baja"` y explicación en `"avisos"`.
   - Panel antiguo: lee `min_marcadores_comunes` de `cabecera.json` o usa un valor proporcional `min(10.000, max(2.000, int(marcadores * 0.35)))`. Si ningún grupo antiguo llega al mínimo, devuelve `"antiguas": []` y añade un aviso.
2. **Contrato de `panel(ruta_panel) -> dict`**:
   - Valida que existan `cabecera.json` y `datos.bin` en el `.zip`, lee solo `cabecera.json` y devuelve `"poblaciones"` como **entero (`int`)**, junto con `"nombre"`, `"version"`, `"fecha"`, `"antiguo"`, `"marcadores"`, `"componentes"` y `"fuentes"`.
3. **Contrato de `analiza(ruta_adn, ruta_panel, ruta_antiguo=None, avance=None) -> dict`**:
   - Exige `antiguo == False` en el panel principal y `antiguo == True` en `ruta_antiguo`.
   - Empareja prioritariamente por `rsid` numérico y como respaldo por `(cromosoma, pos_grch37)`, aceptando orientación directa o complementaria en SNPs no ambiguos (`A<->T`, `C<->G` excluidos).
   - `"componentes"`: lista de tuplas `(nombre, porcentaje_float)` ordenada de mayor a menor, redondeada a 1 decimal sumando exactamente `100.0`.
   - `"cercanas"`: hasta 10 dicts `{"nombre", "zona", "distancia"}` ordenados ascendentemente (`distancia` a 4 decimales).
   - `"antiguas"`: `None` si no se pasa `ruta_antiguo`, o hasta 10 dicts `{"nombre", "zona", "epoca", "distancia"}`.
   - `avance(0.0..1.0)` se invoca en lectura, EM y distancias; si devuelve exactamente `False`, lanza `InterruptedError`.
4. **Aceleración EM**:
   - Se sustituyó el EM clásico simple por **SQUAREM monótono** (Varadhan y Roland, 2008): en la prueba sintética de mezcla `60 / 40` con 12.000 marcadores pasó de `53,1 / 30,4` (EM simple) a **`58,6 / 36,7`**, convergiendo mucho más rápido y dejando los componentes ausentes prácticamente en cero.
5. **Catálogo en `ancestria_paneles.py`**:
   - Define `COMPONENTES` (14 nombres definitivos), `PANELES` (`actual` incluido de serie y `antiguo` opcional, sin URLs de descarga, con `tamano` y `sha256` en `None` hasta la Fase 3) y `obtiene_panel(id)`.
6. **Privacidad verificada**:
   - Auditoría AST dentro de `prueba_ancestria.py`: ni `ancestria.py` ni `ancestria_paneles.py` importan `socket`, `urllib`, `http`, `ftplib`, `ssl` o `requests`, ni usan `print`.

### Resultado de las pruebas de Fase 2

Ejecutado desde `prototipo/` con:

```sh
../entorno/bin/python prueba_ancestria.py
```

Salida:

```text
Panel 45k x 14 x 60: 3.44 MB | cabecera panel(): 0.36 ms | 700.000 líneas analiza(): 3.27 s
PRUEBAS BIEN: 315
```

Cobertura de `prueba_ancestria.py` (con red bloqueada y comprobando que nada fuera de la carpeta temporal cambia):
- Auditoría estática sin módulos de red ni `print`, y catálogo `ancestria_paneles.py` sin URLs.
- Lectura rápida de `panel()` (`0,36 ms` sobre un panel de 45.000 × 14 × 60).
- Persona pura de 1 población (≥ 90 % en su componente, #1 en `cercanas`, suma `100,0`) idéntica en Ancestry `.txt`, 23andMe `.txt`, MyHeritage `.zip` con BOM, FamilyTreeDNA `.csv.gz` con BOM, Living DNA `.tsv` con `chr1..chr22` y con **hebra complementaria invertida**.
- Mezcla conocida `60 % / 40 %` con panel antiguo opcional (verifica exclusión de un grupo antiguo con 95 % de datos faltantes).
- ADN válido con `< 5.000` marcadores comunes (no lanza error, devuelve listas vacías y avisos claros).
- Callback `avance` creciente en `[0.0, 1.0]` y cancelación devolviendo `False` -> `InterruptedError`.
- Errores `ValueError` sin filtrar rutas ni genotipos (inexistente, texto cualquiera, PDF falso, vacío, `< 10.000` SNPs, panel inexistente, no zip, sin `datos.bin`, panel antiguo como principal y panel actual como antiguo).
- Rendimiento realista: 700.000 líneas frente a un panel de 45.000 × 14 × 60 (3,44 MB comprimido) en **`3,27 s`**.

---

## 5. Propuesta definitiva de 14 componentes (en `ancestria_paneles.py`)

Equilibrio pensado para usuarios hispanohablantes y europeos, cubriendo todo el mundo con nombres geográficos claros y neutros en castellano (en la Fase 2 se fusionó Iberia/Europa suroccidental en «Europa occidental y suroeste» para asegurar buena separabilidad con 1000G + HGDP y añadir «Siberia y Asia central»):

| # | Componente (nombre en castellano) | Poblaciones orientativas de referencia (1000G + HGDP) |
| :---: | :--- | :--- |
| 1 | **Europa occidental y suroeste** | España (IBS), vascos, franceses, británicos (GBR), CEU, orcadianos |
| 2 | **Europa del norte y báltica** | Finlandeses (FIN), rusos del norte (HGDP) |
| 3 | **Europa central y oriental** | Grupos del este europeo disponibles en 1000G/HGDP |
| 4 | **Mediterráneo e Italia** | Toscanos (TSI), italianos del norte/Bérgamo, sardos, grupos mediterráneos |
| 5 | **Norte de África** | Mozabitas y otros grupos norteafricanos disponibles en HGDP |
| 6 | **Oriente Próximo y Arabia** | Beduinos, drusos, palestinos (HGDP) |
| 7 | **Cáucaso y Asia suroccidental** | Adigué, grupos iraníes/centro-occidentales de HGDP |
| 8 | **África occidental y central** | Yoruba (YRI), esan (ESN), mende (MSL), mandinka (HGDP), gambianos (GWD) |
| 9 | **África oriental** | Luhya (LWK), bantúes de Kenia, grupos orientales de HGDP |
| 10 | **África meridional** | San, bantúes meridionales (HGDP) |
| 11 | **Asia meridional** | Guyaratíes (GIH), punyabíes (PJL), bengalíes (BEB), tamiles (STU), telugu (ITU), sindhi/balochi/kalash (HGDP) |
| 12 | **Asia oriental** | Han (CHB, CHS), japoneses (JPT), vietnamitas (KHV), dai (CDX) |
| 13 | **Siberia y Asia central** | Yakut y poblaciones de Asia central de HGDP |
| 14 | **América indígena** | Pima, maya, karitiana, surui, colombianos/peruanos con alta ascendencia indígena (HGDP y 1000G) |

*(En Fase 3 se confirmará sobre los datos reales si conviene añadir Oceanía —papúes/bougainville de HGDP— o mantener estos 14 componentes.)*
