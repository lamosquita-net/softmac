"""El ADN de una persona: pruebas, orígenes y parientes por ADN. Sin ventanas.

Se guarda en los campos de siempre de Gramps, en texto que se puede leer allí:
- cada prueba, un dato extra «Prueba de ADN» con una nota; los parientes sin sitio en el árbol, en otra nota;
- los que sí están en el árbol, una asociación «ADN» entre las dos personas.
El fichero bruto del laboratorio no se importa nunca.
"""
import csv
import io
import math
import os
import re
import secrets

import puente
from puente import GENTE, PRUEBA, es_prueba, llano
import editar
from gramps.gen.db import DbTxn
from gramps.gen.lib import Attribute, ChildRefType, Note, PersonRef

UNION = "ADN"
# Qué da cada empresa y cómo se saca. Solo lo comprobado en diciembre de 2026.
EMPRESAS = {
    "MyHeritage": "Sirve: la lista de coincidencias o los tramos compartidos, si su web te deja descargarlos, y los orígenes, copiados de la web.",
    "AncestryDNA": "Sirve: los orígenes, copiados de la web, y los parientes, apuntados a mano. Ancestry no da la lista en un fichero; si otro programa te la ha sacado en CSV, también vale.",
    "FamilyTreeDNA": "Sirve: la lista de parientes que descarga su botón «Export CSV», y los orígenes, copiados de la web.",
    "23andMe": "Sirve: la lista de parientes, si la tienes en CSV, y los orígenes, copiados de la web. Si solo trae el tanto por ciento, el resto se calcula, aproximado.",
    "GEDmatch": "Sirve: la lista de parientes, si la tienes en CSV.",
    "Living DNA": "Sirve: la lista de parientes, si la tienes en CSV, y los orígenes, copiados de la web.",
    "Geneanet": "Sirve: la lista de parientes, que se descarga en CSV.",
}
OTRA = "Sirve: la lista de parientes, si la tienes en CSV, y los orígenes, copiados de la web."
NO_SIRVE = "El fichero con tu ADN en bruto (el .zip o .txt grande que da la empresa) no lleva nombres de parientes: sirve para compararlo aquí con el de otra persona, con «Comparar dos ADN…», y para sacar de él el grupo paterno y el materno y calcular los orígenes."


class Bruto(ValueError):
    """Han elegido el fichero bruto del laboratorio en vez de una lista de parientes"""


CLASES = (("laboratorio", "Prueba de laboratorio"), ("reconstruido", "ADN reconstruido con el de sus parientes"))
CAMPOS = (("nombre", "Nombre"), ("cm", "ADN compartido (cM)"), ("pct", "Porcentaje"), ("seg", "Número de tramos"), ("mayor", "Tramo mayor (cM)"), ("dice", "Parentesco según la empresa"), ("nota", "Notas"), ("id", "Identificador"))
NUMEROS = ("cm", "pct", "seg", "mayor")
TOTAL = 7440  # cM que usa 23andMe para el tanto por ciento

# (generaciones hasta el antepasado común de uno y de otro, medio): nombre, media, mínimo y máximo.
# Shared cM Project 4.0, Blaine T. Bettinger, marzo de 2020, licencia CC BY 4.0, por la herramienta de Jonny Perl (DNA Painter).
TABLA = {
    (0, 1, 0): ("padre, madre o hijo", 3485, 2376, 3720), (1, 1, 0): ("hermano", 2613, 1613, 3488), (1, 1, 1): ("medio hermano", 1759, 1160, 2436), (0, 2, 0): ("abuelo o nieto", 1754, 984, 2462), (1, 2, 0): ("tío o sobrino", 1741, 1201, 2282),
    (0, 3, 0): ("bisabuelo o bisnieto", 887, 485, 1486), (1, 2, 1): ("medio tío o medio sobrino", 871, 492, 1315), (2, 2, 0): ("primo hermano", 866, 396, 1397), (1, 3, 0): ("tío abuelo o sobrino nieto", 850, 330, 1467),
    (2, 2, 1): ("medio primo hermano", 449, 156, 979), (2, 3, 0): ("primo hermano de un padre, o hijo de un primo hermano", 433, 102, 980), (1, 3, 1): ("medio tío abuelo", 431, 184, 668), (1, 4, 0): ("tío bisabuelo o sobrino bisnieto", 420, 186, 713),
    (3, 3, 0): ("primo segundo", 229, 41, 592), (2, 3, 1): ("medio primo hermano de un padre", 224, 62, 469), (2, 4, 0): ("primo hermano de un abuelo, o nieto de un primo hermano", 221, 33, 471), (1, 4, 1): ("medio tío bisabuelo", 208, 103, 284),
    (2, 4, 1): ("medio primo hermano de un abuelo", 125, 16, 269), (3, 4, 0): ("primo segundo de un padre, o hijo de un primo segundo", 122, 14, 353), (3, 3, 1): ("medio primo segundo", 120, 10, 325), (2, 5, 0): ("primo hermano de un bisabuelo", 117, 25, 238),
    (4, 4, 0): ("primo tercero", 73, 0, 234), (3, 5, 0): ("primo segundo de un abuelo", 71, 0, 244), (3, 4, 1): ("medio primo segundo de un padre", 66, 0, 190), (4, 5, 0): ("primo tercero de un padre", 48, 0, 192), (5, 5, 0): ("primo cuarto", 35, 0, 139), (6, 6, 0): ("primo quinto", 25, 0, 117),
}


def cifra(x, d=0):
    """1234.5 -> «1.234,5», con un decimal como mucho si hace falta"""
    if x is None:
        return ""
    t = f"{x:,.{d}f}" if d == 0 else f"{x:,.{d}f}".rstrip("0").rstrip(".")
    return t.replace(",", "·").replace(".", ",").replace("·", ".")


def cantidad(x):
    """Los cM de un pariente y si son aproximados, por salir del tanto por ciento"""
    return (x["cm"], False) if x["cm"] is not None else (x["pct"] * TOTAL / 100, True) if x["pct"] is not None else (None, False)


def compartido(x):
    c, ap = cantidad(x)
    return "" if c is None else ("unos " if ap else "") + cifra(c, 0 if c >= 100 or ap else 1) + " cM"


# --- Qué parentesco puede ser ---

def podria(cm):
    """Los parentescos más propios de esa cantidad, el mejor primero. Orientativo."""
    if not cm:
        return []
    if cm > 3720:
        return ["la misma persona o un gemelo"]
    if cm < 30:
        return ["pariente lejano, o coincidencia por azar" if cm < 8 else "pariente lejano"]
    # A igualdad de ADN, antes lo corriente que un medio pariente o alguien tres generaciones más viejo.
    r = sorted((abs(math.log(cm / m)) + .12 * (medio or b - a > 2), n) for (a, b, medio), (n, m, lo, hi) in TABLA.items() if lo <= cm <= hi)
    return [n for d, n in r if d <= r[0][0] + .35][:4]


_NO = {ChildRefType.NONE, ChildRefType.ADOPTED, ChildRefType.STEPCHILD, ChildRefType.SPONSORED, ChildRefType.FOSTER}


def _de_sangre(db, h):
    """[(padre o madre, familia, ¿se conoce al otro?)]; los adoptivos no cuentan"""
    r = []
    for f in db.get_person_from_handle(h).get_parent_family_handle_list():
        o = db.get_family_from_handle(f); c = next((c for c in o.get_child_ref_list() if c.ref == h), None); p, m = o.get_father_handle(), o.get_mother_handle()
        if c:
            r += [(x, f, bool(p and m)) for x, k in ((p, c.get_father_relation()), (m, c.get_mother_relation())) if x and int(k) not in _NO]
    return r


def _arriba(db, h, tope=12):
    """{antepasado: (generaciones, por qué hijo se llega, familia, ¿se conoce al otro?)}"""
    r = {h: (0, None, None, True)}; capa = [h]
    for n in range(1, tope + 1):
        otra = []
        for x in capa:
            for p, f, dos in _de_sangre(db, x):
                if p not in r:
                    r[p] = (n, x, f, dos); otra.append(p)
        capa = otra
    return r


def parentesco(arbol, a, b):
    """(generaciones de a, generaciones de b, medio, ¿hay más de uno?) según el árbol, o None si no son de la misma sangre"""
    A, B = _arriba(arbol.db, a), _arriba(arbol.db, b); comun = A.keys() & B.keys(); tapados = set()
    for x in comun:
        tapados |= {p for p, _, _ in _de_sangre(arbol.db, x)}
    r = {}
    for x in comun - tapados:
        (na, ca, fa, da), (nb, cb, fb, d2) = A[x], B[x]
        r[ca, cb] = (na, nb, int(bool(na and nb) and fa != fb and da and d2))
    if not r:
        return None
    return (*min(r.values(), key=lambda t: (t[0] + t[1], t)), len(r) > 1)


_ORD = ("hermano", "segundo", "tercero", "cuarto", "quinto", "sexto", "séptimo", "octavo", "noveno", "décimo", "undécimo", "duodécimo")


def _gen(t, sexo):
    """Pone en femenino lo que acaba en «o»: primo hermano -> prima hermana"""
    return " ".join(p[:-1] + "a" if p.endswith("o") else p for p in t.split()) if sexo == 0 else t


def como_se_llama(k, sexo):
    """Qué es la segunda persona de la primera: «prima hermana», «hijo de un primo segundo»…"""
    a, b, medio = k[:3]; g = lambda t: _gen(("medio " if medio else "") + t, sexo); de = lambda l, n: l[n] if n < len(l) else ""
    if a == 0:
        return "la misma persona" if b == 0 else g(de(("", "hijo", "nieto", "bisnieto", "tataranieto"), b) or f"descendiente de {b} generaciones")
    if b == 0:
        return ("madre" if sexo == 0 else "padre") if a == 1 else g(de(("", "", "abuelo", "bisabuelo", "tatarabuelo"), a) or f"antepasado de {a} generaciones")
    if a == 1 and b == 1:
        return g("hermano")
    if b == 1:
        return g(de(("", "", "tío", "tío abuelo", "tío bisabuelo", "tío tatarabuelo"), a) or f"tío de hace {a - 1} generaciones")
    if a == 1:
        return g(de(("", "", "sobrino", "sobrino nieto", "sobrino bisnieto", "sobrino tataranieto"), b) or f"sobrino de {b - 1} generaciones")
    n, d = min(a, b) - 2, abs(a - b); primo = "primo " + _ORD[min(n, 11)]
    if d == 0:
        return g(primo)
    if a > b:
        return g(primo) + " de " + (de(("", "uno de sus padres", "uno de sus abuelos", "uno de sus bisabuelos", "uno de sus tatarabuelos"), d) or f"un antepasado de {d} generaciones")
    return _gen(de(("", "hijo", "nieto", "bisnieto", "tataranieto"), d) or f"descendiente de {d} generaciones", sexo) + " de un " + ("medio " if medio else "") + primo


def encaja(k, cm, aprox=False):
    """(True, False o None si no se sabe, explicación) de esa cantidad con ese parentesco. «aprox»: ADN reconstruido, que sale incompleto."""
    if not cm:
        return None, ""
    if k is None:
        return (None, "En el árbol no son parientes de sangre.") if cm < 30 else (False, "Conviene revisarlo: comparten ADN, pero en el árbol no son parientes de sangre.")
    t = TABLA.get((min(k[:2]), max(k[:2]), k[2]))
    if not t:
        return None, "Es un parentesco lejano: el ADN no lo confirma ni lo descarta."
    _, m, lo, hi = t; n = f"lo normal es entre {cifra(lo)} y {cifra(hi)} cM, unos {cifra(m)} de media"
    if k[3] and cm > m:
        return None, f"Son parientes por más de un lado, así que pueden compartir más de lo normal; por el más cercano, {n}."
    if lo <= cm <= hi:
        return True, f"Encaja: {n}."
    if aprox and cm < lo:
        return None, f"Es menos de lo normal ({n[13:]}), como cabe esperar de un ADN reconstruido, que está incompleto."
    return False, f"Conviene revisarlo: {n}. Puede faltar o sobrar algo en el árbol, o haber un error al apuntarlo."


# --- Leer y guardar en el árbol ---

def vacio(**k):
    return dict(dict(nombre="", cm=None, pct=None, seg=None, mayor=None, dice="", nota="", id="", h=None, r=None), **k)


def prueba(empresa="", clase="laboratorio"):
    return dict(i=None, clave=secrets.token_hex(4), empresa=empresa, clase=clase, fecha="", paterno="", materno="", notas="", privado=False, origenes=[], gente=[])


def _num(t):
    try:
        return float(t) if t.strip() else None
    except ValueError:
        return None


def _sale(k, x):
    x = "" if x is None else x
    return f"{x:.4f}".rstrip("0").rstrip(".") if isinstance(x, float) else re.sub(r"\s*\n\s*", " / ", str(x)).replace("\t", " ")


_LINEAS = (("clave", "Clave"), ("clase", "Clase"), ("fecha", "Fecha"), ("paterno", "Grupo paterno"), ("materno", "Grupo materno"))


def _escribe_prueba(x):
    r = [f"{t}: {x[k]}" for k, t in _LINEAS if x[k]]
    if x["origenes"]:
        r += ["", "Orígenes"] + [f"{n}\t{'' if p is None else format(p, 'g')}" for n, p in x["origenes"]]
    return "\n".join(r + (["", "Observaciones", x["notas"]] if x["notas"] else []))


def _lee_prueba(t):
    x = {}; ls = t.split("\n"); k = 0; por = {n: c for c, n in _LINEAS}
    while k < len(ls) and ": " in ls[k] and ls[k].split(": ", 1)[0] in por:
        n, v = ls[k].split(": ", 1); x[por[n]] = v.strip(); k += 1
    if "clave" not in x:  # no lo ha escrito este programa: se enseña tal cual
        return dict(notas=t.strip())
    o = []; resto = ls[k:]
    if resto[:2] == ["", "Orígenes"]:
        resto = resto[2:]
        while resto and "\t" in resto[0]:
            n, p = resto.pop(0).rsplit("\t", 1); o.append((n, _num(p)))
    x["origenes"] = o; x["notas"] = "\n".join(resto[2:] if resto[:2] == ["", "Observaciones"] else resto).strip("\n"); return x


def _escribe_gente(l):
    return "\n".join(["\t".join(t for _, t in CAMPOS)] + ["\t".join(_sale(k, x[k]) for k, _ in CAMPOS) for x in l])


def _valor(k, t):
    return t if k not in NUMEROS else _num(t) if k != "seg" else (lambda n: None if n is None else int(n))(_num(t))


def _lee_gente(t):
    ls = t.split("\n"); por = {n: c for c, n in CAMPOS}; ks = [por.get(c) for c in ls[0].split("\t")]
    return [vacio(**{k: _valor(k, v) for k, v in zip(ks, l.split("\t")) if k}) for l in ls[1:] if l.strip()]


def _escribe_union(x, clave, empresa):
    return "\n".join([f"Prueba: {clave}", f"Hecha con: {empresa}"] + [f"{t}: {_sale(k, x[k])}" for k, t in CAMPOS if x[k] not in (None, "")])


def _lee_union(t):
    por = {n: c for c, n in CAMPOS} | {"Prueba": "clave", "Hecha con": "empresa"}; d = {por[n]: v for n, v in (l.split(": ", 1) for l in t.split("\n") if ": " in l) if n in por}
    return d.pop("clave", ""), d.pop("empresa", ""), {k: _valor(k, v) for k, v in d.items()}


def _de_tramos(t):
    """La nota de una asociación «DNA» de Gramps: cromosoma, inicio, fin, cM, marcadores."""
    cs = []
    for l in t.split("\n"):
        p = [x.strip().replace(",", "") for x in l.split("\t" if "\t" in l else ",")]
        if len(p) >= 4 and p[1].replace(".", "").isdigit():
            n = [_num(x) for x in p[3:5]]; c = n[0] if n[0] is not None else n[-1]
            if c:
                cs.append(c)
    return vacio(cm=round(sum(cs), 1), seg=len(cs), mayor=max(cs)) if cs else vacio()


def lee(arbol, h):
    """Las pruebas de una persona, con sus parientes por ADN. Cada pariente lleva «h» si está en el árbol."""
    db = arbol.db; g = db.get_person_from_handle(h); r = []
    for i, a in enumerate(g.get_attribute_list()):
        if es_prueba(a):
            x = dict(prueba(a.get_value()), i=i, clave="", privado=bool(a.get_privacy())); suelto = []
            for n in a.get_note_list():
                n = db.get_note_from_handle(n)
                if str(n.get_type()) == GENTE:
                    x["gente"] += _lee_gente(n.get())
                else:
                    suelto.append(_lee_prueba(n.get()))
            otras = [y["notas"] for y in suelto if "clave" not in y and y["notas"]]; x.update(next((y for y in suelto if "clave" in y), {})); x["notas"] = "\n".join(t for t in (x["notas"], *otras) if t); r.append(x)
    por = {x["clave"]: x for x in r if x["clave"]}
    for k, p in enumerate(g.get_person_ref_list()):
        clave, _, d = _union_de(db, p)
        if clave in por:
            por[clave]["gente"].append(vacio(**dict(d, h=p.ref, r=k)))
    for x in r:
        x["gente"].sort(key=lambda y: (-(cantidad(y)[0] or 0), llano(y["nombre"])))
    return r


def _union_de(db, p):
    """(clave de la prueba, empresa, datos) si la asociación es de ADN; si no, («», «», None)"""
    if p.get_relation() == UNION or p.get_relation().upper() in ("DNA", "ADN"):
        for n in p.get_note_list():
            t = db.get_note_from_handle(n).get(); c, e, d = _lee_union(t)
            if c:
                return c, e, d
            t = _de_tramos(t)
            if t["cm"]:
                return "", "", t
        return "", "", {}
    return "", "", None


def uniones(arbol, h):
    """[(otra persona, empresa, datos, ¿ADN reconstruido?)]: con quién del árbol comparte ADN, apuntado en su ficha o en la del otro"""
    db = arbol.db; r = {}; claves = {}

    def rehecho(x, clave):
        if x not in claves:
            claves[x] = {p["clave"]: p["clase"] == "reconstruido" for p in lee(arbol, x)}
        return claves[x].get(clave, False)
    for quien in [h] + [x for _, x in db.find_backlink_handles(h, ["Person"]) if x != h]:
        for p in db.get_person_from_handle(quien).get_person_ref_list():
            if quien == h or p.ref == h:
                c, e, d = _union_de(db, p); otro = p.ref if quien == h else quien
                if d is not None:
                    r.setdefault((otro, e), (otro, e, vacio(**d), rehecho(quien, c)))
    return sorted(r.values(), key=lambda t: -(cantidad(t[2])[0] or 0))


def _nota(db, h, tipo, texto, t):
    """Escribe el texto en su nota, o en una nueva si no la hay o también la usa otro."""
    n, nueva = editar._propio(db, "note", h) if h else (Note(), True); n.set_type(tipo)
    if n.get() != texto:
        n.set(texto)
    if nueva:
        return db.add_note(n, t)
    db.commit_note(n, t); return h


def guarda(arbol, h, viejo, nuevo):
    """Todo en un solo paso. Devuelve si había algo que guardar."""
    if viejo == nuevo:
        return False
    editar.copia(arbol)
    with DbTxn(f"ADN de {arbol.nombre_de(h)}", arbol.db) as t:
        _aplica(arbol, h, viejo, nuevo, t)
    arbol.olvida()
    return True


def _aplica(arbol, h, viejo, nuevo, t):
    db = arbol.db; g = db.get_person_from_handle(h); son = g.get_attribute_list(); refs = g.get_person_ref_list(); antes = {x["i"]: x for x in viejo}; suelto = []
    datos = [a for a in son if not es_prueba(a)]; mias = {y["r"] for x in viejo for y in x["gente"] if y["r"] is not None}; quedan = {}; altas = []
    for x in nuevo:
        a = antes.pop(x["i"], None) if x["i"] is not None else None; o = son[x["i"]] if a else Attribute(); clave = x["clave"] or secrets.token_hex(4)
        if a != x:
            hs = o.get_note_list(); tipos = {n: str(db.get_note_from_handle(n).get_type()) for n in hs}; o.set_type(PRUEBA); o.set_value(x["empresa"].strip() or "Prueba de ADN"); o.set_privacy(x["privado"])
            ng = [n for n in hs if tipos[n] == GENTE]; np = [n for n in hs if tipos[n] != GENTE]; lista = []; sueltos = [y for y in x["gente"] if not y["h"]]
            lista.append(_nota(db, np[0] if np else None, PRUEBA, _escribe_prueba(dict(x, clave=clave)), t))
            if sueltos:
                lista.append(_nota(db, ng[0] if ng else None, GENTE, _escribe_gente(sueltos), t))
            suelto += [("Note", n) for n in hs if n not in lista]; o.set_note_list(lista)
        datos.append(o); eran = {y["r"]: y for y in a["gente"] if y["r"] is not None} if a else {}
        for y in x["gente"]:
            if y["h"]:
                era = eran.get(y["r"]); p = refs[y["r"]] if era else PersonRef()
                if era != y or a["empresa"] != x["empresa"]:
                    p.set_reference_handle(y["h"]); p.set_relation(UNION); p.set_privacy(x["privado"]); hs = p.get_note_list(); n = _nota(db, hs[0] if hs else None, UNION, _escribe_union(y, clave, x["empresa"]), t); p.set_note_list([n] + hs[1:])
                elif a["privado"] != x["privado"]:
                    p.set_privacy(x["privado"])
                if era:
                    quedan[y["r"]] = p
                else:
                    altas.append(p)
    for a in antes.values():
        suelto += son[a["i"]].get_referenced_handles_recursively()
    for k in mias - quedan.keys():
        suelto += [("Note", n) for n in refs[k].get_note_list()]
    g.set_attribute_list(datos); g.set_person_ref_list([p for k, p in enumerate(refs) if k not in mias or k in quedan] + altas); db.commit_person(g, t); editar._recoge(db, suelto, t)


def suelta(arbol, h, t):
    """Antes de borrar a alguien: quien lo tenía por pariente de ADN no pierde el dato, lo conserva sin sitio en el árbol."""
    for x in [x for _, x in arbol.db.find_backlink_handles(h, ["Person"]) if x != h]:
        v = lee(arbol, x)
        if any(y["h"] == h for p in v for y in p["gente"]):
            _aplica(arbol, x, v, [dict(p, gente=[dict(y, h=None, r=None, nombre=y["nombre"] or arbol.nombre_de(h)) if y["h"] == h else y for y in p["gente"]]) for p in v], t)


# --- Leer lo que dan las empresas ---

_BRUTO = re.compile(r"rs_?id\W.*(genotype|result|allele)", re.I)
_BRUTO_SIN_TITULOS = re.compile(r"""^["']?(rs|i)\d+["']?[\t,; ]+["']?(\d{1,2}|X|Y|XY|MT?)["']?[\t,; ]+["']?\d+["']?[\t,; ]""", re.I)
_PISTAS = (("tramo", r"^(chr|chromosome|cromosoma)\b"), ("nombre", r"match(ed)? name|full name|display name|nombre de la coincidencia"), ("nombre", r"^(name|nombre|match|coincidencia|username|usuario)( |$)"), ("mayor", r"largest|longest|mayor|mas largo"), ("pct", r"%|percent|porcentaje"),
           ("cm", r"^(total )?shared (cm|dna)$|total cm|cm total|total shared"), ("cm", r"centimorgan|(^|\W)cms?(\W|$)|shared dna|adn compartido"), ("seg", r"segment(s|os)|tramos"), ("dice", r"relationship|parentesco|relacion"), ("nota", r"^(notes?|notas?)\b"), ("id", r"match (id|guid)|^(id|guid|kit|test ?id)\b|match ?guid|identificador"))
_NO_ES = re.compile(r"unweighted|average|media|^x\W|x-?(match|dna|cm)|start|end |snp|rsid|side|url|link|tree|arbol")


def _texto(ruta):
    if os.path.getsize(ruta) > 60e6:
        raise ValueError("Es demasiado grande para ser una lista de parientes")
    with open(ruta, "rb") as f:
        b = f.read()
    if b[:2] == b"PK" or b[:2] == b"\x1f\x8b":
        raise ValueError("Está comprimido. Si es el .zip que da la empresa con tu ADN, es el ADN en bruto y aquí no sirve. Si es una lista de parientes, ábrelo con doble clic y elige el CSV que salga")
    for c in ("utf-16",) if b[:2] in (b"\xff\xfe", b"\xfe\xff") else ("utf-8-sig", "cp1252", "latin-1"):
        try:
            t = b.decode(c); break
        except UnicodeDecodeError:
            continue
    else:
        raise ValueError("No se entiende el fichero")
    if "\0" in t:
        raise ValueError("No es un fichero de texto. Tiene que ser un CSV")
    return t


def lee_lista(ruta):
    """(columnas, filas, {dato: columna}) de un CSV de cualquier empresa. «tramo» sale si hay una fila por tramo de ADN."""
    t = _texto(ruta); cabeza = t[:6000]
    ls = [l for l in cabeza.split("\n")[:40] if l.strip() and l[0] != "#"][:20]
    if any(_BRUTO.search(l) for l in cabeza.split("\n")[:40]) or ls and sum(bool(_BRUTO_SIN_TITULOS.match(l)) for l in ls) * 2 > len(ls):
        raise Bruto("Este es el fichero con el ADN en bruto. No se ha guardado nada")
    sep = max(",;\t", key=lambda s: max((l.count(s) for l in cabeza.split("\n")[:10]), default=0)); csv.field_size_limit(10**7)
    fs = [[re.sub(r"[\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]", "", c).strip() for c in f] for f in csv.reader(io.StringIO(t.replace("\0", ""), newline=""), delimiter=sep)]; fs = [f for f in fs if any(f)]
    k = max(range(min(10, len(fs))), key=lambda i: (len(_columnas(fs[i])), -i), default=None)
    if k is None or len(fs[k]) < 2 or len(fs) < k + 2:
        raise ValueError("No parece una lista: tiene que ser un CSV con una fila por pariente")
    cab = fs[k]; return cab, [f + [""] * (len(cab) - len(f)) for f in fs[k + 1:]], _columnas(cab)


def _columnas(cab):
    r = {}; ll = [llano(c) for c in cab]
    for dato, p in _PISTAS:
        if dato not in r:
            i = next((i for i, c in enumerate(ll) if i not in r.values() and re.search(p, c) and not _NO_ES.search(c)), None)
            if i is not None:
                r[dato] = i
    return r


def _numeros(col, miles):
    """Una columna de números, en formato español o inglés. «miles»: un punto o coma con tres cifras detrás puede separar miles."""
    ts = [re.sub(r"[^\d.,]", "", c.split("(")[0]).strip(".,") for c in col]; decimal = None
    for t in ts:  # basta un valor claro para saber cómo escribe los decimales
        if "." in t and "," in t:
            decimal = max(".,", key=t.rfind); break
        m = re.search(r"[.,](\d+)$", t)
        if m and t.count(m[0][0]) == 1 and len(m[1]) != 3:
            decimal = m[0][0]; break
    r = []
    for t in ts:
        d = decimal or ("" if miles and re.fullmatch(r"[1-9]\d{0,2}([.,]\d{3})+", t) else "." if "." in t else ",")
        t = "".join("." if c == d else c for c in t if c.isdigit() or c == d); r.append(_num(t) if t.count(".") < 2 else None)
    return r


def convierte(filas, cols):
    """Las filas del CSV, como parientes. Si hay una fila por tramo, se suman los de cada persona."""
    dame = lambda k: [f[cols[k]] for f in filas] if k in cols else [""] * len(filas); d = {k: _numeros(dame(k), k in ("cm", "mayor", "seg")) if k in NUMEROS else dame(k) for k, _ in CAMPOS}; r = []
    if "tramo" in cols:
        suma = {}
        for n, i, c, chrom in zip(d["nombre"], d["id"], d["cm"], dame("tramo")):
            if (n or i) and c and chrom.strip().upper() not in ("X", "23", "Y", "MT"):
                suma.setdefault((i, n), []).append(c)
        return [vacio(nombre=n or i, id=i, cm=round(sum(c), 1), seg=len(c), mayor=max(c)) for (i, n), c in suma.items()]
    for k in range(len(filas)):
        x = vacio(**{c: d[c][k] for c, _ in CAMPOS}); x["seg"] = None if x["seg"] is None else int(x["seg"])
        if (x["nombre"] or x["id"]) and any(x[c] is not None for c in NUMEROS):
            x["nombre"] = x["nombre"] or x["id"]; r.append(x)
    return r


def mezcla(hay, llegan, desde=0):
    """(lista, nuevos, puestos al día). Lo ya apuntado conserva su sitio en el árbol y sus notas; nunca se quita a nadie."""
    r = [dict(x) for x in hay]; por_id = {x["id"]: x for x in r if x["id"]}; por = {}; nuevos = cambian = 0; usados = set()
    for x in r:
        por.setdefault(llano(x["nombre"]), []).append(x)
    for x in llegan:
        c = cantidad(x)[0]; y = por_id.get(x["id"]) if x["id"] else None
        if y is None:
            l = [z for z in por.get(llano(x["nombre"]), []) if id(z) not in usados and not (z["id"] and x["id"])]
            y = min(l, key=lambda z: abs((cantidad(z)[0] or 0) - (c or 0)), default=None)
        if y is not None:
            usados.add(id(y)); antes = dict(y); y.update({k: x[k] for k, _ in CAMPOS if x[k] not in (None, "") and (k != "nota" or not y["nota"])}); cambian += antes != y
        elif (c or 0) >= desde:
            r.append(x); nuevos += 1
    return sorted(r, key=lambda y: (-(cantidad(y)[0] or 0), llano(y["nombre"]))), nuevos, cambian


_PCT = re.compile(r"(<\s*)?(\d{1,3}(?:[.,]\d+)?)\s*%")


def lee_origenes(texto):
    """[(región, %)] de lo que se copia de la web: «Ibérica 45,2 %», o el nombre en una línea y el número en otra."""
    r = []; nombre = pct = None
    for l in (l.strip() for l in texto.split("\n")):
        if not l:
            continue
        m = _PCT.search(l); t = re.sub(r"\s+", " ", _PCT.sub(" ", l)).strip(" \t:·-–—•|")
        if m:
            p = float(m[2].replace(",", "."))
            if t and re.search(r"[^\W\d_]", t):
                if re.match(r"(ranges?|rango|entre|desde)\b", llano(t)):
                    continue
                r.append((t, p)); nombre = pct = None
            elif nombre:
                r.append((nombre, p)); nombre = None
            else:
                pct = p
        elif pct is not None:
            r.append((t, pct)); pct = None
        else:
            nombre = t
    return [(n, p) for n, p in r if p <= 100]
