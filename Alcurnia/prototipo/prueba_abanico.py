"""Pruebas del abanico, sin enseñar ventana."""
import os, sys, tempfile
os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V
from trazado import MODOS, Estado, Medidas, abanico
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt
from PySide6.QtTest import QTest
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
assert w.abre(V.puente.FAMILIA); A = v.arbol; de = lambda t: A.buscar(t)[0][0]; clara = v.foco; n = lambda h: A.persona(h).nombre
i = [m for m, _ in MODOS].index("abanico"); arbol = w.gen["arriba"].value(); w.modos.setCurrentIndex(i); app.processEvents(); v.grab()
es("sus propias generaciones", (arbol, w.gen["arriba"].value(), v.est.arriba, w.gen["abajo"].isEnabled()), (3, 5, 5, False))
c = abanico(A, clara, v.est); es("primer anillo: padre a la izquierda", [(n(h), l, a, b) for h, _, l, nv, a, b, _ in c if nv == 1], [("Andrés", 0, 180, 90), ("Elvira", 1, 90, 90)]); es("abuelos en orden", [n(x[0]) for x in c if x[3] == 2], ["Julián", "Rosa", "Mateo", "Inés"])
# Todos los antepasados, una vez, y cada uno dentro del ángulo de su hijo
todos, cola = [], [clara]
while cola: x = cola.pop(); ps = [p for p in A.padres(x) if p]; todos += ps; cola += ps
es("están todos", (sorted(x[0] for x in c if x[0]), v.visibles), (sorted(todos), len(todos) + 1)); pos = {x[0]: x for x in c if x[0]}; es("dentro de su hijo", all(x[1] == clara or (pos[x[1]][4] >= x[4] and pos[x[1]][4] - pos[x[1]][5] <= x[4] - x[5]) for x in c), True)
es("huecos: solo de quien falta", all((x[0] or None) == A.padres(x[1])[x[2]] for x in c), True); es("nadie de más", max(x[3] for x in c) <= 5, True)
ce = [x for x in v.items() if isinstance(x, V.Celda)]; es("una celda por sitio", len(ce), len(c)); es("sin solapes", sum(a.contains(b.centro) for a in ce for b in ce if a is not b), 0); es("el centro, dentro", all(x.contains(x.centro) for x in ce), True)
for t in (.8, 1.8): M = Medidas(t); es(f"los anillos se tocan, letra {t}", all(abs(M.anillo(k)[1] - M.anillo(k + 1)[0]) < 1e-9 and M.anillo(k)[1] > M.anillo(k)[0] for k in range(1, 10)), True)
# Ratón
def pulsa(p, doble=False): (QTest.mouseDClick if doble else QTest.mouseClick)(v.viewport(), Qt.LeftButton, Qt.NoModifier, v.mapFromScene(p)); app.processEvents(); QTest.qWait(20)
rosa = de("rosa bremosa"); pulsa(v.sitio[rosa]); es("elige", (v.elegida, v.foco), (rosa, clara)); pedido = []; v.falta.disconnect(); v.anade.disconnect(); v.falta.connect(lambda h, r: pedido.append((h, r))); v.anade.connect(lambda h: pedido.append(h))
q = next(x for x in ce if x.h == rosa and not x.hueco); pulsa(q._mas()); es("el +", pedido, [rosa]); h = next(x for x in ce if x.hueco and n(x.de) == "Inés" or x.hueco and n(x.de) == "Amparo" and x.lado == 1); pedido.clear(); pulsa(h.centro); es("el hueco pide madre", (pedido, "Falta la madre de Amparo" in h.toolTip()), ([(h.de, "madre")], True))
pulsa(v.sitio[rosa]); pulsa(v.sitio[rosa], True); es("doble clic centra", (v.foco, v.est.modo), (rosa, "abanico")); v.vuelve(); es("volver", v.foco, clara)
d = V.Anadir(w, h.de); d.radios["madre"].setChecked(True); d.nom.setText("Petra"); antes = v.visibles; w.alta(h.de, "madre", d.opcion(), d.nuevo(), None); es("añadida y a la vista", (v.visibles, n(v.elegida), v.elegida in v.sitio, v.viewport().rect().contains(v.mapFromScene(v.sitio[v.elegida]))), (antes + 1, "Petra", True, True)); w.deshace(); es("deshacer", v.visibles, antes)
# Menos generaciones, y la flecha para seguir por una rama
w.gen["arriba"].setValue(2); es("dos anillos", (v.visibles, w.pref("anillos"), w.pref("arriba")), (7, 2, 3)); fl = [x for x in v.items() if isinstance(x, V.Sigue)]; es("cuatro flechas", len(fl), 4); f = next(x for x in fl if n(x.h) == "Rosa"); pulsa(f.scenePos()); es("sigue por ella", (v.visibles, {"Bruno", "Pilar"} <= {n(x) for x in v.sitio}), (9, True)); v.recoge(); es("recoger", v.visibles, 7)
# Una rama, colores y volver al árbol
w.gen["arriba"].setValue(5); w.leyenda.elige(2); es("rama encendida", {n(x.h) for x in v.items() if isinstance(x, V.Celda) and not x.apagado and not x.hueco} >= {"Mateo", "Esteban", "Luisa"}, True); es("a la vista", v.viewport().rect().adjusted(-3, -3, 3, 3).contains(v.mapFromScene(v.de_rama[2]).boundingRect()), True); w.leyenda.elige(None)
w.pon_pref("colores", 0); v.grab(); w.pon_pref("colores", 1); w.pon_pref("letra_arbol", 160); v.grab(); w.pon_pref("letra_arbol", 100); w.gen["arriba"].setValue(0); v.grab(); es("al menos los padres", (v.visibles, w.gen["arriba"].value()), (3, 1)); w.gen["arriba"].setValue(5); w.modos.setCurrentIndex(0); es("el árbol, como estaba", (w.gen["arriba"].value(), w.gen["abajo"].isEnabled(), v.visibles), (3, True, 23))
# Primos casados: el mismo antepasado en dos sitios; y un árbol infinito no lo cuelga
class Falso:
    def __init__(s, d): s.d = d
    def padres(s, h): return s.d.get(h, (None, None))
c = abanico(Falso({"yo": ("p", "m"), "p": ("x", "y"), "m": ("x", "z")}), "yo", Estado(4)); es("repetido", [x[0] for x in c].count("x"), 2); c = abanico(Falso({"yo": ("yo", "yo")}), "yo", Estado(10)); es("tope", len(c) < 13000, True); es("ángulos", abs(sum(x[5] for x in c if x[3] == 5) - 180) < 1e-6, True)
w.modos.setCurrentIndex(i); v.visibles = 100; v.zum(1.1); es("zoom ligero", v.ligero, True); QTest.qWait(250); es("y vuelve a estar fino", (v.ligero, bool(v.renderHints() & V.QPainter.Antialiasing)), (False, True))
w.close(); print("PRUEBAS BIEN:", ok)
