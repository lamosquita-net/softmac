"""Exportar. El trabajo lo hace Gramps; aquí se decide qué NO debe salir."""
import gzip
import os
import re
from functools import lru_cache

import puente  # prepara el núcleo
from gramps.gen.config import config
from gramps.gen.lib import Attribute, Citation, Event, Family, Media, Note, Person, PersonRef, Source, SrcAttribute
from gramps.gen.proxy import LivingProxyDb, PrivateProxyDb, ReferencedBySelectionProxyDb

ADN = re.compile(r"(?<![^\W_])(adn|dna|mtdna|ydna|adnmt|haplogrup\w*|haplogroup\w*|cromosom\w*|chromosom\w*|centimorgans?)(?![^\W_])", re.I)


def de_adn(o):
    """¿Este dato habla de ADN? Mira tipos, títulos y también el texto de las notas."""
    if isinstance(o, (Attribute, SrcAttribute)):
        t = f"{o.get_type()} {o.get_value()}"
    elif isinstance(o, PersonRef):
        t = o.get_relation()
    elif isinstance(o, Note):
        t = f"{o.get_type()} {o.get()}"
    elif isinstance(o, Event):
        t = f"{o.get_type()} {o.get_description()}"
    elif isinstance(o, Source):
        t = o.get_title()
    elif isinstance(o, Citation):
        t = o.get_page()
    elif isinstance(o, Media):
        t = f"{o.get_description()} {os.path.basename(o.get_path())}"
    else:
        return False
    return bool(ADN.search(t or ""))


_SIGUE = {"Note": "note", "Event": "event", "Citation": "citation", "Media": "media"}


def _suyo(db, o):
    """Las notas, hechos, citas y fotos con ADN que cuelgan de esta ficha, estén a la profundidad que estén."""
    r = set(); vistos = set(); cola = list(o.get_referenced_handles_recursively())
    while cola:
        c, h = cola.pop()
        if c not in _SIGUE or h in vistos:
            continue
        vistos.add(h); x = getattr(db, f"get_{_SIGUE[c]}_from_handle")(h)
        if x is None:
            continue
        s = x.get_reference_handle() if c == "Citation" else None
        if de_adn(x) or s and de_adn(db.get_source_from_handle(s)):
            r.add(h)
        cola += x.get_referenced_handles_recursively()
    return r


def _dentro(o):
    """¿Hay algo de ADN escrito en la propia ficha?"""
    if isinstance(o, (list, tuple)):
        return any(_dentro(x) for x in o)
    return hasattr(o, "__dict__") and (de_adn(o) or any(_dentro(x) for x in vars(o).values() if isinstance(x, (list, tuple)) or hasattr(x, "__dict__")))


def con_adn(db):
    """De quién hay datos de ADN en el árbol: hace falta el permiso de cada uno."""
    r = set()
    for p in db.iter_people():
        if _dentro(p) or _suyo(db, p):
            r.add(p.handle)
        r.update(x.ref for x in p.get_person_ref_list() if de_adn(x))
    for f in db.iter_families():
        if _dentro(f) or _suyo(db, f):
            r.update(h for h in (f.get_father_handle(), f.get_mother_handle()) if h)
    return r


def _familia_si(f, permiso):
    hs = [h for h in (f.get_father_handle(), f.get_mother_handle()) if h]
    return bool(hs) and all(h in permiso for h in hs)


def _sin_permiso(db, permiso):
    """Lo que no puede salir porque es también de alguien que no ha dado permiso. En la duda, no sale."""
    r = set()
    for p in db.iter_people():
        if p.handle not in permiso:
            r |= _suyo(db, p)
        else:
            for x in p.get_person_ref_list():
                if x.ref not in permiso and de_adn(x):
                    r |= _suyo(db, x)
    for f in db.iter_families():
        if not _familia_si(f, permiso):
            r |= _suyo(db, f)
    for x in (*db.iter_places(), *db.iter_repositories(), *db.iter_sources()):
        r |= _suyo(db, x)
    return r


class Marcado:
    """Hace de base de datos y marca como «privado», solo en memoria, lo que no debe salir.

    «adn»: False, nada; True, todo; o los identificadores de las personas que han dado permiso.
    «listas»: si salen los parientes por ADN que no están en el árbol, que son nombres de otras personas."""

    def __init__(self, db, adn, privado, fotos, listas=False):
        self._db, self._adn, self._privado, self._fotos, self._listas = db, bool(adn), privado, fotos, listas
        self._permiso = None if isinstance(adn, bool) else frozenset(adn)
        self._no = _sin_permiso(db, self._permiso) if self._permiso else frozenset()

    def _puede(self, o):
        """¿Puede salir el ADN de esta ficha?"""
        if not self._adn or self._permiso is None:
            return self._adn
        if isinstance(o, Person):
            return o.handle in self._permiso
        if isinstance(o, Family):
            return _familia_si(o, self._permiso)
        return isinstance(o, (Note, Event, Citation, Media, Source)) and o.handle not in self._no

    def __getattr__(self, nombre):
        x = getattr(self._db, nombre)
        if nombre.startswith("get_") and nombre.endswith("_from_handle"):
            # Gramps pide lo mismo decenas de veces. Los filtros de encima hacen copias: este objeto no lo cambia nadie.
            f = lru_cache(200000)(lambda h: self._marca(x(h)))
            setattr(self, nombre, f)
            return f
        if nombre.startswith("get_") and nombre.endswith("_from_gramps_id") or nombre == "get_default_person":
            return lambda *a, **k: self._marca(x(*a, **k))
        if nombre in ("iter_people", "iter_families", "iter_events", "iter_places", "iter_sources", "iter_citations", "iter_media", "iter_repositories", "iter_notes"):
            return lambda *a, **k: (self._marca(o) for o in x(*a, **k))
        return x

    def _marca(self, o, adn=None):
        if adn is None:
            adn = self._puede(o)
        if isinstance(o, (list, tuple)):
            for x in o:
                self._marca(x, adn)
        elif hasattr(o, "__dict__"):
            if hasattr(o, "private"):
                o.private = bool((o.private and not self._privado) or (not self._sale(o, adn) and de_adn(o)) or (getattr(o, "handle", None) in self._no) or (not self._fotos and isinstance(o, Media)))
            for x in vars(o).values():
                if isinstance(x, (list, tuple)) or hasattr(x, "__dict__"):
                    self._marca(x, adn)
        return o

    def _sale(self, o, adn):
        if adn and isinstance(o, PersonRef) and self._permiso is not None:
            return o.ref in self._permiso  # es de los dos: hace falta el permiso de los dos
        return adn and (self._listas or not isinstance(o, Note) or str(o.get_type()) != puente.GENTE)


class SinPrivado(PrivateProxyDb):
    def __init__(self, db):
        PrivateProxyDb.__init__(self, db)
        self.get_person_from_handle = lru_cache(200000)(lambda h: PrivateProxyDb.get_person_from_handle(self, h))


class SinVivos(LivingProxyDb):
    """Igual que el de Gramps, pero calcula una sola vez si cada persona vive."""

    def __init__(self, db):
        self._vive = {}
        LivingProxyDb.__init__(self, db, LivingProxyDb.MODE_REPLACE_COMPLETE_NAME)

    def _LivingProxyDb__is_living(self, p):
        if p.handle not in self._vive:
            self._vive[p.handle] = LivingProxyDb._LivingProxyDb__is_living(self, p)
        return self._vive[p.handle]


def viven(db):
    """Una función que dice si de esa persona no hay que contar nada: vive o está marcada como privada."""
    d = SinVivos(db)

    def f(h):
        p = db.get_person_from_handle(h); return bool(p.get_privacy() or d._LivingProxyDb__is_living(p))
    return f


def filtrada(db, adn=False, vivos=False, privado=False, fotos=False, listas=False):
    config.set("preferences.private-given-text", "Persona viva")
    config.set("preferences.private-surname-text", "")
    d = SinPrivado(Marcado(db, adn, privado, fotos, listas))
    if not vivos:
        d = SinVivos(d)
    # Gramps escribe también las notas y fuentes sueltas: sin esto saldrían las de quien se ha quitado.
    return ReferencedBySelectionProxyDb(d, all_people=True)


def perdidas(db):
    """Lo que un GEDCOM no conserva, contado en este árbol."""
    r = []
    n = db.get_number_of_tags()
    if n:
        r.append(f"las etiquetas ({n})")
    n = sum(1 for f in db.iter_families() if f.get_attribute_list())
    if n:
        r.append(f"los datos extra de {n} familia{'s' * (n > 1)}: van en el fichero y este programa los lee, pero Gramps y otros pueden ignorarlos")
    n = sum(1 for p in db.iter_places() if p.get_placeref_list() or p.get_alternative_names())
    if n:
        r.append(f"parte del detalle de {n} lugar{'es' * (n > 1)}")
    n = db.get_number_of_media()
    if n:
        r.append(f"las fotos y documentos ({n}): el fichero no los lleva dentro")
    return r


def _escribe(ruta, fn, cuenta):
    """Escribe al lado, comprueba y solo entonces pone el fichero en su sitio."""
    base, ext = os.path.splitext(ruta); tmp = f"{base}.a-medias-{os.getpid()}{ext}"
    if fn(tmp) is False or not os.path.exists(tmp):
        raise OSError("No se ha podido escribir el fichero")
    n, esperadas = cuenta(tmp)
    if n != esperadas:
        raise ValueError(f"El fichero tiene {n} personas y deberían ser {esperadas}. Se ha quedado como «{os.path.basename(tmp)}»")
    os.replace(tmp, ruta)
    return n


def _usuario():
    return puente.User(auto_accept=True, quiet=True)


def a_gedcom(arbol, ruta, **que):
    from gramps.plugins.export.exportgedcom import GedcomWriter
    db = filtrada(arbol.db, **que); esperadas = sum(1 for _ in db.iter_person_handles())

    class Escritor(GedcomWriter):
        def _header(self, nombre):
            GedcomWriter._header(self, os.path.basename(ruta))  # sin la ruta de este Mac

    def cuenta(f):
        with open(f, encoding="utf-8-sig") as g:
            return sum(1 for l in g if l.startswith("0 @") and l.rstrip().endswith(" INDI")), esperadas
    return _escribe(ruta, lambda f: Escritor(db, _usuario()).write_gedcom_file(f), cuenta)


def a_gramps(arbol, ruta):
    """Copia completa, sin quitar nada."""
    from gramps.plugins.export import exportxml

    def cuenta(f):
        with open(f, "rb") as g:
            z = g.read(2) == b"\x1f\x8b"
        with (gzip.open if z else open)(f, "rt", encoding="utf-8") as g:
            return sum(1 for l in g if l.lstrip().startswith("<person ")), arbol.total()
    return _escribe(ruta, lambda f: exportxml.export_data(arbol.db, f, _usuario(), None), cuenta)
