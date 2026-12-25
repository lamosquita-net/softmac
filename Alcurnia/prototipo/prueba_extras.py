"""¿Qué pasa con los datos extra y el ADN al guardar y al exportar?"""
import os, sys, tempfile
T = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_DATOS"] = T
from puente import make_database, User
from gramps.gen.db import DbTxn
from gramps.gen.lib import *
from gramps.plugins.importer import importxml, importgedcom
from gramps.plugins.export import exportxml, exportgedcom
def nuevo(n):
    d = os.path.join(T, n); os.makedirs(d); db = make_database("sqlite"); db.load(d, None); return db
a = nuevo("a"); u = User(auto_accept=True, quiet=True)
with DbTxn("x", a) as t:
    ps = []
    for n in ("Ada", "Blas"):
        p = Person(); q = Name(); q.set_first_name(n); s = Surname(); s.set_surname("Prueba"); q.add_surname(s); p.set_primary_name(q); a.add_person(p, t); ps.append(p)
    p, o = ps
    for k, v in (("Color de ojos", "Verdes"), ("_ADN haplogrupo materno", "H1a")):
        x = Attribute(); x.set_type(k); x.set_value(v); p.add_attribute(x)
    r = PersonRef(); r.set_reference_handle(o.handle); r.set_relation("DNA")
    n = Note("1,1000000,5000000,12.5,900"); n.set_type("DNA segments"); a.add_note(n, t); r.add_note(n.handle); p.add_person_ref(r)
    f = Family(); f.set_father_handle(o.handle); f.set_mother_handle(p.handle); y = Attribute(); y.set_type("Casa familiar"); y.set_value("La del puente"); f.add_attribute(y); a.add_family(f, t)
    for z in ps: z.add_family_handle(f.handle); a.commit_person(z, t)
def ver(db, q):
    print("==", q)
    for p in db.iter_people():
        print("  ", p.get_primary_name().get_first_name(), "| extras:", [(str(x.get_type()), x.get_value()) for x in p.get_attribute_list()], "| asociaciones:", [(db.get_person_from_handle(r.ref).get_primary_name().get_first_name(), r.get_relation(), [str(db.get_note_from_handle(h).get_type()) + ": " + db.get_note_from_handle(h).get() for h in r.get_note_list()]) for r in p.get_person_ref_list()], "| hechos:", [(str(db.get_event_from_handle(e.ref).get_type()), db.get_event_from_handle(e.ref).get_description()) for e in p.get_event_ref_list()])
    for f in db.iter_families(): print("   familia:", [(str(x.get_type()), x.get_value()) for x in f.get_attribute_list()])
ver(a, "original")
exportxml.export_data(a, T + "/x.gramps", u, None); b = nuevo("b"); importxml.importData(b, T + "/x.gramps", u); ver(b, "vuelta por .gramps")
exportgedcom.export_data(a, T + "/x.ged", u, None); c = nuevo("c"); importgedcom.importData(c, T + "/x.ged", u); ver(c, "vuelta por GEDCOM")
print(open(T + "/x.ged", encoding="utf-8-sig").read().split("1 LANG")[1])
