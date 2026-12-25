"""Pruebas de añadir parientes, sin enseñar ventana."""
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
# Añadir parientes
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; de = lambda t: A.buscar(t)[0][0]; clara = de("clara valdorre"); w._principal(clara); v.centra(clara); inicio = todo()
def anade(h, rel, nombre, k=0, **mas):
    d = V.Anadir(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios[rel].setChecked(True); d.cual.setCurrentIndex(k); d.nom.setText(nombre)
    for c, x in mas.items(): {"nace": lambda: d.hechos[0]["fecha"].setText(x), "boda": lambda: d.boda["fecha"].setText(x), "union": lambda: d.tipo_union.setCurrentIndex(x), "ap1": lambda: d.ap1.setText(x)}[c]()
    u0 = db.undodb.undo_count; textos = [d.cual.itemText(i) for i in range(d.cual.count())]; w.alta(h, d.rel, d.opcion(), d.nuevo(), d.union()); d.close(); es(f"{nombre}: un solo paso", db.undodb.undo_count, u0 + 1); app.processEvents()
    n = v.elegida; es(f"{nombre}: a la vista", n in v.sitio and v.viewport().rect().contains(v.mapFromScene(v.sitio[n])), True); return n, textos
def ficha(n): p = A.persona(n); return p.nombre, p.apellido, p.sexo
d = V.Anadir(w, clara); es("sin elegir no se añade", (d.si.isEnabled(), d.radios["padre"].isEnabled(), d.radios["madre"].isEnabled(), d.radios["hijo"].isEnabled()), (False, False, False, True)); d.close()
# El «+» con un clic de verdad, y fuera de él no salta
abiertas = []; v.anade.disconnect(); v.anade.connect(abiertas.append); nodo = next(i for i in v.items() if isinstance(i, V.Nodo) and i.h == clara); v.centerOn(nodo)
for p in (nodo._mas(), QPointF(0, v.M.med)): QTest.mouseClick(v.viewport(), Qt.LeftButton, Qt.NoModifier, v.mapFromScene(nodo.mapToScene(p))); QTest.qWait(30); nodo = next(i for i in v.items() if isinstance(i, V.Nodo) and i.h == clara)
es("el + abre una vez", abiertas, [clara]); v.anade.connect(w.anade)
hj, t = anade(clara, "hija", "Sara", nace="1985"); es("hija", ficha(hj), ("Sara", "Escarpa Valdorre", 0)); es("hija, padres", [quien(x) for x in A.padres(hj)], ["Martín Escarpa Dueñal", "Clara Valdorre Quintelar"]); es("hija, en su orden", [A.persona(x).nombre for x in A.uniones(clara)[0][1]], ["Irene", "Sara", "Hugo"]); es("hija, colores", v.tonos.de(hj), ((0, 1, 2, 3), True))
bodas, t = anade(clara, "pareja", "Luis", ap1="Prado", boda="3 de mayo de 2001"); es("segundas nupcias", t, ["Nueva unión (segundas nupcias u otra pareja)"]); es("dos uniones", [quien(x) for x, _ in A.uniones(clara)], ["Martín Escarpa Dueñal", "Luis Prado"]); es("la boda", [x[:3] for x in A.hechos(bodas)], [(2001, "3 mayo 2001", "Matrimonio")]); es("sin tocar la primera", len(A.uniones(clara)[0][1]), 3)
h2, t = anade(clara, "hijo", "Pedro", k=1); es("hijo del segundo", (t, ficha(h2)), (["Con Martín Escarpa Dueñal", "Con Luis Prado", "Con otra persona, sin indicar"], ("Pedro", "Prado Valdorre", 1)))
h3, t = anade(clara, "hijo", "Juan", k=2); es("hijo sin el otro padre", A.padres(h3), (None, clara))
o, t = anade(clara, "pareja", "Raúl", k=0, union=2); es("completa la unión", (t[0], A.padres(h3)), ("Es el otro padre o madre de Juan", (o, clara)))
b, t = anade(clara, "hermano", "Tomás", nace="1960"); es("hermano", (ficha(b), A.padres(b) == A.padres(clara), v.tonos.de(b)), (("Tomás", "Valdorre Quintelar", 1), True, ((0, 1, 2, 3), False)))
m, t = anade(clara, "hermana", "Eva", k=1); es("media hermana", (ficha(m)[1], A.padres(m)), ("Valdorre", (A.padres(clara)[0], None))); es("sin cambiar a los padres de Clara", [quien(x) for x in A.padres(clara)], ["Andrés Valdorre Bremosa", "Elvira Quintelar Landas"])
v.centra(clara); pilar = de("pilar tejal"); pa, _ = anade(pilar, "padre", "Blas"); es("padre", (ficha(pa), A.padres(pilar), v.tonos.de(pa)), (("Blas", "Tejal", 1), (pa, None), ((1,), False)))
ma, _ = anade(pilar, "madre", "Rita"); es("madre, en la misma familia", (ficha(ma), A.padres(pilar), len(db.get_person_from_handle(pilar).get_parent_family_handle_list())), (("Rita", "Soto", 0), (pa, ma), 1))
martin = de("martin escarpa"); h, _ = anade(martin, "hermana", "Nora"); es("hermana sin padres apuntados", (A.hermanos(martin), A.padres(h)), ([h], (None, None))); pd, _ = anade(h, "padre", "Gil"); es("y luego su padre", A.padres(martin), (pd, None))
es("no se puede un segundo padre", V.editar.opciones(A, martin, "padre"), [])
es("la media hermana, junto a los demás", (A.medios(clara), v.tonos.de(m)), ([m], ((0, 1), True))); v.centra(clara); es("y a la vista", m in v.sitio, True)
fin = todo(); [w.deshace() for _ in range(11)]; es("deshacer las once lo deja exactamente igual", (todo() == inicio, v.arbol.total(), v.foco in v.sitio), (True, 28, True)); [w.deshace(True) for _ in range(11)]; es("y rehacer también", (todo() == fin, A.total()), (True, 39))
# Lo añadido, comprobado con el propio Gramps: cada enlace, en los dos sentidos
def enlaces():
    malos = []
    for f in db.iter_families():
        for x in filter(None, (f.get_father_handle(), f.get_mother_handle())): f.handle in db.get_person_from_handle(x).get_family_handle_list() or malos.append(x)
        for c in f.get_child_ref_list(): f.handle in db.get_person_from_handle(c.ref).get_parent_family_handle_list() or malos.append(c.ref)
    for p in db.iter_people():
        for f in p.get_family_handle_list(): p.handle in (db.get_family_from_handle(f).get_father_handle(), db.get_family_from_handle(f).get_mother_handle()) or malos.append(p.handle)
        for f in p.get_parent_family_handle_list(): p.handle in [c.ref for c in db.get_family_from_handle(f).get_child_ref_list()] or malos.append(p.handle)
    return malos
es("enlaces en los dos sentidos", enlaces(), []); w.escribe(os.path.join(D, "s.ged"), dict(vivos=True, adn=True, privado=True, fotos=False)); assert w.abre(os.path.join(D, "s.ged")); es("ida y vuelta por GEDCOM", (v.arbol.total(), len(v.arbol.buscar("sara escarpa valdorre"))), (39, 1))
es("originales intactos tras añadir", (huella(V.puente.FAMILIA), huella(GED)), antes)
w.close(); print("PRUEBAS BIEN:", ok)
