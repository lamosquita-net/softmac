"""Pinta la ventana en un PNG sin enseñarla ni robar el foco. fotografia.py SALIDA ARBOL [oscuro] [acciones]"""
import os, sys, time
A = list(sys.argv); os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import ventana as V
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt
app = QApplication(["x"])
w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); w.abre({"ejemplo": V.puente.EJEMPLO, "familia": V.puente.FAMILIA}.get(A[2], A[2])); app.processEvents()
for x in A[3:]:
    if x.startswith("ver="): w.vista.centra(w.vista.arbol.buscar(x[4:])[0][0])
    if x.startswith("busca="): w.busca.setText(x[6:])
    if x.startswith("modo="): w.modos.setCurrentIndex(int(x[5:]))
    if x.startswith("letra="): w.pon_pref("letra_arbol", int(x[6:]))
    if x == "pref": d = V.Preferencias(w); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); d.grab().save(A[1] + ".pref.png")
    if x.startswith("rama="): w.leyenda.elige(int(x[5:]))
    if x == "exportar": d = V.Exportar(w); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); d.grab().save(A[1] + ".exp.png")
    if x == "editar": d = V.Editar(w, w.vista.elegida); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); d.grab().save(A[1] + ".ed.png")
    if x == "quitar": d = V.Quitar(w, w.vista.elegida); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios["quitar"].setChecked(True); app.processEvents(); d.grab().save(A[1] + ".qu.png")
    if x.startswith("unir="):
        rel, t = x[5:].split(":"); d = V.Anadir(w, w.vista.elegida); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); d.radios[rel].setChecked(True); d.ya.setChecked(True); d.texto.setText(t); d.gente.setCurrentRow(0); app.processEvents(); d.grab().save(A[1] + ".un.png")
    if x.startswith("anadir="):
        d = V.Anadir(w, w.vista.elegida); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); x[7:] and d.radios[x[7:]].setChecked(True); app.processEvents(); d.grab().save(A[1] + ".an.png")
    if x == "hermanos":
        for h, n in [(i.h, i.nivel) for i in w.vista.items() if isinstance(i, V.Boton) and i.que == "origen" and not i.abierta]: w.vista.est.tocado["hermanos", h] = True
        w.vista.dibuja(); w.vista.ver_todo()
    app.processEvents()
from PySide6.QtGui import QPixmap, QPainter, QPalette
f = w.grab(); q = QPixmap(f.size()); q.setDevicePixelRatio(f.devicePixelRatio()); q.fill(app.palette().color(QPalette.Window)); g = QPainter(q); g.drawPixmap(0, 0, f); g.end(); q.save(A[1]); print("personas a la vista", w.vista.visibles, "plataforma", app.platformName(), "estilo", app.style().objectName()); w.close()
