"""Pruebas de guardar en PDF, sin enseñar ventana."""
import json, os, subprocess, sys, tempfile
D = os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V, papel as P
from gramps.gen.db import DbTxn
from gramps.gen.lib import Media, MediaRef
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt
from PySide6.QtGui import QColor, QImage
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0; AQUI = os.path.dirname(os.path.abspath(__file__))
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def lee(f): return json.loads(subprocess.run(["osascript", "-l", "JavaScript", AQUI + "/lee_pdf.js", f], capture_output=True, text=True, check=True).stdout)
junto = lambda t: "".join(t.split())  # PDFKit parte algunas palabras por el ajuste entre letras
def pdf(d, n):
    f = f"{D}/{n}.pdf"; es("se escribe " + n, d.escribe(f), True); r = lee(f); r["texto"] = junto(r["texto"]); return r
def dialogo(): d = P.Papel(w); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); return d
assert w.abre(V.puente.FAMILIA); A = v.arbol; clara = v.foco; de = lambda t: A.buscar(t)[0][0]; todos = lambda: {A.persona(h).nombre for h in v.sitio}
antes = (v.foco, v.elegida, v.visibles)
# Cada vista, entera y con su título
for i, (m, t) in enumerate(V.MODOS):
    w.modos.setCurrentIndex(i); d = dialogo(); r = pdf(d, m); es("nadie falta en " + m, [n for n in todos() if junto(n) not in r["texto"]], []); es("una hoja A4", sorted(r["hojas"][0]) + [len(r["hojas"])], [210, 297, 1]); es("sin botones", [x for x in ("+padre", "+madre", "Mostrar") if x in r["texto"]], []); es("título " + m, r["titulo"], {"completo": "Familia", "bloques": "Familia", "descendientes": "Descendientes"}.get(m, "Antepasados") + " de Clara Valdorre Quintelar"); es("sin datos del autor", [x for x in r["datos"] if x not in ("Creator", "Producer", "Title", "CreationDate", "ModDate")], [])
    es("leyenda", "JuliánValdorreOstal" in r["texto"].split("Quintelar", 1)[1], m != "descendientes" or "JuliánValdorreOstal" in r["texto"]) if m != "descendientes" else es("sin leyenda", d.hoja.leyenda, [])
# Papeles, orientación y hojas para pegar
w.modos.setCurrentIndex(4); d = dialogo(); d.papel.setCurrentIndex(2); r = pdf(d, "a2"); es("A2 apaisado", r["hojas"], [[594, 420]]); es("nada de repartir si no se pide", d.junta(), False); d.a4.setChecked(True); col, fil, a, b, tum = d.hoja.trozos(); r = pdf(d, "a2-hojas"); es("hojas para pegar", (len(r["hojas"]), {tuple(sorted(x)) for x in r["hojas"]}), (col * fil, {(210, 297)})); es("cubren todo", a * col >= d.hoja.w and b * fil >= d.hoja.h, True); es("numeradas", (f"Fila1de{fil},hoja1de{col}." in r["texto"], f"Fila{fil}de{fil},hoja{col}de{col}." in r["texto"]), (True, True)); es("lo dice", d.nota.text().startswith(f"{col * fil} hojas A4"), True)
d.papel.setCurrentIndex(0); es("en A4 no se reparte", (d.junta(), d.a4.isEnabled()), (False, False)); d.papel.setCurrentIndex(5); r = pdf(d, "medida"); es("a medida", [abs(r["hojas"][0][0] - d.hoja.w) < 2, abs(r["hojas"][0][1] - d.hoja.h) < 2, d.junta()], [True, True, False]); d.a4.setChecked(False); d.papel.setCurrentIndex(4); es("A0", pdf(d, "a0")["hojas"][0], [1189, 841])
for i in range(len(P.PAPELES)): h = d._hoja(i); es(f"cabe en {P.PAPELES[i][0]}", h.dibujo.left() >= P.BORDE and h.dibujo.top() >= P.BORDE + h.tit - .01 and h.dibujo.right() <= h.w - P.BORDE and h.dibujo.bottom() <= h.h - h.pie - P.BORDE + .01, True)
# Huecos
d.papel.setCurrentIndex(0); d.hue.setChecked(True); t = pdf(d, "huecos")["texto"]; es("huecos para escribir", ("padre" in t, "madre" in t, "+padre" in t), (True, True, False)); d.hue.setChecked(False)
# Título propio, sin título y larguísimo
d.tit.setText("Los míos & <b>más</b>"); d._escrito(""); d.viv.setCurrentIndex(1); es("respeta el mío", pdf(d, "mio")["titulo"], "Los míos & <b>más</b>"); d.tit.setText(""); d.pon(); r = pdf(d, "sin"); es("sin título", (d.hoja.tit, "Antepasados" in r["texto"]), (0, False)); d.tit.setText("La familia " * 30); d.pon(); f = d.hoja._f(d.hoja.tit * 6, V.QFont.DemiBold, d.hoja.titulo, 1000); es("el largo cabe", P.QFontMetricsF(f).horizontalAdvance(d.hoja.titulo) <= 1010, True)
# Personas vivas y lo privado: ni en el texto ni en el fichero
w.modos.setCurrentIndex(0); vivos = [h for h in v.sitio if P.exportar.viven(A.db)(h)]; es("hay vivos y muertos", 0 < len(vivos) < len(v.sitio), True); d = dialogo(); d.viv.setCurrentIndex(1); r = pdf(d, "nombre"); es("vivos sin fechas", ([h for h in vivos if f"{A.persona(h).nace}–" in r["texto"]], "Hugo" in r["texto"], "1929–2004" in r["texto"]), ([], True, True)); d.viv.setCurrentIndex(2); r = pdf(d, "nada"); es("sin nombres de vivos", [A.persona(h).nombre for h in vivos if junto(A.persona(h).nombre + A.persona(h).apellido) in r["texto"]], []); es("salen como vivas", r["texto"].count("Personaviva"), len(vivos)); es("ni en el título", r["titulo"], "Árbol familiar"); es("los muertos sí", "Andrés" in r["texto"], True)
rosa = de("rosa bremosa"); es("Rosa sale", "Rosa" in r["texto"], True)
with DbTxn("x", A.db) as tx: p = A.db.get_person_from_handle(rosa); p.set_privacy(True); A.db.commit_person(p, tx)
d = dialogo(); d.viv.setCurrentIndex(2); r = pdf(d, "privada"); es("lo privado, tampoco", ("1903" in r["texto"], "RosaBremosa" in r["texto"]), (False, False)); es("en pantalla sigue igual", (A.persona(vivos[0]).nace is not None, A.persona(rosa).nombre), (True, "Rosa")); w.deshace()
# Con foto; al ocultar vivos no sale
im = QImage(900, 900, QImage.Format_RGB32); im.fill(QColor("#c02020")); im.save(D + "/f.jpg", "JPG", 95)
with DbTxn("x", A.db) as tx:
    m = Media(); m.set_path(D + "/f.jpg"); m.set_mime_type("image/jpeg"); A.db.add_media(m, tx); p = A.db.get_person_from_handle(clara); x = MediaRef(); x.set_reference_handle(m.handle); p.add_media_reference(x); A.db.commit_person(p, tx)
A._p.clear(); v.cambiado(); foto = lambda n: open(f"{D}/{n}.pdf", "rb").read().count(b"/Subtype /Image"); d = dialogo(); pdf(d, "foto"); es("lleva la foto", foto("foto") > 0, True); d.viv.setCurrentIndex(1); pdf(d, "sinfoto"); es("y sin foto", foto("sinfoto"), 0); es("ni su ruta", b"f.jpg" in open(D + "/foto.pdf", "rb").read(), False)
# Si falla, lo que había se queda como estaba
f = D + "/a2.pdf"; bueno = open(f, "rb").read(); os.makedirs(D + "/cerrada"); os.replace(f, D + "/cerrada/a2.pdf"); f = D + "/cerrada/a2.pdf"; os.chmod(D + "/cerrada", 0o500)
try: d.escribe(f); fallo = False
except OSError: fallo = True
os.chmod(D + "/cerrada", 0o700); es("avisa del fallo", fallo, True); es("intacto", open(f, "rb").read() == bueno, True); es("sin restos", os.listdir(D + "/cerrada"), ["a2.pdf"]); QApplication.restoreOverrideCursor()
# Una rama encendida se guarda como se ve; un árbol de una persona; sin colores; letra grande
w.modos.setCurrentIndex(4); w.leyenda.elige(1); d = dialogo(); es("rama encendida", d.lam.resalta, 1); pdf(d, "rama"); w.leyenda.elige(None); w.pon_pref("colores", 0); d = dialogo(); es("sin colores ni leyenda", d.hoja.leyenda, []); pdf(d, "gris"); w.pon_pref("colores", 1); w.pon_pref("letra_arbol", 160); pdf(dialogo(), "grande"); w.pon_pref("letra_arbol", 100); v.centra(de("ramón valdorre")); d = dialogo(); es("una sola persona", (d.lam.visibles, junto("Ramón") in pdf(d, "solo")["texto"]), (1, True)); v.vuelve()
# Aviso de letra pequeña, y la ventana como estaba
w.modos.setCurrentIndex(0); d = dialogo(); es("letra en puntos", 4 < d.hoja.letra() < 8, True); d.lam.contenido = d.lam.contenido.adjusted(-900, -900, 900, 900); d.pon(); es("avisa y propone", "costará leerla" in d.nota.text() and "En A" in d.nota.text(), True)
v.ver_todo(); es("la ventana no cambia", (v.papel, v.foco, v.visibles), (False, clara, antes[2])); es("sin tocar el árbol", A.persona(clara).nombre, "Clara"); w.close(); print("PRUEBAS BIEN:", ok)
