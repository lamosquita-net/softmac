"""Pruebas de documentos y de lo que dice cada fuente, sin enseñar ventana."""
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
from gramps.gen.lib import NoteType
P = os.path.join(D, "mis papeles"); os.makedirs(P)
def papel(n, t):
    r = os.path.join(P, n); open(r, "wb").write(t); return r
pdf, txt, otro = papel("partida ñ.pdf", b"%PDF-1.4 inventado"), papel("carta.txt", b"Querida hermana"), papel("padron.pdf", b"%PDF-1.4 otro"); originales = {r: huella(r) for r in (pdf, txt, otro)}
nace = lambda h: next(y for y in E.datos(A, h)["hechos"] if y["clase"] == "nace")
def fila_nace(d): return next(f for f in d.hechos if f["x"]["clase"] == "nace")["apuntes"]
v.centra(clara); ini = todo(); medios = db.get_number_of_media(); notas = db.get_number_of_notes()
# Una fuente con lo que dice el documento y dos ficheros
d = ficha(clara); f = fila_nace(d).pon("fuentes"); f["titulo"].setText("Registro Civil de Lugo"); f["dice"].setPlainText("  En Lugo, a tres de mayo,\nnació una niña.\n"); f["adjunta"]([pdf, txt, pdf, "/no/existe.pdf"])
es("dos documentos, sin repetir", [os.path.basename(y["ruta"]) for y in f["docs"]], ["partida ñ.pdf", "carta.txt"]); es("un solo paso", guarda(d, clara), 1); con = todo(); c = nace(clara)["fuentes"][0]
es("lo guardado", (c["dice"], [y["ruta"] for y in c["docs"]], c["textos"]), ("En Lugo, a tres de mayo,\nnació una niña.", [pdf, txt], []))
cita = db.get_citation_from_handle(c["id"]); n = db.get_note_from_handle(cita.get_note_list()[0]); es("es el texto de la fuente", n.get_type() == NoteType.SOURCE_TEXT, True)
es("tipo y título de los ficheros", sorted((m.get_description(), m.get_mime_type()) for m in db.iter_media())[-2:], [("carta", "text/plain"), ("partida ñ", "application/pdf")]); es("ficheros intactos", {r: huella(r) for r in originales}, originales)
t = texto(); es("la ficha lo enseña", ["Dice: «En Lugo, a tres de mayo," in t, sorted(b.text() for b in w.panel.findChildren(QPushButton) if b.text().startswith("Abrir "))], [True, ["Abrir carta.txt", "Abrir partida ñ.pdf"]])
d = ficha(clara); fila_nace(d).abre(); es("abrir y guardar sin tocar", (d.nuevo() == d.viejo, guarda(d, clara), todo() == con), (True, 0, True))
w.deshace(); es("deshacer", (todo() == ini, db.get_number_of_media(), db.get_number_of_notes()), (True, medios, notas)); w.deshace(True); es("rehacer", todo() == con, True)
# Corregir el texto: la misma nota. El mismo fichero en otra fuente: no se repite
d = ficha(clara); f = fila_nace(d).filas["fuentes"][0]; f["dice"].setPlainText("En Lugo, a tres de mayo de 1950,\nnació una niña."); g = d.apuntes["persona"].pon("fuentes"); g["dice"].setPlainText("Solo el texto"); g["adjunta"]([pdf, otro]); es("un paso", guarda(d, clara), 1)
c = nace(clara)["fuentes"][0]; cita = db.get_citation_from_handle(c["id"]); es("corregido en la misma nota", (c["dice"], cita.get_note_list()[0] == n.handle, db.get_number_of_notes()), ("En Lugo, a tres de mayo de 1950,\nnació una niña.", True, notas + 2))
x = E.datos(A, clara)["apuntes"]["persona"]["fuentes"][0]; es("fuente solo con texto", (x["titulo"], x["dice"], [os.path.basename(y["ruta"]) for y in x["docs"]]), ("Fuente sin título", "Solo el texto", ["partida ñ.pdf", "padron.pdf"])); es("tres ficheros, no cuatro", db.get_number_of_media(), medios + 3)
# Compartida con otra persona: se cambia aquí y no allí
with DbTxn("x", db) as t:
    p = db.get_person_from_handle(irene); p.add_citation(c["id"]); db.commit_person(p, t)
A.olvida(); d = ficha(clara); f = fila_nace(d).filas["fuentes"][0]; f["dice"].setPlainText("Otra lectura"); d._quita(None, None) if False else None; f["docs"].pop(0); es("un paso", guarda(d, clara), 1); i = A.apuntes(db.get_person_from_handle(irene))["fuentes"][0]; c = nace(clara)["fuentes"][0]
es("aquí cambia y allí no", (c["dice"], [os.path.basename(y["ruta"]) for y in c["docs"]], i["dice"], len(i["docs"])), ("Otra lectura", ["carta.txt"], "En Lugo, a tres de mayo de 1950,\nnació una niña.", 2))
# Quitar el texto y los ficheros: no queda nada suelto, y los ficheros siguen en su sitio
d = ficha(clara); f = fila_nace(d).filas["fuentes"][0]; f["dice"].setPlainText("  "); f["docs"].clear(); guarda(d, clara); c = nace(clara)["fuentes"][0]; es("quitados", (c["dice"], c["docs"], suelto()), ("", [], [])); es("ficheros intactos", {r: huella(r) for r in originales}, originales)
es("la carta sigue por la otra", sorted(os.path.basename(m.get_path()) for m in db.iter_media())[-3:], ["carta.txt", "padron.pdf", "partida ñ.pdf"])
# Si el fichero se mueve, lo dice
os.rename(otro, otro + ".movido"); v.elige(martin); app.processEvents(); v.elige(clara); app.processEvents(); es("no se encuentra", "No se encuentra el documento" in texto(), True); os.rename(otro + ".movido", otro)
# GEDCOM: el texto sale; los ficheros, solo si se pide
g = os.path.join(D, "a.ged"); V.exportar.a_gedcom(A, g, vivos=True); s = open(g, encoding="utf-8-sig").read(); es("GEDCOM", ("Solo el texto" in s, "padron.pdf" in s), (True, False)); V.exportar.a_gedcom(A, g, vivos=True, fotos=True); es("con ficheros, si se pide", "padron.pdf" in open(g, encoding="utf-8-sig").read(), True)
# Documentos de la persona, en la ventana de fotos
import fotos as F
from PySide6.QtGui import QColor, QImage
def abre(h, n=()):
    d = F.Fotos(w, h, n); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); return d
def guarda_f(d, h):
    u = db.undodb.undo_count; w.guarda_fotos(h, d.viejo, d.nuevo()); d.close(); app.processEvents(); return db.undodb.undo_count - u
foto = os.path.join(P, "cara.png"); q = QImage(200, 200, QImage.Format_RGB32); q.fill(QColor("gray")); assert q.save(foto)
d = abre(martin, [pdf, foto, pdf, "/no/existe.doc", os.path.join(D, "a.ged")]); es("un documento y una foto", [(os.path.basename(x["ruta"]), x["imagen"]) for x in d.fotos], [("partida ñ.pdf", False), ("cara.png", True)]); d.lista.setCurrentRow(0); app.processEvents()
es("dice que es un documento", ("Es un documento" in d.pie.text(), d.ver.isEnabled(), d.arbol_b.isEnabled(), d.foto.img.isNull()), (True, True, False, True)); d.titulo.setText("Partida de nacimiento"); d._titula("Partida de nacimiento"); n0 = db.get_number_of_media(); es("un paso", guarda_f(d, martin), 1)
es("la del árbol es la foto", (A.persona(martin).foto[0], [x["imagen"] for x in E.fotos(A, martin)]), (foto, [False, True])); es("el mismo fichero no se repite", db.get_number_of_media(), n0 + 1)
es("dibujo con la clase de fichero", F.icono(pdf, 80).isNull(), False); v.elige(martin); app.processEvents(); es("la ficha", "Fotos y documentos" in texto(), True)
d = abre(martin); d.lista.setCurrentRow(0); d.quita(); guarda_f(d, martin); es("quitado de la persona, sigue en la fuente", ([x["imagen"] for x in E.fotos(A, martin)], any(m.get_path().endswith("partida ñ.pdf") for m in db.iter_media()), suelto()), ([True], True, []))
es("ficheros intactos", {r: huella(r) for r in originales}, originales); es("originales intactos", (huella(V.puente.FAMILIA), huella(V.puente.EJEMPLO)), origen); w.close(); print("PRUEBAS BIEN:", ok)
