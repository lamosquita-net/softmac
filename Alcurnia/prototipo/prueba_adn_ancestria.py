"""Pruebas de «Calcular aquí con el fichero de ADN…» en la ventana y de los paneles, sin enseñar nada y con datos inventados. Con una carpeta detrás, deja allí fotos."""
import ast, hashlib, json, os, random, shutil, sys, tempfile, time, zipfile
from pathlib import Path
FOTOS = sys.argv[1] if len(sys.argv) > 1 else ""
D = os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"; os.environ["GENEA_PANELES"] = "https://127.0.0.1:9/paneles/"  # un sitio donde no hay nadie: las pruebas no llaman nunca al servidor de verdad
T = tempfile.mkdtemp(prefix="genea-fuera-")  # lo que no es de Alcurnia: los ficheros de ADN, los paneles sueltos y «el servidor»
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = socket.getaddrinfo = _sin_red
import ventana as V, genes as G, adn as N, ancestria as A, ancestria_paneles as AP, paneles as P
from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def foto(x, n):
    if FOTOS: app.processEvents(); x.grab().save(os.path.join(FOTOS, n + ".png"))
def espera(d, tope=120):
    t = time.time(); vivo = 0
    while d.hilo and time.time() - t < tope:
        app.processEvents(); vivo += 1; time.sleep(.01)
    assert not d.hilo, "el cálculo no termina"; app.processEvents(); return vivo
def falla(fn):
    try:
        fn()
    except ValueError as e:
        return str(e)
    raise AssertionError("tenía que fallar")

# Los datos inventados se fabrican con las mismas funciones que usa prueba_ancestria.py (se toman de allí sin pasar sus pruebas)
codigo = ast.parse(Path(__file__).with_name("prueba_ancestria.py").read_text(encoding="utf-8")); AY = {"A": A, "Path": Path}
exec(compile(ast.Module([n for n in codigo.body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef)) and getattr(n, "module", "") != "comparar" and not (isinstance(n, ast.Import) and n.names[0].name in ("ancestria", "ancestria_paneles")) or isinstance(n, ast.Assign) and getattr(n.targets[0], "id", "").startswith("_")], []), "ayudas", "exec"), AY)
rng = random.Random(7); COMPS = list(AP.COMPONENTES)
POBS = [{"nombre": f"Pueblo de hoy {i + 1}", "zona": f"Zona {i % 5 + 1}"} for i in range(20)]; VIEJOS = [{"nombre": f"Gente antigua {i + 1}", "zona": f"Región {i % 4 + 1}", "epoca": f"Edad del Bronce, hace unos {3500 + i * 200} años"} for i in range(15)]
F_ACT, F_ANT = os.path.join(T, "un_panel.zip"), os.path.join(T, "otro_panel.zip")
meta, frec = AY["_crea_panel_sintetico"](Path(F_ACT), rng, n_marc=12000, componentes=COMPS, poblaciones=POBS, antiguo=False, bytes_comp=2, bytes_pob=1, pob_comp_idx=[i % 14 for i in range(20)])
AY["_crea_panel_sintetico"](Path(F_ANT), rng, n_marc=12000, componentes=[], poblaciones=VIEJOS, antiguo=True, bytes_comp=1, bytes_pob=1, min_comunes=4000)
pesos = [0.0] * 14; pesos[0], pesos[4] = 0.6, 0.4; F_ADN = os.path.join(T, "adn.txt"); AY["_escribe_adn"](Path(F_ADN), AY["_genera_adn_desde_mezcla"](rng, meta, frec, pesos), "23andme")
F_TEXTO = os.path.join(T, "texto.txt"); open(F_TEXTO, "w").write("esto no es ADN\n" * 50); F_MAL = os.path.join(T, "mal.zip"); open(F_MAL, "wb").write(b"esto no es un zip " * 50)
def con_fecha(ruta, destino, fecha, version):
    """El mismo panel con otra fecha y otra versión en su cabecera."""
    with zipfile.ZipFile(ruta) as z, zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as o:
        c = json.loads(z.read("cabecera.json")); c.update(fecha=fecha, version=version); o.writestr("cabecera.json", json.dumps(c, ensure_ascii=False)); o.writestr("datos.bin", z.read("datos.bin"))
    return destino
SERIE = P.DE_SERIE = os.path.join(T, "de_serie"); os.makedirs(SERIE)  # los paneles «que vienen dentro de la aplicación», aquí de mentira
es("los propios van a la carpeta de datos", P.PROPIOS, os.path.join(D, "paneles")); es("las actualizaciones, de su sitio", (P.DE_FABRICA, P.ACTUALIZACIONES), ("https://alcurnia.lamosquita.net/paneles/", "https://127.0.0.1:9/paneles/"))
pedidos = []; trae0 = P._trae
def cuenta(url, tope=0): pedidos.append(url); return trae0(url, tope)
P._trae = cuenta

assert w.abre(V.puente.FAMILIA); arbol = v.arbol; h = arbol.buscar("clara valdorre")[0][0]; v.centra(h); antes = sorted(os.listdir(D))
def abre():
    d = N.Adn(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); return d
def origenes(d, ruta=""):
    d.origenes(ruta); c = d.calculador; c.setAttribute(Qt.WA_DontShowOnScreen); c.show(); app.processEvents(); return c

# 1. Sin ningún panel: se dice claro y no se puede calcular
es("sin panel", (P.busca("actual"), P.busca("antiguo")), (("", None), ("", None)))
d = abre(); es("sin pruebas se ofrece calcular", d.b_calc0.text(), "Calcular los orígenes aquí…"); c = origenes(d, F_ADN)
es("lo dice", (c.que_panel.text(), c.b_elige.isEnabled(), c.si.isEnabled(), c.hilo, c.b_panel.isEnabled(), c.b_nuevo.isEnabled()), (N.SIN_PANEL, False, False, None, True, True)); foto(c, "40-sin-panel")
c.pon_panel(F_MAL); es("un zip cualquiera no es un panel", (c.sale.text(), os.path.exists(P.PROPIOS)), ("Este fichero no es un panel de poblaciones de Alcurnia.", False))
c.pon_panel(F_TEXTO); es("ni un texto", c.sale.text(), "Este fichero no es un panel de poblaciones de Alcurnia.")

# 2. Elegir un panel a mano: se guarda como propio y ya se puede calcular
c.pon_panel(F_ACT); es("puesto", (c.sale.text(), os.listdir(P.PROPIOS), c.b_elige.isEnabled(), c.si.isEnabled()), ("Puesto el panel de poblaciones actuales.", ["panel_actual.zip"], True, False))
es("se enseña cuál es", c.que_panel.text(), "Panel sintético actual, versión 1.0-test"); es("el de fuera sigue en su sitio", os.path.isfile(F_ACT), True)
c.pon(F_ADN); es("calcula aparte", (bool(c.hilo), c.b_elige.isEnabled(), c.si.isEnabled(), c.barra.isHidden()), (True, False, False, False)); es("la ventana no se para", espera(c) > 0, True)
R = A.analiza(F_ADN, P.busca("actual")[0]); es("sale lo que da el módulo", (c.r["componentes"], c.r["cercanas"], c.r["antiguas"]), (R["componentes"], R["cercanas"], None))
es("los dos primeros, los de la mezcla", [n for n, _ in R["componentes"][:2]], [COMPS[0], COMPS[4]]); es("se puede guardar", (c.si.isEnabled(), c.barra.isHidden(), c.b_elige.isEnabled()), (True, True, True))
o, nota = c.valor(); es("lo que se guarda", (o, round(sum(p for _, p in o), 1)), ([x for x in R["componentes"] if x[1] >= .1], 100.0)); es("la nota dice de dónde sale", ("Calculado en este ordenador" in nota, "Panel sintético actual, versión 1.0-test" in nota, R["cercanas"][0]["nombre"] in nota, "antiguas" in nota), (True, True, True, False))
vistos = " ".join(x.text() for x in c.zona.widget().findChildren(N.QLabel)); es("se ve todo", all(t in vistos for t in [COMPS[0], COMPS[4], "Poblaciones de hoy más parecidas", R["cercanas"][0]["nombre"]] + R["avisos"]), True); es("sin antiguas no se nombran", "antiguas" in vistos, False)
es("se avisa de que es orientativo y de que no sale de aquí", ("orientativa" in N.ORIENTATIVO, "no sale de aquí" in N.ORIENTATIVO), (True, True)); foto(c, "41-calculado")

# 3. Con el panel antiguo salen además las poblaciones antiguas
c.pon_panel(F_ANT); es("puesto el antiguo", (c.sale.text(), sorted(os.listdir(P.PROPIOS))), ("Puesto el panel de poblaciones antiguas.", ["panel_actual.zip", "panel_antiguo.zip"])); es("los dos", c.que_panel.text(), "Panel sintético actual, versión 1.0-test · Panel sintético antiguo, versión 1.0-test")
c.pon(F_ADN); espera(c); R2 = A.analiza(F_ADN, P.busca("actual")[0], P.busca("antiguo")[0]); es("con antiguas", (c.r["componentes"], c.r["antiguas"], len(R2["antiguas"]) > 0), (R2["componentes"], R2["antiguas"], True))
vistos = " ".join(x.text() for x in c.zona.widget().findChildren(N.QLabel)); es("se ven con su época", ("Poblaciones antiguas más parecidas" in vistos, R2["antiguas"][0]["nombre"] in vistos, R2["antiguas"][0]["epoca"] in vistos), (True, True, True)); es("y van a la nota", "Poblaciones antiguas más parecidas: " + R2["antiguas"][0]["nombre"] in c.valor()[1], True)
t = c.texto_fuentes(); es("las fuentes, con licencia y cita", all(x in t for x in ("Panel sintético actual", "Panel sintético antiguo", "Datos inventados", "CC0", "Generado en memoria")), True); foto(c, "42-con-antiguas")

# 4. Ficheros que no valen, y parar a medias
c.pon(F_TEXTO); espera(c); es("un texto no vale", (c.r, c.si.isEnabled(), c.sale.text().endswith("\nElige otro fichero."), F_TEXTO in c.sale.text()), (None, False, True, False)); foto(c, "43-no-vale")
c.pon(os.path.join(T, "no_esta.txt")); espera(c); es("uno que no está", (c.r, c.si.isEnabled()), (None, False))
c.pon(F_ADN); es("en marcha", bool(c.hilo), True); c.reject(); es("cerrar a medias lo para", (c.hilo, c.r), (None, None))

# 5. A la ficha: una prueba aparte, que no se mezcla con las de las empresas, y que se pone al día sin repetirse
d.anade("23andMe"); app.processEvents(); d._region("Ibérico", 80.0); d._region("Italiano", 20.0); d.notas.setPlainText("lo de la empresa")
d.pon_origenes(o, nota); es("prueba aparte", ([x["empresa"] for x in d.ps], d.ps[0]["origenes"], d.ps[0]["notas"], d.ps[1]["origenes"], d.ps[1]["notas"]), (["23andMe", N.CALCULADO], [("Ibérico", 80.0), ("Italiano", 20.0)], "lo de la empresa", o, nota))
es("se queda en ella", (d.k, d.empresa.currentText(), d.hojitas.currentIndex(), len(d.regiones)), (1, N.CALCULADO, 0, len(o))); foto(d, "44-en-la-ficha")
o2, nota2 = [(COMPS[0], 55.5), (COMPS[4], 44.5)], "otra vez"; d.pon_origenes(o2, nota2); es("no se repite", ([x["empresa"] for x in d.ps], d.ps[1]["origenes"], d.ps[1]["notas"]), (["23andMe", N.CALCULADO], o2, nota2))
w.guarda(h, d.viejo, d.nuevo(), G.guarda); d.deleteLater(); app.processEvents(); l = G.lee(arbol, h); es("guardado en el árbol", ([x["empresa"] for x in l], [(n, p) for n, p in l[1]["origenes"]], l[1]["notas"], [(n, p) for n, p in l[0]["origenes"]]), (["23andMe", N.CALCULADO], o2, nota2, [("Ibérico", 80.0), ("Italiano", 20.0)]))
d = abre(); es("con pruebas, el botón está en Orígenes", (d.b_calc.text(), d.b_calc.isVisibleTo(d)), ("Calcular aquí con el fichero de ADN…", True)); d.reject()

d = abre(); d.importa(F_ADN); es("al importar el bruto se ofrece", (d.aviso.calc.text(), "Calcular con él tus orígenes" in d.aviso.informativeText(), "calcular los orígenes" in G.NO_SIRVE), ("Calcular orígenes…", True, True)); d.aviso.setAttribute(Qt.WA_DontShowOnScreen); d.aviso.show(); foto(d.aviso, "47-aviso"); d.aviso.close(); d.reject()

# 6. Qué panel se usa: el de la aplicación, o el propio si no es más viejo
shutil.move(os.path.join(P.PROPIOS, "panel_actual.zip"), os.path.join(T, "apartado.zip")); es("sin el propio, nada", P.busca("actual"), ("", None))
shutil.copy(F_ACT, os.path.join(SERIE, "panel_actual.zip")); es("el de la aplicación", P.busca("actual")[0], os.path.join(SERIE, "panel_actual.zip"))
con_fecha(F_ACT, os.path.join(T, "nuevo.zip"), "2027-03-01", "2.0"); es("instalar dice la clase", P.instala(os.path.join(T, "nuevo.zip")), "actual"); es("el propio más nuevo gana", (P.busca("actual")[0], P.busca("actual")[1]["version"]), (os.path.join(P.PROPIOS, "panel_actual.zip"), "2.0"))
con_fecha(F_ACT, os.path.join(SERIE, "panel_actual.zip"), "2027-06-01", "3.0"); es("si la aplicación trae uno más nuevo, gana ese", P.busca("actual")[1]["version"], "3.0")
con_fecha(F_ACT, os.path.join(SERIE, "panel_actual.zip"), "2027-03-01", "2.0b"); es("a igual fecha, el propio", P.busca("actual")[1]["version"], "2.0")
shutil.copy(F_ANT, os.path.join(P.PROPIOS, "panel_actual.zip")); es("uno antiguo con nombre de actual no cuela", P.busca("actual")[1]["version"], "2.0b"); P.instala(os.path.join(T, "nuevo.zip"))
es("lo que se sustituye se aparta, no se borra", len(os.listdir(os.path.join(P.PROPIOS, "anteriores"))), 1); es("no es panel", falla(lambda: P.instala(F_TEXTO)), "Este fichero no es un panel de poblaciones de Alcurnia")

# 7. Actualizaciones: solo al pedirlas, con su huella comprobada. «El servidor» es un diccionario
es("hasta aquí, ni una petición", pedidos, [])
def huella(f): return hashlib.sha256(open(f, "rb").read()).hexdigest()
def servidor(indice, ficheros):
    def trae(url, tope=0):
        pedidos.append(url); assert url.startswith(P.ACTUALIZACIONES); n = url[len(P.ACTUALIZACIONES):]
        assert n == P.INDICE or n.startswith("descargas/"), n
        return json.dumps(indice).encode() if n == P.INDICE else open(ficheros[n[10:]], "rb").read()
    return trae
N3 = con_fecha(F_ACT, os.path.join(T, "v3.zip"), "2027-09-01", "3.0"); A3 = con_fecha(F_ANT, os.path.join(T, "a3.zip"), "2027-09-01", "3.0")
I = {"actual": {"fichero": "panel_actual-3.0.zip", "version": "3.0", "fecha": "2027-09-01", "sha256": huella(N3)}, "antiguo": {"fichero": "panel_antiguo-3.0.zip", "version": "3.0", "fecha": "2027-09-01", "sha256": huella(A3)}}; FS = {"panel_actual-3.0.zip": N3, "panel_antiguo-3.0.zip": A3}
es("hay dos más nuevos", sorted(P.novedades(servidor(I, FS))), ["actual", "antiguo"]); es("mirar no baja nada", pedidos, [P.ACTUALIZACIONES + "indice.json"])
viejo = dict(I, actual=dict(I["actual"], fecha="2027-01-01")); es("uno más viejo no es novedad", sorted(P.novedades(servidor(viejo, FS))), ["antiguo"])
for mal in ({"actual": dict(I["actual"], sha256="x")}, {"actual": dict(I["actual"], fichero="../fuera.zip")}, {"actual": dict(I["actual"], fichero="-raro-3.0.zip")}, {"actual": dict(I["actual"], fichero="panel_actual.zip")}, {"actual": "x"}, []):
    es("un índice raro no da nada", P.novedades(servidor(mal, FS)), {})
es("ni uno que no es JSON", falla(lambda: P.novedades(lambda u, t=0: b"<html>")), "No se entiende la lista de paneles del servidor")
es("otro fichero en su lugar no entra", falla(lambda: P.pon_al_dia(servidor(I, dict(FS, **{"panel_actual-3.0.zip": F_ACT})))), "El panel bajado no coincide con el publicado, y no se ha instalado"); es("y queda el de antes", (P.busca("actual")[1]["version"], [x for x in os.listdir(P.PROPIOS) if x.startswith("bajando")]), ("2.0", []))
cuela = dict(I, actual=dict(I["actual"], sha256=huella(A3))); es("uno de otra clase tampoco, aunque cuadre la huella", falla(lambda: P.baja("actual", cuela["actual"], servidor(cuela, dict(FS, **{"panel_actual-3.0.zip": A3})))), "El panel bajado no vale, y no se ha instalado")
es("solo https", falla(lambda: trae0("http://127.0.0.1:9/paneles/indice.json")), "La dirección de las actualizaciones no es segura")
del pedidos[:]; es("se ponen al día", sorted(P.pon_al_dia(servidor(I, FS))), ["actual", "antiguo"]); es("los zip se piden en descargas", pedidos, [P.ACTUALIZACIONES + x for x in ("indice.json", "descargas/panel_actual-3.0.zip", "descargas/panel_antiguo-3.0.zip")]); es("ya son los nuevos", (P.busca("actual")[1]["version"], P.busca("antiguo")[1]["version"]), ("3.0", "3.0")); es("y ya no hay más", P.novedades(servidor(I, FS)), {})

# 8. El botón de la ventana: nada al abrir ni al calcular; sin conexión lo dice y no pasa nada
del pedidos[:]; d = abre(); c = origenes(d); c.pon(F_ADN); espera(c); es("abrir y calcular no piden nada", (pedidos, bool(c.r["componentes"]), c.r["panel"]["version"]), ([], True, "3.0"))
es("el botón explica lo que hace", ("Buscar actualizaciones de paneles" == c.b_nuevo.text(), "No se envía nada" in c.b_nuevo.toolTip()), (True, True))
c.actualiza(); es("va aparte", bool(c.hilo), True); espera(c); es("sin conexión", (pedidos, c.sale.text(), c.r is not None, c.si.isEnabled()), ([P.ACTUALIZACIONES + "indice.json"], "No se ha podido conectar para mirar si hay paneles más nuevos.", True, True)); foto(c, "45-sin-conexion")
P._trae = servidor(I, FS); c.actualiza(); espera(c); es("al día", c.sale.text(), "Ya tienes los paneles más nuevos.")
N4 = con_fecha(F_ACT, os.path.join(T, "v4.zip"), "2028-01-01", "4.0"); P._trae = servidor(dict(I, actual={"fichero": "paneles-actual-4.0.zip", "version": "4.0", "fecha": "2028-01-01", "sha256": huella(N4)}), dict(FS, **{"paneles-actual-4.0.zip": N4})); c.actualiza(); espera(c)
es("baja el nuevo y lo enseña", (c.sale.text(), c.que_panel.text()), ("Puestos al día: poblaciones actuales.", "Panel sintético actual, versión 4.0 · Panel sintético antiguo, versión 3.0")); foto(c, "46-al-dia"); c.reject(); d.reject()

# 9. Privacidad: del ADN no queda nada en la carpeta de Alcurnia, y la red solo está en paneles.py
es("en la carpeta de datos solo se añaden los paneles", sorted(os.listdir(D)), sorted(antes + ["copias", "paneles", "preferencias.ini"]))  # copias y preferencias son de guardar la ficha; es("y dentro, solo paneles", sorted(x for x in os.listdir(P.PROPIOS) if x != "anteriores"), ["panel_actual.zip", "panel_antiguo.zip"])
es("los de fuera, intactos", (os.path.getsize(F_ADN) > 100000, sorted(os.listdir(SERIE))), (True, ["panel_actual.zip"]))
for n in ("adn.py", "genes.py", "ancestria.py", "ancestria_paneles.py"):
    es(n + " sin red", [x for x in ast.walk(ast.parse(Path(__file__).with_name(n).read_text(encoding="utf-8"))) if isinstance(x, (ast.Import, ast.ImportFrom)) and any(m.split(".")[0] in ("socket", "urllib", "http", "ssl", "requests") for m in [getattr(x, "module", "") or ""] + [a.name for a in x.names])], [])
print("PRUEBAS BIEN:", ok)
