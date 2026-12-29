"""Dónde están los paneles de poblaciones y cómo se ponen al día. El cálculo no está aquí: es de ancestria.py.

Los paneles vienen dentro de la aplicación. Si en la carpeta de datos hay uno más nuevo (elegido a mano o bajado
con «Buscar actualizaciones de paneles»), se usa ese. Aquí está lo único de Alcurnia que toca la red, y solo
cuando alguien pulsa ese botón: se pide un fichero público y no se envía nada del árbol ni del ADN.
"""
import hashlib, json, os, re, shutil, time

import ancestria, ancestria_paneles
from puente import DATOS

DE_SERIE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "paneles")
PROPIOS = os.path.join(DATOS, "paneles")
DE_FABRICA = "https://alcurnia.lamosquita.net/paneles/"  # de aquí salen las actualizaciones; se cambia aquí, o con GENEA_PANELES para probar
ACTUALIZACIONES = os.environ.get("GENEA_PANELES") or DE_FABRICA
DESCARGAS = "descargas/"  # los .zip publicados están en esta carpeta, al lado de la lista; su nombre acaba en -<versión>.zip
INDICE = "indice.json"  # {"actual": {"fichero", "version", "fecha", "sha256"}, "antiguo": {…}}
TOPE = 64 * 1024 * 1024
CLASES = {False: "actual", True: "antiguo"}


def fichero(clase):
    return ancestria_paneles.obtiene_panel(clase)["fichero"]


def ficha(ruta, clase=None):
    """Lo que dice de sí mismo un panel, o None si no vale o no es de esa clase."""
    try:
        x = ancestria.panel(ruta)
    except (ValueError, OSError):
        return None
    return x if clase is None or CLASES[x["antiguo"]] == clase else None


def busca(clase):
    """La ruta y la ficha del panel que toca usar: el propio, si lo hay y no es más viejo que el que viene de serie."""
    l = []
    for orden, d in enumerate((PROPIOS, DE_SERIE)):
        r = os.path.join(d, fichero(clase)); x = ficha(r, clase) if os.path.isfile(r) else None
        if x:
            l.append((x["fecha"], -orden, r, x))
    return max(l, key=lambda y: y[:2])[2:] if l else ("", None)


def instala(ruta):
    """Guarda como propio un panel elegido a mano o recién bajado, y dice de qué clase es. El que hubiera se aparta, no se borra."""
    x = ficha(ruta)
    if not x:
        raise ValueError("Este fichero no es un panel de poblaciones de Alcurnia")
    clase = CLASES[x["antiguo"]]; d = os.path.join(PROPIOS, fichero(clase)); os.makedirs(PROPIOS, exist_ok=True)
    if os.path.abspath(ruta) != os.path.abspath(d):
        if os.path.exists(d):
            a = os.path.join(PROPIOS, "anteriores"); os.makedirs(a, exist_ok=True); os.replace(d, os.path.join(a, time.strftime("%Y%m%d-%H%M%S-") + fichero(clase)))
        shutil.copyfile(ruta, d)
    return clase


def _trae(url, tope=TOPE):
    """Baja una dirección https con el curl del sistema, que usa los certificados del Mac. Solo pide el fichero: no manda nada."""
    if not url.startswith("https://"):
        raise ValueError("La dirección de las actualizaciones no es segura")
    import subprocess
    r = subprocess.run(["/usr/bin/curl", "-fsSL", "--proto", "=https", "--proto-redir", "=https", "--max-time", "180", "--max-filesize", str(tope), "-A", "Alcurnia", url], capture_output=True)
    if r.returncode:
        raise OSError("sin respuesta del servidor")
    if len(r.stdout) > tope:
        raise ValueError("El fichero del servidor es demasiado grande")
    return r.stdout


def novedades(trae=None):
    """Los paneles del servidor que son más nuevos que los de aquí: {clase: sus datos}."""
    b = (trae or _trae)(ACTUALIZACIONES + INDICE, 1 << 20)
    try:
        i = json.loads(b.decode("utf-8"))
    except ValueError:
        raise ValueError("No se entiende la lista de paneles del servidor") from None
    r = {}
    for clase in CLASES.values():
        x = i.get(clase) if isinstance(i, dict) else None; ya = busca(clase)[1]
        if isinstance(x, dict) and all(isinstance(x.get(k), str) for k in ("fichero", "version", "fecha", "sha256")) and re.fullmatch(r"[0-9a-f]{64}", x["sha256"]) and re.fullmatch(r"[A-Za-z0-9][\w.-]*\.zip", x["fichero"]) and x["fichero"].endswith("-" + x["version"] + ".zip") and (not ya or x["fecha"] > ya["fecha"]):
            r[clase] = x
    return r


def baja(clase, x, trae=None):
    """Baja un panel, comprueba que es exactamente el publicado (SHA-256) y que vale, y solo entonces lo instala."""
    b = (trae or _trae)(ACTUALIZACIONES + DESCARGAS + x["fichero"])
    if hashlib.sha256(b).hexdigest() != x["sha256"]:
        raise ValueError("El panel bajado no coincide con el publicado, y no se ha instalado")
    os.makedirs(PROPIOS, exist_ok=True); t = os.path.join(PROPIOS, "bajando-" + fichero(clase))
    with open(t, "wb") as o:
        o.write(b)
    try:
        if not ficha(t, clase):
            raise ValueError("El panel bajado no vale, y no se ha instalado")
        instala(t)
    finally:
        os.unlink(t)


def pon_al_dia(trae=None):
    """Mira y baja lo que haya más nuevo. Devuelve las clases que se han puesto al día."""
    return [(baja(clase, x, trae), clase)[1] for clase, x in novedades(trae).items()]
