"""La única puerta entre la interfaz y el núcleo de Gramps.

La interfaz no importa nada de Gramps: solo usa lo que hay aquí.
Todo se guarda en DATOS, nunca en la carpeta de Gramps.
"""
import hashlib
import json
import os
import re
import sys
import types
import unicodedata
from collections import OrderedDict
from datetime import date

AQUI = os.path.dirname(os.path.abspath(__file__))
NUCLEO = os.environ.get("GENEA_NUCLEO") or os.path.join(os.path.dirname(AQUI), "nucleo")


def _casa():
    """La carpeta de datos. La primera vez se pasa la del nombre viejo al nuevo, sin copiar ni borrar nada."""
    nueva, vieja = (os.path.expanduser("~/Library/Application Support/" + x) for x in ("Alcurnia", "Genealogia-prototipo"))
    if not os.path.exists(nueva) and os.path.isdir(vieja) and not os.path.islink(vieja):
        import subprocess
        if subprocess.run(["/usr/bin/pgrep", "-f", "Genealogia.app/Contents/MacOS/Genealogia"], capture_output=True).returncode == 0:
            return vieja  # la versión anterior está abierta: se deja para la próxima vez
        try:
            os.rename(vieja, nueva); os.symlink(nueva, vieja)  # el enlace deja que las versiones viejas sigan yendo
        except OSError:
            return nueva if os.path.isdir(nueva) else vieja
    return nueva


DATOS = os.environ.get("GENEA_DATOS") or _casa()


def _sin_internet(que, _):
    """Alcurnia no se conecta a nada. Si algo de lo que lleva dentro lo intentara, aquí se corta. No se puede quitar en marcha."""
    if que in ("socket.connect", "socket.bind", "socket.sendto", "socket.sendmsg", "socket.getaddrinfo", "socket.gethostbyname", "socket.gethostbyaddr", "socket.getnameinfo"):
        raise PermissionError("Alcurnia no se conecta a internet")


sys.addaudithook(_sin_internet)


def _preparar():
    os.makedirs(DATOS, exist_ok=True)
    os.environ["GRAMPSHOME"] = DATOS
    os.environ["XDG_CACHE_HOME"] = os.path.join(DATOS, "cache")
    os.environ["GRAMPS_RESOURCES"] = os.path.join(NUCLEO, "share")
    os.environ.setdefault("LANGUAGE", "es")
    os.environ.setdefault("LANG", "es_ES.UTF-8")
    sys.path.insert(0, NUCLEO)
    # Los exportadores piden una ventana de opciones de GTK: se sustituye por una vacía.
    paquete = types.ModuleType("gramps.gui.plug"); paquete.__path__ = []
    ventana = types.ModuleType("gramps.gui.plug.export")
    ventana.WriterOptionBox = ventana.WriterOptionBoxWithCompression = type("SinVentana", (), {})
    sys.modules["gramps.gui.plug"] = paquete
    sys.modules["gramps.gui.plug.export"] = ventana


_preparar()
import logging  # noqa: E402
logging.disable(logging.WARNING)
from gramps.gen.const import USER_DATA  # noqa: E402
assert os.path.realpath(USER_DATA).startswith(os.path.realpath(DATOS)), "El núcleo apunta fuera de la carpeta propia"
from gramps.gen.db.utils import make_database  # noqa: E402
from gramps.gen.datehandler import displayer as _fechas  # noqa: E402
_fechas.set_format(4)  # día, mes y año
from gramps.gen.lib import Attribute, EventType, NoteType  # noqa: E402
from gramps.gen.display.name import displayer as nombres  # noqa: E402
from gramps.gen.utils.file import media_path_full  # noqa: E402
from gramps.cli.user import User  # noqa: E402

HOY = date.today().year


def di_fecha(d):
    return re.sub(r"\b(Enero|Febrero|Marzo|Abril|Mayo|Junio|Julio|Agosto|Septiembre|Octubre|Noviembre|Diciembre)\b", lambda m: m.group().lower(), _fechas.display(d))


def _lee_datos_de_familia():
    """Gramps escribe los datos extra de una familia en el GEDCOM, pero no sabe volver a leerlos. Aquí sí."""
    from gramps.plugins.lib import libgedcom as L
    if getattr(L.GedcomParser, "_genea", False):
        return
    inicio = L.GedcomParser.__init__

    def init(self, *a, **k):
        inicio(self, *a, **k)

        def dato(linea, estado):
            sub = L.CurrentState(); sub.family, sub.attr, sub.level = estado.family, Attribute(), estado.level + 1
            sub.attr.set_value(linea.data); estado.family.add_attribute(sub.attr)
            self._GedcomParser__parse_level(sub, self.person_fact_parse_tbl, self._GedcomParser__ignore)
            estado.msg += sub.msg
        self.family_func[L.TOKEN_FACT] = dato
    L.GedcomParser.__init__, L.GedcomParser._genea = init, True


EJEMPLO = os.path.join(NUCLEO, "ejemplo", "example.gramps")

FAMILIA = os.path.join(AQUI, "ejemplos", "Familia Valdorre.gramps")


def llano(t):
    return "".join(c for c in unicodedata.normalize("NFD", t.lower()) if not unicodedata.combining(c))


GENTE = "Parientes por ADN"  # la nota con los que no están en el árbol
PRUEBA = "Prueba de ADN"  # el dato extra que lleva una prueba; lo lee y escribe genes.py


def es_prueba(a):
    """¿Este dato extra es una prueba de ADN con su nota? Se enseña y se cambia en «ADN», no con los demás datos."""
    return str(a.get_type()) == PRUEBA and bool(a.get_note_list())


def importados():
    """[(carpeta, nombre)] de las copias que hay en este Mac, la última primero."""
    base = os.path.join(DATOS, "arboles"); r = []
    for c in os.listdir(base) if os.path.isdir(base) else []:
        f = os.path.join(base, c, "importado")
        if os.path.exists(f):
            with open(f, encoding="utf-8") as g:
                r.append((os.path.getmtime(f), os.path.join(base, c), g.read().strip() or c))
    return [x[1:] for x in sorted(r, reverse=True)]


class Persona:
    __slots__ = ("id", "nombre", "apellido", "sexo", "nace", "muere", "foto", "familias", "padres", "muerto")


class Arbol:
    """Un árbol abierto. Lee del disco solo lo que se pide y recuerda lo último."""

    def __init__(self, carpeta, nombre=None):
        os.makedirs(carpeta, exist_ok=True)
        self.carpeta, self.nombre, self.recien = carpeta, nombre or os.path.basename(carpeta), False
        self.db = make_database("sqlite")
        self.db.load(carpeta, None)
        self._p = OrderedDict()
        self._f = OrderedDict()
        self._indice = self._sitios = self._titulos = None
        self.base = self.db.undodb.undo_count  # hasta aquí se puede deshacer

    @classmethod
    def abre(cls, ruta):
        """Copia un .gramps o un .ged a nuestra carpeta (solo la primera vez) y abre la copia."""
        if os.path.isdir(ruta):
            with open(os.path.join(ruta, "importado"), encoding="utf-8") as f:
                return cls(ruta, f.read().strip())
        ged = ruta.lower().endswith(".ged")
        if not ged and not ruta.lower().endswith(".gramps"):
            raise ValueError("Solo se abren ficheros .gramps y .ged")
        with open(ruta, "rb") as f:
            marca = hashlib.sha256(f.read()).hexdigest()[:16]
        base = carpeta = os.path.join(DATOS, "arboles", marca); n = 1
        while os.path.exists(carpeta):
            if os.path.exists(os.path.join(carpeta, "importado")):
                return cls.abre(carpeta)
            n += 1; carpeta = f"{base}-{n}"  # quedó a medias: se empieza en otra carpeta
        nombre = os.path.splitext(os.path.basename(ruta))[0]
        a = cls(carpeta, nombre)
        try:
            u = User(auto_accept=True, quiet=True)
            if ged:
                from gramps.plugins.importer import importgedcom as lector
                _lee_datos_de_familia()
            else:
                from gramps.plugins.importer import importxml as lector
            lector.importData(a.db, ruta, u)
            if not a.total():
                raise ValueError("El fichero no tiene personas o no se entiende")
        except Exception:
            a.cerrar(); raise
        if not a.db.get_default_person():
            a.pon_principal(a._mas_reciente())
        a.db.set_mediapath(os.path.dirname(os.path.abspath(ruta)))
        with open(os.path.join(carpeta, "importado"), "w", encoding="utf-8") as f:
            f.write(nombre)
        a.recien, a.base = True, a.db.undodb.undo_count
        return a

    def olvida(self):
        self._p.clear(); self._f.clear(); self._indice = self._sitios = self._titulos = None

    def nombre_de(self, h):
        p = self.persona(h)
        return f"{p.nombre} {p.apellido}".strip()

    def extras(self, h):
        """[(pareja o '', [(dato, valor, privado)])] de la persona y de sus familias"""
        lista = lambda o: [(str(a.get_type()), a.get_value(), a.get_privacy()) for a in o.get_attribute_list() if not es_prueba(a)]
        g = self.db.get_person_from_handle(h); r = [("", lista(g))]
        for f in g.get_family_handle_list():
            o = self.db.get_family_from_handle(f); par = o.get_mother_handle() if o.get_father_handle() == h else o.get_father_handle()
            r.append((self.nombre_de(par) if par else "pareja sin nombre", lista(o)))
        return [x for x in r if x[1]]

    def lugar_de(self, h):
        from gramps.gen.display.place import displayer as lugares
        o = self.db.get_place_from_handle(h) if h else None
        return lugares.display(self.db, o) if o else ""

    def lugares(self):
        """{nombre sin acentos: lugar}, para reutilizar los que ya hay"""
        if self._sitios is None:
            self._sitios, self.nombres_lugar = {}, []
            for h in self.db.get_place_handles():
                n = self.lugar_de(h)
                if n and llano(n) not in self._sitios:
                    self._sitios[llano(n)] = h; self.nombres_lugar.append(n)
        return self._sitios

    def fuentes(self):
        """{título sin acentos: fuente}, para reutilizar las que ya hay"""
        if self._titulos is None:
            self._titulos, self.nombres_fuente = {}, []
            for s in self.db.iter_sources():
                n = " ".join(s.get_title().split())
                if n and llano(n) not in self._titulos:
                    self._titulos[llano(n)] = s.handle; self.nombres_fuente.append(n)
        return self._titulos

    def detalle_fuente(self, h):
        """Autor y publicación, si se saben"""
        s = self.db.get_source_from_handle(h)
        return " · ".join(x.strip() for x in (s.get_author(), s.get_publication_info()) if x.strip())

    def apuntes(self, o, veces=False):
        """Las notas y las fuentes de una persona, un nombre, una familia o un hecho. «veces»: en cuántos sitios más están."""
        db = self.db; otras = lambda h: sum(1 for _ in db.find_backlink_handles(h)) - 1 if veces else 0; r = dict(notas=[], fuentes=[])
        for h in o.get_note_list():
            n = db.get_note_from_handle(h); r["notas"].append(dict(id=h, texto=n.get(), privado=bool(n.get_privacy()), veces=otras(h)))
        for h in o.get_citation_list():
            c = db.get_citation_from_handle(h); s = c.get_reference_handle(); f = c.get_date_object()
            detalle = " · ".join(x for x in (self.detalle_fuente(s) if s else "", "" if f.is_empty() else di_fecha(f)) if x)
            ns = [db.get_note_from_handle(x) for x in c.get_note_list()]; d = next((n for n in ns if n.get_type() == NoteType.SOURCE_TEXT), None); docs = []
            for m in c.get_media_list():  # la partida escaneada, el PDF…
                o = db.get_media_from_handle(m.ref); docs.append(dict(id=m.ref, ruta=media_path_full(db, o.get_path()), titulo=o.get_description()))
            r["fuentes"].append(dict(id=h, titulo=" ".join(db.get_source_from_handle(s).get_title().split()) if s else "", pagina=c.get_page(), fiable=c.get_confidence_level(), privado=bool(c.get_privacy()), detalle=detalle, dice=d.get() if d else "", docs=docs, textos=[n.get() for n in ns if n is not d], veces=otras(h)))
        return r

    def apuntes_de(self, h):
        """[(título, apuntes)]: los de la persona, los de su nombre y los de sus familias, solo si hay"""
        g = self.db.get_person_from_handle(h); r = [("Notas y fuentes", g), ("Notas y fuentes del nombre", g.get_primary_name())]
        for f in g.get_family_handle_list():
            o = self.db.get_family_from_handle(f); par = o.get_mother_handle() if o.get_father_handle() == h else o.get_father_handle()
            r.append((f"Notas y fuentes de la familia con {self.nombre_de(par) if par else 'pareja sin nombre'}", o))
        return [(t, a) for t, a in ((t, self.apuntes(o)) for t, o in r) if a["notas"] or a["fuentes"]]

    def deshacer(self):
        return self._mueve(self.db.undodb.undo_count > self.base and self.db.undo)

    def rehacer(self):
        return self._mueve(self.db.undodb.redo_count > 0 and self.db.redo)

    def _mueve(self, fn):
        if not fn:
            return False
        fn(); self.olvida()
        return True

    def cerrar(self):
        self.db.close()

    def total(self):
        return self.db.get_number_of_people()

    def _anio(self, ref):
        if not ref:
            return None
        e = self.db.get_event_from_handle(ref.ref)
        return e.get_date_object().get_year() or None

    def persona(self, h):
        p = self._p.get(h)
        if p:
            self._p.move_to_end(h)
            return p
        g = self.db.get_person_from_handle(h)
        n = g.get_primary_name()
        p = Persona()
        p.id, p.nombre, p.apellido, p.sexo = h, n.get_first_name(), n.get_surname(), g.get_gender()
        p.nace, p.muere = self._anio(g.get_birth_ref()), self._anio(g.get_death_ref())
        p.familias, p.padres = list(g.get_family_handle_list()), g.get_main_parents_family_handle()
        p.muerto = bool(g.get_death_ref() or (p.nace and p.nace < HOY - 110)) or any(int(self.db.get_event_from_handle(x.ref).get_type()) in (EventType.BURIAL, EventType.CREMATION) for x in g.get_event_ref_list())
        p.foto = None
        for m in g.get_media_list():
            o = self.db.get_object_from_handle(m.ref) if hasattr(self.db, "get_object_from_handle") else self.db.get_media_from_handle(m.ref)
            if o and (o.get_mime_type() or "").startswith("image"):
                p.foto = (media_path_full(self.db, o.get_path()), m.get_rectangle())
                break
        self._p[h] = p
        if len(self._p) > 20000:
            self._p.popitem(last=False)
        return p

    def familia(self, h):
        """(padre, madre, [hijos])"""
        f = self._f.get(h)
        if f is None:
            g = self.db.get_family_from_handle(h)
            f = (g.get_father_handle(), g.get_mother_handle(), [r.ref for r in g.get_child_ref_list()])
            self._f[h] = f
            if len(self._f) > 20000:
                self._f.popitem(last=False)
        return f

    def padres(self, h):
        f = self.persona(h).padres
        return self.familia(f)[:2] if f else (None, None)

    def hermanos(self, h):
        f = self.persona(h).padres
        return [x for x in self.familia(f)[2] if x != h] if f else []

    def medios(self, h):
        """Medios hermanos: hijos de su padre o de su madre con otra persona."""
        suyos = {h, *self.hermanos(h)}; origen = self.persona(h).padres
        return list(dict.fromkeys(x for p in self.padres(h) if p for f in self.persona(p).familias if f != origen for x in self.familia(f)[2] if x not in suyos))

    def uniones(self, h):
        """[(pareja o None, [hijos])]"""
        r = []
        for f in self.persona(h).familias:
            a, b, hijos = self.familia(f)
            r.append((b if a == h else a, hijos))
        return r

    def buscar(self, texto, cuantos=60):
        """[(id, nombre completo)] sin distinguir acentos ni mayúsculas; mira los dos apellidos."""
        if self._indice is None:
            self.db.dbapi.execute("SELECT handle, json_extract(json_data, '$.primary_name.first_name'), json_extract(json_data, '$.primary_name.surname_list') FROM person")
            self._indice = []
            for h, n, s in self.db.dbapi.fetchall():
                ap = " ".join(t for x in json.loads(s or "[]") for t in (x["prefix"], x["surname"], x["connector"]) if t)
                todo = f"{n or ''} {ap}".strip(); self._indice.append((h, todo, " " + llano(todo), llano(ap)))
            self._indice.sort(key=lambda t: (t[3], t[2]))
        trozos = llano(texto).split()
        if not trozos:
            return []
        si = [t for t in self._indice if all(x in t[2] for x in trozos)]
        si.sort(key=lambda t: not all(" " + x in t[2] for x in trozos))  # primero, palabras que empiezan así
        return [t[:2] for t in si[:cuantos]]

    def principal(self):
        p = self.db.get_default_person()
        if p:
            return p.handle
        self.db.dbapi.execute("SELECT handle FROM person ORDER BY gramps_id LIMIT 1")
        r = self.db.dbapi.fetchone()
        return r[0] if r else None

    def _mas_reciente(self):
        """Quien tiene más generaciones de antepasados: buen punto de partida si el fichero no dice quién es."""
        self.db.dbapi.execute("SELECT handle FROM person ORDER BY gramps_id")
        todos = [x[0] for x in self.db.dbapi.fetchall()]; hondo = {}
        for h in todos:
            pila = [h]; dentro = set()
            while pila:
                x = pila[-1]
                if x in hondo:
                    pila.pop(); continue
                ps = [p for p in self.padres(x) if p]
                faltan = [p for p in ps if p not in hondo and p not in dentro]  # «dentro» evita vueltas sin fin
                dentro.add(x)
                if faltan:
                    pila += faltan
                else:
                    hondo[x] = 1 + max((hondo.get(p, 0) for p in ps), default=0); pila.pop()
        return max(todos, key=lambda h: hondo[h])

    def pon_principal(self, h):
        """Se guarda en nuestra copia, no en el fichero original."""
        self.db.set_default_person_handle(h)

    def hechos(self, h):
        """[(año, fecha, qué, detalle, lugar, apuntes)]"""
        from gramps.gen.display.place import displayer as lugares
        g = self.db.get_person_from_handle(h)
        refs = [r.ref for r in g.get_event_ref_list()]
        for f in g.get_family_handle_list():
            refs += [r.ref for r in self.db.get_family_from_handle(f).get_event_ref_list()]
        r = []
        for x in dict.fromkeys(refs):
            e = self.db.get_event_from_handle(x)
            r.append((e.get_date_object().get_year() or 9999, di_fecha(e.get_date_object()), str(e.get_type()), e.get_description(), lugares.display_event(self.db, e), self.apuntes(e)))
        return sorted(r, key=lambda t: t[0])
