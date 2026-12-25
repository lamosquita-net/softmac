"""Tiempos con un árbol grande. medir.py CARPETA"""
import os, sys, time
A = list(sys.argv); os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import ventana as V
from trazado import trazar
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista
def t(q, f, n=1):
    a = time.perf_counter(); [f() for _ in range(n)]; print(f"{q:52}{(time.perf_counter()-a)/n*1000:9.1f} ms   {v.visibles} personas a la vista")
t("abrir el árbol y dibujarlo", lambda: w.abre(A[1])); print(v.arbol.total(), "personas en total")
# Alguien del medio: con antepasados y descendientes
db = v.arbol.db.dbapi
def cuantos(h, tope=20000):
    c, cola = 0, [h]
    while cola and c < tope:
        x = cola.pop(); c += 1; cola += [z for _, hs in v.arbol.uniones(x) for z in hs]
    return c
db.execute("SELECT handle FROM person ORDER BY handle LIMIT 40"); m = max((x[0] for x in db.fetchall()), key=cuantos); print("antepasado con", cuantos(m), "descendientes")
nieto = next(z for _, hs in v.arbol.uniones(m) for z in hs if v.arbol.uniones(z) and v.arbol.uniones(z)[0][1]); 
t("centrar en otra persona", lambda: v.centra(m)); t("mover (repintar)", lambda: v.grab(), 5)
t("buscar un nombre", lambda: v.arbol.buscar("elena quevino"))
t("abrir una rama", lambda: v.cambia_rama("hijos", nieto, 1, None)); t("cerrarla", lambda: v.cambia_rama("hijos", nieto, 1, None))
for n in (4, 5, 6, 7, 8):
    t(f"desplegar {n} generaciones hacia abajo", lambda: v.generaciones(abajo=n)); t("   mover (repintar)", lambda: v.grab(), 3)
v.fitInView(v.contenido, Qt.KeepAspectRatio); t("   verlo entero de lejos (repintar)", lambda: v.grab(), 3)
import resource; print("memoria máxima", resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 2**20, "MB"); w.close()
