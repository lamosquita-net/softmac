"""Árbol INVENTADO y grande, con familias enlazadas, para medir. Uso: arbol_grande.py N"""
import os, random, sys, time
N = int(sys.argv[1])
import puente
from gramps.gen.db import DbTxn
from gramps.gen.lib import *
random.seed(7)
carpeta = os.path.join(puente.DATOS, "arboles", f"inventado-{N}"); assert not os.path.exists(os.path.join(carpeta, "importado")), "ya existe"
a = puente.Arbol(carpeta); db = a.db; t0 = time.time()
H = "Luis Juan Pedro Tomás Hugo Mateo Andrés Lucas Bruno Julián".split(); M = "Ana Rosa Elena Clara Inés Pilar Nuria Marta Vera Irene".split()
Ap = [x + y for x in "Val Que Bre Lan Mon Cas Ord Per Tej Ros".split() for y in "dorre mosa telar vino quera lenda dal ueña".split()]
nombre = {}; todos = []
def crea(tr, sexo, ape, anio):
    p = Person(); p.set_handle(f"i{len(todos):07d}"); p.set_gramps_id(f"I{len(todos):06d}"); q = Name(); q.set_first_name(random.choice(H if sexo else M)); s = Surname(); s.set_surname(ape); q.add_surname(s); p.set_primary_name(q); p.set_gender(sexo)
    for tipo, a_, pon in ((EventType.BIRTH, anio, p.set_birth_ref), (EventType.DEATH, anio + random.randint(45, 90), p.set_death_ref)):
        if a_ > 2020: continue
        e = Event(); e.set_type(tipo); d = Date(); d.set_yr_mon_day(a_, random.randint(1, 12), random.randint(1, 28)); e.set_date_object(d); db.add_event(e, tr); r = EventRef(); r.ref = e.handle; pon(r)
    todos.append(p); return p
with DbTxn("inventado", db, batch=True) as tr:
    gen = [(crea(tr, 1, random.choice(Ap), 1640 + random.randint(0, 20)), 1640) for _ in range(40)]; nf = 0
    while gen and len(todos) < N:
        sig = []
        for p, an in gen:
            if len(todos) >= N: break
            if random.random() < .12: continue
            an = p.get_event_ref_list() and an or an
            c = crea(tr, 1 - p.get_gender(), random.choice(Ap), an + random.randint(-5, 5))
            f = Family(); f.set_handle(f"f{nf:07d}"); f.set_gramps_id(f"F{nf:06d}"); nf += 1
            pa, ma = (p, c) if p.get_gender() else (c, p); f.set_father_handle(pa.handle); f.set_mother_handle(ma.handle)
            for z in (p, c): z.add_family_handle(f.handle)
            ape = pa.get_primary_name().get_surname()
            for _ in range(random.choice([1, 2, 2, 3, 3, 4, 6])):
                na = an + random.randint(22, 38); h = crea(tr, random.randint(0, 1), ape, na); h.add_parent_family_handle(f.handle); r = ChildRef(); r.ref = h.handle; f.add_child_ref(r); sig.append((h, na))
            db.add_family(f, tr)
        random.shuffle(sig); gen = sig
    # Los padres de la mitad de las parejas: también tienen su rama
    for p in todos: db.add_person(p, tr)
db.set_default_person_handle(gen[0][0].handle if gen else todos[-1].handle)
open(os.path.join(carpeta, "importado"), "w").close(); print(len(todos), "personas", nf, "familias %.0fs" % (time.time() - t0)); a.cerrar()
