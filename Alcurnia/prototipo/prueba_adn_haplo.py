"""Pruebas de «Sacar los grupos del fichero de ADN…» en la ventana, sin enseñarla y con ficheros inventados. Con una carpeta detrás, deja allí fotos."""
import os, sys, tempfile, time
FOTOS = sys.argv[1] if len(sys.argv) > 1 else ""
D = os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = socket.getaddrinfo = _sin_red
import ventana as V, genes as G, adn as N, haplo, haplo_y, haplo_mt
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
    """Deja que termine la lectura, que va aparte, sin parar la ventana."""
    t = time.time(); vivo = 0
    while d.hilo and time.time() - t < tope:
        app.processEvents(); vivo += 1; time.sleep(.01)
    assert not d.hilo, "la lectura no termina"; return vivo

# Ficheros inventados con el propio árbol de referencia: los marcadores de una rama y de las que llevan a ella, y relleno
def rama(arbol, n):
    l = []
    while n in arbol:
        l += arbol[n]["snps"]; n = arbol[n]["padre"]
    return l
def fich(n, y="", mt="", relleno=(150, 80)):
    f = os.path.join(D, n); ya = set()
    with open(f, "w", newline="") as o:
        o.write("# inventado\n# rsid\tchromosome\tposition\tgenotype\n")
        for k in range(3000):
            o.write(f"rs{900000 + k}\t{k % 22 + 1}\t{1_000_000 + k * 5000}\tAG\n")
        for c, arbol, cual, cuantos in (("Y", haplo_y.ARBOL_Y, y, relleno[0]), ("MT", haplo_mt.ARBOL_MT, mt, relleno[1])):
            if not cual:
                continue
            for r, p, _, der in rama(arbol, cual):
                if p not in ya:
                    ya.add(p); o.write(f"{r or f'i{p}'}\t{c}\t{p}\t{der}\n")
            en_arbol = {s[1] for x in arbol.values() for s in x["snps"]}; k = 0; p = 1001
            while k < cuantos:
                if p not in en_arbol:
                    o.write(f"i{7000000 + p}\t{c}\t{p}\tA\n"); k += 1
                p += 7
    return f
F_EL, F_ELLA, F_NADA = fich("el.txt", "R1b", "H"), fich("ella.txt", "", "U5"), fich("nada.txt"); F_TEXTO = os.path.join(D, "texto.txt"); open(F_TEXTO, "w").write("esto no es ADN\n" * 50); F_MAL = os.path.join(D, "mal.zip"); open(F_MAL, "wb").write(b"esto no es un zip " * 50)
antes = sorted(os.listdir(D))
# Lo que da el módulo con estos ficheros: la ventana tiene que enseñar justo eso
R_EL, R_ELLA, R_NADA = haplo.haplogrupos(F_EL), haplo.haplogrupos(F_ELLA), haplo.haplogrupos(F_NADA)
es("los inventados valen", (R_EL["paterno"]["nombre"], R_EL["materno"]["nombre"], R_ELLA["paterno"], R_ELLA["materno"]["nombre"], R_NADA["paterno"], R_NADA["materno"], bool(R_NADA["avisos"])), ("R1b", "H", None, "U5", None, None, True))

assert w.abre(V.puente.FAMILIA); A = v.arbol; h = A.buscar("clara valdorre")[0][0]; v.centra(h)
def abre():
    d = N.Adn(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); d.anade("23andMe"); app.processEvents(); return d
def grupos(d, ruta=""):
    d.grupos(ruta); c = d.agrupador; c.setAttribute(Qt.WA_DontShowOnScreen); c.show(); app.processEvents(); return c

# El botón está, junto a las dos casillas, y la ventanita dice qué falta
d = abre(); es("el botón, a la vista", (d.b_grupos.isVisible(), d.b_grupos.text()), (True, "Sacar los grupos del fichero de ADN…")); es("lo dice al explicar el bruto", "el grupo paterno y el materno" in d.que_da.text(), True)
c = grupos(d); es("falta el fichero", (c.sale.text(), c.si.isEnabled(), c.valor()), ("Falta elegir el fichero.", False, ("", ""))); foto(c, "30-grupos-vacio")
# Al elegirlo, lo mira solo y sin parar la ventana
c.pon(F_EL); es("empieza solo", (bool(c.hilo), c.sale.text(), c.donde.text(), c.b_elige.isEnabled(), c.si.isEnabled()), (True, "Mirando el fichero…", "el.txt", False, False)); espera(c); t = c.sale.text()
es("las dos líneas", (c.valor(), "Línea paterna (de padre a padre): R1b (" in t, "Línea materna (de madre a madre): H (" in t, R_EL["paterno"]["explica"] in t, R_EL["materno"]["explica"] in t, c.si.isEnabled(), c.b_elige.isEnabled()), (("R1b", "H"), True, True, True, True, True, True))
es("dice lo seguro que es", all(N.SEGURO[R_EL[k]["fiabilidad"]] in t for k in ("paterno", "materno")), True); es("y que es orientativo y no sale de aquí", any("estimación orientativa" in q.text() and "no sale de aquí" in q.text() for q in c.findChildren(N.QLabel)), True); foto(c, "31-grupos-los-dos")
# Se ponen en la ficha
c.accept(); d.pon_grupos(*c.valor()); es("en las casillas", (d.paterno.text(), d.materno.text()), ("R1b", "H")); foto(d, "32-grupos-en-la-ficha")
# Una mujer: solo la línea materna, y el aviso del módulo tal cual; la paterna que ya estaba no se toca
c = grupos(d); c.pon(F_ELLA); espera(c); t = c.sale.text(); es("solo la materna", (c.valor(), "Línea paterna (de padre a padre): no se puede saber con este fichero." in t, all(a in t for a in R_ELLA["avisos"]), c.si.isEnabled()), (("", "U5"), True, True, True)); foto(c, "33-grupos-ella")
c.accept(); d.pon_grupos(*c.valor()); es("la que no sale no se borra", (d.paterno.text(), d.materno.text()), ("R1b", "U5"))
# Un fichero sin esas líneas, como los de MyHeritage: se dice por qué y no hay nada que poner
c = grupos(d); c.pon(F_NADA); espera(c); t = c.sale.text(); es("nada que poner", (c.valor(), all(a in t for a in R_NADA["avisos"]), t.count("no se puede saber con este fichero"), c.si.isEnabled()), (("", ""), True, 2, False)); foto(c, "34-grupos-nada")
# Elegir otro vuelve a mirar
c.pon(F_EL); es("vuelve a empezar", (bool(c.hilo), c.r), (True, None)); espera(c); es("y sale el nuevo", c.valor(), ("R1b", "H")); c.reject()
# Un fichero que no es ADN: aviso claro, sin datos del fichero, y se puede elegir otro
c = grupos(d); c.pon(F_MAL); espera(c); t = c.sale.text(); es("aviso claro", (c.r, t.endswith("Elige otro fichero."), "esto no es" in t, D in t, c.si.isEnabled(), c.b_elige.isEnabled()), (None, True, False, False, False, True)); foto(c, "35-grupos-mal")
# Un texto cualquiera: el módulo no lo rechaza, pero no saca nada y no hay nada que poner
c.pon(F_TEXTO); espera(c); es("texto que no es ADN", (c.valor(), c.si.isEnabled(), "esto no es" in c.sale.text()), (("", ""), False, False))
c.pon(os.path.join(D, "no-existe.txt")); espera(c); es("el que no existe", (c.r, D in c.sale.text(), c.si.isEnabled()), (None, False, False)); c.reject()
# Cerrar a medias no deja nada colgando
c = grupos(d); c.pon(F_EL); es("en marcha", bool(c.hilo), True); c.reject(); es("cerrada sin esperar al resultado", (c.hilo, c.r), (None, None)); app.processEvents()
# Llega con el fichero ya puesto, y el aviso del bruto lo ofrece
c = grupos(d, F_EL); espera(c); es("llega puesto y lo mira solo", (c.donde.text(), c.valor()), ("el.txt", ("R1b", "H"))); c.reject()
d.importa(F_EL); es("el aviso lo ofrece", (d.aviso.grupos.text(), "el grupo paterno y el materno" in d.aviso.informativeText()), ("Sacar los grupos…", True)); d.aviso.setAttribute(Qt.WA_DontShowOnScreen); d.aviso.show(); foto(d.aviso, "36-bruto-con-grupos"); d.aviso.close()
# No se ha copiado ni guardado ningún fichero, y en el árbol solo quedan los dos nombres
es("ningún fichero nuevo", sorted(os.listdir(D)) == antes or [n for n in set(os.listdir(D)) - set(antes) if n.endswith((".txt", ".zip", ".gz", ".csv"))], True if sorted(os.listdir(D)) == antes else [])
G.guarda(A, h, d.viejo, d.nuevo()); x = G.lee(A, h)[-1]; es("guardado en el árbol", (x["empresa"], x["paterno"], x["materno"]), ("23andMe", "R1b", "U5"))
guardado = "\n".join(n.get() for n in (A.db.get_note_from_handle(i) for i in A.db.get_note_handles())); es("ni rutas ni letras del fichero", any(z in guardado for z in ("el.txt", "ella.txt", D, "rs9")), False)
d.close(); w.close(); print("PRUEBAS BIEN:", ok)
