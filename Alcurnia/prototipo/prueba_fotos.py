"""Pruebas de las fotos y de la ventana de fuentes, sin enseñar ventana."""
import gzip, hashlib, os, re, sys, tempfile
AR = list(sys.argv); os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V, fotos as F, fuentes as U
from PySide6.QtWidgets import QApplication, QLabel, QPushButton
from PySide6.QtCore import Qt, QPoint, QMimeData, QUrl
from PySide6.QtGui import QImage, QPainter, QColor, QImageWriter
from PySide6.QtTest import QTest
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0; D = V.puente.DATOS; E = V.editar
huella = lambda r: hashlib.sha256(open(r, "rb").read()).hexdigest()
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def todo():
    x = os.path.join(D, "foto.gramps"); V.exportar.a_gramps(v.arbol, x); return re.sub(r' change="[0-9]+"', "", gzip.decompress(open(x, "rb").read()).decode())
# Fotos inventadas: gris, con un cuadro rojo donde estaría la cara (20-40 % a lo ancho, 10-40 % a lo alto)
P = os.path.join(D, "mis fotos"); os.makedirs(P)
def dibuja(n, giro=None, W=800, H=600):
    i = QImage(W, H, QImage.Format_RGB32); i.fill(QColor("gray")); g = QPainter(i); g.fillRect(int(W * .2), int(H * .1), int(W * .2), int(H * .3), QColor("red")); g.end(); r = os.path.join(P, n); q = QImageWriter(r)
    assert q.write(i), q.errorString()
    if giro:  # la marca que pone la cámara (EXIF, 1 a 8)
        x = b"Exif\0\0MM\0*\0\0\0\x08\0\x01\x01\x12\0\x03\0\0\0\x01\0" + bytes([giro]) + b"\0\0\0\0\0\0"; b = open(r, "rb").read(); open(r, "wb").write(b[:2] + b"\xff\xe1" + (len(x) + 2).to_bytes(2, "big") + x + b[2:])
    return r
una, dos, girada = dibuja("una ñ.jpg"), dibuja("dos.png"), dibuja("girada.jpg", 6); originales = {r: huella(r) for r in (una, dos, girada)}
rojo = lambda c: c.red() > 200 and c.green() < 60
def es_roja(img): return all(rojo(img.pixelColor(int(img.width() * a), int(img.height() * b))) for a in (.1, .5, .9) for b in (.1, .5, .9))
# El giro, ida y vuelta, en los ocho casos posibles
r0 = (20, 10, 40, 40); es("giros", [F.torcido(F.derecho(r0, t), t) for t in range(8)], [r0] * 8); es("se ve derecha", (F.lee(girada).width(), F.lee(girada).height()), (600, 800))
for r in (una, dos, girada): es("recorte en su sitio " + os.path.basename(r), es_roja(F.miniatura(r, r0)), True)
es("los ocho giros de una cámara", [es_roja(F.miniatura(dibuja(f"g{k}.jpg", k), r0)) for k in range(1, 9)], [True] * 8); es("de verdad giran", sorted(F._vuelta(os.path.join(P, f"g{k}.jpg")) for k in range(1, 9)), list(range(8)))
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; de = lambda t: A.buscar(t)[0][0]; clara, martin = de("clara valdorre"), de("martin escarpa"); v.centra(clara); ini = todo()
def abre(h, n=()):
    d = F.Fotos(w, h, n); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); return d
def guarda(d, h):
    u = db.undodb.undo_count; w.guarda_fotos(h, d.viejo, d.nuevo()); d.close(); app.processEvents(); return db.undodb.undo_count - u
d = abre(clara); es("vacía", ("Todavía no hay fotos" in d.pie.text(), d.nuevo() == d.viejo, d.fuera.isEnabled(), guarda(d, clara), todo() == ini), (True, True, False, 0, True))
d = abre(clara, [una, dos, una, "/no/es/foto.txt"]); es("dos y sin repetir", (d.lista.count(), d.lista.currentRow()), (2, 0)); d.titulo.setText("En la playa"); d._titula("En la playa")
# Recortar arrastrando con el ratón, y mover el recorte
q = d.foto; e, o = q._escala(), q._origen(); W, H = q.img.width(), q.img.height(); pt = lambda x, y: QPoint(round(o.x() + x * W * e), round(o.y() + y * H * e))
QTest.mousePress(q, Qt.LeftButton, Qt.NoModifier, pt(.5, .5)); QTest.mouseMove(q, pt(.6, .55)); QTest.mouseMove(q, pt(.7, .6)); QTest.mouseRelease(q, Qt.LeftButton, Qt.NoModifier, pt(.7, .6)); r = d.fotos[0]["rect"]; es("cuadrado arrastrado", (abs(r[0] - 50) < 2, abs(r[2] - 70) < 2, abs((r[2] - r[0]) * W - (r[3] - r[1]) * H) < .02 * 100 * W), (True, True, True))
QTest.mousePress(q, Qt.LeftButton, Qt.NoModifier, pt(.6, .6)); QTest.mouseMove(q, pt(.3, .3)); QTest.mouseRelease(q, Qt.LeftButton, Qt.NoModifier, pt(.3, .3)); m = d.fotos[0]["rect"]; es("se mueve entero", (abs(m[0] - 20) < 2, abs((m[2] - m[0]) - (r[2] - r[0])) < 2), (True, True)); QTest.mouseClick(q, Qt.LeftButton, Qt.NoModifier, pt(.95, .95)); es("un clic no lo estropea", d.fotos[0]["rect"], m)
d.sin_recorte(); es("foto entera", (d.fotos[0]["rect"], d.entera.isEnabled()), (None, False)); d.fotos[0]["rect"] = r0
es("un paso", guarda(d, clara), 1); p = A.persona(clara); es("sale en el árbol", (p.foto, F.cara(p, 256) is not None), ((una, r0), True)); con = todo(); es("título y tipo", [(m.get_description(), m.get_mime_type()) for m in sorted(db.iter_media(), key=lambda m: m.get_path())], [("", "image/png"), ("En la playa", "image/jpeg")]); w.deshace(); es("deshacer", todo() == ini, True); w.deshace(True); es("rehacer", todo() == con, True)
# Otra delante, la misma foto en dos personas, y quitarla de una
d = abre(clara); d.lista.setCurrentRow(1); d.primera(); es("la primera es la del árbol", guarda(d, clara) and A.persona(clara).foto[0], dos); d = abre(martin, [una]); guarda(d, martin); es("compartida, no repetida", (db.get_number_of_media(), E.fotos(A, martin)[0]["titulo"]), (2, "En la playa")); es("cada uno con su recorte", (E.fotos(A, martin)[0]["rect"], E.fotos(A, clara)[1]["rect"]), (None, r0))
d = abre(clara); d.lista.setCurrentRow(1); d.quita(); d.quita(); guarda(d, clara); es("quitadas", (E.fotos(A, clara), db.get_number_of_media(), A.persona(martin).foto[0], A.persona(clara).foto), ([], 1, una, None)); es("ficheros intactos", {r: huella(r) for r in originales}, originales)
# Si el fichero se mueve: se sigue viendo la pequeña, y se puede decir dónde está
F.cara(A.persona(martin), 256); F._caras.clear(); nueva = os.path.join(P, "movida.jpg"); os.rename(una, nueva); es("se sigue viendo", F.cara(A.persona(martin), 256) is not None, True); d = abre(martin); es("lo dice", ("No se encuentra" in d.pie.text(), d.donde.isVisible(), d.ver.isEnabled(), d.foto.isEnabled()), (True, True, False, False)); d.cambia_sitio(nueva); guarda(d, martin); es("recolocada", (A.persona(martin).foto[0], db.get_number_of_media()), (nueva, 1))
g = os.path.join(D, "a.ged"); V.exportar.a_gedcom(A, g, vivos=True); s = open(g, encoding="utf-8-sig").read(); es("GEDCOM sin fotos por defecto", "movida" in s or "En la playa" in s, False); V.exportar.a_gedcom(A, g, vivos=True, fotos=True); s = open(g, encoding="utf-8-sig").read(); es("con fotos, si se pide", "movida.jpg" in s, True)
a = os.path.join(P, "falsa.jpg"); open(a, "w").write("no soy una foto"); d = abre(clara, [a]); es("no es una imagen", "No se ha podido leer" in d.pie.text(), True); d.close()
grande = dibuja("grande.jpg", W=9000, H=7000); import time; t = time.time(); F.miniatura(grande); es("63 megapíxeles, rápido", time.time() - t < 2, True)
if sys.platform == "darwin":
    import subprocess; h = os.path.join(P, "iphone.heic")
    if subprocess.run(["sips", "-s", "format", "heic", dos, "--out", h], capture_output=True).returncode == 0 and os.path.exists(h): es("foto de iPhone", es_roja(F.miniatura(h, r0)), True)
# --- La ventana de fuentes
def pon(h, titulo, pag, donde="persona"):
    x = E.datos(A, h); n = E.copias.deepcopy(x); f = dict(id=None, titulo=titulo, pagina=pag, fiable=2, privado=False)
    (n["apuntes"]["persona"] if donde == "persona" else next(y for y in n["hechos"] if y["tipo"] == donde))["fuentes"].append(f); E.guarda(A, h, x, n)
u = U.Fuentes(w); es("sin fuentes", ("aún no tiene fuentes" in u.quien_t.text(), u.si.isEnabled()), (True, False)); u.close()
pon(clara, "Padrón", "hoja 1"); pon(martin, "Padrón", "hoja 2"); pon(clara, "Libro", "f. 3", "Matrimonio"); pon(clara, "Padron de 1950", "")
def ventana():
    u = U.Fuentes(w); u.setAttribute(Qt.WA_DontShowOnScreen); u.cambiado.connect(lambda t: v.cambiado()); u.show(); app.processEvents(); return u
def pica(u, t): u.lista.setCurrentRow(next(i for i in range(u.lista.count()) if u.lista.item(i).text().startswith(t))); app.processEvents()
u = ventana(); es("la lista", [u.lista.item(i).text() for i in range(u.lista.count())], ["Libro   (1)", "Padrón   (2)", "Padron de 1950   (1)"]); es("la boda es de los dos", [u.quien.item(i).text() for i in range(u.quien.count())], ["Clara Valdorre Quintelar: Matrimonio, f. 3", "Martín Escarpa Dueñal: Matrimonio, f. 3"])
u.busca.setText("padron 19"); es("buscar sin acentos", u.lista.count(), 1); u.busca.clear(); pica(u, "Libro"); ini = todo()
for k, x in (("autor", "Parroquia"), ("archivo", "Archivo Diocesano"), ("signatura", "Caja 4")): u.c[k].setText(x)
es("a medias no se cambia de fuente", (u.lista.isEnabled(), u.si.isEnabled(), u.no.isEnabled()), (False, True, True)); u.guarda(); es("guardada", (E.datos_fuente(A, u.h), u.lista.isEnabled()), (dict(titulo="Libro", autor="Parroquia", publicacion="", archivo="Archivo Diocesano", signatura="Caja 4"), True)); w.deshace(); es("deshacer fuente", todo() == ini, True); w.deshace(True); u.carga()
pica(u, "Padrón "); u.c["archivo"].setText("archivo diocesano"); u.guarda(); es("el mismo archivo", db.get_number_of_repositories(), 1); u.c["archivo"].setText("Archivo Municipal"); u.guarda(); es("el otro no cambia", sorted(r.get_name() for r in db.iter_repositories()), ["Archivo Diocesano", "Archivo Municipal"]); u.c["archivo"].setText(""); u.guarda(); es("el archivo sin uso se va", [r.get_name() for r in db.iter_repositories()], ["Archivo Diocesano"])
# Unir: al poner el título de otra
u.c["autor"].setText("Ayuntamiento"); u.guarda(); pica(u, "Padron de 1950"); u.c["autor"].setText("Otro autor"); u.guarda(); u.c["titulo"].setText("PADRÓN"); es("avisa", (u.si.text(), "pasan a ser una" in u.pie.text()), ("Guardar y unir", True)); antes = todo(); n = db.undodb.undo_count; u.guarda(); es("unidas, un paso", (db.undodb.undo_count - n, db.get_number_of_sources(), u.n), (1, 2, 3)); s = db.get_source_from_handle(u.h); es("nada se pierde", (s.get_title(), s.get_author(), [db.get_note_from_handle(x).get() for x in s.get_note_list()]), ("PADRÓN", "Otro autor", ["De la fuente repetida que se unió a esta. Autor: Ayuntamiento"])); w.deshace(); es("deshacer unir", todo() == antes, True); w.deshace(True)
# Repetidas que ya venían en el fichero, y quitar la que no usa nadie
from gramps.gen.db import DbTxn
from gramps.gen.lib import Source
with DbTxn("x", db) as t:
    for x in ("Libro", "libro", "Suelta"): s = Source(); s.set_title(x); db.add_source(s, t)
A.olvida(); u.carga(); u.lista.setCurrentRow(next(i for i in range(u.lista.count()) if u.lista.item(i).text() == "Libro   (1)")); es("ofrece unir", (u.unir.isVisible(), "Hay 3 fuentes" in u.pie.text(), u.fuera.isVisible()), (True, True, False)); u.guarda(True); es("unidas las tres", sorted(s.get_title() for s in db.iter_sources()), ["Libro", "PADRÓN", "Suelta"])
pica(u, "Suelta"); es("se puede quitar", u.fuera.isVisible(), True); u.quita(); es("quitada", sorted(s.get_title() for s in db.iter_sources()), ["Libro", "PADRÓN"])
try: E.quita_fuente(A, u.h); mal = True
except ValueError: mal = False
es("la que se usa, no", mal, False); ido = []; u.ve.connect(ido.append); pica(u, "Libro"); u._ir(u.quien.item(0)); es("ir a la persona", ido, [clara])
es("sin título no", (lambda u: (pica(u, "Libro"), u.c["titulo"].setText(" "), u.si.isEnabled())[2])(ventana()), False)
# El árbol de ejemplo de Gramps, con cientos de fuentes: todo abre y nada cambia
assert w.abre(V.puente.EJEMPLO); A = v.arbol; db = A.db; u = ventana(); n = db.undodb.undo_count
for i in range(0, u.lista.count(), max(1, u.lista.count() // 40)): u.lista.setCurrentRow(i); assert u.nuevo() == u.viejo
es("fuentes de ejemplo", (u.lista.count() == db.get_number_of_sources(), db.undodb.undo_count), (True, n)); u.close(); con = [p.handle for p in db.iter_people() if p.get_media_list()]; mal = 0
for h in con: d = F.Fotos(w, h); mal += d.nuevo() != d.viejo; d.deleteLater()
es(f"{len(con)} personas con fotos, iguales", (len(con) > 0, mal), (True, 0)); w.close(); print("PRUEBAS BIEN:", ok)
