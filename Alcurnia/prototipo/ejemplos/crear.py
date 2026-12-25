"""Crea «Familia Valdorre.gramps» y .ged: familia INVENTADA con dos apellidos."""
import json, os, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-")
import puente
from gramps.gen.db import DbTxn
from gramps.gen.lib import *
from gramps.plugins.export import exportgedcom, exportxml
AQUI = os.path.dirname(os.path.abspath(__file__)); d = json.load(open(AQUI + "/familia.json", encoding="utf-8")); P = d["PERSONAS"]
a = puente.Arbol(os.path.join(puente.DATOS, "f")); db = a.db; sitios = {}
def lugar(n, t):
    if n not in sitios:
        p = Place(); q = PlaceName(); q.set_value(n); p.set_name(q); p.set_title(n); db.add_place(p, t); sitios[n] = p.handle
    return sitios[n]
def hecho(tipo, anio, sitio, t, texto=""):
    e = Event(); e.set_type(tipo); f = Date(); f.set_year(anio); e.set_date_object(f); e.set_description(texto)
    if sitio: e.set_place_handle(lugar(sitio, t))
    db.add_event(e, t); r = EventRef(); r.ref = e.handle; return r
with DbTxn("familia", db) as t:
    G = {}
    for i, x in P.items():
        g = Person(); n = Name(); n.set_first_name(x["nombre"])
        for k, ap in enumerate(x["apellidos"].split(" ", 1)):
            s = Surname(); s.set_surname(ap); s.set_primary(k == 0); s.set_origintype([NameOriginType.PATRILINEAL, NameOriginType.MATRILINEAL][k]); n.add_surname(s)
        g.set_primary_name(n); g.set_gender(1 if x["sexo"] == "h" else 0)
        if x["nace"]: g.set_birth_ref(hecho(EventType.BIRTH, x["nace"], x["lugarN"], t))
        if x["muere"]: g.set_death_ref(hecho(EventType.DEATH, x["muere"], x["lugarM"], t))
        if x["oficio"]:
            q = Attribute(); q.set_type(AttributeType.OCCUPATION); q.set_value(x["oficio"]); g.add_attribute(q)
        for y in d["HECHOS"].get(i, []): g.add_event_ref(hecho(y[1], y[0], y[2], t, y[3]))
        db.add_person(g, t); G[i] = g
    F = {}
    def fam(h, m):
        if (h, m) not in F:
            f = Family(); f.set_father_handle(G[h].handle if h else None); f.set_mother_handle(G[m].handle if m else None); db.add_family(f, t); F[h, m] = f
            for z in (h, m):
                if z: G[z].add_family_handle(f.handle)
        return F[h, m]
    for h, m, anio, sitio, _ in d["BODAS"]: fam(h, m).add_event_ref(hecho(EventType.MARRIAGE, anio, sitio, t))
    for i, x in P.items():
        if x["padre"] or x["madre"]:
            f = fam(x["padre"], x["madre"]); r = ChildRef(); r.ref = G[i].handle; f.add_child_ref(r); G[i].add_parent_family_handle(f.handle)
    for f in F.values(): db.commit_family(f, t)
    for g in G.values(): db.commit_person(g, t)
db.set_default_person_handle(G["clara"].handle)
u = puente.User(auto_accept=True, quiet=True); exportxml.export_data(db, AQUI + "/Familia Valdorre.gramps", u, None); exportgedcom.export_data(db, AQUI + "/Familia Valdorre.ged", u, None); print(a.total(), "personas"); a.cerrar()
