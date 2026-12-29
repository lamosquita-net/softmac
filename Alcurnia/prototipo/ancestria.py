"""Estimación local de ancestría y poblaciones parecidas a partir de ADN en bruto.

Solo usa la biblioteca estándar de Python 3.11: sin red, sin paquetes compilados,
sin copias temporales en disco y sin incluir genotipos ni rutas en mensajes de error.
"""
from array import array
import gzip
import io
import json
import math
from operator import mul
from pathlib import Path
import struct
import sys
import zipfile

try:
    from .comparar import MAX_BYTES_MUESTRA, _elige_miembro_zip, _parece_binario
except ImportError:
    from comparar import MAX_BYTES_MUESTRA, _elige_miembro_zip, _parece_binario

# Formato binario del miembro datos.bin dentro del .zip del panel.
FIRMA_DATOS = b"ALCP"
VERSION_FORMATO = 1
CABECERA_DATOS = struct.Struct("<4sBIIIBBB")
MIEMBRO_CABECERA = "cabecera.json"
MIEMBRO_DATOS = "datos.bin"

# Umbrales de calidad.
MIN_MARCADORES_ADN = 10_000
MIN_COMUNES_PRINCIPAL = 5_000
UMBRAL_MEDIA = 15_000
UMBRAL_ALTA = 30_000
MAX_RESULTADOS = 10

# Avisos fijos en castellano llano.
AVISO_ORIENTATIVO = (
    "Esta es una estimación estadística orientativa calculada en tu ordenador. "
    "No es un diagnóstico ni una prueba exacta de origen."
)
AVISO_POCOS_COMUNES = (
    "El fichero de ADN es válido, pero comparte muy pocos marcadores con este panel "
    "para calcular porcentajes fiables. Comprueba que la prueba sea de la misma versión "
    "de referencia (normalmente GRCh37)."
)
AVISO_SIN_ANTIGUAS = (
    "No hay suficientes marcadores en común con ningún grupo del panel de ADN antiguo "
    "para mostrar parecidos fiables."
)
AVISO_FIABILIDAD_BAJA = (
    "Coinciden pocos marcadores con el panel: los porcentajes son muy aproximados y "
    "pueden variar bastante."
)
AVISO_FIABILIDAD_MEDIA = (
    "La cobertura con el panel es intermedia: el resultado es útil como orientación, "
    "pero algo menos preciso."
)

# Codificación de bases A=1, C=2, G=3, T=4 y complementarios de hebra.
_BASE_A_NUM = {"A": 1, "C": 2, "G": 3, "T": 4}
_COMP = (0, 4, 3, 2, 1)

# Solo cromosomas autosómicos del 1 al 22.
_CROMOSOMAS = {}
for _n in range(1, 23):
    _s = str(_n)
    _CROMOSOMAS[_s] = _n
    _CROMOSOMAS["CHR" + _s] = _n

_CABECERAS = {"rsid", "rs_id", "#rsid", "snp", "marker", "id", "name", "nombre"}

# Pares válidos de dos letras (A/C/G/T) -> tupla (codigo1, codigo2).
_GENOTIPO_A_PAR = {
    b1 + b2: (_BASE_A_NUM[b1], _BASE_A_NUM[b2])
    for b1 in ("A", "C", "G", "T")
    for b2 in ("A", "C", "G", "T")
}


def _notifica(avance, valor: float) -> None:
    """Llama al callback de progreso y aborta con InterruptedError si devuelve False."""
    if avance is not None:
        if avance(valor) is False:
            raise InterruptedError("Análisis cancelado por el usuario.")


def _valida_cabecera_json(cab) -> dict:
    """Comprueba la estructura de cabecera.json y devuelve el diccionario interno normalizado."""
    if not isinstance(cab, dict):
        raise ValueError("La cabecera del panel no tiene un formato válido.")
    obligatorias = ("nombre", "version", "fecha", "antiguo", "marcadores", "componentes", "poblaciones", "fuentes")
    for clave in obligatorias:
        if clave not in cab:
            raise ValueError("Al panel le faltan datos básicos en su cabecera.")
    if not isinstance(cab["antiguo"], bool):
        raise ValueError("El tipo de panel en la cabecera no es válido.")
    if not isinstance(cab["marcadores"], int) or isinstance(cab["marcadores"], bool) or cab["marcadores"] < 0:
        raise ValueError("El número de marcadores del panel no es válido.")
    if not isinstance(cab["componentes"], list) or not all(isinstance(c, str) for c in cab["componentes"]):
        raise ValueError("La lista de componentes del panel no es válida.")
    if not isinstance(cab["poblaciones"], list) or not all(isinstance(p, dict) for p in cab["poblaciones"]):
        raise ValueError("La lista de poblaciones del panel no es válida.")
    if not isinstance(cab["fuentes"], list):
        raise ValueError("La lista de fuentes del panel no es válida.")

    fuentes = []
    for f in cab["fuentes"]:
        if not isinstance(f, dict):
            raise ValueError("Una fuente del panel no tiene el formato esperado.")
        for k in ("nombre", "version", "licencia", "cita"):
            if k not in f or not isinstance(f[k], str):
                raise ValueError("A una fuente del panel le faltan datos de licencia o cita.")
        fuentes.append({
            "nombre": f["nombre"],
            "version": f["version"],
            "licencia": f["licencia"],
            "cita": f["cita"],
        })

    for p in cab["poblaciones"]:
        if "nombre" not in p or "zona" not in p:
            raise ValueError("Una población del panel no tiene nombre o zona.")
        if cab["antiguo"] and "epoca" not in p:
            raise ValueError("Una población del panel antiguo no indica su época.")

    return {
        "nombre": str(cab["nombre"]),
        "version": str(cab["version"]),
        "fecha": str(cab["fecha"]),
        "antiguo": cab["antiguo"],
        "marcadores": cab["marcadores"],
        "componentes": list(cab["componentes"]),
        "poblaciones_lista": cab["poblaciones"],
        "fuentes": fuentes,
        "min_marcadores_comunes": cab.get("min_marcadores_comunes"),
    }


def _abre_cabecera_panel(ruta_panel):
    """Abre un .zip de panel y valida cabecera.json y la presencia de datos.bin."""
    if not ruta_panel:
        raise ValueError("No se ha indicado la ruta del panel de referencia.")
    camino = Path(ruta_panel)
    if not camino.exists() or not camino.is_file():
        raise ValueError("No se encuentra el panel de referencia indicado.")
    try:
        with zipfile.ZipFile(camino, "r") as zf:
            nombres = set(zf.namelist())
            if MIEMBRO_CABECERA not in nombres or MIEMBRO_DATOS not in nombres:
                raise ValueError("El archivo elegido no es un panel válido de Alcurnia.")
            crudo = zf.read(MIEMBRO_CABECERA)
    except ValueError:
        raise
    except (zipfile.BadZipFile, RuntimeError, KeyError, OSError):
        raise ValueError("El panel de referencia está dañado o no se puede leer.") from None

    try:
        cab = json.loads(crudo.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        raise ValueError("La cabecera del panel de referencia está dañada.") from None

    return _valida_cabecera_json(cab)


def panel(ruta_panel) -> dict:
    """Lee solo la cabecera de un fichero de panel y devuelve sus metadatos en milisegundos."""
    cab = _abre_cabecera_panel(ruta_panel)
    return {
        "nombre": cab["nombre"],
        "version": cab["version"],
        "fecha": cab["fecha"],
        "antiguo": cab["antiguo"],
        "marcadores": cab["marcadores"],
        "componentes": cab["componentes"],
        "poblaciones": len(cab["poblaciones_lista"]),
        "fuentes": cab["fuentes"],
    }


def _lee_datos_panel(ruta_panel, cab: dict):
    """Carga datos.bin del panel en memoria y valida sus dimensiones."""
    camino = Path(ruta_panel)
    try:
        with zipfile.ZipFile(camino, "r") as zf:
            crudo = zf.read(MIEMBRO_DATOS)
    except (zipfile.BadZipFile, RuntimeError, KeyError, OSError):
        raise ValueError("No se pueden leer los datos internos del panel de referencia.") from None

    if len(crudo) < CABECERA_DATOS.size:
        raise ValueError("Los datos del panel de referencia están incompletos.")

    firma, version, m, k, n, bytes_comp, bytes_pob, _ = CABECERA_DATOS.unpack_from(crudo, 0)
    if firma != FIRMA_DATOS or version != VERSION_FORMATO:
        raise ValueError("El formato interno del panel de referencia no es compatible.")
    if m != cab["marcadores"] or k != len(cab["componentes"]) or n != len(cab["poblaciones_lista"]):
        raise ValueError("Las dimensiones del panel no coinciden con su cabecera.")
    if bytes_comp not in (1, 2) or bytes_pob not in (1, 2):
        raise ValueError("La precisión numérica del panel no es válida.")

    tam_marc = m * 10
    tam_comp = m * k * bytes_comp
    tam_pob = m * n * bytes_pob
    esperado = CABECERA_DATOS.size + tam_marc + tam_comp + tam_pob
    if len(crudo) != esperado:
        raise ValueError("El bloque de datos del panel está truncado o alterado.")

    off = CABECERA_DATOS.size
    mv = memoryview(crudo)

    # Leemos la tabla de marcadores (M x 10 bytes: rsid_num, crom, pos, alelos).
    rsid_a_idx = {}
    pos_a_idx = {}
    alelos = array("B")
    alelos.frombytes(bytes(m))
    unpack_marc = struct.Struct("<IBIB").iter_unpack
    for idx, (rs_num, crom, pos, par_al) in enumerate(unpack_marc(mv[off:off + tam_marc])):
        ref = (par_al >> 4) & 0x0F
        alt = par_al & 0x0F
        alelos[idx] = par_al
        # Defensivamente ignoramos marcadores ambiguos A/T o C/G o mal codificados.
        if ref < 1 or ref > 4 or alt < 1 or alt > 4 or ref == alt or alt == _COMP[ref]:
            continue
        if rs_num:
            rsid_a_idx[rs_num] = idx
        if 1 <= crom <= 22 and pos > 0:
            pos_a_idx[(crom, pos)] = idx

    off += tam_marc
    bloque_comp = mv[off:off + tam_comp]
    off += tam_comp
    bloque_pob = mv[off:off + tam_pob]

    tipo_c = "B" if bytes_comp == 1 else "H"
    tipo_p = "B" if bytes_pob == 1 else "H"
    mat_comp = array(tipo_c)
    mat_pob = array(tipo_p)
    if k > 0:
        mat_comp.frombytes(bloque_comp)
        if bytes_comp == 2 and sys.byteorder != "little":
            mat_comp.byteswap()
    if n > 0:
        mat_pob.frombytes(bloque_pob)
        if bytes_pob == 2 and sys.byteorder != "little":
            mat_pob.byteswap()

    return {
        "m": m,
        "k": k,
        "n": n,
        "bytes_comp": bytes_comp,
        "bytes_pob": bytes_pob,
        "alelos": alelos,
        "rsid_a_idx": rsid_a_idx,
        "pos_a_idx": pos_a_idx,
        "mat_comp": mat_comp,
        "mat_pob": mat_pob,
    }


def _dosis_desde_par(a1: int, a2: int, par_al: int) -> int | None:
    """Calcula la dosis del alelo alternativo (0, 1 o 2), admitiendo hebra complementaria."""
    ref = (par_al >> 4) & 0x0F
    alt = par_al & 0x0F
    if ref < 1 or ref > 4 or alt < 1 or alt > 4 or ref == alt or alt == _COMP[ref]:
        return None
    if (a1 == ref or a1 == alt) and (a2 == ref or a2 == alt):
        return (1 if a1 == alt else 0) + (1 if a2 == alt else 0)
    c_ref = _COMP[ref]
    c_alt = _COMP[alt]
    if (a1 == c_ref or a1 == c_alt) and (a2 == c_ref or a2 == c_alt):
        return (1 if a1 == c_alt else 0) + (1 if a2 == c_alt else 0)
    return None


def _lee_flujo_adn(flujo, objetivo_rsid, objetivo_pos, avance=None, p_ini=0.10, p_fin=0.45):
    """Recorre el ADN en bruto una sola vez y extrae solo las posiciones de interés."""
    lecturas_rs = {}
    lecturas_pos = {}
    total_validos = 0
    cabecera_parientes = False
    sep = None
    lineas_vistas = 0

    get_crom = _CROMOSOMAS.get
    get_par = _GENOTIPO_A_PAR.get
    en_rs = objetivo_rsid.__contains__
    en_pos = objetivo_pos.__contains__

    for linea in flujo:
        if not linea or linea[0] == "#":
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

        rsid = partes[0].strip().strip('"')
        if not rsid:
            continue
        rs_bajo = rsid.lower()
        if rs_bajo in _CABECERAS:
            baja = linea.lower()
            if "centimorgan" in baja or "shared cm" in baja or "shared dna" in baja or "match name" in baja:
                cabecera_parientes = True
            continue
        if lineas_vistas <= 5:
            baja = linea.lower()
            if "centimorgan" in baja or "shared cm" in baja or "shared dna" in baja or "match name" in baja:
                cabecera_parientes = True
                continue

        crom = get_crom(partes[1].strip().strip('"').upper())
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

        par = get_par(gt)
        if par is None:
            continue

        total_validos += 1
        if avance is not None and (total_validos & 65535) == 0:
            # Progreso estimado suponiendo ~700.000 marcadores típicos.
            frac = min(1.0, total_validos / 700_000)
            _notifica(avance, p_ini + (p_fin - p_ini) * frac)

        rs_num = 0
        if rs_bajo.startswith("rs") and rs_bajo[2:].isdigit():
            rs_num = int(rs_bajo[2:])
            if en_rs(rs_num):
                lecturas_rs[rs_num] = par

        clave_pos = (crom, int(pos_texto))
        if en_pos(clave_pos):
            lecturas_pos[clave_pos] = par

    if cabecera_parientes and total_validos < MIN_MARCADORES_ADN:
        raise ValueError(
            "El archivo elegido parece una lista de parientes por ADN, "
            "no un fichero con tu ADN en bruto."
        )
    if total_validos < MIN_MARCADORES_ADN:
        raise ValueError(
            "El archivo elegido no contiene suficientes datos de ADN válidos "
            "para analizarlo. Comprueba que sea el fichero de ADN en bruto completo."
        )
    return lecturas_rs, lecturas_pos


def _carga_adn_para_paneles(ruta_adn, objetivo_rsid, objetivo_pos, avance=None):
    """Abre el fichero de ADN (.txt, .csv, .tsv, .gz o .zip) en memoria y valida su formato."""
    etiqueta = "el fichero de ADN"
    if not ruta_adn:
        raise ValueError(f"No se ha indicado la ruta de {etiqueta}.")
    camino = Path(ruta_adn)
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
                            return _lee_flujo_adn(texto, objetivo_rsid, objetivo_pos, avance)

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
                return _lee_flujo_adn(texto, objetivo_rsid, objetivo_pos, avance)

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
            return _lee_flujo_adn(texto, objetivo_rsid, objetivo_pos, avance)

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


def _empareja_marcadores(datos_panel: dict, lecturas_rs: dict, lecturas_pos: dict):
    """Empareja marcadores priorizando rsid y luego (cromosoma, posición)."""
    alelos = datos_panel["alelos"]
    indices = []
    dosis = []
    usados = set()

    # Primero por rsid (prioritario entre versiones de genoma).
    rsid_a_idx = datos_panel["rsid_a_idx"]
    for rs_num, par in lecturas_rs.items():
        idx = rsid_a_idx.get(rs_num)
        if idx is None or idx in usados:
            continue
        d = _dosis_desde_par(par[0], par[1], alelos[idx])
        if d is not None:
            usados.add(idx)
            indices.append(idx)
            dosis.append(d)

    # Después respaldo por (cromosoma, posición GRCh37).
    pos_a_idx = datos_panel["pos_a_idx"]
    for clave, par in lecturas_pos.items():
        idx = pos_a_idx.get(clave)
        if idx is None or idx in usados:
            continue
        d = _dosis_desde_par(par[0], par[1], alelos[idx])
        if d is not None:
            usados.add(idx)
            indices.append(idx)
            dosis.append(d)

    return indices, dosis


def _paso_em(cols_f, dosis, dos_menos_g, q, inv_2m, eps, tope):
    """Un paso fijo de EM supervisado y su log-verosimilitud en q."""
    k = len(cols_f)
    m_obs = len(dosis)
    p = [0.0] * m_obs
    for j in range(k):
        qj = q[j]
        if qj > 1e-12:
            fj = cols_f[j]
            p = [pi + qj * f for pi, f in zip(p, fj)]

    alpha = []
    suma_beta = 0.0
    ll = 0.0
    log = math.log
    for g, g2, pm in zip(dosis, dos_menos_g, p):
        if pm < eps:
            pm = eps
        elif pm > tope:
            pm = tope
        omp = 1.0 - pm
        if g:
            ll += g * log(pm)
        if g2:
            ll += g2 * log(omp)
        b = g2 / omp
        suma_beta += b
        alpha.append(g / pm - b)

    q_nuevo = []
    for j in range(k):
        qj = q[j]
        if qj <= 1e-12:
            q_nuevo.append(0.0)
        else:
            val = qj * (suma_beta + sum(map(mul, alpha, cols_f[j]))) * inv_2m
            q_nuevo.append(val if val > 0.0 else 0.0)

    suma_q = sum(q_nuevo)
    if suma_q > 0.0:
        inv_s = 1.0 / suma_q
        q_nuevo = [v * inv_s for v in q_nuevo]
    return q_nuevo, ll


def _log_verosimilitud(cols_f, dosis, dos_menos_g, q, eps, tope):
    """Calcula la log-verosimilitud binomial de mezcla para un vector q."""
    k = len(cols_f)
    m_obs = len(dosis)
    p = [0.0] * m_obs
    for j in range(k):
        qj = q[j]
        if qj > 1e-12:
            fj = cols_f[j]
            p = [pi + qj * f for pi, f in zip(p, fj)]
    ll = 0.0
    log = math.log
    for g, g2, pm in zip(dosis, dos_menos_g, p):
        if pm < eps:
            pm = eps
        elif pm > tope:
            pm = tope
        if g:
            ll += g * log(pm)
        if g2:
            ll += g2 * log(1.0 - pm)
    return ll


def _ejecuta_em(cols_f, dosis, n_iters, tol, q_ini=None, avance=None, p_ini=0.5, p_fin=0.8):
    """EM acelerado (SQUAREM monótono) sobre el símplex de frecuencias alélicas."""
    k = len(cols_f)
    m_obs = len(dosis)
    if k == 0 or m_obs == 0:
        return []
    q0 = list(q_ini) if q_ini is not None else [1.0 / k] * k
    inv_2m = 1.0 / (2.0 * m_obs)
    eps = 1e-4
    tope = 1.0 - eps
    dos_menos_g = [2.0 - g for g in dosis]

    for it in range(n_iters):
        q1, _ = _paso_em(cols_f, dosis, dos_menos_g, q0, inv_2m, eps, tope)
        if max(abs(a - b) for a, b in zip(q1, q0)) < tol:
            q0 = q1
            if avance is not None:
                _notifica(avance, p_fin)
            break

        q2, _ = _paso_em(cols_f, dosis, dos_menos_g, q1, inv_2m, eps, tope)
        r = [b - a for a, b in zip(q0, q1)]
        v = [(c - b) - ri for b, c, ri in zip(q1, q2, r)]
        vv = sum(vi * vi for vi in v)
        rr = sum(ri * ri for ri in r)

        q_siguiente = q2
        if vv > 1e-24 and rr > 0.0:
            paso = -math.sqrt(rr / vv)
            if paso > -1.0:
                paso = -1.0
            # Paso extrapolado SQUAREM proyectado al no-negativo y normalizado.
            q_acc = [max(0.0, a - 2.0 * paso * ri + paso * paso * vi) for a, ri, vi in zip(q0, r, v)]
            s_acc = sum(q_acc)
            if s_acc > 0.0:
                inv_s = 1.0 / s_acc
                q_acc = [x * inv_s for x in q_acc]
                # Estabilización con un paso EM y aceptación solo si mejora la verosimilitud.
                q_est, ll_acc = _paso_em(cols_f, dosis, dos_menos_g, q_acc, inv_2m, eps, tope)
                ll_q2 = _log_verosimilitud(cols_f, dosis, dos_menos_g, q2, eps, tope)
                if ll_acc >= ll_q2 - 1e-9:
                    q_siguiente = q_est

        diff = max(abs(a - b) for a, b in zip(q_siguiente, q0))
        q0 = q_siguiente

        if avance is not None:
            _notifica(avance, p_ini + (p_fin - p_ini) * ((it + 1) / n_iters))
        if diff < tol:
            break

    return q0


def _estima_componentes(datos_panel: dict, indices: list, dosis: list, nombres_comp: list, avance=None):
    """Estima los porcentajes de los K componentes en dos etapas (calentamiento + refinamiento)."""
    k = datos_panel["k"]
    m_obs = len(indices)
    if k == 0 or m_obs == 0:
        return []

    bytes_c = datos_panel["bytes_comp"]
    faltante = 255 if bytes_c == 1 else 65535
    escala = 1.0 / (254.0 if bytes_c == 1 else 65534.0)
    mat = datos_panel["mat_comp"]

    # Construimos las K columnas solo para los marcadores observados sin datos faltantes.
    cols_f = [[] for _ in range(k)]
    dosis_limpia = []
    for idx, g in zip(indices, dosis):
        base = idx * k
        # Si un marcador tiene un valor faltante en algún componente, se omite en EM.
        valido = True
        for j in range(k):
            if mat[base + j] == faltante:
                valido = False
                break
        if not valido:
            continue
        dosis_limpia.append(float(g))
        for j in range(k):
            cols_f[j].append(mat[base + j] * escala)

    m_limpio = len(dosis_limpia)
    if m_limpio == 0:
        return []

    # Etapa 1: calentamiento rápido con una submuestra repartida de hasta 10.000 marcadores.
    if m_limpio > 10_000:
        paso = max(1, m_limpio // 10_000)
        sub_d = dosis_limpia[::paso]
        sub_cols = [col[::paso] for col in cols_f]
        q_ini = _ejecuta_em(sub_cols, sub_d, n_iters=25, tol=5e-4, avance=avance, p_ini=0.50, p_fin=0.60)
        q = _ejecuta_em(cols_f, dosis_limpia, n_iters=45, tol=1e-4, q_ini=q_ini, avance=avance, p_ini=0.60, p_fin=0.80)
    else:
        q = _ejecuta_em(cols_f, dosis_limpia, n_iters=60, tol=1e-4, avance=avance, p_ini=0.50, p_fin=0.80)

    # Redondeamos a 1 decimal asegurando suma exacta de 100.0.
    comp = [(nombres_comp[j], round(q[j] * 100.0, 1)) for j in range(k)]
    comp.sort(key=lambda t: (-t[1], t[0]))
    if comp:
        dif = round(100.0 - sum(v for _, v in comp), 1)
        if dif != 0.0:
            nombre0, val0 = comp[0]
            comp[0] = (nombre0, round(val0 + dif, 1))
    return comp


def _calcula_distancias(
    datos_panel: dict,
    indices: list,
    dosis: list,
    lista_pob: list,
    min_comunes: int,
    es_antiguo: bool,
    avance=None,
    p_ini=0.80,
    p_fin=0.95,
):
    """Calcula la entropía cruzada media suavizada frente a cada población."""
    n = datos_panel["n"]
    if n == 0 or not indices:
        return []

    bytes_p = datos_panel["bytes_pob"]
    max_val = 254 if bytes_p == 1 else 65534
    faltante = max_val + 1
    inv_max = 1.0 / max_val
    eps = 0.01
    factor = 1.0 - 2.0 * eps

    # Tablas precalculadas para g = 0, 1 y 2 (valor 0.0 para el código de dato faltante).
    tabla_0 = [0.0] * (faltante + 1)
    tabla_1 = [0.0] * (faltante + 1)
    tabla_2 = [0.0] * (faltante + 1)
    for v in range(faltante):
        p = factor * (v * inv_max) + eps
        lp = -math.log(p)
        lq = -math.log(1.0 - p)
        tabla_0[v] = 2.0 * lq
        tabla_1[v] = lp + lq
        tabla_2[v] = 2.0 * lp

    mat = datos_panel["mat_pob"]
    sumas = [0.0] * n
    cuentas = [0] * n

    # Recorremos por marcador para mantener acceso lineal en memoria.
    total_m = len(indices)
    paso_av = max(1, total_m // 10)
    for num, (idx, g) in enumerate(zip(indices, dosis)):
        if avance is not None and (num % paso_av) == 0:
            _notifica(avance, p_ini + (p_fin - p_ini) * (num / total_m))
        t = tabla_0 if g == 0 else (tabla_1 if g == 1 else tabla_2)
        base = idx * n
        for j in range(n):
            v = mat[base + j]
            if v != faltante:
                sumas[j] += t[v]
                cuentas[j] += 1

    resultados = []
    for j in range(n):
        c = cuentas[j]
        if c < min_comunes:
            continue
        p_info = lista_pob[j]
        dist = round(sumas[j] / c, 4)
        if es_antiguo:
            resultados.append({
                "nombre": str(p_info["nombre"]),
                "zona": str(p_info["zona"]),
                "epoca": str(p_info["epoca"]),
                "distancia": dist,
            })
        else:
            resultados.append({
                "nombre": str(p_info["nombre"]),
                "zona": str(p_info["zona"]),
                "distancia": dist,
            })

    resultados.sort(key=lambda d: (d["distancia"], d["nombre"]))
    return resultados[:MAX_RESULTADOS]


def _min_comunes_antiguo(cab_ant: dict) -> int:
    """Determina el mínimo de marcadores comunes por grupo antiguo (proporcional o explícito)."""
    explicito = cab_ant.get("min_marcadores_comunes")
    if isinstance(explicito, int) and not isinstance(explicito, bool) and explicito > 0:
        return explicito
    m = cab_ant["marcadores"]
    return min(10_000, max(2_000, int(m * 0.35)))


def analiza(ruta_adn, ruta_panel, ruta_antiguo=None, avance=None) -> dict:
    """Analiza en local un fichero de ADN en bruto frente a un panel de referencia."""
    _notifica(avance, 0.0)

    # Validamos las cabeceras antes de descomprimir o leer el ADN.
    cab_prin = _abre_cabecera_panel(ruta_panel)
    if cab_prin["antiguo"]:
        raise ValueError("El panel principal no puede ser un panel de ADN antiguo.")

    cab_ant = None
    if ruta_antiguo is not None:
        cab_ant = _abre_cabecera_panel(ruta_antiguo)
        if not cab_ant["antiguo"]:
            raise ValueError("El segundo panel debe ser un panel de ADN antiguo.")

    info_panel = {
        "nombre": cab_prin["nombre"],
        "version": cab_prin["version"],
        "fecha": cab_prin["fecha"],
        "antiguo": cab_prin["antiguo"],
        "marcadores": cab_prin["marcadores"],
        "componentes": cab_prin["componentes"],
        "poblaciones": len(cab_prin["poblaciones_lista"]),
        "fuentes": cab_prin["fuentes"],
    }

    _notifica(avance, 0.05)
    datos_prin = _lee_datos_panel(ruta_panel, cab_prin)
    objetivo_rs = set(datos_prin["rsid_a_idx"].keys())
    objetivo_pos = set(datos_prin["pos_a_idx"].keys())

    datos_ant = None
    if cab_ant is not None:
        datos_ant = _lee_datos_panel(ruta_antiguo, cab_ant)
        objetivo_rs.update(datos_ant["rsid_a_idx"].keys())
        objetivo_pos.update(datos_ant["pos_a_idx"].keys())

    _notifica(avance, 0.10)
    lecturas_rs, lecturas_pos = _carga_adn_para_paneles(ruta_adn, objetivo_rs, objetivo_pos, avance=avance)
    _notifica(avance, 0.48)

    idx_prin, dosis_prin = _empareja_marcadores(datos_prin, lecturas_rs, lecturas_pos)
    m_obs = len(idx_prin)
    de = cab_prin["marcadores"]
    avisos = [AVISO_ORIENTATIVO]

    # Pocos marcadores en común con un ADN válido: NO lanzar ValueError.
    if m_obs < MIN_COMUNES_PRINCIPAL:
        avisos.append(AVISO_POCOS_COMUNES)
        antiguas = None
        if datos_ant is not None:
            idx_ant, dosis_ant = _empareja_marcadores(datos_ant, lecturas_rs, lecturas_pos)
            min_ant = _min_comunes_antiguo(cab_ant)
            antiguas = _calcula_distancias(
                datos_ant, idx_ant, dosis_ant, cab_ant["poblaciones_lista"],
                min_comunes=min_ant, es_antiguo=True, avance=avance, p_ini=0.80, p_fin=0.98,
            )
            if not antiguas:
                avisos.append(AVISO_SIN_ANTIGUAS)
        _notifica(avance, 1.0)
        return {
            "componentes": [],
            "cercanas": [],
            "antiguas": antiguas,
            "marcadores": m_obs,
            "de": de,
            "fiabilidad": "baja",
            "avisos": avisos,
            "panel": info_panel,
        }

    if m_obs < UMBRAL_MEDIA:
        fiabilidad = "baja"
        avisos.append(AVISO_FIABILIDAD_BAJA)
    elif m_obs < UMBRAL_ALTA:
        fiabilidad = "media"
        avisos.append(AVISO_FIABILIDAD_MEDIA)
    else:
        fiabilidad = "alta"

    componentes = _estima_componentes(datos_prin, idx_prin, dosis_prin, cab_prin["componentes"], avance=avance)

    p_fin_prin = 0.88 if datos_ant is not None else 0.98
    cercanas = _calcula_distancias(
        datos_prin, idx_prin, dosis_prin, cab_prin["poblaciones_lista"],
        min_comunes=max(1, min(1_000, m_obs // 2)), es_antiguo=False,
        avance=avance, p_ini=0.80, p_fin=p_fin_prin,
    )

    antiguas = None
    if datos_ant is not None:
        idx_ant, dosis_ant = _empareja_marcadores(datos_ant, lecturas_rs, lecturas_pos)
        min_ant = _min_comunes_antiguo(cab_ant)
        antiguas = _calcula_distancias(
            datos_ant, idx_ant, dosis_ant, cab_ant["poblaciones_lista"],
            min_comunes=min_ant, es_antiguo=True, avance=avance, p_ini=0.88, p_fin=0.98,
        )
        if not antiguas:
            avisos.append(AVISO_SIN_ANTIGUAS)

    _notifica(avance, 1.0)
    return {
        "componentes": componentes,
        "cercanas": cercanas,
        "antiguas": antiguas,
        "marcadores": m_obs,
        "de": de,
        "fiabilidad": fiabilidad,
        "avisos": avisos,
        "panel": info_panel,
    }
