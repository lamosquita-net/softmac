"""Leer y guardar lo que se edita de una persona. Solo cambia lo que ha cambiado."""
import copy as copias
import mimetypes
import os
import re
import time

import puente
from puente import llano
from gramps.gen.datehandler import parser as _lee
from gramps.gen.db import DbTxn
from gramps.gen.lib import Attribute, AttributeType, ChildRef, Citation, Date, Event, EventRef, EventType, Family, FamilyRelType, Media, MediaRef, NameOriginType, Note, NoteType, Person, Place, PlaceName, RepoRef, Repository, RepositoryType, Source, StyledText, Surname
from gramps.gen.utils.file import create_checksum

_MES = "enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|setiembre|octubre|noviembre|diciembre"


def fecha(texto):
    """Texto a fecha, con las formas normales en español. Lo que no se entiende se guarda como texto."""
    t = " ".join(texto.split())
    t = re.sub(rf"\b(\d{{1,2}}) de (?=(?:{_MES})\b)", r"\1 ", t, flags=re.I)
    t = re.sub(rf"\b({_MES}),? del? (?=\d{{3,4}}\b)", r"\1 ", t, flags=re.I)
    t = re.sub(r"\bsetiembre\b", "septiembre", t, flags=re.I)
    t = re.sub(r"^(?:h\.|ha\.|ca?\.|sobre|alrededor de|aprox\.?)\s*(?=\d)", "hacia ", t, flags=re.I)
    t = re.sub(r"\b(\d{1,2})[-.](\d{1,2})[-.](\d{4})\b", r"\1/\2/\3", t)
    return _lee.parse(t) if t else Date()


def entiende(texto):
    """(¿se entiende?, cómo se ha entendido)"""
    if not texto.strip():
        return True, ""
    d = fecha(texto)
    return d.get_modifier() != Date.MOD_TEXTONLY and d.is_valid(), puente.di_fecha(d)


def tipos_de_hecho(arbol):
    r = {str(EventType(i)) for i in EventType._I2SMAP if i > 0} - {str(EventType(EventType.BIRTH)), str(EventType(EventType.DEATH))}
    return sorted(r | set(arbol.db.get_event_types()), key=llano)


def tipos_de_dato(arbol):
    r = {str(AttributeType(i)) for i in AttributeType._I2SMAP if i > 0}
    return sorted(r | set(arbol.db.get_person_attribute_types()) | set(arbol.db.get_family_attribute_types()), key=llano)


def _apellido(s):
    return " ".join(x for x in (s.get_prefix(), s.get_surname()) if x)


def _extras(o, de):
    return [dict(de=de, i=i, tipo=str(a.get_type()), valor=a.get_value(), privado=bool(a.get_privacy())) for i, a in enumerate(o.get_attribute_list()) if not puente.es_prueba(a)]


def datos(arbol, h):
    db = arbol.db; g = db.get_person_from_handle(h); n = g.get_primary_name(); ap = n.get_surname_list()
    r = dict(nombre=n.get_first_name(), ap1=_apellido(ap[0]) if ap else "", ap2=_apellido(ap[1]) if len(ap) > 1 else "", sexo=g.get_gender(), hechos=[], extras=_extras(g, h), familias=[], apuntes={"persona": arbol.apuntes(g, True), "nombre": arbol.apuntes(n, True)})

    def hecho(eh, clase, con=""):
        e = db.get_event_from_handle(eh)
        return dict(id=eh, clase=clase, tipo=str(e.get_type()), fecha=puente.di_fecha(e.get_date_object()), lugar=arbol.lugar_de(e.get_place_handle()), detalle=e.get_description(), con=con, **arbol.apuntes(e, True))
    nace, muere = g.get_birth_ref(), g.get_death_ref()
    for ref, clase in ((nace, "nace"), (muere, "muere")):
        if ref:
            r["hechos"].append(hecho(ref.ref, clase))
    ya = {x.ref for x in (nace, muere) if x}
    r["hechos"] += [hecho(x.ref, "") for x in g.get_event_ref_list() if x.ref not in ya]
    for f in g.get_family_handle_list():
        o = db.get_family_from_handle(f); par = o.get_mother_handle() if o.get_father_handle() == h else o.get_father_handle()
        con = arbol.nombre_de(par) if par else "pareja sin nombre"
        r["familias"].append((f, con)); r["apuntes"][f] = arbol.apuntes(o, True); r["extras"] += _extras(o, f); r["hechos"] += [hecho(x.ref, "", con) for x in o.get_event_ref_list()]
    return r


def _pon_lugar(arbol, e, texto, t):
    texto = texto.strip()
    if not texto:
        e.set_place_handle(""); return
    lugar = arbol.lugares().get(llano(texto))
    if not lugar:
        p = Place(); n = PlaceName(); n.set_value(texto); p.set_name(n); p.set_title(texto); lugar = arbol.db.add_place(p, t); arbol.lugares()[llano(texto)] = lugar
    e.set_place_handle(lugar)


def _pon_apellido(lista, i, texto):
    texto = " ".join(texto.split())
    if i < len(lista):
        s = lista[i]; pre = s.get_prefix()
        if pre and texto.startswith(pre + " "):
            s.set_surname(texto[len(pre) + 1:])
        else:
            s.set_prefix(""); s.set_surname(texto)
        if i and not texto:
            del lista[i]
    elif texto:
        s = Surname(); s.set_surname(texto); s.set_primary(not lista); s.set_origintype(NameOriginType.MATRILINEAL if i else NameOriginType.PATRILINEAL); lista.append(s)


def _texto(n, nuevo):
    """Cambia el texto de una nota y conserva las negritas y enlaces de lo que no se ha tocado."""
    viejo = n.get(); a, b = len(viejo), len(nuevo); i = next((k for k, (x, y) in enumerate(zip(viejo, nuevo)) if x != y), min(a, b))
    f = next((k for k in range(min(a, b) - i) if viejo[a - 1 - k] != nuevo[b - 1 - k]), min(a, b) - i)
    ini, fin = (lambda p: p if p <= i else p + b - a if p >= a - f else i), (lambda p: p if p <= i else p + b - a if p >= a - f else b - f); marcas = []
    for m in n.get_styledtext().get_tags():
        m.ranges = [(ini(x), fin(y)) for x, y in m.ranges if ini(x) < fin(y)]
        if m.ranges:
            marcas.append(m)
    n.set_styledtext(StyledText(nuevo, marcas))


def _propio(db, clase, h):
    """(objeto, ¿es nuevo?): si también se usa en otro sitio se hace una copia, para no cambiar lo de allí."""
    o = getattr(db, f"get_{clase}_from_handle")(h)
    if sum(1 for _ in db.find_backlink_handles(h)) < 2:
        return o, False
    o = copias.deepcopy(o); o.set_handle(None); o.set_gramps_id(None)
    return o, True


def _fuente(arbol, c, titulo, t):
    """La fuente de una cita. Si ya hay una con ese título, es esa; si la de antes solo se usaba aquí, se le cambia el título."""
    db = arbol.db; titulo = " ".join(titulo.split()) or "Fuente sin título"; ya = arbol.fuentes().get(llano(titulo)); h = c.get_reference_handle()
    if h and ya in (None, h) and all(x == c.get_handle() for _, x in db.find_backlink_handles(h)):
        s = db.get_source_from_handle(h); s.set_title(titulo); db.commit_source(s, t); ya = h
    elif not ya:
        s = Source(); s.set_title(titulo); ya = db.add_source(s, t)
    ts = arbol.fuentes()
    for k in [k for k, x in ts.items() if x == ya]:
        del ts[k]
    ts[llano(titulo)] = ya; c.set_reference_handle(ya)


def _dice(db, c, texto, ajena, t):
    """Lo que dice el documento, copiado: una nota «texto de la fuente» en la cita, que es donde lo ponen Gramps y GEDCOM."""
    texto = texto.strip(); h = next((x for x in c.get_note_list() if db.get_note_from_handle(x).get_type() == NoteType.SOURCE_TEXT), None)
    if not h:
        if texto:
            n = Note(); n.set_type(NoteType.SOURCE_TEXT); n.set(texto); c.add_note(db.add_note(n, t))
        return []
    if not texto:
        c.remove_note(h)
        return [("Note", h)]
    n = db.get_note_from_handle(h)
    if ajena or sum(1 for _ in db.find_backlink_handles(h)) > 1:  # también está en otra cita: aquí va una copia
        n = copias.deepcopy(n); n.set_handle(None); n.set_gramps_id(None); _texto(n, texto); lista = c.get_note_list(); lista[lista.index(h)] = db.add_note(n, t); c.set_note_list(lista)
    else:
        _texto(n, texto); db.commit_note(n, t)
    return []


def _docs(arbol, c, nuevo, t):
    """Los documentos de una cita. Los ficheros no se tocan: solo se apunta dónde están. El mismo fichero no se repite en el árbol."""
    db = arbol.db; son = {m.ref: m for m in c.get_media_list()}; ya = None; lista = []
    for x in nuevo:
        if x["id"] in son:
            lista.append(son[x["id"]]); continue
        if ya is None:
            ya = {puente.media_path_full(db, o.get_path()): o.handle for o in db.iter_media()}
        r = x["ruta"]; ref = MediaRef()
        if r not in ya:
            o = Media(); o.set_path(r); o.set_mime_type(tipo_de_fichero(r)); o.set_checksum(create_checksum(r)); o.set_description(x["titulo"] or os.path.splitext(os.path.basename(r))[0]); ya[r] = db.add_media(o, t)
        ref.ref = ya[r]; lista.append(ref)
    c.set_media_list(lista); quedan = {m.ref for m in lista}
    return [("Media", h) for h in son if h not in quedan]


def _apuntes(arbol, o, viejo, nuevo, tipo, t):
    """Pasa las notas y fuentes a «o», que se guarda después. Devuelve lo que se ha soltado, para recogerlo entonces."""
    db = arbol.db; suelto = []
    for clase, k in (("note", "notas"), ("citation", "fuentes")):
        v, w = viejo.get(k, []), nuevo.get(k, [])
        if v == w:
            continue
        antes = {x["id"]: x for x in v}; lista = []
        for x in w:
            a = antes.get(x["id"])
            if a == x:
                lista.append(x["id"]); continue
            y, nueva = _propio(db, clase, x["id"]) if a else (Note() if k == "notas" else Citation(), True)
            y.set_privacy(x["privado"])
            if k == "notas":
                if not a:
                    y.set_type(tipo)
                if not a or x["texto"] != a["texto"]:
                    _texto(y, x["texto"])
            else:
                if not a or x["pagina"] != a["pagina"]:
                    y.set_page(x["pagina"].strip())
                y.set_confidence_level(x["fiable"])
                if not a or x["titulo"] != a["titulo"]:
                    _fuente(arbol, y, x["titulo"], t)
                if x.get("dice", "") != (a.get("dice", "") if a else ""):
                    suelto += _dice(db, y, x["dice"], bool(a) and nueva, t)
                if x.get("docs", []) != (a.get("docs", []) if a else []):
                    suelto += _docs(arbol, y, x["docs"], t)
            lista.append(getattr(db, "add_" + clase)(y, t) if nueva else y.get_handle()); nueva or getattr(db, "commit_" + clase)(y, t)
        suelto += [(clase, h) for h in antes if h not in lista]; getattr(o, f"set_{clase}_list")(lista)
    return suelto


def guarda(arbol, h, viejo, nuevo):
    """Todo en un solo paso, para que un «Deshacer» lo quite entero. Devuelve si había algo que guardar."""
    if viejo == nuevo:
        return False
    copia(arbol)
    with DbTxn(f"Editar a {arbol.nombre_de(h)}", arbol.db) as t:
        _aplica(arbol, arbol.db.get_person_from_handle(h), h, viejo, nuevo, t)
    arbol.olvida()
    return True


def _evento(arbol, e, x, a, t):
    """Pasa al hecho lo que haya cambiado respecto a «a»."""
    if x["fecha"] != (a["fecha"] if a else ""):
        e.set_date_object(fecha(x["fecha"]))
    if x["lugar"] != (a["lugar"] if a else ""):
        _pon_lugar(arbol, e, x["lugar"], t)
    if x["detalle"] != (a["detalle"] if a else ""):
        e.set_description(x["detalle"].strip())
    return _apuntes(arbol, e, a or {}, x, NoteType.EVENT, t)


def _aplica(arbol, g, h, viejo, nuevo, t):
    db = arbol.db; suelto = []
    n = g.get_primary_name()
    if nuevo["nombre"] != viejo["nombre"]:
        n.set_first_name(" ".join(nuevo["nombre"].split()))
    ap = n.get_surname_list()
    if nuevo["ap2"] != viejo["ap2"]:
        if not ap:
            _pon_apellido(ap, 0, nuevo["ap1"] or " ")
        _pon_apellido(ap, 1, nuevo["ap2"])
    if nuevo["ap1"] != viejo["ap1"]:
        _pon_apellido(ap, 0, nuevo["ap1"])
    n.set_surname_list(ap)
    if nuevo["sexo"] != viejo["sexo"]:
        g.set_gender(nuevo["sexo"])
    antes = {x["id"]: x for x in viejo["hechos"]}
    for x in nuevo["hechos"]:
        a = antes.pop(x["id"], None)
        if a == x:
            continue
        e = db.get_event_from_handle(x["id"]) if a else Event()
        if not a:
            e.set_type({"nace": EventType.BIRTH, "muere": EventType.DEATH}.get(x["clase"], x["tipo"]))
        elif x["tipo"] != a["tipo"]:
            e.set_type(x["tipo"])
        suelto += _evento(arbol, e, x, a, t)
        if a:
            db.commit_event(e, t)
        else:
            ref = EventRef(); ref.ref = db.add_event(e, t)
            {"nace": g.set_birth_ref, "muere": g.set_death_ref}.get(x["clase"], g.add_event_ref)(ref)
    for eh, a in antes.items():
        if not a["con"]:  # lo de la familia no se quita desde aquí
            g.remove_handle_references("Event", [eh]); suelto.append(("Event", eh))
    va, na = viejo.get("apuntes", {}), nuevo.get("apuntes", {})
    suelto += _apuntes(arbol, g, va.get("persona", {}), na.get("persona", {}), NoteType.PERSON, t) + _apuntes(arbol, n, va.get("nombre", {}), na.get("nombre", {}), NoteType.PERSONNAME, t)
    for de in dict.fromkeys([h] + [f for f, _ in viejo["familias"]]):
        v, w = ([x for x in d["extras"] if x["de"] == de] for d in (viejo, nuevo))
        if v == w and (de == h or va.get(de) == na.get(de)):
            continue
        o = g if de == h else db.get_family_from_handle(de); son = o.get_attribute_list(); lista = []; eran = {x["i"]: x for x in v}
        for x in w:
            y = son[x["i"]] if x["i"] is not None else Attribute(); a = eran.get(x["i"])
            if not a or x["tipo"] != a["tipo"]:
                y.set_type(x["tipo"])
            y.set_value(x["valor"]); y.set_privacy(x["privado"]); lista.append(y)
        o.set_attribute_list(lista + [y for y in son if puente.es_prueba(y)])
        if de != h:
            suelto += _apuntes(arbol, o, va.get(de, {}), na.get(de, {}), NoteType.FAMILY, t); db.commit_family(o, t)
    db.commit_person(g, t); _recoge(db, suelto, t)


def vacia():
    return dict(nombre="", ap1="", ap2="", sexo=Person.UNKNOWN, hechos=[], extras=[], familias=[], apuntes={k: dict(notas=[], fuentes=[]) for k in ("persona", "nombre")})


PARENTESCOS = [("padre", "Padre"), ("madre", "Madre"), ("hermano", "Hermano"), ("hermana", "Hermana"), ("pareja", "Pareja o cónyuge"), ("hijo", "Hijo"), ("hija", "Hija")]


def opciones(arbol, h, rel):
    """[((familia o None, con quién se crea), texto)] para ese parentesco. Vacío: no se puede."""
    p = arbol.persona(h); nom = lambda x: arbol.nombre_de(x) or "sin nombre"; origen = p.padres
    if rel in ("padre", "madre"):
        return [((origen, None), "")] if not origen or not arbol.familia(origen)[rel == "madre"] else []
    otro = lambda f, x: next((y for y in arbol.familia(f)[:2] if y and y != x), None)
    if rel in ("hermano", "hermana"):
        if not origen:
            return [((None, None), "De los mismos padres, aún sin indicar")]
        ps = [x for x in arbol.familia(origen)[:2] if x]
        r = [((origen, None), "De los mismos padres" + (f": {' y '.join(map(nom, ps))}" if ps else ", aún sin indicar"))]
        for x in ps:
            r += [((f, None), f"Medio hermano: de {nom(x)} y {nom(otro(f, x)) if otro(f, x) else 'otra persona sin indicar'}") for f in arbol.persona(x).familias if f != origen]
            r.append(((None, x), f"Medio hermano: de {nom(x)} y otra persona nueva"))
        return r
    if rel == "pareja":
        r = [((f, None), "Es el otro padre o madre de " + ", ".join(arbol.persona(x).nombre or "?" for x in arbol.familia(f)[2]) if arbol.familia(f)[2] else "Completa la unión que está sin nombre") for f in p.familias if not otro(f, h)]
        return r + [((None, h), "Nueva unión (segundas nupcias u otra pareja)" if p.familias else "Nueva unión")]
    r = [((f, None), f"Con {nom(otro(f, h))}" if otro(f, h) else "Con una persona sin indicar") for f in p.familias]
    return r + [((None, h), "Con otra persona, sin indicar" if r else "Sin indicar el otro padre o madre")]


def propuesta(arbol, h, rel, opcion):
    """(primer apellido, segundo apellido, sexo) que se propone; siempre se puede cambiar."""
    def aps(x):
        l = arbol.db.get_person_from_handle(x).get_primary_name().get_surname_list() if x else []
        return [_apellido(y).strip() for y in l[:2]] + [""] * (2 - len(l[:2]))
    suyo = aps(h); sexo = arbol.persona(h).sexo
    if rel == "padre":
        return suyo[0], "", Person.MALE
    if rel == "madre":
        return suyo[1], "", Person.FEMALE
    if rel == "pareja":
        return "", "", {Person.MALE: Person.FEMALE, Person.FEMALE: Person.MALE}.get(sexo, Person.UNKNOWN)
    f, con = opcion; s = Person.MALE if rel in ("hermano", "hijo") else Person.FEMALE
    if rel in ("hermano", "hermana") and f == arbol.persona(h).padres:
        return suyo[0], suyo[1], s
    a, b = arbol.familia(f)[:2] if f else ((None, con) if con and arbol.persona(con).sexo == Person.FEMALE else (con, None))
    return aps(a)[0], aps(b)[0], s


def _hijo(arbol, f, quien, anio=0):
    """Pone a «quien» de hijo en la familia, en su sitio por año de nacimiento."""
    c = ChildRef(); c.ref = quien.get_handle(); l = f.get_child_ref_list(); i = len(l)
    if anio:
        i = next((k for k, x in enumerate(l) if (arbol.persona(x.ref).nace or 0) > anio), i)
    l.insert(i, c); f.set_child_ref_list(l); quien.add_parent_family_handle(f.get_handle())


def _adulto(f, quien, sitio):
    """sitio: 0 el del padre, 1 el de la madre; si está ocupado, el otro."""
    if f.get_mother_handle() if sitio else f.get_father_handle():
        sitio = not sitio
    (f.set_mother_handle if sitio else f.set_father_handle)(quien.get_handle()); quien.add_family_handle(f.get_handle())


def _union(arbol, f, union, t):
    tipo, boda = union or (None, None)
    if tipo is not None:
        f.set_relationship(FamilyRelType(tipo))
    if boda:
        e = Event(); e.set_type(EventType.MARRIAGE); _evento(arbol, e, boda, None, t); ref = EventRef(); ref.ref = arbol.db.add_event(e, t); f.add_event_ref(ref)


def alta(arbol, h, rel, opcion, nuevo, union=None):
    """Crea a la persona y la une a «h». union: (tipo, hecho de la boda). Todo en un solo paso. Devuelve quién es."""
    if opcion not in [o for o, _ in opciones(arbol, h, rel)]:
        raise ValueError("Ese parentesco ya está ocupado")
    copia(arbol); db = arbol.db; fh, con = opcion
    with DbTxn(f"Añadir a {nuevo['nombre']} {nuevo['ap1']}".strip(), db) as t:
        g = Person(); g.set_gender(nuevo["sexo"]); n = db.add_person(g, t)
        f = db.get_family_from_handle(fh) if fh else Family()
        if not fh:
            db.add_family(f, t)
        nace = next((fecha(x["fecha"]).get_year() for x in nuevo["hechos"] if x["clase"] == "nace"), 0)
        if con:  # la persona que ya estaba, en la familia que se estrena
            p = db.get_person_from_handle(con); s = p.get_gender()
            _adulto(f, p, s == Person.FEMALE or (s not in (Person.MALE, Person.FEMALE) and rel == "pareja" and nuevo["sexo"] == Person.MALE)); db.commit_person(p, t)
        if not fh and not con:  # «h» no tenía padres apuntados
            p = db.get_person_from_handle(h); _hijo(arbol, f, p); db.commit_person(p, t)
        if rel in ("padre", "madre"):
            _adulto(f, g, rel == "madre")
        elif rel == "pareja":
            _adulto(f, g, nuevo["sexo"] == Person.FEMALE); _union(arbol, f, union, t)
        else:
            _hijo(arbol, f, g, nace)
        db.commit_family(f, t)
        _aplica(arbol, g, "", dict(vacia(), sexo=nuevo["sexo"]), nuevo, t)
    arbol.olvida()
    return n


def opciones_con(arbol, h, rel, x):
    """Como «opciones», pero para unir a «x», que ya está en el árbol."""
    if rel in ("padre", "madre") and not arbol.persona(h).padres:
        return opciones(arbol, x, "hijo")
    suyos = arbol.persona(x).padres; nom = lambda f: " y ".join(arbol.nombre_de(p) for p in arbol.familia(f)[:2] if p) or "sin indicar"
    if rel in ("hijo", "hija") and suyos:
        return [((suyos, None), f"Completa a sus padres (ya figura: {nom(suyos)})")]
    if rel in ("hermano", "hermana") and suyos and not arbol.persona(h).padres:
        return [((suyos, None), f"De los padres de {arbol.nombre_de(x)}: {nom(suyos)}")]
    return opciones(arbol, h, rel)


def _plan(arbol, h, rel, opcion, x):
    """(familia o None, [adultos que entran], [hijos que entran]). Si no puede ser, ValueError con el motivo."""
    if x == h:
        raise ValueError("Es la misma persona")
    if opcion not in [o for o, _ in opciones_con(arbol, h, rel, x)]:
        raise ValueError("Ese parentesco ya está ocupado")
    p, q = arbol.persona(h), arbol.persona(x); fh, con = opcion; adultos, hijos = [con] if con else [], []
    mal = {"padre": (Person.FEMALE, "mujer"), "madre": (Person.MALE, "hombre"), "hijo": (Person.FEMALE, "mujer"), "hija": (Person.MALE, "hombre"), "hermano": (Person.FEMALE, "mujer"), "hermana": (Person.MALE, "hombre")}.get(rel)
    if mal and q.sexo == mal[0]:
        raise ValueError(f"{arbol.nombre_de(x)} figura como {mal[1]}")
    if rel in ("padre", "madre"):
        if p.padres:
            adultos = [x]
        else:
            hijos = [h]
    elif rel in ("hijo", "hija"):
        if q.padres:
            adultos = [h]
        else:
            hijos = [x]
    elif rel == "pareja":
        adultos.append(x)
    else:
        hijos = [h] if q.padres and not p.padres else [x] if p.padres else [h, x]
    ya = arbol.familia(fh) if fh else (None, None, []); todos = [a for a in ya[:2] if a] + adultos
    if len(todos) > 2:
        raise ValueError(f"{arbol.nombre_de(hijos[0] if hijos else ya[2][0] if ya[2] else x)} ya tiene padre y madre apuntados")
    for c in hijos:
        if arbol.persona(c).padres:
            raise ValueError(f"{arbol.nombre_de(c)} ya tiene padres o hermanos apuntados")
    if len(set(todos)) < len(todos):
        raise ValueError("Ya están unidos así")
    if len(todos) == 2 and adultos and any(set(todos) == set(arbol.familia(f)[:2]) for f in arbol.persona(todos[0]).familias if f != fh):
        raise ValueError(f"{arbol.nombre_de(todos[0])} y {arbol.nombre_de(todos[1])} ya figuran como pareja en otra unión")
    for a in todos:  # nadie puede ser antepasado de sí mismo
        arriba = _antepasados(arbol, a)
        for c in hijos + (ya[2] if adultos else []):
            if c in arriba:
                raise ValueError(f"No puede ser: {arbol.nombre_de(a)} " + ("sería su propio antepasado" if a == c else f"desciende de {arbol.nombre_de(c)}"))
    return fh, adultos, hijos


def _antepasados(arbol, h):
    """Él mismo y todos los de arriba, también por familias secundarias."""
    vistos, cola = set(), [h]
    while cola:
        x = cola.pop()
        if x not in vistos:
            vistos.add(x); cola += [p for f in arbol.db.get_person_from_handle(x).get_parent_family_handle_list() for p in arbol.familia(f)[:2] if p]
    return vistos


def impide(arbol, h, rel, opcion, x):
    """Por qué no se puede unir, o vacío si se puede."""
    try:
        _plan(arbol, h, rel, opcion, x)
    except ValueError as e:
        return str(e)
    return ""


def une(arbol, h, rel, opcion, x, union=None):
    """Une a dos personas que ya están en el árbol. No cambia sus fichas. Un solo paso."""
    fh, adultos, hijos = _plan(arbol, h, rel, opcion, x); copia(arbol); db = arbol.db
    with DbTxn(f"Unir a {arbol.nombre_de(x)}", db) as t:
        f = db.get_family_from_handle(fh) if fh else Family()
        if not fh:
            db.add_family(f, t)
        gente = [db.get_person_from_handle(a) for a in adultos]
        for g in sorted(gente, key=lambda g: g.get_gender() not in (Person.MALE, Person.FEMALE)):  # quien no tiene sexo indicado, al hueco que quede
            _adulto(f, g, g.get_gender() == Person.FEMALE or (g.get_gender() != Person.MALE and rel == "madre")); db.commit_person(g, t)
        for c in hijos:
            g = db.get_person_from_handle(c); _hijo(arbol, f, g, arbol.persona(c).nace or 0); db.commit_person(g, t)
        if rel == "pareja":
            _union(arbol, f, union, t)
        db.commit_family(f, t)
    arbol.olvida()
    return x


def _lista(l):
    return l[0] if len(l) == 1 else ", ".join(l[:-1]) + " y " + l[-1]


def separaciones(arbol, h):
    """[(clave, texto, qué pasa)]: lo que se puede separar de esta persona sin borrar a nadie."""
    nom = lambda x: arbol.nombre_de(x) or "alguien sin nombre"; p = arbol.persona(h); r = []
    for f in p.familias:
        a, b, hs = arbol.familia(f); otro = b if a == h else a; hijos = _lista([arbol.persona(x).nombre or "?" for x in hs]) if hs else ""
        if otro and hs:
            for sale, queda in ((otro, h), (h, otro)):
                r.append((("fuera", f, sale), f"Su unión con {nom(otro)}; los hijos se quedan con {nom(queda)}", f"Los dos siguen en el árbol. {nom(sale)} deja de figurar como padre o madre de {hijos}. La boda y los datos de esa familia se quedan con {nom(queda)}."))
        elif otro:
            r.append((("deshacer", f, None), f"Su unión con {nom(otro)}", "Los dos siguen en el árbol. Se borran la boda y los datos de esa unión."))
        r += [(("hijo", f, c), f"Su {'hija' if arbol.persona(c).sexo == Person.FEMALE else 'hijo'} {nom(c)}", f"{nom(c)} sigue en el árbol, pero sin padres apuntados en esta familia.") for c in hs]
    if p.padres:
        a, b, hs = arbol.familia(p.padres); ps = [nom(x) for x in (a, b) if x]
        r.append((("hijo", p.padres, h), "Sus padres y hermanos: " + _lista(ps) if ps else "Sus hermanos: " + _lista([nom(x) for x in hs if x != h] or ["ninguno"]), f"{nom(h)} sigue en el árbol, pero sin padres apuntados. Sus padres y hermanos siguen unidos entre sí."))
    return r


def _trozos(arbol, h, tope=5000):
    """En cuántos trozos queda el árbol sin esta persona; 0 si es tan grande que no se ha mirado entero."""
    def vecinos(x):
        p = arbol.persona(x)
        for f in p.familias + ([p.padres] if p.padres else []):
            a, b, hs = arbol.familia(f); yield from (y for y in (a, b, *hs) if y and y != h and y != x)
    faltan, n = set(vecinos(h)), 0
    while faltan:
        n += 1; cola = [faltan.pop()]; vistos = set(cola)
        while cola:
            for y in vecinos(cola.pop()):
                if y not in vistos:
                    vistos.add(y); cola.append(y); faltan.discard(y)
            if not faltan:
                break
            if len(vistos) > tope:
                return 0
    return n


def que_pasa(arbol, h):
    """(¿se puede?, explicación) de quitar a esta persona del árbol."""
    nom = lambda x: arbol.nombre_de(x) or "alguien sin nombre"; g = arbol.db.get_person_from_handle(h)
    if h == arbol.principal():
        return False, "Es la persona principal del árbol. Para quitarla, haz antes principal a otra."
    cuenta = [f"{n} {uno if n == 1 else varios}" for n, uno, varios in ((len(g.get_event_ref_list()), "hecho", "hechos"), (len(g.get_attribute_list()), "dato extra", "datos extra"), (len(g.get_note_list()), "nota", "notas"), (len(g.get_media_list()), "foto", "fotos")) if n]
    t = [f"Se borra su ficha{': ' + _lista(cuenta) if cuenta else ''}."]
    if g.get_media_list():
        t.append("Los ficheros de las fotos no se tocan.")
    for f in arbol.persona(h).familias:
        a, b, hs = arbol.familia(f); otro = b if a == h else a
        if hs:
            t.append(f"{_lista([arbol.persona(x).nombre or '?' for x in hs])} {'se queda' if len(hs) == 1 else 'se quedan'} {'solo con ' + nom(otro) if otro else 'sin padres apuntados'}.")
        elif otro:
            t.append(f"Se borra su unión con {nom(otro)}.")
    n = _trozos(arbol, h)
    if n != 1:
        t.append("El árbol puede quedar partido." if not n and arbol.total() > 5000 else f"El árbol queda partido en {n} trozos sin relación entre sí; nadie más se borra y se les encuentra con el buscador." if n else "")
    return True, " ".join(x for x in t if x)


def _miembros(o):
    return [x for x in (o.get_father_handle(), o.get_mother_handle()) if x] + [c.ref for c in o.get_child_ref_list()]


def _borra_familia(db, f, t):
    """La familia y la mención en sus miembros. Devuelve a qué apuntaba, para recoger lo que quede suelto."""
    refs = db.get_family_from_handle(f).get_referenced_handles_recursively(); db.remove_family_relationships(f, t)
    return refs


def _recoge(db, refs, t):
    """Quita los hechos, notas, fotos y citas que ya no usa nadie, para que no quede rastro suelto en el fichero."""
    cola = list(refs)
    while cola:
        clase, x = cola.pop(); k = clase.lower()
        if k not in ("event", "note", "media", "citation") or not getattr(db, f"has_{k}_handle")(x) or any(True for _ in db.find_backlink_handles(x)):
            continue
        cola += getattr(db, f"get_{k}_from_handle")(x).get_referenced_handles_recursively(); getattr(db, f"remove_{k}")(x, t)


def separa(arbol, h, clave):
    """Deshace un parentesco, sin borrar a nadie. Un solo paso."""
    if clave not in [c for c, _, _ in separaciones(arbol, h)]:
        raise ValueError("Ya no están unidos así")
    copia(arbol); db = arbol.db; que, f, x = clave; refs = []
    with DbTxn(f"Separar a {arbol.nombre_de(h)}", db) as t:
        if que == "deshacer":
            refs = _borra_familia(db, f, t)
        elif que == "fuera":
            db.remove_parent_from_family(x, f, t)
        else:
            db.remove_child_from_family(x, f, t)
            if db.has_family_handle(f):
                o = db.get_family_from_handle(f)
                if len(_miembros(o)) < 2 and not o.get_event_ref_list() and not o.get_attribute_list():
                    refs = _borra_familia(db, f, t)
        _recoge(db, refs, t)
    arbol.olvida()


def quita(arbol, h):
    """Borra a una persona y lo que solo era suyo. Un solo paso."""
    import genes
    puede, por_que = que_pasa(arbol, h)
    if not puede:
        raise ValueError(por_que)
    copia(arbol); db = arbol.db; g = db.get_person_from_handle(h); refs = g.get_referenced_handles_recursively(); fs = g.get_family_handle_list() + g.get_parent_family_handle_list()
    with DbTxn(f"Quitar a {arbol.nombre_de(h)}", db) as t:
        for f in fs:
            refs += db.get_family_from_handle(f).get_referenced_handles_recursively()
        genes.suelta(arbol, h, t); db.delete_person_from_database(g, t)
        for f in fs:
            if db.has_family_handle(f) and len(_miembros(db.get_family_from_handle(f))) < 2:
                refs += _borra_familia(db, f, t)
        _recoge(db, refs, t)
    arbol.olvida()


def copia(arbol):
    """Una copia de seguridad completa al día, antes del primer cambio. Si no se puede hacer, no se edita."""
    import exportar
    d = os.path.join(puente.DATOS, "copias", os.path.basename(arbol.carpeta)); os.makedirs(d, exist_ok=True)
    f = os.path.join(d, f"{arbol.nombre.replace('/', '-')} {time.strftime('%Y-%m-%d')}.gramps")
    if not os.path.exists(f):
        exportar.a_gramps(arbol, f)


# --- Fuentes del árbol ---

def fuentes(arbol):
    """[(fuente, título, cuántos datos la usan)] por orden alfabético"""
    db = arbol.db; db.dbapi.execute("SELECT s.ref_handle, COUNT(*) FROM reference s JOIN reference c ON c.ref_handle = s.obj_handle WHERE s.ref_class = 'Source' AND s.obj_class = 'Citation' GROUP BY s.ref_handle"); n = dict(db.dbapi.fetchall())
    return sorted(((s.handle, " ".join(s.get_title().split()) or "Sin título", n.get(s.handle, 0)) for s in db.iter_sources()), key=lambda x: llano(x[1]))


def datos_fuente(arbol, h):
    s = arbol.db.get_source_from_handle(h); r = s.get_reporef_list(); a = arbol.db.get_repository_from_handle(r[0].ref) if r else None
    return dict(titulo=" ".join(s.get_title().split()), autor=s.get_author(), publicacion=s.get_publication_info(), archivo=a.get_name() if a else "", signatura=r[0].get_call_number() if r else "")


def archivos(arbol):
    return sorted({r.get_name() for r in arbol.db.iter_repositories() if r.get_name()}, key=llano)


def usos(arbol, h, tope=300):
    """[(persona o None, texto)]: quién usa la fuente y para qué"""
    db = arbol.db; r = {}; nom = lambda x: arbol.nombre_de(x) or "Sin nombre"

    def gente(clase, o):
        if clase == "Person":
            return [o]
        if clase == "Family":
            return [x for x in arbol.familia(o)[:2] if x]
        return [p for c, x in db.find_backlink_handles(o, ["Person", "Family"]) for p in gente(c, x)] if clase == "Event" else []
    for _, c in db.find_backlink_handles(h, ["Citation"]):
        pag = db.get_citation_from_handle(c).get_page().strip()
        for clase, o in db.find_backlink_handles(c):
            que = str(db.get_event_from_handle(o).get_type()) if clase == "Event" else {"Person": "ficha", "Family": "familia", "Place": "un lugar", "Media": "una foto"}.get(clase, "otro dato")
            for p in gente(clase, o) or [None]:
                r[p, ": ".join(x for x in (nom(p) if p else "", que) if x) + (f", {pag}" if pag else "")] = True
            if len(r) >= tope:
                return list(r)
    return sorted(r, key=lambda x: llano(x[1]))


def _archivo(arbol, s, nombre, signatura, t):
    """Dónde se guarda la fuente. Mismo criterio que con las fuentes: se usa el que ya hay, y si era solo suyo se le cambia el nombre."""
    db = arbol.db; nombre = " ".join(nombre.split()); l = s.get_reporef_list(); viejo = l[0].ref if l else None
    if not nombre and not signatura.strip():
        s.set_reporef_list(l[1:])
        return viejo
    nombre = nombre or "Archivo sin nombre"; ya = next((r.handle for r in db.iter_repositories() if llano(r.get_name()) == llano(nombre)), None)
    if viejo and ya in (None, viejo) and all(x == s.handle for _, x in db.find_backlink_handles(viejo)):
        r = db.get_repository_from_handle(viejo); r.set_name(nombre); db.commit_repository(r, t); ya = viejo
    elif not ya:
        r = Repository(); r.set_name(nombre); r.set_type(RepositoryType.ARCHIVE); ya = db.add_repository(r, t)
    ref = l[0] if l else RepoRef(); ref.ref = ya; ref.set_call_number(signatura.strip()); s.set_reporef_list([ref] + l[1:])
    return viejo if viejo != ya else None


def _une_fuentes(db, s, otras, t):
    """Pasa a «s» todo lo que usaba las otras. Lo que no encaje en sus casillas se queda en una nota: no se pierde nada."""
    for h in otras:
        o = db.get_source_from_handle(h); sobra = []
        for que, lee_, pon in (("Autor", "get_author", "set_author"), ("Publicación", "get_publication_info", "set_publication_info"), ("Abreviatura", "get_abbreviation", "set_abbreviation")):
            suyo, mio = getattr(o, lee_)().strip(), getattr(s, lee_)().strip()
            if suyo and not mio:
                getattr(s, pon)(suyo)
            elif suyo and suyo != mio:
                sobra.append(f"{que}: {suyo}")
        s.merge(o)
        if sobra:
            n = Note("De la fuente repetida que se unió a esta. " + ". ".join(sobra)); n.set_type(NoteType.SOURCE); s.add_note(db.add_note(n, t))
        for _, c in list(db.find_backlink_handles(h, ["Citation"])):
            x = db.get_citation_from_handle(c); x.set_reference_handle(s.handle); db.commit_citation(x, t)
        db.commit_source(s, t); db.remove_source(h, t)


def guarda_fuente(arbol, h, viejo, nuevo, unir=()):
    """Un solo paso. «unir»: otras fuentes que pasan a ser esta."""
    if viejo == nuevo and not unir:
        return False
    if not nuevo["titulo"].strip():
        raise ValueError("La fuente necesita un título")
    copia(arbol); db = arbol.db
    with DbTxn(f"Fuente {nuevo['titulo']}", db) as t:
        s = db.get_source_from_handle(h); suelto = None
        for k, pon in (("titulo", s.set_title), ("autor", s.set_author), ("publicacion", s.set_publication_info)):
            if nuevo[k] != viejo[k]:
                pon(" ".join(nuevo[k].split()) if k == "titulo" else nuevo[k].strip())
        if (nuevo["archivo"], nuevo["signatura"]) != (viejo["archivo"], viejo["signatura"]):
            suelto = _archivo(arbol, s, nuevo["archivo"], nuevo["signatura"], t)
        _une_fuentes(db, s, unir, t); db.commit_source(s, t)
        if suelto and not any(True for _ in db.find_backlink_handles(suelto)):
            db.remove_repository(suelto, t)
    arbol.olvida()
    return True


def quita_fuente(arbol, h):
    db = arbol.db
    if any(True for _ in db.find_backlink_handles(h)):
        raise ValueError("Hay datos que usan esta fuente")
    copia(arbol); refs = db.get_source_from_handle(h).get_referenced_handles_recursively()
    with DbTxn("Quitar una fuente", db) as t:
        db.remove_source(h, t); _recoge(db, refs, t)
        for clase, x in refs:
            if clase == "Repository" and db.has_repository_handle(x) and not any(True for _ in db.find_backlink_handles(x)):
                db.remove_repository(x, t)
    arbol.olvida()


# --- Fotos ---

def fotos(arbol, h):
    r = []
    for i, m in enumerate(arbol.db.get_person_from_handle(h).get_media_list()):
        o = arbol.db.get_media_from_handle(m.ref); q = m.get_rectangle(); q = tuple(q) if q and q[2] > q[0] and q[3] > q[1] and tuple(q) != (0, 0, 100, 100) else None
        r.append(dict(i=i, id=m.ref, ruta=puente.media_path_full(arbol.db, o.get_path()), titulo=o.get_description(), rect=q, imagen=(o.get_mime_type() or "").startswith("image")))
    return r


def guarda_fotos(arbol, h, viejo, nuevo):
    """Un solo paso. La primera imagen de la lista es la que sale en el árbol. Los ficheros no se tocan."""
    if viejo == nuevo:
        return False
    copia(arbol); db = arbol.db; antes = {x["i"]: x for x in viejo}
    with DbTxn(f"Fotos de {arbol.nombre_de(h)}", db) as t:
        g = db.get_person_from_handle(h); son = g.get_media_list(); lista = []; ya = {}
        if any(x["i"] is None for x in nuevo):
            ya = {puente.media_path_full(db, o.get_path()): o.handle for o in db.iter_media()}
        for x in nuevo:
            a = antes.get(x["i"]); ref = son[x["i"]] if a else MediaRef()
            if not a and x["ruta"] in ya:  # la misma foto, en otra persona: se comparte
                ref.ref = ya[x["ruta"]]; o = db.get_media_from_handle(ref.ref)
                if x["titulo"] and x["titulo"] != o.get_description():
                    o.set_description(x["titulo"]); db.commit_media(o, t)
            elif not a or (x["ruta"], x["titulo"]) != (a["ruta"], a["titulo"]):
                o = db.get_media_from_handle(ref.ref) if a else Media()
                if not a or x["ruta"] != a["ruta"]:
                    o.set_path(x["ruta"]); o.set_mime_type(tipo_de_fichero(x["ruta"])); o.set_checksum(create_checksum(x["ruta"]))
                o.set_description(x["titulo"])
                if a:
                    db.commit_media(o, t)
                else:
                    ref.ref = ya[x["ruta"]] = db.add_media(o, t)
            if not a or x["rect"] != a["rect"]:
                ref.set_rectangle(x["rect"])
            lista.append(ref)
        g.set_media_list(lista); db.commit_person(g, t); quedan = {r.ref for r in lista}; _recoge(db, [("Media", x["id"]) for x in viejo if x["id"] not in quedan], t)
    arbol.olvida()
    return True


def tipo_de_fichero(ruta):
    ext = os.path.splitext(ruta)[1].lower()
    return {".heic": "image/heic", ".heif": "image/heif", ".webp": "image/webp"}.get(ext) or mimetypes.guess_type(ruta)[0] or "application/octet-stream"
