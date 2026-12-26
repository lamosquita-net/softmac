"""Pruebas de «Comparar dos ADN…» en la ventana, sin enseñarla y con ficheros inventados. Con una carpeta detrás, deja allí fotos."""
import os, random, sys, tempfile, time
FOTOS = sys.argv[1] if len(sys.argv) > 1 else ""
D = os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = socket.getaddrinfo = _sin_red
import ventana as V, genes as G, adn as N
from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def foto(x, n):
    if FOTOS: app.processEvents(); x.grab().save(os.path.join(FOTOS, n + ".png"))
def espera(d, tope=60):
    """Deja que termine la comparación, que va aparte, sin parar la ventana."""
    t = time.time(); vivo = 0
    while d.hilo and time.time() - t < tope:
        app.processEvents(); vivo += 1; time.sleep(.01)
    assert not d.hilo, "la comparación no termina"; return vivo

# Ficheros inventados: letras al azar en sitios repartidos por los 22 cromosomas
R = random.Random(7); SITIOS = [(c, p) for c in range(1, 23) for p in range(1_000_000, 250_000_000, 50_000)]
def azar(): return [R.choice("ACGT") + R.choice("ACGT") for _ in SITIOS]
def fich(n, letras, estilo="ancestry"):
    f = os.path.join(D, n)
    with open(f, "w", newline="") as o:
        o.write("rsid\tchromosome\tposition\tallele1\tallele2\n" if estilo == "ancestry" else "# inventado\n# rsid\tchromosome\tposition\tgenotype\n")
        for k, ((c, p), g) in enumerate(zip(SITIOS, letras)):
            o.write(f"rs{k + 1}\t{c}\t{p}\t{g[0]}\t{g[1]}\n" if estilo == "ancestry" else f"rs{k + 1}\t{c}\t{p}\t{g}\n")
    return f
una = azar(); otra = azar(); primo = [a if c == 4 and 5_000_000 <= p <= 45_000_000 else b for (c, p), a, b in zip(SITIOS, una, azar())]
F_UNA, F_IGUAL, F_OTRA, F_PRIMO = fich("una.txt", una), fich("igual.txt", una, "23"), fich("otra.txt", otra), fich("primo.txt", primo, "23"); F_MAL = os.path.join(D, "mal.txt"); open(F_MAL, "w").write("esto no es ADN\n" * 50)
antes = sorted(os.listdir(D))

assert w.abre(V.puente.FAMILIA); A = v.arbol; h = A.buscar("clara valdorre")[0][0]; v.centra(h)
def abre():
    d = N.Adn(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); d.anade("AncestryDNA"); d.hojitas.setCurrentIndex(1); app.processEvents(); return d

# El botón está y la ventanita explica qué falta
d = abre(); es("el botón, a la vista", (d.b_comp.isVisible(), d.b_comp.text()), (True, "Comparar dos ADN…")); es("lo dice con la lista vacía", "«Comparar dos ADN…»" in d.pie.text(), True)
d.compara(); c = d.comparador; c.setAttribute(Qt.WA_DontShowOnScreen); c.show(); app.processEvents(); es("faltan los dos", (c.sale.text(), c.si.isEnabled()), ("Falta elegir los dos ficheros.", False)); foto(c, "20-comparar-vacio")
c.pon(0, F_UNA); es("falta el otro", (c.sale.text(), c.donde[0].text(), c.hilo), ("Falta elegir el otro fichero.", "una.txt", None))
# Al tener los dos, compara solo y sin parar la ventana
c.pon(1, F_PRIMO); es("empieza solo", (bool(c.hilo), c.sale.text(), [b.isEnabled() for b in c.b_elige], c.si.isEnabled()), (True, "Comparando… Tarda unos segundos.", [False, False], False)); es("la ventana sigue viva", espera(c) > 0, True)
t = c.sale.text(); es("un tramo", (c.r["tramos"], t.startswith("Comparten "), " en 1 tramo. " in t, "Puede ser: " in t, N.CORTE in t), (1, True, True, True, True)); es("sin nombre no se apunta", (c.si.isEnabled(), bool(c.si.toolTip())), (False, True)); c.nombre.setText("  Primo   Inventado "); es("con nombre, sí", (c.si.isEnabled(), c.si.toolTip()), (True, "")); foto(c, "21-comparar-primo")
x = c.valor(); es("lo que se apunta", (x["nombre"], x["cm"] == round(c.r["cm_total"], 1), x["seg"], x["mayor"] == round(c.r["tramo_mayor"], 1), x["nota"], x["h"], x["id"]), ("Primo Inventado", True, 1, True, N.HECHO_AQUI, None, ""))
c.accept(); d.apunta_comparado(x); es("entra en la lista y queda elegido", ([y["nombre"] for y in d.ps[d.k]["gente"]], [y["nombre"] for y in d.elegidos()], d.hojitas.currentIndex()), (["Primo Inventado"], ["Primo Inventado"], 1)); es("y dice qué puede ser", "Puede ser: " in d.pie.text() and N.HECHO_AQUI in d.pie.text(), True); foto(d, "22-comparado-en-la-lista")
# Repetir la comparación pone al día al mismo, no lo duplica
d.apunta_comparado(dict(x, cm=x["cm"] + 5)); es("no se repite", [(y["nombre"], y["cm"]) for y in d.ps[d.k]["gente"]], [("Primo Inventado", x["cm"] + 5)])

# Los mismos datos en dos formatos: todo el ADN; padre e hijo no se distinguen de la misma persona
d.compara(F_UNA); c = d.comparador; es("llega con el primero puesto", (c.donde[0].text(), c.hilo), ("una.txt", None)); c.pon(1, F_IGUAL); espera(c); t = c.sale.text(); es("todo en común", (c.r["tramos"], c.r["cm_total"] > 3200, "Puede ser: padre, madre o hijo; la misma persona, o un gemelo." in t), (22, True, True)); c.reject()
es("por encima de 3.200", (N.puede_ser(3486), N.puede_ser(2600) == G.podria(2600), "hermano" in N.puede_ser(2600)), (["padre, madre o hijo", "la misma persona, o un gemelo"], True, True))
# Dos que no son parientes: se dice, y no hay nada que apuntar
d.compara(F_UNA); c = d.comparador; c.nombre.setText("Nadie"); c.pon(1, F_OTRA); espera(c); es("nada en común", (c.r["tramos"], c.sale.text().startswith("No comparten ningún tramo largo"), c.si.isEnabled()), (0, True, False)); foto(c, "23-comparar-nada")
# Cambiar un fichero vuelve a comparar
c.pon(1, F_PRIMO); es("vuelve a empezar", (bool(c.hilo), c.r), (True, None)); espera(c); es("y sale el nuevo", (c.r["tramos"], c.si.isEnabled()), (1, True)); c.reject()
# Un fichero que no es ADN: aviso claro, sin datos del fichero, y se puede elegir otro
d.compara(F_UNA); c = d.comparador; c.nombre.setText("Nadie"); c.pon(1, F_MAL); espera(c); t = c.sale.text(); es("aviso claro", (c.r, t.endswith("Elige otro fichero."), "esto no es" in t, D in t, c.si.isEnabled(), [b.isEnabled() for b in c.b_elige]), (None, True, False, False, False, [True, True])); foto(c, "24-comparar-mal")
c.pon(1, os.path.join(D, "no-existe.txt")); espera(c); es("el que no existe", (c.r, D in c.sale.text(), c.si.isEnabled()), (None, False, False)); c.reject()
# Cerrar a medias no deja nada colgando
d.compara(F_UNA); c = d.comparador; c.pon(1, F_IGUAL); es("en marcha", bool(c.hilo), True); c.reject(); es("cerrada sin esperar al resultado", (c.hilo, c.r), (None, None)); app.processEvents()
# El fichero en bruto soltado en «Importar» ofrece compararlo
d.importa(F_UNA); es("el aviso lo ofrece", (d.aviso.comp.text(), "Compararlo aquí" in d.aviso.informativeText()), ("Comparar con otro ADN…", True))
# No se ha copiado ni guardado ningún fichero, y en el árbol solo queda el resultado
es("ningún fichero de ADN nuevo", [n for n in set(os.listdir(D)) - set(antes) if n.endswith((".txt", ".zip", ".gz", ".csv"))], [])
G.guarda(A, h, d.viejo, d.nuevo()); g = G.lee(A, h)[-1]["gente"]; es("guardado en el árbol", [(y["nombre"], y["seg"], y["nota"]) for y in g], [("Primo Inventado", 1, N.HECHO_AQUI)])
guardado = "\n".join(n.get() for n in (A.db.get_note_from_handle(i) for i in A.db.get_note_handles())); es("ni rutas ni letras del fichero", any(z in guardado for z in ("una.txt", "primo.txt", D, "rs1\t")), False)
d.close(); w.close(); print("PRUEBAS BIEN:", ok)
