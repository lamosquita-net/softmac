"""Pruebas de notas y fuentes, sin enseñar ventana."""
import gzip, hashlib, os, re, sys, tempfile
os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V
from PySide6.QtWidgets import QApplication, QLabel, QPushButton
from PySide6.QtCore import Qt
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
huella = lambda r: hashlib.sha256(open(r, "rb").read()).hexdigest(); origen = huella(V.puente.FAMILIA), huella(V.puente.EJEMPLO)
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
D = V.puente.DATOS; E = V.editar
def todo():
    x = os.path.join(D, "foto.gramps"); V.exportar.a_gramps(v.arbol, x); return re.sub(r' change="[0-9]+"', "", gzip.decompress(open(x, "rb").read()).decode())
from gramps.gen.db import DbTxn
from gramps.gen.lib import Note, StyledText, StyledTextTag, StyledTextTagType, Citation, Source
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; de = lambda t: A.buscar(t)[0][0]; clara, martin, irene = de("clara valdorre"), de("martin escarpa"), de("irene escarpa")
def ficha(h):
    d = V.Editar(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); return d
def guarda(d, h):
    u = db.undodb.undo_count; n = d.nuevo(); w.guarda(h, d.viejo, n); d.deleteLater(); app.processEvents(); return db.undodb.undo_count - u
def texto(): return "\n".join(q.text() for q in w.panel.widget().findChildren(QLabel))
suelto = lambda: [h for k in ("event", "note", "media", "citation") for h in getattr(db, f"get_{k}_handles")() if not any(True for _ in db.find_backlink_handles(h))]
v.centra(clara); ini = todo()
# Abrir y guardar sin tocar no cambia nada
d = ficha(clara); es("sin tocar", (d.nuevo() == d.viejo, guarda(d, clara), todo() == ini), (True, 0, True))
# Poner fuente y nota en el nacimiento, en el nombre, en la persona y en la familia
d = ficha(clara); na = next(f for f in d.hechos if f["x"]["clase"] == "nace")["apuntes"]
f = na.pon("fuentes"); f["titulo"].setText("Registro Civil de  Lugo"); f["pagina"].setText("Tomo 3, folio 12"); f["fiable"].setCurrentIndex(3); n = na.pon("notas"); n["texto"].setPlainText("La partida dice\nque nació de noche.\n")
f = d.apuntes["nombre"].pon("fuentes"); f["titulo"].setText("registro civil de lugo"); es("avisa de que ya está o es nueva", f["w"].findChild(QLabel).text(), "")
n = d.apuntes["persona"].pon("notas"); n["texto"].setPlainText("Nota <b>reservada</b>"); n["privado"].setChecked(True); d.apuntes["persona"].pon("notas"); d.apuntes["persona"].pon("fuentes")  # las vacías no cuentan
fam = d.viejo["familias"][0][0]; f = d.apuntes[fam].pon("fuentes"); f["titulo"].setText("Libro de familia"); f["pagina"].setText("https://ejemplo.invalid/libro?p=1.")
es("un solo paso", guarda(d, clara), 1); con = todo()
es("una sola fuente con ese título", sorted(s.get_title() for s in db.iter_sources()), ["Libro de familia", "Registro Civil de Lugo"]); es("tres citas y dos notas", (db.get_number_of_citations(), db.get_number_of_notes()), (3, 2))
x = E.datos(A, clara); h = next(y for y in x["hechos"] if y["clase"] == "nace"); es("lo guardado", ([(y["titulo"], y["pagina"], y["fiable"]) for y in h["fuentes"]], [y["texto"] for y in h["notas"]], [(y["texto"], y["privado"]) for y in x["apuntes"]["persona"]["notas"]], x["apuntes"]["persona"]["fuentes"]), ([("Registro Civil de Lugo", "Tomo 3, folio 12", 3)], ["La partida dice\nque nació de noche."], [("Nota <b>reservada</b>", True)], []))
t = texto(); es("la ficha lo enseña", [z in t for z in ("Fuente: Registro Civil de Lugo, Tomo 3, folio 12. Fiabilidad alta", "Nota: La partida dice", "Nota <b>reservada</b>  (privada)", "Notas y fuentes del nombre", "Notas y fuentes de la familia con Martín")], [True] * 5); es("enlace", [b.toolTip() for b in w.panel.findChildren(QPushButton) if b.text() == "Abrir ejemplo.invalid"], ["https://ejemplo.invalid/libro?p=1"])
es("también en la pareja", "Libro de familia" in (v.elige(martin), app.processEvents(), texto())[2], True)
w.deshace(); es("deshacer lo deja igual", todo() == ini, True); w.deshace(True); es("rehacer", todo() == con, True)
# Privado fuera del GEDCOM; lo demás de un fallecido, dentro
g = os.path.join(D, "a.ged"); V.exportar.a_gedcom(A, g, vivos=True); s = open(g, encoding="utf-8-sig").read(); es("GEDCOM", ("reservada" in s, "Registro Civil de Lugo" in s, "Tomo 3, folio 12" in s, "nació de noche" in s), (False, True, True, True)); V.exportar.a_gedcom(A, g); s = open(g, encoding="utf-8-sig").read(); es("de los vivos, nada", "Lugo" in s or "nació de noche" in s, False)
# Compartida: se cambia aquí y no allí
c = h["fuentes"][0]["id"]; nota = h["notas"][0]["id"]
with DbTxn("x", db) as t:
    p = db.get_person_from_handle(irene); p.add_citation(c); p.add_note(nota); db.commit_person(p, t)
A.olvida(); d = ficha(clara); na = next(f for f in d.hechos if f["x"]["clase"] == "nace")["apuntes"]; es("avisa", "También está en 1 sitio más" in na.filas["fuentes"][0]["w"].findChildren(QLabel)[-1].text(), True)
na.filas["fuentes"][0]["pagina"].setText("Folio 99"); na.filas["notas"][0]["texto"].setPlainText("Otra cosa"); es("un paso", guarda(d, clara), 1); i = A.apuntes(db.get_person_from_handle(irene)); h = next(y for y in E.datos(A, clara)["hechos"] if y["clase"] == "nace")
es("aquí cambia y allí no", (h["fuentes"][0]["pagina"], h["notas"][0]["texto"], i["fuentes"][0]["pagina"], i["notas"][0]["texto"]), ("Folio 99", "Otra cosa", "Tomo 3, folio 12", "La partida dice\nque nació de noche.")); ids = [x.get_gramps_id() for x in db.iter_citations()]; es("números sin repetir", len(ids), len(set(ids)))
# Cambiar el título: si la fuente es solo de aquí se renombra; si no, otra o una que ya hay
d = ficha(clara); a = d.apuntes[fam]; s0 = db.get_citation_from_handle(a.a["fuentes"][0]["id"]).get_reference_handle(); a.filas["fuentes"][0]["titulo"].setText("Libro de familia de 1999"); guarda(d, clara); es("renombra la suya", (db.get_source_from_handle(s0).get_title(), db.get_number_of_sources()), ("Libro de familia de 1999", 2))
d = ficha(clara); f = d.apuntes["nombre"].filas["fuentes"][0]; f["titulo"].setText("Padrón de 1999"); guarda(d, clara); es("la compartida no se renombra", sorted(s.get_title() for s in db.iter_sources()), ["Libro de familia de 1999", "Padrón de 1999", "Registro Civil de Lugo"])
d = ficha(clara); f = d.apuntes["nombre"].filas["fuentes"][0]; f["titulo"].setText("REGISTRO CIVIL DE LUGO"); es("dice que ya está", "Ya está en el árbol" in f["w"].findChildren(QLabel)[-1].text(), True); guarda(d, clara); es("usa la que hay", E.datos(A, clara)["apuntes"]["nombre"]["fuentes"][0]["titulo"], "Registro Civil de Lugo")
# Quitar: la que solo era suya se va, la compartida se queda; nada suelto
d = ficha(clara); na = next(f for f in d.hechos if f["x"]["clase"] == "nace")["apuntes"]; d._quita(na.filas["fuentes"], na.filas["fuentes"][0]); na.filas["notas"][0]["texto"].setPlainText("  "); u = todo(); es("quitar, un paso", guarda(d, clara), 1); h = next(y for y in E.datos(A, clara)["hechos"] if y["clase"] == "nace"); es("quitadas y nada suelto", (h["fuentes"], h["notas"], suelto(), db.has_citation_handle(c), db.has_note_handle(nota)), ([], [], [], True, True)); w.deshace(); es("deshacer quitar", todo() == u, True)
# Un hecho nuevo con fuente, y quitarlo entero
d = ficha(irene); d._hecho(d.caja_h, d._vacio("")); q = d.hechos[-1]; q["tipo"].setCurrentText("Bautismo"); q["apuntes"].pon("notas")["texto"].setPlainText("Padrinos: nadie"); f = q["apuntes"].pon("fuentes"); f["pagina"].setText("folio 1"); b = todo(); guarda(d, irene); y = next(y for y in E.datos(A, irene)["hechos"] if y["tipo"] == "Bautismo"); es("hecho nuevo con todo", (y["fuentes"][0]["titulo"], y["notas"][0]["texto"]), ("Fuente sin título", "Padrinos: nadie"))
d = ficha(irene); d._quita(d.hechos, next(f for f in d.hechos if f["x"]["tipo"] == "Bautismo")); guarda(d, irene); es("se va con sus notas", suelto(), [])
# Alguien nuevo con fuente, y la boda con fuente
d = V.Anadir(w, irene); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios["pareja"].setChecked(True); d.nom.setText("Bruno"); d.boda["fecha"].setText("2020"); d.boda["apuntes"].pon("fuentes")["titulo"].setText("Acta de boda"); d.apuntes["persona"].pon("notas")["texto"].setPlainText("Lo contó su tía"); w.alta(irene, d.rel, d.opcion(), d.nuevo(), d.union(), None); x = E.datos(A, de("bruno")); es("alta con nota y boda con fuente", (x["apuntes"]["persona"]["notas"][0]["texto"], [y["fuentes"][0]["titulo"] for y in x["hechos"] if y["fuentes"]]), ("Lo contó su tía", ["Acta de boda"]))
# Negritas y enlaces que se conservan al corregir otra parte
n = Note(); n.set_styledtext(StyledText("uno dos tres cuatro", [StyledTextTag(StyledTextTagType.BOLD, True, [(4, 7)]), StyledTextTag(StyledTextTagType.ITALIC, True, [(13, 19)])]))
def marcas(): return [n.get()[a:b] for t in n.get_styledtext().get_tags() for a, b in t.ranges]
E._texto(n, "uno dos y pico tres cuatro"); es("negritas en su sitio", (n.get(), marcas()), ("uno dos y pico tres cuatro", ["dos", "cuatro"])); E._texto(n, "uno cuatro"); es("al borrar un trozo", marcas(), ["cuatro"]); E._texto(n, ""); es("vacía", (n.get(), marcas()), ("", []))
for a, b in (("aaa", "aa"), ("aa", "aaaa"), ("", "x"), ("abab", "ab")): n = Note(a); E._texto(n, b); es("texto repetido", n.get(), b)
# Nada queda aplastado al añadir filas
from PySide6.QtWidgets import QLineEdit
d = ficha(clara)
for _ in range(3): d.hechos[0]["apuntes"].pon("fuentes"); d.apuntes["persona"].pon("notas")["texto"].setPlainText("a\nb\nc")
for _ in range(6): app.processEvents()
es("filas enteras", [x.text() for k in (QPushButton, QLineEdit) for x in d.findChildren(k) if x.isVisible() and type(x.parent()).__name__ != "QComboBox" and x.height() < x.minimumSizeHint().height() - 1], []); d.close()
# El árbol de ejemplo de Gramps: todas las fichas entran y salen iguales, con muchas notas y fuentes de verdad
assert w.abre(V.puente.EJEMPLO); A = v.arbol; db = A.db; app.processEvents(); con = [p.handle for p in db.iter_people() if p.get_citation_list() or p.get_note_list()]; muestra = con[:: max(1, len(con) // 60)]; mal = 0
for h in muestra:
    d = ficha(h)
    for a in list(d.apuntes.values()) + [f["apuntes"] for f in d.hechos]: a.abre()
    mal += d.nuevo() != d.viejo; w.panel.muestra(A, h, ((), False)); d.close(); d.deleteLater()
es(f"{len(muestra)} fichas de ejemplo, iguales", (len(muestra) > 30, mal), (True, 0))
es("originales intactos", (huella(V.puente.FAMILIA), huella(V.puente.EJEMPLO)), origen); w.close(); print("PRUEBAS BIEN:", ok)
