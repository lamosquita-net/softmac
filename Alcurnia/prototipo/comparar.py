"""Compara en local dos ficheros de ADN en bruto y calcula cuánto ADN comparten.

Todo ocurre en memoria en este ordenador: no se conecta a internet, no crea copias
temporales en disco y no incluye datos de ADN en mensajes de error ni en pantalla.
Solo usa la biblioteca estándar de Python 3.11.
"""
import gzip
import io
from pathlib import Path
import zipfile

try:
    from .comparar_mapa import posicion_a_cm
except ImportError:
    from comparar_mapa import posicion_a_cm

# Mínimos por defecto (criterio habitual tipo GEDmatch / MyHeritage).
MIN_CM_DEFECTO = 7.0
MIN_MARCADORES_DEFECTO = 500
# Mínimo de marcadores autosómicos válidos para considerar que un fichero es un ADN en bruto.
MIN_MARCADORES_FICHERO = 10_000
# Un choque opuesto (IBS0) se ignora como ruido de chip si dista >= este valor del anterior y del siguiente.
DISTANCIA_RUIDO_IBS0 = 250
# Límite de seguridad de tamaño descomprimido en caracteres/bytes al leer en memoria.
MAX_BYTES_MUESTRA = 4096

# Codificación compacta: homocigotos como potencias de 2 y cualquier heterocigoto como 0.
# Hay choque opuesto (IBS0) si y solo si: cod_a != 0 and cod_b != 0 and cod_a != cod_b.
_GENOTIPOS = {
    "AA": 1,
    "CC": 2,
    "GG": 4,
    "TT": 8,
    "AC": 0, "CA": 0,
    "AG": 0, "GA": 0,
    "AT": 0, "TA": 0,
    "CG": 0, "GC": 0,
    "CT": 0, "TC": 0,
    "GT": 0, "TG": 0,
}

# Solo cromosomas autosómicos del 1 al 22 (acepta "1".."22" y "chr1".."chr22").
_CROMOSOMAS = {}
for _n in range(1, 23):
    _s = str(_n)
    _CROMOSOMAS[_s] = _n
    _CROMOSOMAS["chr" + _s] = _n
    _CROMOSOMAS["CHR" + _s] = _n

_CABECERAS = {"rsid", "rs_id", "#rsid", "snp", "marker", "id", "name", "nombre"}
_FIRMAS_BINARIAS = (
    b"%PDF",
    b"\x89PNG\r\n\x1a\n",
    b"\xff\xd8\xff",
    b"GIF87a",
    b"GIF89a",
    b"BM",
    b"II*\x00",
    b"MM\x00*",
    b"PK\x03\x04",
    b"\x1f\x8b",
    b"Rar!\x1a\x07",
    b"7z\xbc\xaf'\x1c",
    b"\xd0\xcf\x11\xe0",
    b"\xca\xfe\xba\xbe",
    b"\xcf\xfa\xed\xfe",
)
_EXTENSIONES_TEXTO = (".txt", ".csv", ".tsv")


def _parece_binario(muestra: bytes) -> bool:
    """Detecta de forma rápida si una muestra parece un PDF, una imagen u otro binario."""
    if not muestra:
        return False
    if muestra.startswith(_FIRMAS_BINARIAS):
        return True
    if muestra.startswith(b"RIFF") and b"WEBP" in muestra[:16]:
        return True
    if b"\x00" in muestra:
        return True
    # Proporción alta de caracteres de control impropios de un fichero de texto.
    raros = sum(1 for b in muestra if b < 32 and b not in (9, 10, 13))
    return raros * 20 > len(muestra)


def _es_miembro_util(nombre: str) -> bool:
    """Descarta carpetas y ficheros auxiliares ocultos de macOS dentro de un .zip."""
    partes = nombre.replace("\\", "/").split("/")
    if not partes or partes[-1] == "":
        return False
    if any(p == "__MACOSX" or p.startswith(".") for p in partes):
        return False
    return True


def _elige_miembro_zip(zf: zipfile.ZipFile, etiqueta: str) -> zipfile.ZipInfo:
    """Elige en memoria el mejor fichero de texto dentro de un .zip."""
    candidatos = [info for info in zf.infolist() if not info.is_dir() and _es_miembro_util(info.filename)]
    if not candidatos:
        raise ValueError(f"El archivo comprimido de {etiqueta} no contiene ningún fichero de ADN válido.")
    de_texto = [info for info in candidatos if info.filename.lower().endswith(_EXTENSIONES_TEXTO)]
    grupo = de_texto or candidatos
    return max(grupo, key=lambda info: info.file_size)


def _lee_lineas_en_memoria(flujo, etiqueta: str) -> dict:
    """Lee un flujo de texto línea a línea y devuelve {cromosoma: {posicion: codigo}}."""
    datos = {c: {} for c in range(1, 23)}
    get_crom = _CROMOSOMAS.get
    get_gt = _GENOTIPOS.get
    sep = None
    cabecera_parientes = False
    lineas_vistas = 0

    for linea in flujo:
        if not linea:
            continue
        linea = linea.strip()
        if not linea or linea[0] == "#":
            continue
        lineas_vistas += 1

        if sep is None:
            if "\t" in linea:
                sep = "\t"
            elif "," in linea:
                sep = ","
            elif ";" in linea:
                sep = ";"
            else:
                # Todavía podría ser una línea de título o aviso; seguimos buscando.
                if lineas_vistas > 20:
                    break
                continue

        partes = linea.split(sep)
        if len(partes) < 4:
            # Si una línea suelta cambia de separador, lo comprobamos antes de descartarla.
            if "\t" in linea:
                partes = linea.split("\t")
            elif "," in linea:
                partes = linea.split(",")
            elif ";" in linea:
                partes = linea.split(";")
            if len(partes) < 4:
                continue

        rsid = partes[0].strip().strip('"')
        if not rsid:
            continue
        if rsid.lower() in _CABECERAS:
            baja = linea.lower()
            if "centimorgan" in baja or "shared cm" in baja or "shared dna" in baja or "match name" in baja:
                cabecera_parientes = True
            continue
        if lineas_vistas <= 5:
            baja = linea.lower()
            if "centimorgan" in baja or "shared cm" in baja or "shared dna" in baja or "match name" in baja:
                cabecera_parientes = True
                continue

        crom = get_crom(partes[1].strip().strip('"'))
        if crom is None:
            continue

        pos_texto = partes[2].strip().strip('"')
        if not pos_texto.isdigit():
            continue

        if len(partes) >= 5:
            a1 = partes[3].strip().strip('"')
            a2 = partes[4].strip().strip('"')
            if len(a1) == 1 and len(a2) == 1:
                gt = (a1 + a2).upper()
            elif len(a1) == 2 and not a2:
                gt = a1.upper()
            else:
                gt = a1.upper()
        else:
            gt = partes[3].strip().strip('"').upper()

        codigo = get_gt(gt)
        if codigo is None:
            continue

        datos[crom][int(pos_texto)] = codigo

    if cabecera_parientes and sum(len(d) for d in datos.values()) < MIN_MARCADORES_FICHERO:
        raise ValueError(
            f"El archivo de {etiqueta} parece una lista de parientes por ADN, "
            "no un fichero con tu ADN en bruto."
        )
    return datos


def _carga_fichero(ruta, etiqueta: str) -> dict:
    """Abre y valida un fichero de ADN en bruto (.txt, .csv, .tsv, .gz o .zip) solo en memoria."""
    if not ruta:
        raise ValueError(f"No se ha indicado la ruta de {etiqueta}.")
    camino = Path(ruta)
    if not camino.exists() or not camino.is_file():
        raise ValueError(f"No se encuentra {etiqueta}. Comprueba que no se haya movido o borrado.")

    try:
        tam = camino.stat().st_size
    except OSError:
        raise ValueError(f"No se puede leer {etiqueta}. Comprueba los permisos del archivo.") from None
    if tam == 0:
        raise ValueError(f"El archivo de {etiqueta} está vacío.")

    nombre = camino.name.lower()

    try:
        if nombre.endswith(".zip"):
            with zipfile.ZipFile(camino, "r") as zf:
                miembro = _elige_miembro_zip(zf, etiqueta)
                if miembro.flag_bits & 0x1:
                    raise ValueError(
                        f"El archivo comprimido de {etiqueta} tiene contraseña. "
                        "Descomprímelo primero en tu ordenador y elige el archivo de texto."
                    )
                if miembro.file_size == 0:
                    raise ValueError(f"El archivo de {etiqueta} está vacío.")
                with zf.open(miembro, "r") as crudo:
                    muestra = crudo.read(MAX_BYTES_MUESTRA)
                    if not muestra:
                        raise ValueError(f"El archivo de {etiqueta} está vacío.")
                    if _parece_binario(muestra):
                        raise ValueError(
                            f"El archivo de {etiqueta} no parece un fichero de ADN en bruto."
                        )
                    # Volvemos a abrir el miembro en memoria para leerlo entero desde el principio.
                    with zf.open(miembro, "r") as crudo_completo:
                        with io.TextIOWrapper(crudo_completo, encoding="utf-8-sig", errors="replace") as texto:
                            datos = _lee_lineas_en_memoria(texto, etiqueta)

        elif nombre.endswith(".gz"):
            with open(camino, "rb") as bin_f:
                cab = bin_f.read(2)
            if cab != b"\x1f\x8b":
                raise ValueError(
                    f"El archivo comprimido de {etiqueta} está dañado o no es un archivo .gz válido."
                )
            with gzip.open(camino, mode="rb") as gz_bin:
                muestra = gz_bin.read(MAX_BYTES_MUESTRA)
            if not muestra:
                raise ValueError(f"El archivo de {etiqueta} está vacío.")
            if _parece_binario(muestra):
                raise ValueError(f"El archivo de {etiqueta} no parece un fichero de ADN en bruto.")
            with gzip.open(camino, mode="rt", encoding="utf-8-sig", errors="replace") as texto:
                datos = _lee_lineas_en_memoria(texto, etiqueta)

        else:
            with open(camino, "rb") as bin_f:
                muestra = bin_f.read(MAX_BYTES_MUESTRA)
            if not muestra:
                raise ValueError(f"El archivo de {etiqueta} está vacío.")
            if _parece_binario(muestra):
                raise ValueError(
                    f"El archivo de {etiqueta} no parece un fichero de ADN en bruto. "
                    "Elige el archivo de texto o el .zip/.gz descargado de la empresa."
                )
            with open(camino, mode="rt", encoding="utf-8-sig", errors="replace") as texto:
                datos = _lee_lineas_en_memoria(texto, etiqueta)

    except ValueError:
        raise
    except zipfile.BadZipFile:
        raise ValueError(f"El archivo comprimido de {etiqueta} está dañado o no se puede abrir.") from None
    except RuntimeError:
        raise ValueError(
            f"El archivo comprimido de {etiqueta} tiene contraseña. "
            "Descomprímelo primero en tu ordenador y elige el archivo de texto."
        ) from None
    except (gzip.BadGzipFile, EOFError):
        raise ValueError(f"El archivo comprimido de {etiqueta} está dañado o no se puede abrir.") from None
    except OSError:
        raise ValueError(f"No se puede leer {etiqueta}. Comprueba que exista y tenga permisos de lectura.") from None

    total_validos = sum(len(d) for d in datos.values())
    if total_validos < MIN_MARCADORES_FICHERO:
        raise ValueError(
            f"El archivo de {etiqueta} no contiene suficientes datos de ADN válidos "
            "para compararlo. Comprueba que sea el fichero de ADN en bruto completo."
        )
    return datos


def _detecta_tramos_cromosoma(
    crom: int,
    da: dict,
    db: dict,
    min_cm: float,
    min_marcadores: int,
) -> list:
    """Detecta tramos HIR en un cromosoma tolerando errores aislados de lectura (IBS0)."""
    if len(da) < min_marcadores or len(db) < min_marcadores:
        return []
    pos_comunes = sorted(da.keys() & db.keys())
    n = len(pos_comunes)
    if n < 500 or n < min_marcadores:
        return []

    # Localizamos los índices donde hay un choque opuesto (IBS0).
    ibs0 = []
    for idx, pos in enumerate(pos_comunes):
        ca = da[pos]
        if ca:
            cb = db[pos]
            if cb and ca != cb:
                ibs0.append(idx)

    # Un IBS0 es ruido aislado si dista >= 250 marcadores comunes del anterior y del siguiente.
    num_ibs0 = len(ibs0)
    fronteras = []
    for j in range(num_ibs0):
        idx = ibs0[j]
        dist_ant = idx - ibs0[j - 1] if j > 0 else idx
        dist_sig = ibs0[j + 1] - idx if j + 1 < num_ibs0 else (n - 1 - idx)
        if dist_ant < DISTANCIA_RUIDO_IBS0 or dist_sig < DISTANCIA_RUIDO_IBS0:
            fronteras.append(idx)

    # Generamos los candidatos a tramo entre fronteras duras.
    conjunto_ibs0 = set(ibs0) if ibs0 else None
    tramos = []
    ini = 0
    for corte in fronteras + [n]:
        fin = corte
        if conjunto_ibs0:
            while ini < fin and ini in conjunto_ibs0:
                ini += 1
            while fin > ini and (fin - 1) in conjunto_ibs0:
                fin -= 1
        largo = fin - ini
        if largo >= min_marcadores:
            pos_ini = pos_comunes[ini]
            pos_fin = pos_comunes[fin - 1]
            cm = posicion_a_cm(crom, pos_fin) - posicion_a_cm(crom, pos_ini)
            if cm >= min_cm:
                tramos.append({
                    "cromosoma": crom,
                    "inicio": pos_ini,
                    "fin": pos_fin,
                    "cm": cm,
                    "marcadores": largo,
                })
        ini = corte + 1
    return tramos


def compara(ruta_a, ruta_b, min_cm=MIN_CM_DEFECTO, min_marcadores=MIN_MARCADORES_DEFECTO) -> dict:
    """Compara dos ficheros de ADN en bruto en local y devuelve cuánto ADN comparten.

    Devuelve un diccionario con:
    - "cm_total": centimorgans compartidos en total (float redondeado a 2 decimales)
    - "tramo_mayor": tramo compartido más largo en cM (float redondeado a 2 decimales)
    - "tramos": número total de tramos compartidos (int)
    - "detalle": lista de tramos {"cromosoma", "inicio", "fin", "cm", "marcadores"}
    """
    if min_cm < 0 or min_marcadores < 1:
        raise ValueError("Los valores mínimos de comparación no son válidos.")

    datos_a = _carga_fichero(ruta_a, "la primera persona")
    datos_b = _carga_fichero(ruta_b, "la segunda persona")

    todos = []
    for crom in range(1, 23):
        todos.extend(_detecta_tramos_cromosoma(crom, datos_a[crom], datos_b[crom], min_cm, min_marcadores))

    cm_total = sum(t["cm"] for t in todos)
    tramo_mayor = max((t["cm"] for t in todos), default=0.0)
    detalle = [
        {
            "cromosoma": t["cromosoma"],
            "inicio": t["inicio"],
            "fin": t["fin"],
            "cm": round(t["cm"], 2),
            "marcadores": t["marcadores"],
        }
        for t in todos
    ]

    return {
        "cm_total": round(cm_total, 2),
        "tramo_mayor": round(tramo_mayor, 2),
        "tramos": len(detalle),
        "detalle": detalle,
    }
