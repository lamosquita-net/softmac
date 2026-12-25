"""Pruebas de unir a quien ya está, sin enseñar ventana."""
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
# Unir a quien ya está en el árbol
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; de = lambda t: A.buscar(t)[0][0]; clara = de("clara valdorre"); ini = todo()
def anade(h, rel, nombre, k=0, **mas):
    d = V.Anadir(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios[rel].setChecked(True); d.cual.setCurrentIndex(k); d.nom.setText(nombre)
    for c, x in mas.items(): {"nace": lambda: d.hechos[0]["fecha"].setText(x), "boda": lambda: d.boda["fecha"].setText(x), "union": lambda: d.tipo_union.setCurrentIndex(x), "ap1": lambda: d.ap1.setText(x)}[c]()
    u0 = db.undodb.undo_count; textos = [d.cual.itemText(i) for i in range(d.cual.count())]; w.alta(h, d.rel, d.opcion(), d.nuevo(), d.union()); d.close(); es(f"{nombre}: un solo paso", db.undodb.undo_count, u0 + 1); app.processEvents()
    n = v.elegida; es(f"{nombre}: a la vista", n in v.sitio and v.viewport().rect().contains(v.mapFromScene(v.sitio[n])), True); return n, textos
def enlaces():
    malos = []
    for f in db.iter_families():
        for x in filter(None, (f.get_father_handle(), f.get_mother_handle())): f.handle in db.get_person_from_handle(x).get_family_handle_list() or malos.append(x)
        for c in f.get_child_ref_list(): f.handle in db.get_person_from_handle(c.ref).get_parent_family_handle_list() or malos.append(c.ref)
    for p in db.iter_people():
        for f in p.get_family_handle_list(): p.handle in (db.get_family_from_handle(f).get_father_handle(), db.get_family_from_handle(f).get_mother_handle()) or malos.append(p.handle)
        for f in p.get_parent_family_handle_list(): p.handle in [c.ref for c in db.get_family_from_handle(f).get_child_ref_list()] or malos.append(p.handle)
    return malos
def une(h, rel, x, k=0, union=None):
    d = V.Anadir(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios[rel].setChecked(True); d.ya.setChecked(True); d.texto.setText(A.nombre_de(x)); fila = next(i for i in range(d.gente.count()) if d.gente.item(i).data(Qt.UserRole) == x); d.gente.setCurrentRow(fila); d.cual.setCurrentIndex(k)
    es(f"unir {rel}: se puede", (d.si.isEnabled(), d.motivo.text(), d.quien()), (True, "", x)); u0 = db.undodb.undo_count; n = A.total(); w.alta(h, d.rel, d.opcion(), d.nuevo(), d.union(), d.quien()); d.close(); app.processEvents(); es(f"unir {rel}: un paso, nadie nuevo, a la vista", (db.undodb.undo_count, A.total(), x in v.sitio), (u0 + 1, n, True))
def no(h, rel, x, texto, k=0): m = V.editar.impide(A, h, rel, V.editar.opciones_con(A, h, rel, x)[k][0], x); es(f"no {rel}: {texto}", texto in m, True)
leo, hugo, pablo, martin, nuria, ramon, oscar = map(de, ("leo serrel", "hugo escarpa", "pablo serrel", "martin escarpa", "nuria valdorre", "ramon valdorre", "oscar valdorre"))
no(clara, "pareja", clara, "misma persona"); no(clara, "pareja", martin, "ya figuran como pareja"); no(ramon, "padre", leo, "desciende de"); no(ramon, "padre", clara, "figura como mujer"); no(clara, "hijo", hugo, "padre y madre"); no(leo, "hijo", ramon, "desciende de"); no(clara, "hermana", leo, "figura como hombre"); no(clara, "hermano", leo, "ya tiene padres"); no(leo, "hermano", clara, "figura como mujer")
d = V.Anadir(w, clara); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios["pareja"].setChecked(True); d.ya.setChecked(True); es("sin elegir a nadie no se une", d.si.isEnabled(), False); d.texto.setText("martin escarpa"); d.gente.setCurrentRow(0); es("motivo a la vista", ("ya figuran" in d.motivo.text(), d.si.isEnabled()), (True, False)); d.close()
une(nuria, "pareja", oscar); es("boda entre parientes", [x for x, _ in A.uniones(nuria)], [oscar]); v.centra(leo); v.ver_todo()
w.deshace(); une(martin, "hermano", pablo); es("hermanos sin padres", (A.hermanos(martin), A.padres(pablo)), ([pablo], (None, None)))
p1, _ = anade(pablo, "padre", "Elías"); es("padre de los dos", A.padres(martin), (p1, None)); w.deshace(); w.deshace(); es("como al principio", todo() == ini, True)
s1, _ = anade(martin, "padre", "Saúl"); une(pablo, "padre", s1); es("el mismo padre, otra unión", (A.padres(pablo)[0], pablo in A.medios(martin) + A.hermanos(martin)), (s1, True))
ol, _ = anade(hugo, "hermana", "Olga", k=1); k1, _ = anade(ol, "hijo", "Iván"); une(pablo, "hijo", k1); es("completa a sus padres", set(A.padres(k1)), {pablo, ol})
k2, _ = anade(ol, "hija", "Alba", k=1); es("hija aparte", set(A.padres(k2)), {ol, None}); no(pablo, "hija", k2, "ya figuran como pareja")
es("enlaces en los dos sentidos, tras unir", enlaces(), []); es("originales intactos tras unir", (huella(V.puente.FAMILIA), huella(GED)), antes)
w.close(); print("PRUEBAS BIEN:", ok)
