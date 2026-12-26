"""Estimación local y conservadora de haplogrupos paterno (Y) y materno (MT).

Solo usa la biblioteca estándar de Python 3.11, sin internet y sin escribir nada
en disco. Reutiliza los ayudantes de validación de comparar.py sin modificarlo.
"""
import gzip
import io
from pathlib import Path
import zipfile

try:
    from .comparar import MAX_BYTES_MUESTRA, _elige_miembro_zip, _parece_binario
    from .haplo_mt import ARBOL_MT, RAIZ as RAIZ_MT
    from .haplo_y import ARBOL_Y, RAIZ as RAIZ_Y
except ImportError:
    from comparar import MAX_BYTES_MUESTRA, _elige_miembro_zip, _parece_binario
    from haplo_mt import ARBOL_MT, RAIZ as RAIZ_MT
    from haplo_y import ARBOL_Y, RAIZ as RAIZ_Y

MIN_MARCADORES_Y = 100
MIN_MARCADORES_MT = 50

AVISO_SIN_Y = (
    "Este fichero no trae cromosoma Y suficiente: es de una mujer o la empresa no lo incluye."
)
AVISO_SIN_MT = (
    "Este fichero no trae suficientes marcadores de la línea materna (ADN mitocondrial)."
)
AVISO_Y_INCONCLUSO = (
    "Hay cromosoma Y en el fichero, pero no hay suficientes marcadores claros "
    "para asignar una línea paterna con seguridad."
)
AVISO_MT_INCONCLUSO = (
    "Hay ADN mitocondrial en el fichero, pero no hay suficientes marcadores claros "
    "para asignar una línea materna con seguridad."
)

_CROM_Y = {"Y", "CHRY", "24", "CHR24"}
_CROM_MT = {"MT", "M", "CHRM", "CHRMT", "26", "CHR26"}
_CROM_OBJETIVO = {c: "Y" for c in _CROM_Y}
_CROM_OBJETIVO.update({c: "MT" for c in _CROM_MT})

_BASES = {"A", "C", "G", "T"}
_NO_LLAMADA = {"", "-", "0", "N"}
_CABECERAS = {"rsid", "rs_id", "#rsid", "snp", "marker", "id", "name", "nombre"}


def _normaliza_alelo(partes) -> str | None:
    """Devuelve un alelo simple ('A', 'C', 'G' o 'T') para Y/MT o None si no es válido."""
    if len(partes) >= 5:
        a1 = partes[3].strip().strip('"').upper()
        a2 = partes[4].strip().strip('"').upper()
        if len(a1) == 1 and len(a2) == 1:
            if a1 == a2 and a1 in _BASES:
                return a1
            if a1 in _BASES and a2 in _NO_LLAMADA:
                return a1
            if a2 in _BASES and a1 in _NO_LLAMADA:
                return a2
            # Heterocigoto real en Y/MT (error de lectura o región PAR): se descarta.
            return None
        if len(a1) == 2 and not a2:
            gt = a1
        else:
            gt = a1
    else:
        gt = partes[3].strip().strip('"').upper()

    if len(gt) == 1:
        return gt if gt in _BASES else None
    if len(gt) == 2 and gt[0] == gt[1] and gt[0] in _BASES:
        return gt[0]
    return None


def _lee_y_mt(flujo):
    """Lee solo los cromosomas Y y MT del flujo de texto en memoria."""
    y_rsid = {}
    y_pos = {}
    mt_rsid = {}
    mt_pos = {}
    y_vistos = 0
    mt_vistos = 0
    claves_y = set()
    claves_mt = set()

    get_crom = _CROM_OBJETIVO.get
    sep = None
    lineas_vistas = 0

    for linea in flujo:
        if not linea:
            continue
        if linea[0] == "#":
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
                if lineas_vistas > 20:
                    break
                continue

        partes = linea.split(sep)
        if len(partes) < 4:
            continue

        tipo = get_crom(partes[1].strip().strip('"').upper())
        if tipo is None:
            continue

        rsid = partes[0].strip().strip('"').lower()
        if rsid in _CABECERAS:
            continue

        alelo = _normaliza_alelo(partes)
        if alelo is None:
            continue

        pos_texto = partes[2].strip().strip('"')
        pos = int(pos_texto) if pos_texto.isdigit() else None

        if tipo == "Y":
            if rsid:
                y_rsid[rsid] = alelo
            if pos is not None:
                y_pos[pos] = alelo
            clave = pos if pos is not None else rsid
            if clave and clave not in claves_y:
                claves_y.add(clave)
                y_vistos += 1
        else:
            if rsid:
                mt_rsid[rsid] = alelo
            if pos is not None:
                mt_pos[pos] = alelo
            clave = pos if pos is not None else rsid
            if clave and clave not in claves_mt:
                claves_mt.add(clave)
                mt_vistos += 1

    return (y_rsid, y_pos, y_vistos), (mt_rsid, mt_pos, mt_vistos)


def _carga_y_mt(ruta):
    """Abre el fichero (.txt, .csv, .tsv, .gz o .zip) en memoria y extrae solo Y y MT."""
    etiqueta = "el fichero de ADN"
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
        raise ValueError("El archivo de ADN está vacío.")

    nombre = camino.name.lower()

    try:
        if nombre.endswith(".zip"):
            with zipfile.ZipFile(camino, "r") as zf:
                miembro = _elige_miembro_zip(zf, etiqueta)
                if miembro.flag_bits & 0x1:
                    raise ValueError(
                        "El archivo comprimido tiene contraseña. "
                        "Descomprímelo primero en tu ordenador y elige el archivo de texto."
                    )
                if miembro.file_size == 0:
                    raise ValueError("El archivo de ADN está vacío.")
                with zf.open(miembro, "r") as crudo:
                    muestra = crudo.read(MAX_BYTES_MUESTRA)
                    if not muestra:
                        raise ValueError("El archivo de ADN está vacío.")
                    if _parece_binario(muestra):
                        raise ValueError("El archivo elegido no parece un fichero de ADN en bruto.")
                    with zf.open(miembro, "r") as crudo_completo:
                        with io.TextIOWrapper(crudo_completo, encoding="utf-8-sig", errors="replace") as texto:
                            return _lee_y_mt(texto)

        if nombre.endswith(".gz"):
            with open(camino, "rb") as bin_f:
                cab = bin_f.read(2)
            if cab != b"\x1f\x8b":
                raise ValueError("El archivo comprimido está dañado o no es un archivo .gz válido.")
            with gzip.open(camino, mode="rb") as gz_bin:
                muestra = gz_bin.read(MAX_BYTES_MUESTRA)
            if not muestra:
                raise ValueError("El archivo de ADN está vacío.")
            if _parece_binario(muestra):
                raise ValueError("El archivo elegido no parece un fichero de ADN en bruto.")
            with gzip.open(camino, mode="rt", encoding="utf-8-sig", errors="replace") as texto:
                return _lee_y_mt(texto)

        with open(camino, "rb") as bin_f:
            muestra = bin_f.read(MAX_BYTES_MUESTRA)
        if not muestra:
            raise ValueError("El archivo de ADN está vacío.")
        if _parece_binario(muestra):
            raise ValueError(
                "El archivo elegido no parece un fichero de ADN en bruto. "
                "Elige el archivo de texto o el .zip/.gz descargado de la empresa."
            )
        with open(camino, mode="rt", encoding="utf-8-sig", errors="replace") as texto:
            return _lee_y_mt(texto)

    except ValueError:
        raise
    except zipfile.BadZipFile:
        raise ValueError("El archivo comprimido está dañado o no se puede abrir.") from None
    except RuntimeError:
        raise ValueError(
            "El archivo comprimido tiene contraseña. "
            "Descomprímelo primero en tu ordenador y elige el archivo de texto."
        ) from None
    except (gzip.BadGzipFile, EOFError):
        raise ValueError("El archivo comprimido está dañado o no se puede abrir.") from None
    except OSError:
        raise ValueError("No se puede leer el archivo de ADN. Comprueba que exista y tenga permisos.") from None


def _evalua_nodo(nodo, lecturas_rsid, lecturas_pos):
    """Evalúa los SNPs de un nodo priorizando rsid y luego posición."""
    positivos = []
    negativos = []
    for rsid, pos, ancestral, derivado in nodo["snps"]:
        alelo = None
        if rsid:
            alelo = lecturas_rsid.get(rsid.lower())
        if alelo is None and pos is not None:
            alelo = lecturas_pos.get(pos)
        if alelo is None:
            continue
        if alelo == derivado:
            positivos.append((rsid, pos))
        elif alelo == ancestral:
            negativos.append((rsid, pos))
    return positivos, negativos


def _asigna_haplogrupo(arbol, raiz, lecturas_rsid, lecturas_pos):
    """Recorre el árbol de forma conservadora desde la raíz hacia las hojas."""
    hijos = {n: [] for n in arbol}
    for nombre, nodo in arbol.items():
        padre = nodo["padre"]
        if padre is not None and padre in hijos:
            hijos[padre].append(nombre)

    evaluacion = {
        nombre: _evalua_nodo(nodo, lecturas_rsid, lecturas_pos)
        for nombre, nodo in arbol.items()
    }

    def mejor_camino(nombre):
        """Devuelve (puntuacion_pos, penalizacion_neg, camino_nodos) o None si no hay soporte."""
        pos_n, neg_n = evaluacion[nombre]
        n_pos = len(pos_n)
        n_neg = len(neg_n)

        # Si el propio nodo tiene mayoría de negativos contradictorios, se bloquea la rama.
        if n_neg > n_pos:
            return None
        # Un nodo evaluado con 0 positivos y al menos 1 negativo también bloquea el descenso.
        if n_pos == 0 and n_neg > 0:
            return None

        mejor_hijo = None
        for h in hijos[nombre]:
            cand = mejor_camino(h)
            if cand is None:
                continue
            if mejor_hijo is None or cand[:2] > mejor_hijo[:2]:
                mejor_hijo = cand

        # Si hay un subcamino hijo viable, podemos bajar si este nodo es positivo,
        # es la raíz virtual, o es un puente sin marcadores evaluados en el chip.
        if mejor_hijo is not None and (nombre == raiz or n_pos > 0 or (n_pos == 0 and n_neg == 0)):
            h_pos, h_neg, h_camino = mejor_hijo
            return (h_pos + n_pos, h_neg - n_neg, [nombre] + h_camino)

        # Sin hijos viables: solo nos quedamos aquí si tiene al menos 1 SNP derivado positivo.
        if nombre != raiz and n_pos >= 1 and n_neg <= n_pos:
            return (n_pos, -n_neg, [nombre])
        return None

    resultado = mejor_camino(raiz)
    if resultado is None:
        return None

    _, _, camino_completo = resultado
    # Quitamos la raíz virtual del camino visible.
    camino_nodos = [n for n in camino_completo if n != raiz]
    if not camino_nodos:
        return None

    # Deduplicamos SNPs compartidos entre nodos del camino para contar evidencia real.
    vistos_pos = set()
    vistos_neg = set()
    camino_confirmado = []
    for n in camino_nodos:
        pos_n, neg_n = evaluacion[n]
        if pos_n:
            camino_confirmado.append(n)
        vistos_pos.update(pos_n)
        vistos_neg.update(neg_n)

    ganador = camino_confirmado[-1] if camino_confirmado else camino_nodos[-1]
    nodo_g = arbol[ganador]
    total_pos = len(vistos_pos)
    total_neg = len(vistos_neg)
    pos_propios = len(evaluacion[ganador][0])
    neg_propios = len(evaluacion[ganador][1])

    if total_pos >= 3 and total_neg == 0:
        fiabilidad = "alta"
    elif total_pos == 2 and total_neg == 0:
        fiabilidad = "media"
    else:
        fiabilidad = "baja"

    # En subramas muy finas con un solo marcador propio, mantenemos prudencia.
    if nodo_g.get("fina") and pos_propios <= 1 and neg_propios == 0 and fiabilidad != "baja":
        if total_pos < 3:
            fiabilidad = "baja"

    return {
        "nombre": nodo_g["nombre"],
        "camino": camino_confirmado,
        "fiabilidad": fiabilidad,
        "positivos": total_pos,
        "negativos": total_neg,
        "evaluados": total_pos + total_neg,
        "explica": nodo_g["explica"],
    }


def analiza(ruta) -> dict:
    """Estima los haplogrupos paterno (Y) y materno (MT) de un fichero de ADN en bruto.

    Devuelve un diccionario con:
    - "paterno": dict con nombre, camino, fiabilidad, positivos, negativos, evaluados y explica; o None.
    - "materno": igual que "paterno", o None.
    - "avisos": lista de mensajes claros en castellano si falta información o no se puede concluir.
    """
    (y_rsid, y_pos, n_y), (mt_rsid, mt_pos, n_mt) = _carga_y_mt(ruta)
    avisos = []

    if n_y < MIN_MARCADORES_Y:
        paterno = None
        avisos.append(AVISO_SIN_Y)
    else:
        paterno = _asigna_haplogrupo(ARBOL_Y, RAIZ_Y, y_rsid, y_pos)
        if paterno is None:
            avisos.append(AVISO_Y_INCONCLUSO)

    if n_mt < MIN_MARCADORES_MT:
        materno = None
        avisos.append(AVISO_SIN_MT)
    else:
        materno = _asigna_haplogrupo(ARBOL_MT, RAIZ_MT, mt_rsid, mt_pos)
        if materno is None:
            avisos.append(AVISO_MT_INCONCLUSO)

    return {
        "paterno": paterno,
        "materno": materno,
        "avisos": avisos,
    }


def haplogrupos(ruta) -> dict:
    """Nombre principal del contrato: devuelve paterno, materno y avisos para un fichero de ADN."""
    return analiza(ruta)
