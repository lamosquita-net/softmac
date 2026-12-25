"""Pruebas automáticas, sin enseñar ventana."""
import hashlib, os, sys, tempfile
os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V
from trazado import MODOS
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt, QPoint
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
assert w.abre(V.puente.FAMILIA); app.processEvents()
es("principal", quien(v.foco), "Clara Valdorre Quintelar"); es("a la vista", v.visibles, 23)
es("segundo apellido sin acento", [n for _, n in v.arbol.buscar("peruel")], ["Inés Landas Perúel", "Amparo Perúel"]); es("dos apellidos", v.arbol.buscar("quintelar val")[0][1], "Clara Valdorre Quintelar"); es("nada", v.arbol.buscar("zzz"), [])
# Un clic de ratón de verdad en «+ 1 hermano» y en el «–» que lo cierra
def pulsa(que, h):
    b = next(i for i in v.items() if isinstance(i, V.Boton) and (i.que, i.h) == (que, h)); v.centerOn(b); QTest.mouseClick(v.viewport(), Qt.LeftButton, Qt.NoModifier, v.mapFromScene(b.sceneBoundingRect().center())); QTest.qWait(20)
padre = v.arbol.padres(v.foco)[0]; n = v.visibles
pulsa("origen", padre); es("abre hermanos", v.visibles, n + 1); pulsa("origen", padre); es("cierra padres y hermanos a la vez", v.visibles, n - 6); pulsa("origen", padre); es("y los abre a la vez", v.visibles, n + 1); v.recoge(); es("recoge", v.visibles, n)
es("un solo mando por persona", max(sum(1 for i in v.items() if isinstance(i, V.Boton) and i.que == "origen" and i.h == h) for h in v.sitio), 1)
pulsa("hijos", v.foco); es("oculta hijos", v.visibles, n - 5); pulsa("hijos", v.foco); es("muestra hijos", v.visibles, n)
x = v.sitio[padre]; v.centerOn(x); p = v.mapFromScene(x); QTest.mouseClick(v.viewport(), Qt.LeftButton, Qt.NoModifier, p); es("elige", v.elegida, padre)
QTest.mouseDClick(v.viewport(), Qt.LeftButton, Qt.NoModifier, p); QTest.qWait(20); es("doble clic centra", v.foco, padre); v.vuelve(); es("atrás", quien(v.foco), "Clara Valdorre Quintelar")
w.gen["arriba"].setValue(5); es("cinco arriba", v.visibles > n, True); w.gen["arriba"].setValue(0); w.gen["abajo"].setValue(0); es("cero generaciones", v.visibles, 4)
w.gen["arriba"].setValue(3); w.gen["abajo"].setValue(2)
for i in range(len(MODOS)):
    w.modos.setCurrentIndex(i); app.processEvents(); v.grab()
    if MODOS[i][0] == "abanico": continue  # tiene su propia prueba
    # Nadie encima de nadie
    c = [a.sceneBoundingRect().adjusted(8, 12, -8, -12) for a in v.items() if isinstance(a, V.Nodo)]
    es("sin solapes en " + MODOS[i][1], sum(a.intersects(b) for k, a in enumerate(c) for b in c[k + 1:]), 0)
w.modos.setCurrentIndex(0)
for clave, x in (("letra_arbol", 180), ("letra_arbol", 80), ("letra_ventana", 180), ("colores", 0), ("letra_arbol", 100), ("letra_ventana", 115), ("colores", 1)):
    w.pon_pref(clave, x); app.processEvents(); w.grab()
w.vista.arbol.pon_principal(padre)
assert w.abre(GED); app.processEvents(); es("GEDCOM, personas", v.arbol.total(), 28); es("GEDCOM, empieza por", quien(v.foco), "Leo Serrel Escarpa")
hechos = v.arbol.hechos(v.arbol.buscar("tomás valdorre")[0][0]); es("GEDCOM, oficio", any("Carpintero de ribera" in t[3] for t in hechos), True)
assert w.abre(V.puente.FAMILIA); es("recuerda la principal", v.foco, padre)
malo = os.path.join(V.puente.DATOS, "malo.ged"); open(malo, "w").write("esto no es un GEDCOM\n")
try: w.abre(malo); fallo = False
except Exception: fallo = True
es("fichero malo rechazado", fallo, True); es("y sigue el árbol anterior", v.arbol.total(), 28)
es("originales intactos", (huella(V.puente.FAMILIA), huella(GED)), antes)
w.a_inicio(); es("inicio", v.foco, padre); w._principal(v.arbol.buscar("clara valdorre")[0][0])
# Rueda: de ratón clásico, de ratón suave (como el Magic Mouse), con inercia y con Cmd
from PySide6.QtGui import QWheelEvent, QDropEvent
from PySide6.QtCore import QMimeData, QPointF, QUrl
def rueda(pix, ang, mod=Qt.NoModifier, fase=Qt.NoScrollPhase):
    p = QPointF(200, 200); k = v.transform().m11(); QApplication.sendEvent(v.viewport(), QWheelEvent(p, QPointF(v.viewport().mapToGlobal(QPoint(200, 200))), QPoint(0, pix), QPoint(0, ang), Qt.NoButton, mod, fase, False)); return round(v.transform().m11() / k, 3)
es("rueda acerca", rueda(0, 120) > 1, True); es("rueda aleja", rueda(0, -120) < 1, True); es("rueda suave", rueda(20, 40, fase=Qt.ScrollUpdate) > 1, True)
es("inercia no", rueda(20, 40, fase=Qt.ScrollMomentum), 1); es("Cmd mueve", rueda(0, 120, Qt.ControlModifier), 1); w.pon_pref("rueda", 0); es("al revés", rueda(0, 120), 1); w.pon_pref("rueda", 1)
# Ramas
v.centra(v.arbol.buscar("clara valdorre")[0][0]); ramas = {quien(i.h): i.ramas for i in v.items() if isinstance(i, V.Nodo)}
es("padre, dos colores", ramas["Andrés Valdorre Bremosa"], (0, 1)); es("madre, los otros", ramas["Elvira Quintelar Landas"], (2, 3)); es("bisabuelo", ramas["Bruno Bremosa Alcor"], (1,)); es("hija, cuatro y gris", (ramas["Irene Escarpa Valdorre"], v.tonos.de(v.arbol.buscar("irene escarpa")[0][0])[1]), ((0, 1, 2, 3), True)); es("hermano, cuatro", v.tonos.de(v.arbol.buscar("jaime valdorre")[0][0]), ((0, 1, 2, 3), False)); es("yerno gris", ramas["Pablo Serrel Abadal"], ()); es("hermana del padre", v.tonos.de(v.arbol.buscar("teresa valdorre")[0][0]), ((0, 1), False))
QTest.mouseClick(w.leyenda.botones[2], Qt.LeftButton); vivos = {quien(i.h) for i in v.items() if isinstance(i, V.Nodo) and i.ramas == (2,) and not i.apagado}; es("resalta la rama", vivos, {"Mateo Quintelar Roncal", "Esteban Quintelar Mours", "Luisa Roncal Bayón"})
es("a la vista", v.viewport().rect().adjusted(-3, -3, 3, 3).contains(v.mapFromScene(v.de_rama[2]).boundingRect()), True); QTest.mouseClick(w.leyenda.botones[2], Qt.LeftButton); es("todas otra vez", v.resalta, None)
# Soltar un fichero en la ventana
m = QMimeData(); m.setUrls([QUrl.fromLocalFile(GED)]); w.dropEvent(QDropEvent(QPointF(9, 9), Qt.CopyAction, m, Qt.LeftButton, Qt.NoModifier)); QTest.qWait(50); es("soltar .ged", w.windowTitle(), "Familia Valdorre"); es("en la lista", len(V.puente.importados()), 2)
# Exportar: se añaden datos delicados a la copia y se mira el fichero
assert w.abre(V.puente.FAMILIA); db = v.arbol.db
from gramps.gen.db import DbTxn
from gramps.gen.lib import Attribute, Event, EventRef, Media, MediaRef, Note, PersonRef
def per(t): return db.get_person_from_handle(v.arbol.buscar(t)[0][0])
def nota(t, texto, tipo="General"):
    n = Note(texto); n.set_type(tipo); db.add_note(n, t); return n.handle
def attr(k, x, priv=False):
    a = Attribute(); a.set_type(k); a.set_value(x); a.set_privacy(priv); return a
with DbTxn("x", db) as t:
    p = per("julián valdorre"); p.add_note(nota(t, "NOTA-NORMAL de Julián")); p.add_note(nota(t, "Se hizo una prueba de ADN en 1970 ZZADN1")); p.add_attribute(attr("Color de ojos", "OJOS-VERDES")); p.add_attribute(attr("_ADN haplogrupo", "ZZADN2")); p.add_attribute(attr("Secreto", "ZZPRIV1", True))
    r = PersonRef(); r.set_reference_handle(per("mateo quintelar").handle); r.set_relation("DNA"); r.add_note(nota(t, "ZZADN3,1,2,3", "DNA segments")); p.add_person_ref(r)
    e = Event(); e.set_type("Prueba de ADN"); e.set_description("ZZADN4"); db.add_event(e, t); er = EventRef(); er.ref = e.handle; p.add_event_ref(er)
    o = Media(); o.set_path("/Users/alguien/ZZFOTO.jpg"); o.set_mime_type("image/jpeg"); o.set_description("Retrato"); db.add_media(o, t); mr = MediaRef(); mr.ref = o.handle; p.add_media_reference(mr); db.commit_person(p, t)
    p = per("clara valdorre"); p.add_note(nota(t, "ZZVIVA1 cosas de Clara")); p.add_attribute(attr("Teléfono", "ZZVIVA2")); db.commit_person(p, t)
D = V.puente.DATOS
def saca(**q):
    f = os.path.join(D, "s.ged"); w.escribe(f, dict(dict(vivos=False, adn=False, privado=False, fotos=False), **q)); return open(f, encoding="utf-8-sig").read()
x = saca()
es("nada delicado", [z for z in ("ZZ", "Clara", "Irene", "Vera", "/Users/", D) if z in x], []); es("sí lo normal", all(z in x for z in ("NOTA-NORMAL", "OJOS-VERDES", "Julián", "Carpintero de ribera")), True); es("no quita personas", x.count(" INDI\n"), 28)
es("con ADN", all(f"ZZADN{i}" in saca(adn=True) for i in (1, 2, 3, 4)), True); y = saca(vivos=True); es("con vivos", "ZZVIVA1" in y and "ZZVIVA2" in y and "Clara" in y and "ZZADN" not in y and "ZZPRIV" not in y, True)
y = saca(privado=True); es("con privado", "ZZPRIV1" in y and "ZZADN" not in y, True); es("con fotos", "ZZFOTO" in saca(fotos=True), True)
es("el árbol no cambia al exportar", [a.get_privacy() for a in per("julián valdorre").get_attribute_list()].count(True), 1)
g = os.path.join(D, "s.gramps"); w.escribe(g, None); viejo = open(g, "rb").read(); es("copia completa", all(z.encode() in __import__("gzip").decompress(viejo) for z in ("ZZADN1", "ZZADN2", "ZZADN3", "ZZADN4", "ZZPRIV1", "ZZVIVA1", "ZZFOTO")), True)
saca(vivos=True); assert w.abre(os.path.join(D, "s.ged")); es("el GEDCOM se vuelve a abrir", v.arbol.total(), 28); assert w.abre(g); es("la copia se vuelve a abrir", v.arbol.total(), 28)
es("sin restos a medias", [z for z in os.listdir(D) if "a-medias" in z], [])
d = V.Exportar(w); es("por defecto no sale nada", d.opciones(), dict(vivos=False, adn=False, privado=False, fotos=False)); d.close()
es("originales intactos otra vez", (huella(V.puente.FAMILIA), huella(GED)), antes)
from PySide6.QtGui import QFileOpenEvent
f = V.Ficheros(w); f.lista = True; es("abrir desde el Finder", (f.eventFilter(app, QFileOpenEvent(GED)), w.windowTitle()), (True, "Familia Valdorre"))
# Editar
from PySide6.QtCore import Qt as Q
E = V.editar
for t, bien in (("21 de junio de 1855", "21 junio 1855"), ("21-6-1855", "21 junio 1855"), ("h. 1850", "hacia 1850"), ("sobre 1850", "hacia 1850"), ("junio de 1855", "junio 1855"), ("antes de 1900", "antes de 1900"), ("entre 1850 y 1860", "entre 1850 y 1860"), ("setiembre de 1901", "septiembre 1901")): es(t, E.entiende(t), (True, bien))
es("fecha mala", [E.entiende(t)[0] for t in ("ni idea", "31/02/1900")], [False, False])
def todo():
    x = os.path.join(D, "foto.gramps"); V.exportar.a_gramps(v.arbol, x); import gzip, re
    b = gzip.decompress(open(x, "rb").read()).decode(); return re.sub(r' change="[0-9]+"', "", b)
assert w.abre(V.puente.FAMILIA); db = v.arbol.db; h = v.arbol.buscar("clara valdorre")[0][0]; v.centra(h); al_abrir = todo()
def abre(): d = V.Editar(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); return d
def guarda(d): w.guarda(h, d.viejo, d.nuevo()); d.close()
d = abre(); es("sin tocar, nada cambia", d.nuevo() == d.viejo, True); n0 = db.undodb.undo_count; guarda(d); es("y no se guarda nada", db.undodb.undo_count, n0)
d = abre(); d.nom.setText("Clara María"); d.ap2.setText("Quintelar Nuevo"); nace = d.hechos[0]; nace["fecha"].setText("3 de mayo de 1958"); nace["lugar"].setText("MONTELUN"); d.murio.setChecked(True)
boda = next(f for f in d.hechos if f["x"]["con"]); boda["lugar"].setText("Pueblo Nuevo"); est = next(f for f in d.hechos if f["x"]["tipo"] == "Estudia Historia"); d._quita(d.hechos, est)
d._hecho(d.caja_h, d._vacio("")); d.hechos[-1]["tipo"].setCurrentText("Residencia"); d.hechos[-1]["fecha"].setText("1990")
d.extras[0]["valor"].setText("Archivera jefa"); fam = d.viejo["familias"][0][0]
from PySide6.QtWidgets import QVBoxLayout
d._extra(QVBoxLayout(), dict(de=h, i=None, tipo="", valor="", privado=False)); d.extras[-1]["tipo"].setCurrentText("Color de ojos"); d.extras[-1]["valor"].setText("Verdes"); d.extras[-1]["privado"].setChecked(True)
d._extra(QVBoxLayout(), dict(de=fam, i=None, tipo="", valor="", privado=False)); d.extras[-1]["tipo"].setCurrentText("Casa familiar"); d.extras[-1]["valor"].setText("La del puente")
n_ev, n_lu = db.get_number_of_events(), db.get_number_of_places(); guarda(d); p = v.arbol.persona(h)
es("nombre y apellidos", (p.nombre, p.apellido, p.muerto, p.nace), ("Clara María", "Valdorre Quintelar Nuevo", True, 1958)); es("un solo paso", db.undodb.undo_count, n0 + 1)
x = E.datos(v.arbol, h); q = {y["clase"] or y["tipo"]: y for y in x["hechos"]}
es("nacimiento", (q["nace"]["fecha"], q["nace"]["lugar"]), ("3 mayo 1958", "Montelún")); es("boda", q["Matrimonio"]["lugar"], "Pueblo Nuevo"); es("hechos", ("Estudia Historia" in q, "Residencia" in q, "muere" in q), (False, True, True))
es("extras", [(y["tipo"], y["valor"], y["privado"]) for y in x["extras"]], [("Ocupación", "Archivera jefa", False), ("Teléfono", "ZZVIVA2", False), ("Color de ojos", "Verdes", True), ("Casa familiar", "La del puente", False)])
es("reutiliza lugares", db.get_number_of_places(), n_lu + 1); es("no deja hechos sueltos", db.get_number_of_events(), n_ev + 1)
es("copia de seguridad", sum(len(f) for _, _, f in os.walk(os.path.join(D, "copias"))) >= 1, True); f = os.path.join(D, "copias", os.path.basename(v.arbol.carpeta)); f = os.path.join(f, os.listdir(f)[0]); es("la copia es la de antes", b"Clara Mar" in __import__("gzip").decompress(open(f, "rb").read()), False)
despues = todo(); w.deshace(); es("deshacer lo deja exactamente igual", todo() == al_abrir, True); w.deshace(True); es("rehacer lo repite exactamente", todo() == despues, True)
w.deshace(); w.deshace(); w.deshace(); es("no se deshace la importación", v.arbol.total(), 28); w.deshace(True)
# Datos de familia: ida y vuelta por GEDCOM
saca(vivos=True, privado=True); assert w.abre(os.path.join(D, "s.ged")); h = v.arbol.buscar("clara maria")[0][0]; es("GEDCOM, datos de familia", v.arbol.extras(h)[-1][1], [("Casa familiar", "La del puente", False)])
# Lo que no se ve en la hoja se conserva: notas, fuentes, prefijos
assert w.abre(V.puente.EJEMPLO); db = v.arbol.db; h = next(x.handle for x in db.iter_people() if x.get_citation_list() and x.get_note_list() and x.get_birth_ref() and db.get_event_from_handle(x.get_birth_ref().ref).get_citation_list())
def oculto(): g = db.get_person_from_handle(h); return g.get_citation_list(), g.get_note_list(), db.get_event_from_handle(g.get_birth_ref().ref).get_citation_list(), g.get_media_list()[:1] and g.get_media_list()[0].ref
o = oculto(); d = abre(); es("ejemplo, sin tocar", d.nuevo() == d.viejo, True); d.hechos[0]["fecha"].setText("1801"); d.nom.setText("Prueba"); guarda(d); es("conserva notas y fuentes", oculto(), o); es("y cambia el año", v.arbol.persona(h).nace, 1801)
mal = [x.handle for k, x in enumerate(db.iter_people()) if k % 9 == 0 and (lambda e: e.nuevo() != e.viejo or e.deleteLater())(V.Editar(w, x.handle))]; es("240 hojas abiertas sin cambiar nada solas", mal, [])
es("originales intactos al final", (huella(V.puente.FAMILIA), huella(GED)), antes)
w.close(); print("PRUEBAS BIEN:", ok)
