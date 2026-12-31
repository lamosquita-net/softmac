"""Pruebas de los resultados de ADN, en la pantalla «ADN» y en la ventana aparte, sin enseñar nada y con datos inventados. Con una carpeta detrás, deja allí fotos."""
import ast, os, random, shutil, sys, tempfile, time
from pathlib import Path
FOTOS = sys.argv[1] if len(sys.argv) > 1 else ""
D = os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"; os.environ["GENEA_PANELES"] = "https://127.0.0.1:9/paneles/"
T = tempfile.mkdtemp(prefix="genea-fuera-")  # lo que no es de Alcurnia: los ficheros de ADN y los paneles
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = socket.getaddrinfo = _sin_red
import ventana as V, genes as G, adn as N, resultados as R, ancestria as A, ancestria_paneles as AP, paneles as P, haplo_y, haplo_mt
from PySide6.QtCore import Qt
from PySide6.QtGui import QColor, QPalette
from PySide6.QtWidgets import QApplication, QComboBox, QPushButton
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def foto(x, n):
    if FOTOS: app.processEvents(); x.grab().save(os.path.join(FOTOS, n + ".png"))
def quieto(tope=120):
    """Deja que termine el cálculo, que va aparte, y que la pantalla se rehaga."""
    t = time.time()
    while time.time() - t < tope:
        app.processEvents(); time.sleep(.01)
        if not hoja().hilo and not hoja().marcha.isVisible():
            break
    assert not hoja().hilo, "el cálculo no termina"
    for _ in range(5):
        app.processEvents()
def hoja():
    return w.aparte.hoja if w.pref("adn_forma") else w.pantalla.hoja

# Un fichero de ADN inventado con las dos líneas (como en prueba_adn_haplo.py)
def rama(arbol, n):
    l = []
    while n in arbol:
        l += arbol[n]["snps"]; n = arbol[n]["padre"]
    return l
def fich(n, y, mt):
    f = os.path.join(T, n); ya = set()
    with open(f, "w", newline="") as o:
        o.write("# inventado\n# rsid\tchromosome\tposition\tgenotype\n")
        for k in range(3000):
            o.write(f"rs{900000 + k}\t{k % 22 + 1}\t{1_000_000 + k * 5000}\tAG\n")
        for c, arbol, cual, cuantos in (("Y", haplo_y.ARBOL_Y, y, 150), ("MT", haplo_mt.ARBOL_MT, mt, 80)):
            for r, p, _, der in rama(arbol, cual):
                if p not in ya:
                    ya.add(p); o.write(f"{r or f'i{p}'}\t{c}\t{p}\t{der}\n")
            en_arbol = {s[1] for x in arbol.values() for s in x["snps"]}; k = 0; p = 1001
            while k < cuantos:
                if p not in en_arbol:
                    o.write(f"i{7000000 + p}\t{c}\t{p}\tA\n"); k += 1
                p += 7
    return f
F_EL = fich("el.txt", "R1b", "H"); F_MAL = os.path.join(T, "mal.zip"); open(F_MAL, "wb").write(b"esto no es un zip " * 50)
SERIE = P.DE_SERIE = os.path.join(T, "de_serie"); os.makedirs(SERIE)  # los paneles «que vienen dentro de la aplicación»: al principio, ninguno

assert w.abre(V.puente.FAMILIA); arbol = v.arbol; h = arbol.buscar("clara valdorre")[0][0]; otro = arbol.buscar("valdorre")[1][0]; otro = otro if otro != h else arbol.buscar("valdorre")[0][0]; v.centra(h); app.processEvents(); antes = sorted(os.listdir(D)); ya = R.con_adn(arbol)

# 1. Por defecto, la pantalla «ADN»; el botón de arriba va y vuelve
es("por defecto, en pantalla", (w.pref("adn_forma"), w.pila.currentIndex(), w.b_adn.text(), w.muelle.isVisible()), (0, 0, "ADN", True))
w.cambia_adn(); app.processEvents(); p = w.pantalla
es("entra", (w.pila.currentIndex(), w.b_adn.text(), w.muelle.isVisible(), p.h), (1, "Volver al árbol", False, h))
es("sin datos: se dice y se ofrece el fichero", (p.hoja.vacia(), any(b.text() == "Elegir fichero…" for b in p.hoja.findChildren(QPushButton)), any(R.AQUI == q.text() for q in p.hoja.findChildren(N.QLabel))), (True, True, True))
es("en la lista, ella la primera", (p.lista.count(), p.lista.item(0).data(Qt.UserRole), p.lista.item(0).text().endswith("Sin datos todavía")), (len(ya) + (h not in ya), h, h not in ya)); foto(w, "50-pantalla-sin-datos")
w.cambia_adn(); es("vuelve al árbol", (w.pila.currentIndex(), w.b_adn.text(), w.muelle.isVisible()), (0, "ADN", True))

# 2. Con datos apuntados: rosca, líneas, poblaciones y parientes
ORIG = [("Península Ibérica", 58.0), ("Francia y los Alpes", 17.0), ("Italia", 11.0), ("Islas Británicas", 8.0), ("Norte de África", 6.0)]
viejo = G.lee(arbol, h); x = G.prueba("MyHeritage"); x.update(origenes=[ORIG[2], ORIG[0], ORIG[4], ORIG[1], ORIG[3]], paterno="", materno="H1e", gente=[G.vacio(nombre="Remedios Inventada Sot", cm=874.0), G.vacio(nombre="Julián Inventado Ro", cm=231.0), G.vacio(nombre="Pariente del árbol", cm=1700.0, h=otro)])
w.guarda(h, viejo, viejo + [x], G.guarda); w.ve_adn(h); app.processEvents(); d = p.hoja.d
es("los orígenes, de mayor a menor", (d["origenes"], d["de"]), (ORIG, "MyHeritage")); es("las líneas", (d["paterno"], d["materno"]), ("", "H1e"))
es("los parientes, de más a menos", [(n, c, bool(hh)) for n, c, _, _, hh in d["gente"]], [(arbol.nombre_de(otro), 1700.0, True), ("Remedios Inventada Sot", 874.0, False), ("Julián Inventado Ro", 231.0, False)])
es("lo que puede ser cada uno", (d["gente"][1][2].startswith("Puede ser: "), d["gente"][1][3]), (True, "874 cM"))
es("hay rosca y barras", (len(p.hoja.findChildren(R.Rosca)), len(p.hoja.findChildren(R.Via)), p.hoja.vacia()), (1, 3, False)); es("la lista dice la empresa", p.lista.currentItem().text(), arbol.nombre_de(h) + "\nMyHeritage"); foto(w, "51-pantalla-hecho")
es("el otro sale en la lista por compartir ADN", otro in [p.lista.item(i).data(Qt.UserRole) for i in range(p.lista.count())], True)
# Más de ocho zonas: las pequeñas se juntan
es("los que no llegan al 1 % se juntan", (R.pliega([("A", 60), ("B", 38.5), ("C", .9), ("D", .6)]), R.pliega([("A", 99.5), ("B", .5)])), ([("A", 60), ("B", 38.5), ("Otros", 1.5)], [("A", 99.5), ("B", .5)]))
es("se pliega en «Otros»", (len(R.pliega([(f"Z{i}", 20 - i) for i in range(12)])), R.pliega([(f"Z{i}", 20 - i) for i in range(12)])[-1]), (8, ("Otros", 13 + 12 + 11 + 10 + 9)))
# Elegir a otro en la lista enseña lo suyo
k = next(i for i in range(p.lista.count()) if p.lista.item(i).data(Qt.UserRole) == otro); p.lista.setCurrentRow(k); app.processEvents(); es("cambia de persona", (p.h, p.hoja.h, [g[0] for g in p.hoja.d["gente"]]), (otro, otro, [arbol.nombre_de(h)]))
p.lista.setCurrentRow(next(i for i in range(p.lista.count()) if p.lista.item(i).data(Qt.UserRole) == h)); app.processEvents()
# Desde un pariente se va al árbol
w.ve_en_arbol(otro); es("lleva al árbol", (w.pila.currentIndex(), v.elegida), (0, otro)); v.centra(h); app.processEvents()
# La ficha lo ofrece
es("la ficha lo ofrece", any(b.text() == "Ver los resultados de ADN" for b in w.panel.findChildren(QPushButton)), True); next(b for b in w.panel.findChildren(QPushButton) if b.text() == "Ver los resultados de ADN").click(); app.processEvents(); es("y lleva a la pantalla", (w.pila.currentIndex(), p.h), (1, h))

# 3. Calcular con el fichero en bruto, sin panel: salen las dos líneas y se dice lo del panel
p.hoja.calcula(F_EL); es("en marcha, con los pasos a la vista", (bool(p.hoja.hilo), p.hoja.marcha.isVisible(), p.hoja.b_calc.isEnabled(), "mirando el fichero" in p.hoja.pasos[0].text()), (True, True, False, True)); foto(w, "52-pantalla-calculando"); quieto()
x = next(y for y in G.lee(arbol, h) if y["empresa"] == N.CALCULADO); es("guardadas las dos líneas", (x["paterno"], x["materno"], x["origenes"]), ("R1b", "H", [])); es("y a la vista", (p.hoja.d["paterno"], p.hoja.dice.text(), p.hoja.dice.isVisible()), ("R1b", R.SIN_PANEL, True))
es("los orígenes de la empresa siguen", p.hoja.d["de"], "MyHeritage")
# Un fichero que no vale: aviso claro y nada cambia
n0 = len(G.lee(arbol, h)); p.hoja.calcula(F_MAL); quieto(); es("aviso claro", (p.hoja.dice.isVisible(), p.hoja.dice.text().endswith("No se ha cambiado nada."), T in p.hoja.dice.text(), len(G.lee(arbol, h))), (True, True, False, n0))
# Deshacer quita lo calculado, y la pantalla se entera
w.deshace(); app.processEvents(); app.processEvents(); es("deshecho", ([y["empresa"] for y in G.lee(arbol, h)], p.hoja.d["paterno"]), (["MyHeritage"], ""))

# 4. Con paneles inventados: también los orígenes, y pasan a mandar los calculados aquí
codigo = ast.parse(Path(__file__).with_name("prueba_ancestria.py").read_text(encoding="utf-8")); AY = {"A": A, "Path": Path}
exec(compile(ast.Module([n for n in codigo.body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef)) and getattr(n, "module", "") != "comparar" and not (isinstance(n, ast.Import) and n.names[0].name in ("ancestria", "ancestria_paneles")) or isinstance(n, ast.Assign) and getattr(n.targets[0], "id", "").startswith("_")], []), "ayudas", "exec"), AY)
rng = random.Random(7); COMPS = list(AP.COMPONENTES); POBS = [{"nombre": f"Pueblo de hoy {i + 1}", "zona": f"Zona {i % 5 + 1}"} for i in range(20)]; VIEJOS = [{"nombre": f"Gente antigua {i + 1}", "zona": f"Región {i % 4 + 1}", "epoca": f"Edad del Bronce, hace unos {3500 + i * 200} años"} for i in range(15)]
meta, frec = AY["_crea_panel_sintetico"](Path(SERIE, P.fichero("actual")), rng, n_marc=12000, componentes=COMPS, poblaciones=POBS, antiguo=False, bytes_comp=2, bytes_pob=1, pob_comp_idx=[i % 14 for i in range(20)])
AY["_crea_panel_sintetico"](Path(SERIE, P.fichero("antiguo")), rng, n_marc=12000, componentes=[], poblaciones=VIEJOS, antiguo=True, bytes_comp=1, bytes_pob=1, min_comunes=4000)
pesos = [0.0] * 14; pesos[0], pesos[4] = 0.6, 0.4; F_ADN = os.path.join(T, "adn.txt"); AY["_escribe_adn"](Path(F_ADN), AY["_genera_adn_desde_mezcla"](rng, meta, frec, pesos), "23andme")
esperado = A.analiza(F_ADN, P.busca("actual")[0], P.busca("antiguo")[0])
p.hoja.calcula(F_ADN); quieto(); x = next(y for y in G.lee(arbol, h) if y["empresa"] == N.CALCULADO); d = p.hoja.d
es("los orígenes, los del módulo", sorted(x["origenes"]), sorted((n, q) for n, q in esperado["componentes"] if q >= 0.1)); es("mandan los calculados aquí", (d["de"], len(d["origenes"]) <= R.TOPE, d["origenes"][0][0]), (N.CALCULADO, True, max(esperado["componentes"], key=lambda t: t[1])[0]))
es("las poblaciones de hoy y las antiguas, en su orden", (d["hoy"], d["antes"]), ([t["nombre"] for t in esperado["cercanas"][:5]], [t["nombre"] for t in esperado["antiguas"][:5]])); es("sin aviso", p.hoja.dice.isVisible(), False); foto(w, "53-pantalla-calculado")
# En oscuro
claro = app.palette(); era = N._noche(w); osc = QPalette()  # el otro tema: oscuro si el Mac está en claro, y al revés
for papel, c in ((QPalette.Window, "#ececec"), (QPalette.Base, "#ffffff"), (QPalette.WindowText, "#1c1c1c"), (QPalette.Text, "#1c1c1c"), (QPalette.Mid, "#c4c4c4"), (QPalette.Button, "#f4f4f4"), (QPalette.ButtonText, "#1c1c1c"), (QPalette.Link, "#0b6e84")) if era else ((QPalette.Window, "#1e1e1e"), (QPalette.Base, "#2a2a2a"), (QPalette.WindowText, "#e8e8e8"), (QPalette.Text, "#e8e8e8"), (QPalette.Mid, "#4a4a4a"), (QPalette.Button, "#333333"), (QPalette.ButtonText, "#e8e8e8"), (QPalette.Link, "#5cc2d6")):
    osc.setColor(papel, QColor(c))
app.setPalette(osc); p.rehaz(); app.processEvents(); es("en el otro tema se pinta igual", (N._noche(p.hoja), len(p.hoja.findChildren(R.Rosca))), (not era, 1)); foto(w, "54-pantalla-otro-tema")

# 5. La preferencia: en una ventana aparte, con pestañas
pr = V.Preferencias(w); c = next(q for q in pr.findChildren(QComboBox) if q.accessibleName() == "Resultados de ADN"); es("está en Preferencias", ([c.itemText(i) for i in range(c.count())], c.currentIndex()), (["En la pantalla «ADN»", "En una ventana aparte"], 0))
c.setCurrentIndex(1); app.processEvents(); es("al cambiarla, vuelve al árbol", (w.pref("adn_forma"), w.pila.currentIndex(), w.muelle.isVisible()), (1, 0, True)); pr.close()
w.ve_adn(h); a = w.aparte; a.setAttribute(Qt.WA_DontShowOnScreen); a.show(); app.processEvents(); t = a.hoja.hojas
es("ventana aparte, con sus pestañas", (w.pila.currentIndex(), a.windowTitle(), [t.tabText(i) for i in range(t.count())]), (0, f"ADN de {arbol.nombre_de(h)}", ["Resumen", "Orígenes", "Orígenes antiguos", "Líneas paterna y materna", "Parientes"])); foto(a, "55-aparte-otro-tema")
app.setPalette(claro); a.rehaz(); app.processEvents(); app.processEvents(); t = a.hoja.hojas; es("el resumen lleva la tira, no la rosca", (len(t.widget(0).findChildren(N.Barra)), len(t.widget(0).findChildren(R.Rosca)), len(t.widget(1).findChildren(R.Rosca))), (1, 0, 1)); foto(a, "56-aparte-resumen"); t.setCurrentIndex(1); foto(a, "57-aparte-origenes"); t.setCurrentIndex(4); foto(a, "58-aparte-parientes")
# También calcula desde ahí, y se rehace sola
a.hoja.calcula(F_EL); quieto(); x = next(y for y in G.lee(arbol, h) if y["empresa"] == N.CALCULADO); es("calcula desde la ventana aparte", (x["paterno"], x["materno"], a.hoja.d["paterno"], bool(x["origenes"])), ("R1b", "H", "R1b", True))
# Cerrar a medias no deja nada colgando
a.hoja.calcula(F_ADN); es("en marcha", bool(a.hoja.hilo), True); hj = a.hoja; a.reject(); es("cerrada sin esperar", hj.hilo, None); app.processEvents()
# Sin datos, en ventana aparte
sola = next(x[0] for x in arbol.buscar("valdorre") if x[0] not in R.con_adn(arbol)); w.ve_adn(sola); a = w.aparte; a.setAttribute(Qt.WA_DontShowOnScreen); a.show(); app.processEvents(); es("sin datos, lo dice", (a.hoja.vacia(), hasattr(a.hoja, "hojas")), (True, False)); foto(a, "59-aparte-sin-datos"); a.reject()
# Vuelta a la pantalla
w.pon_pref("adn_forma", 0); w.ve_adn(h); app.processEvents(); es("y vuelta a la pantalla", (w.pila.currentIndex(), p.hoja.d["paterno"]), (1, "R1b"))

# 6. Ni ficheros copiados ni nada del fichero en el árbol; y abrir otro árbol vuelve al árbol
es("ningún fichero nuevo de ADN", [n for n in set(os.listdir(D)) - set(antes) if n.endswith((".txt", ".zip", ".gz", ".csv"))], [])
guardado = "\n".join(n.get() for n in (arbol.db.get_note_from_handle(i) for i in arbol.db.get_note_handles())); es("ni rutas ni letras del fichero", any(z in guardado for z in ("el.txt", "adn.txt", T, "rs9")), False)
assert w.abre(V.puente.FAMILIA); es("otro árbol: se vuelve al árbol", (w.pila.currentIndex(), w.b_adn.text()), (0, "ADN"))
w.close(); shutil.rmtree(T, ignore_errors=True); print("PRUEBAS BIEN:", ok)
