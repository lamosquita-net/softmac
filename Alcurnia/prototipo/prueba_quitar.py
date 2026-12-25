"""Pruebas de quitar y separar, sin enseñar ventana."""
import hashlib, os, sys, tempfile
os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V
from trazado import MODOS
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt, QPoint, QPointF
from PySide6.QtTest import QTest
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista
huella = lambda r: hashlib.sha256(open(r, "rb").read()).hexdigest()
quien = lambda h: (lambda p: f"{p.nombre} {p.apellido}")(v.arbol.persona(h))
GED = V.puente.FAMILIA.replace(".gramps", ".ged")
antes = huella(V.puente.FAMILIA), huella(GED); ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
D = V.puente.DATOS
def todo():
    x = os.path.join(D, "foto.gramps"); V.exportar.a_gramps(v.arbol, x); import gzip, re
    b = gzip.decompress(open(x, "rb").read()).decode(); return re.sub(r' change="[0-9]+"', "", b)
from gramps.gen.db import DbTxn
from gramps.gen.lib import Note, Attribute, Media, MediaRef, PersonRef
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; E = V.editar; de = lambda t: A.buscar(t)[0][0]
def enlaces():
    malos = []
    for f in db.iter_families():
        for x in filter(None, (f.get_father_handle(), f.get_mother_handle())): f.handle in db.get_person_from_handle(x).get_family_handle_list() or malos.append(x)
        for c in f.get_child_ref_list(): f.handle in db.get_person_from_handle(c.ref).get_parent_family_handle_list() or malos.append(c.ref)
    for p in db.iter_people():
        for f in p.get_family_handle_list(): p.handle in (db.get_family_from_handle(f).get_father_handle(), db.get_family_from_handle(f).get_mother_handle()) or malos.append(p.handle)
        for f in p.get_parent_family_handle_list(): p.handle in [c.ref for c in db.get_family_from_handle(f).get_child_ref_list()] or malos.append(p.handle)
    return malos

def suelto():
    """Hechos, notas, fotos y citas que no usa nadie"""
    return sorted(h for k in ("event", "note", "media", "citation") for h in getattr(db, f"get_{k}_handles")() if not any(True for _ in db.find_backlink_handles(h)))
clara, andres, martin, irene, hugo, pablo, leo, jaime, oscar, elvira = map(de, ("clara valdorre", "andres valdorre", "martin escarpa", "irene escarpa", "hugo escarpa", "pablo serrel", "leo serrel", "jaime valdorre", "oscar valdorre", "elvira quintelar"))
# Una nota y una foto solo de Martín, otra nota compartida con Hugo, y Hugo lo menciona como padrino
with DbTxn("x", db) as t:
    ns = []
    for x in ("SOLO-MARTIN", "COMPARTIDA"): n = Note(x); db.add_note(n, t); ns.append(n.handle)
    m = Media(); m.set_path("/no/existe.jpg"); m.set_mime_type("image/jpeg"); db.add_media(m, t); g = db.get_person_from_handle(martin); g.add_note(ns[0]); g.add_note(ns[1]); r = MediaRef(); r.ref = m.handle; g.add_media_reference(r); db.commit_person(g, t)
    g = db.get_person_from_handle(hugo); g.add_note(ns[1]); r = PersonRef(); r.ref = martin; r.set_relation("Padrino"); g.add_person_ref(r); db.commit_person(g, t)
A.olvida(); v.centra(clara); ini, su0 = todo(), suelto()
def vuelve(que): w.deshace(); es(que + ": deshacer lo deja exactamente igual", (todo() == ini, enlaces()), (True, []))
def separa(h, tipo, x=None):
    c = next(c for c, _, _ in E.separaciones(A, h) if c[0] == tipo and (x is None or c[2] == x)); u, n = db.undodb.undo_count, A.total(); w.separa(h, c); app.processEvents(); es(f"{tipo}: un paso, nadie menos, enlaces bien", (db.undodb.undo_count, A.total(), enlaces(), suelto()), (u + 1, n, [], su0))
# La ventana
d = V.Quitar(w, clara); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); es("la principal no se quita; nada elegido", (d.radios["quitar"].isEnabled(), d.si.isEnabled(), d.clave()), (False, False, None)); es("opciones de Clara", len(E.separaciones(A, clara)), 5); d.close()
try: E.quita(A, clara); mal = True
except ValueError: mal = False
es("ni a la fuerza", (mal, todo() == ini), (False, True))
d = V.Quitar(w, martin); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios["quitar"].setChecked(True); tx = d.que.text(); es("explica lo que pasa", all(z in tx for z in ("2 notas", "1 foto", "Irene y Hugo se quedan solo con Clara", "no se tocan")) and "partido" not in tx, True); es("botón", (d.si.isEnabled(), d.si.text(), d.clave()), (True, "Quitar", "quitar")); d.close()
# Quitar
n = A.total(); w.separa(martin, "quitar"); app.processEvents(); es("Martín fuera", (A.total(), A.buscar("martin escarpa"), A.padres(irene), enlaces(), suelto()), (n - 1, [], (None, clara), [], su0)); es("su nota y su foto se van, la compartida se queda", (db.has_note_handle(ns[0]), db.has_media_handle(m.handle), db.has_note_handle(ns[1])), (False, False, True)); es("sin mención", db.get_person_from_handle(hugo).get_person_ref_list(), []); x = todo(); es("sin rastro en el fichero", "SOLO-MARTIN" in x or "Dueñal" in x, False)
es("la vista sigue", (v.foco, v.elegida in v.sitio), (clara, True)); vuelve("quitar")
v.centra(irene); w.separa(irene, "quitar"); app.processEvents(); es("quitar a la del centro vuelve a la principal", (v.foco, v.elegida, clara in v.sitio), (clara, clara, True)); vuelve("quitar centro")
es("parte el árbol", E._trozos(A, irene), 2); es("una hoja no parte", "partido" in E.que_pasa(A, leo)[1], False)
# Separar
v.centra(clara); separa(clara, "fuera", martin); es("hijos con Clara", (A.padres(irene), [x for x, _ in A.uniones(clara)]), ((None, clara), [None])); vuelve("fuera")
separa(clara, "fuera", clara); es("hijos con Martín", (A.padres(irene), A.uniones(clara)), ((martin, None), [])); vuelve("fuera 2")
separa(clara, "hijo", hugo); es("Hugo suelto", (A.padres(hugo), hugo in A.uniones(clara)[0][1], irene in A.uniones(clara)[0][1]), ((None, None), False, True)); vuelve("hijo")
separa(clara, "hijo", clara); es("Clara sin padres", (A.padres(clara), A.hermanos(clara), A.padres(jaime)), ((None, None), [], (andres, elvira))); vuelve("padres")
w.alta(leo, "pareja", (None, leo), dict(E.vacia(), nombre="Ada", sexo=0), (0, dict(fecha="2040", lugar="", detalle=""))); ada = v.elegida; x = db.get_number_of_events(); separa(leo, "deshacer"); es("unión sin hijos: fuera la boda", (A.uniones(leo), A.uniones(ada), db.get_number_of_events()), ([], [], x - 1)); w.deshace(); w.separa(ada, "quitar"); es("quitar a la pareja", (A.uniones(leo), db.get_number_of_events()), ([], x - 1)); w.deshace(); vuelve("alta")
w.alta(oscar, "hijo", (None, oscar), dict(E.vacia(), nombre="Teo", sexo=1)); teo = v.elegida; separa(oscar, "hijo", teo); es("sin familia vacía", A.persona(oscar).familias, []); w.deshace(); vuelve("hijo único")
# Todos, uno a uno: quitar y deshacer no estropea nada
for h in [x.handle for x in db.iter_people()]:
    if h != clara: n = A.total(); E.quita(A, h); assert (A.total(), enlaces(), suelto()) == (n - 1, [], su0), quien(h); A.deshacer()
es("los 27, uno a uno", todo() == ini, True); es("originales intactos tras quitar", (huella(V.puente.FAMILIA), huella(GED)), antes)
w.close(); print("PRUEBAS BIEN:", ok)
