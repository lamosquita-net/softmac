"""Pruebas de privacidad, con datos inventados: qué ADN sale, con permiso de quién, y que nada use la red."""
import hashlib, os, socket, sys, tempfile
FOTOS = sys.argv[1] if len(sys.argv) > 1 else ""
os.environ["GENEA_DATOS"] = D = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import ventana as V, genes as G
from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication, QLabel
from gramps.gen.db import DbTxn
from gramps.gen.lib import Attribute, Citation, Event, EventRef, Note, Source
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def foto(x, n):
    x.setAttribute(Qt.WA_DontShowOnScreen); x.show(); app.processEvents()
    if FOTOS: x.grab().save(os.path.join(FOTOS, n + ".png"))
# La red, cerrada de verdad: ni conectar, ni escuchar, ni preguntar una dirección. En 127.0.0.1, para no salir de aquí aunque fallara
def corta(fn):
    try: fn(); return False
    except PermissionError as e: return "no se conecta" in str(e)
s = socket.socket(); u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
es("red cerrada", [corta(f) for f in (lambda: s.connect(("127.0.0.1", 9)), lambda: s.bind(("127.0.0.1", 0)), lambda: u.sendto(b"x", ("127.0.0.1", 9)), lambda: socket.getaddrinfo("127.0.0.1", 9), lambda: socket.gethostbyname("localhost"))], [True] * 5); s.close(); u.close()
huella = lambda r: hashlib.sha256(open(r, "rb").read()).hexdigest(); origen = huella(V.puente.FAMILIA)
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; de = lambda t: A.buscar(t)[0][0]; clara, martin, irene, teresa, jaime = (de(t) for t in ("clara valdorre", "martin escarpa", "irene escarpa", "teresa valdorre", "jaime valdorre"))
# Sin ADN en el árbol
d = V.Exportar(w); d.que["adn"].setChecked(True); es("árbol sin ADN", (d.gente, d.dice.text(), d.si.isEnabled(), d.opciones()["adn"]), ([], "En este árbol no hay datos de ADN.", True, set())); d.close()
def prueba(h, empresa, grupo, gente):
    x = dict(G.prueba(empresa), materno=grupo, gente=gente); G.guarda(A, h, G.lee(A, h), G.lee(A, h) + [x])
prueba(clara, "MyHeritage", "ZZCLARA", [G.vacio(nombre="ZZFUERA", cm=50.0), G.vacio(nombre="ZZTERESA", cm=870.0, h=teresa), G.vacio(nombre="ZZIRENE", cm=3400.0, h=irene)])
prueba(martin, "AncestryDNA", "ZZMARTIN", [])
with DbTxn("x", db) as t:  # ADN escrito de otras maneras: una nota, un hecho y una cita, algunos compartidos entre dos personas
    def nota(x):
        n = Note(x); db.add_note(n, t); return n.handle
    fu = Source(); fu.set_title("Resultados de ADN"); db.add_source(fu, t); ci = Citation(); ci.set_reference_handle(fu.handle); ci.set_page("ZZCITA"); db.add_citation(ci, t); ci2 = Citation(); ci2.set_reference_handle(fu.handle); ci2.set_page("ZZDEELLA"); db.add_citation(ci2, t)
    ev = Event(); ev.set_type("Prueba de ADN"); ev.set_description("ZZHECHO"); ev.add_note(nota("ZZHONDA cromosoma 7")); db.add_event(ev, t); er = EventRef(); er.ref = ev.handle; ambos = nota("ADN de los dos ZZAMBOS"); solo = nota("Mi ADN ZZSOLO")
    c = db.get_person_from_handle(clara); c.add_note(ambos); c.add_note(solo); c.add_citation(ci2.handle); db.commit_person(c, t)
    m = db.get_person_from_handle(martin); m.add_note(ambos); m.add_event_ref(er); m.add_citation(ci.handle); db.commit_person(m, t)
    f = db.get_family_from_handle(c.get_family_handle_list()[0]); a = Attribute(); a.set_type("ADN"); a.set_value("ZZFAMILIA"); f.add_attribute(a); db.commit_family(f, t)
A.olvida(); es("de quién hay ADN", V.exportar.con_adn(db), {clara, martin, teresa, irene})
TODO = ("ZZCLARA", "ZZMARTIN", "ZZFUERA", "ZZTERESA", "ZZIRENE", "ZZCITA", "ZZDEELLA", "ZZHECHO", "ZZHONDA", "ZZAMBOS", "ZZSOLO", "ZZFAMILIA"); r = os.path.join(D, "a.ged")
def sale(**q):
    w.escribe(r, dict(dict(vivos=True, privado=True, fotos=True), **q)); s = open(r, encoding="utf-8-sig").read(); return {z for z in TODO if z in s}
es("por defecto, nada, aunque salga todo lo demás", sale(), set()); es("nadie marcado, nada", sale(adn=set(), listas=True), set())
es("solo ella", sale(adn={clara}), {"ZZCLARA", "ZZSOLO", "ZZDEELLA"}); es("solo él", sale(adn={martin}), {"ZZMARTIN", "ZZHECHO", "ZZHONDA", "ZZCITA"}); es("la otra parte sola no abre lo de ella", sale(adn={teresa, irene}), set())
es("lo de dos, con las dos", sale(adn={clara, teresa}) - sale(adn={clara}), {"ZZTERESA"}); es("la pareja", sale(adn={clara, martin}) - sale(adn={clara}) - sale(adn={martin}), {"ZZAMBOS", "ZZFAMILIA"})
es("los de fuera, solo si se piden", sale(adn={clara}, listas=True) - sale(adn={clara}), {"ZZFUERA"}); es("todos", sale(adn={clara, martin, teresa, irene}, listas=True), set(TODO))
vive = V.exportar.viven(db); vivas = {h for h in (clara, martin, teresa, irene) if vive(h)}; es("hay de las dos clases", 0 < len(vivas) < 5, True); es("de quien vive, nada si no se pide también", "ZZCLARA" in sale(adn={clara}, vivos=False), False)
# La ventana
d = V.Exportar(w); foto(d, "1-exportar"); es("empieza apagado", (d.permiso.isVisible(), d.si.isEnabled(), d.opciones()), (False, True, dict(vivos=False, adn=False, privado=False, fotos=False)))
d.que["adn"].setChecked(True); app.processEvents(); es("nadie marcado y no deja seguir", (d.marcadas(), d.lista.count(), d.otros.isChecked(), d.consta.isChecked(), d.si.isEnabled()), (set(), 4, False, False, False)); foto(d, "2-permisos")
i = next(i for i in map(d.lista.item, range(4)) if i.data(Qt.UserRole) == clara); i.setCheckState(Qt.Checked); es("falta decir que consta", (d.si.isEnabled(), d.opciones()["adn"]), (False, set())); d.consta.setChecked(True); es("ya se puede", (d.si.isEnabled(), d.opciones()["adn"], d.opciones()["listas"]), (True, {clara}, False)); foto(d, "3-con-permiso")
i.setCheckState(Qt.Unchecked); es("sin nadie, otra vez no", d.si.isEnabled(), False); d.gra.setChecked(True); app.processEvents(); es("la copia completa avisa", (d.si.isEnabled(), d.ojo.isVisible()), (True, True)); foto(d, "4-copia"); d.close(); d = V.Exportar(w); d.que["adn"].setChecked(True); es("no se recuerda", (d.marcadas(), d.consta.isChecked()), (set(), False)); d.close()
p = V.Privacidad(w); foto(p, "5-privacidad"); es("se explica", all(any(z in q.text() for q in p.findChildren(QLabel)) for z in ("este Mac", "internet", "ADN", "permiso", ".gramps")), True); es("en el menú", "Privacidad…" in [a.text() for m in w.menuBar().actions() for a in m.menu().actions()], True); p.close()
es("original intacto", huella(V.puente.FAMILIA), origen); w.close(); print("PRUEBAS BIEN:", ok)
