"""Pruebas del ADN, sin enseñar ventana y con datos inventados. Con una carpeta detrás, deja allí fotos."""
import gzip, hashlib, os, re, sys, tempfile, time
FOTOS = sys.argv[1] if len(sys.argv) > 1 else ""
D = os.environ["GENEA_DATOS"] = tempfile.mkdtemp(prefix="genea-"); os.environ["GENEA_FOTO"] = "x"; os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
import socket
def _sin_red(*a, **k): raise AssertionError("intento de usar la red")
socket.socket.connect = _sin_red; socket.getaddrinfo = _sin_red
import ventana as V, genes as G, adn as N
from PySide6.QtWidgets import QApplication, QLabel, QPushButton
from PySide6.QtCore import Qt
from gramps.gen.db import DbTxn
from gramps.gen.lib import Attribute, ChildRefType, Note, PersonRef
app = QApplication(["x"]); w = V.Ventana(); w.setAttribute(Qt.WA_DontShowOnScreen); w.show(); v = w.vista; ok = 0
def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1
def foto(x, n):
    if FOTOS: app.processEvents(); x.grab().save(os.path.join(FOTOS, n + ".png"))
def fich(n, t, cod="utf-8"):
    f = os.path.join(D, n); open(f, "w", encoding=cod, newline="").write(t); return f
def todo():
    x = os.path.join(D, "foto.gramps"); V.exportar.a_gramps(v.arbol, x); return re.sub(r' change="[0-9]+"', "", gzip.decompress(open(x, "rb").read()).decode())
def falla(fn):
    try: fn(); return ""
    except ValueError as e: return str(e)
huella = lambda r: hashlib.sha256(open(r, "rb").read()).hexdigest(); origen = huella(V.puente.FAMILIA)
assert w.abre(V.puente.FAMILIA); A = v.arbol; db = A.db; de = lambda t: A.buscar(t)[0][0]; clara, martin, irene, jaime, teresa, julian = (de(t) for t in ("clara valdorre", "martin escarpa", "irene escarpa", "jaime valdorre", "teresa valdorre", "julián valdorre"))
suelto = lambda: [h for h in db.get_note_handles() if not any(True for _ in db.find_backlink_handles(h))]
# Parentescos del árbol
ll = lambda a, b: (lambda k: G.como_se_llama(k, A.persona(b).sexo) if k else None)(G.parentesco(A, a, b))
es("parentescos", [ll(clara, x) for x in (irene, jaime, teresa, A.padres(clara)[0], A.padres(clara)[1], martin, clara)], ["hija", "hermano", "tía", "padre", "madre", None, "la misma persona"]); es("al revés", (ll(teresa, clara), ll(irene, jaime), ll(jaime, irene), ll(irene, teresa)), ("sobrina", "tío", "sobrina", "tía abuela"))
nom = lambda *k: G.como_se_llama(k, 1); fem = lambda *k: G.como_se_llama(k, 0)
es("nombres", (nom(2, 2, 0), fem(2, 2, 0), fem(3, 3, 0), nom(3, 2, 0), nom(4, 2, 0), fem(2, 3, 0), nom(2, 4, 0), fem(1, 1, 1), nom(3, 0, 0), fem(1, 3, 0), nom(3, 1, 0), nom(6, 6, 0)), ("primo hermano", "prima hermana", "prima segunda", "primo hermano de uno de sus padres", "primo hermano de uno de sus abuelos", "hija de un primo hermano", "nieto de un primo hermano", "media hermana", "bisabuelo", "sobrina nieta", "tío abuelo", "primo quinto"))
# Qué puede ser
es("lo primero", [G.podria(c)[0] for c in (3480, 2600, 870, 230, 15, 5, 7000)], ["padre, madre o hijo", "hermano", "primo hermano", "primo segundo", "pariente lejano", "pariente lejano, o coincidencia por azar", "la misma persona o un gemelo"]); es("sin dato", G.podria(None), []); es("todas las cantidades dan algo", all(G.podria(c) for c in range(1, 3800)), True); es("tabla con sentido", all(lo <= m <= hi and a <= b for (a, b, _), (_, m, lo, hi) in G.TABLA.items()), True)
es("encaja", (G.encaja((2, 2, 0, False), 870)[0], G.encaja((2, 2, 0, False), 90)[0], G.encaja((2, 2, 0, False), 90, True)[0], G.encaja((2, 2, 0, True), 1500)[0], G.encaja(None, 800)[0], G.encaja(None, 12)[0], G.encaja((9, 9, 0, False), 9)[0]), (True, False, None, None, False, None, None)); es("dicho", G.encaja((0, 1, 0, False), 3485)[1], "Encaja: lo normal es entre 2.376 y 3.720 cM, unos 3.485 de media.")
es("cifras", (G.cifra(1234.5, 1), G.cifra(870.0, 1), G.cifra(None), G.cifra(12345)), ("1.234,5", "870", "", "12.345"))
# Números de cada país
es("números", (G._numeros(["1,234.5", "870.5"], True), G._numeros(["1.234", "870"], True), G._numeros(["12,5%", ""], False), G._numeros(["870,5 cM (12%)", "1.234,5"], True), G._numeros(["3.485", "8.5"], True), G._numeros(["nada"], True)), ([1234.5, 870.5], [1234, 870], [12.5, None], [870.5, 1234.5], [3.485, 8.5], [None]))
# Listas con distintas columnas, separadores y letras
F1 = fich("mh.csv", '\ufeffDNA Match ID,Name,Age,Country,Estimated relationships,Total cM shared,Percent DNA shared,Number of shared segments,Largest segment (cM),Notes\r\nD-1,"Ñuño, Prueba",60\'s,Spain,"1st cousin",870.5,12.3%,25,90.1,\r\nD-2,Ada Prueba,,,"2nd cousin","1,029.5",14.5%,30,101,"de ""Lugo"""\r\nD-3,Lejana Prueba,,,,12.1,0.2%,1,12.1,\r\nD-4,Ada Prueba,,,,45.5,0.6%,2,30,\r\n')
c, f, k = G.lee_lista(F1); es("columnas", {a: c[i] for a, i in k.items()}, {"nombre": "Name", "id": "DNA Match ID", "dice": "Estimated relationships", "cm": "Total cM shared", "pct": "Percent DNA shared", "seg": "Number of shared segments", "mayor": "Largest segment (cM)", "nota": "Notes"}); l = G.convierte(f, k)
es("filas", (len(l), l[0]["nombre"], l[0]["cm"], l[1]["cm"], l[1]["nota"], l[0]["seg"]), (4, "Ñuño, Prueba", 870.5, 1029.5, 'de "Lugo"', 25))
c, f, k = G.lee_lista(fich("es.csv", "Coincidencia;cM compartidos;Porcentaje de ADN compartido;Segmentos compartidos;Segmento más largo;Parentesco\nÍñigo Prueba;870,5;12,3 %;25;90,1;Primo\nEva;1.200,0;17;30;100;\n", "cp1252")); l = G.convierte(f, k); es("en español", [(x["nombre"], x["cm"], x["pct"], x["seg"], x["mayor"], x["dice"]) for x in l], [("Íñigo Prueba", 870.5, 12.3, 25, 90.1, "Primo"), ("Eva", 1200, 17, 30, 100, "")])
c, f, k = G.lee_lista(fich("ft.csv", "Full Name,First Name,Match Date,Relationship Range,Shared DNA,Longest Block,X-Match,Notes\nAda P,Ada,2020,1st,870.5,90,12,\n")); es("sin confundir la X", {a: c[i] for a, i in k.items()}, {"nombre": "Full Name", "dice": "Relationship Range", "cm": "Shared DNA", "mayor": "Longest Block", "nota": "Notes"})
c, f, k = G.lee_lista(fich("23.csv", "Display Name,Percent DNA Shared,Number of Segments\nAda,12.5%,20\n")); x = G.convierte(f, k)[0]; es("solo porcentaje", (x["cm"], G.compartido(x)), (None, "unos 930 cM"))
c, f, k = G.lee_lista(fich("tr.csv", "Name,Match Name,Chromosome,Start Location,End Location,Start RSID,End RSID,Centimorgans,SNPs\nYo,Ada,1,1,2,rs1,rs2,20.5,900\nYo,Ada,2,1,2,rs1,rs2,30,900\nYo,Ada,X,1,2,rs1,rs2,50,900\nYo,Blas,3,1,2,rs1,rs2,9,900\n")); es("una fila por tramo", [(x["nombre"], x["cm"], x["seg"], x["mayor"]) for x in G.convierte(f, k)], [("Ada", 50.5, 2, 30.0), ("Blas", 9.0, 1, 9.0)])
es("rechaza el bruto", ["bruto" in falla(lambda t=t: G.lee_lista(fich("b.txt", t))) for t in ("#AncestryDNA raw data\nrsid\tchromosome\tposition\tallele1\tallele2\nrs1\t1\t82154\tA\tA\n", "RSID,CHROMOSOME,POSITION,RESULT\nrs1,1,2,AA\n", "# rsid\tchromosome\tposition\tgenotype\nrs1\t1\t2\tAA\n", "rs1\t1\t752721\tA\tG\nrs2\t1\t759036\tG\tG\n", '"rs1","1","752721","AG"\n"rs2","X","759036","GG"\n')], [True] * 5); es("rechaza lo demás", [bool(falla(lambda t=t: G.lee_lista(fich("c.csv", t)))) for t in ("", "hola", "PK\3\4xx", "Name,cM\n")], [True] * 4)
es("el .zip se explica", "bruto" in falla(lambda: G.lee_lista(fich("z.zip", "PK\3\4xx"))), True)
# Orígenes pegados
es("pegar", G.lee_origenes("Orígenes\n\nPenínsula Ibérica 62,5 %\nVasco\n12%\nRanges from 5% to 20%\n3 %\nNorte de África\nFrancia: <1 %"), [("Península Ibérica", 62.5), ("Vasco", 12.0), ("Norte de África", 3.0), ("Francia", 1.0)])
# La ventana: dos empresas, orígenes, lista importada
v.centra(clara); ini = todo()
def abre(h):
    d = N.Adn(w, h); d.setAttribute(Qt.WA_DontShowOnScreen); d.show(); app.processEvents(); return d
def guarda(d, h):
    u = db.undodb.undo_count; w.guarda(h, d.viejo, d.nuevo(), G.guarda); d.deleteLater(); app.processEvents(); return db.undodb.undo_count - u
def texto(): return "\n".join([q.text() for q in w.panel.widget().findChildren(QLabel)] + [q.text() for q in w.panel.widget().findChildren(QPushButton)])
es("sin ADN no sale nada", "\nADN\n" in texto(), False); d = abre(clara); es("vacía", (d.hojas.currentIndex(), d.nuevo()), (0, [])); foto(d, "1-empresas"); d.anade(""); es("sin rellenar no cuenta", (d.nuevo(), guarda(d, clara), todo() == ini), ([], 0, True))
d = abre(clara); d.empresas["MyHeritage"].click(); d.pega("Península Ibérica 62,5 %\nVasco 12 %\nNorte de África 3,5 %\nFrancia 22 %"); es("suma", d.suma.text(), "Suman 100 %."); d.materno.setText("H1a"); d.fecha.setText("2019"); d.notas.setPlainText("Kit inventado\n\nOrígenes\nno\tes esto"); foto(d, "2-origenes"); d.importa(F1); es("desde 20 cM", [x["nombre"] for x in d.ps[0]["gente"]], ["Ada Prueba", "Ñuño, Prueba", "Ada Prueba"])
d.hojitas.setCurrentIndex(1); d.vista.selectRow(1); d.coloca(teresa); es("dice si encaja", ("su tía" in d.pie.text(), "Conviene revisarlo" in d.pie.text()), (True, True)); foto(d, "3-parientes"); d.vista.selectRow(0); foto(d, "4-puede-ser"); es("dice qué puede ser", d.pie.text().startswith("Puede ser: primo hermano"), True)
d._elige(-1); d.empresas["AncestryDNA"].click(); es("dos pruebas", [x["empresa"] for x in d.ps], ["MyHeritage", "AncestryDNA"]); d._cambia([G.vacio(nombre="Jaime P.", cm=2600.0)]); d.vista.selectRow(0); d.coloca(jaime); d.lista.setCurrentRow(0); es("al volver sigue todo", (d.materno.text(), len(d.regiones), len(d.tabla.l), d.notas.toPlainText().startswith("Kit")), ("H1a", 4, 3, True))
es("un solo paso", guarda(d, clara), 1); con = todo(); x = G.lee(A, clara); es("lo guardado", ([(p["empresa"], p["materno"], p["fecha"], len(p["gente"])) for p in x], x[0]["origenes"][0], x[0]["notas"]), ([("MyHeritage", "H1a", "2019", 3), ("AncestryDNA", "", "", 1)], ("Península Ibérica", 62.5), "Kit inventado\n\nOrígenes\nno\tes esto"))
y = next(y for y in x[0]["gente"] if y["h"]); es("en el árbol", (y["h"], y["nombre"], y["cm"], y["pct"], y["seg"], y["id"]), (teresa, "Ñuño, Prueba", 870.5, 12.3, 25, "D-1")); t = texto(); es("la ficha", [z in t for z in ("MyHeritage", "AncestryDNA", "Grupo materno: H1a", "Península Ibérica", "62,5 %", "2 parientes por ADN sin colocar", "Hermano · 2.600 cM · AncestryDNA", "Tía · 870 cM · MyHeritage", "Conviene revisarlo")], [True] * 9); foto(w, "5-ficha"); w.panel.verticalScrollBar().setValue(9999); foto(w, "6-ficha"); foto(w.panel.widget(), "7-ficha-entera")
v.elige(teresa); app.processEvents(); es("y en la otra persona", "Sobrina · 870 cM · MyHeritage" in texto(), True); v.elige(clara)
w.deshace(); es("deshacer", todo() == ini, True); w.deshace(True); es("rehacer", todo() == con, True)
# El botón de importar, siempre a la vista; el bruto se explica y no deja nada
d = abre(irene); d.anade("AncestryDNA"); es("botón en las tres hojas", [(d.hojitas.setCurrentIndex(k), app.processEvents(), d.b_imp.isVisible())[2] for k in range(3)], [True] * 3); d.hojitas.setCurrentIndex(0); foto(d, "11-ancestry"); es("dice qué sirve y para qué vale el bruto", ("Sirve:" in d.que_da.text(), "«Comparar dos ADN…»" in d.que_da.text()), (True, True)); n = d.nuevo()
d.importa(fich("bruto.txt", "#AncestryDNA raw data\nrsid\tchromosome\tposition\tallele1\tallele2\nrs1\t1\t82154\tA\tA\n")); es("ofrece lo que sí se puede", [b.text() for b in (d.aviso.comp, d.aviso.pegar, d.aviso.mano)], ["Comparar con otro ADN…", "Pegar orígenes…", "Apuntar pariente…"]); es("no deja nada", d.nuevo() == n, True); d.aviso.setAttribute(Qt.WA_DontShowOnScreen); d.aviso.show(); foto(d.aviso, "12-bruto"); d.aviso.close(); d.importa(F1); es("al importar se ve la lista", d.hojitas.currentIndex(), 1); d.close(); d.deleteLater()
# Abrir y guardar sin tocar; editar lo demás de la persona no toca el ADN, y al revés
d = abre(clara); es("sin tocar", (d.nuevo() == d.viejo, guarda(d, clara)), (True, 0)); e = V.Editar(w, clara); es("no sale en los datos extra", [q["tipo"] for q in e.viejo["extras"]], ["Ocupación"]); ex = A.extras(clara); e._extra(e.findChildren(V.QVBoxLayout)[0], dict(de=clara, i=None, tipo="Color de ojos", valor="Verdes", privado=False)); w.guarda(clara, e.viejo, e.nuevo()); es("los datos extra no lo pisan", (G.lee(A, clara)[0]["gente"], [k[0] for k in A.extras(clara)[0][1]]), (x[0]["gente"], ["Ocupación", "Color de ojos"]))
e = V.Editar(w, clara); e._quita(e.extras, e.extras[-1]); w.guarda(clara, e.viejo, e.nuevo()); es("ni al quitarlos", (len(G.lee(A, clara)), A.extras(clara)), (2, ex)); es("nada suelto", suelto(), [])
# Volver a importar pone al día y no quita; el sitio en el árbol se conserva
F2 = fich("mh2.csv", "DNA Match ID,Name,Total cM shared,Notes\nD-1,Otro nombre,880.5,x\nD-9,Nueva Prueba,100,\nD-10,Menuda,9,\n"); d = abre(clara); d.importa(F2); g = d.ps[0]["gente"]; es("puesta al día", sorted((q["nombre"], q["cm"], bool(q["h"])) for q in g), [("Ada Prueba", 45.5, False), ("Ada Prueba", 1029.5, False), ("Nueva Prueba", 100.0, False), ("Otro nombre", 880.5, True)]); n = len(g); d.importa(F2); es("dos veces, igual", len(d.ps[0]["gente"]), n); i = N.Importar(d, F1, d.ps[0]["gente"]); i.setAttribute(Qt.WA_DontShowOnScreen); i.show(); foto(i, "8-importar"); es("las columnas, elegidas y recogidas", (i.columnas.isVisible(), i.si.isEnabled(), i.c["cm"].currentIndex() > 0), (False, True, True)); i.cambia.click(); app.processEvents(); es("se pueden cambiar", i.columnas.isVisible(), True); foto(i, "8b-columnas"); i.c["cm"].setCurrentIndex(0); i.c["pct"].setCurrentIndex(0); es("sin cantidad no se importa", i.si.isEnabled(), False); i.close(); i = N.Importar(d, fich("otra.csv", "Ciudad,Habitantes\nLugo,98000\n"), []); es("si no es una lista, lo dice", ("No encuentro" in i.cabeza.text(), i.si.isEnabled()), (True, False)); i.setAttribute(Qt.WA_DontShowOnScreen); i.show(); foto(i, "8c-no-es"); i.close()
es("un paso", guarda(d, clara), 1); es("una sola unión", [p.get_relation() for p in db.get_person_from_handle(clara).get_person_ref_list()], ["ADN", "ADN"])
# A mano
m = N.Pariente(d, G.vacio()); m.c["nombre"].setText("Bea"); m.c["cm"].setText("870,5"); m.c["pct"].setText("12,3"); m.c["seg"].setText("20"); es("a mano", {k: q for k, q in m.valor().items() if q}, dict(nombre="Bea", cm=870.5, pct=12.3, seg=20)); es("lo dice", m.pie.text().startswith("Puede ser: primo hermano"), True); foto(m, "9-mano"); m.c["cm"].setText("mucho"); es("no traga cualquier cosa", m.si.isEnabled(), False)
q = N.Quien(d, A, G.vacio(nombre="Valdorre", cm=870.0), {clara}); es("buscar quién es", (q.gente.count() > 3, clara in [q.gente.item(k).data(Qt.UserRole) for k in range(q.gente.count())], q.si.isEnabled()), (True, False, False)); q.gente.setCurrentRow(0); es("elegido", q.si.isEnabled(), True)
# ADN reconstruido
d = abre(martin); d.rehecho.click(); d.empresa.setCurrentText("Programa inventado"); d._cambia([G.vacio(nombre="Irene", cm=1500.0)]); d.vista.selectRow(0); d.coloca(irene); es("cuenta con que falta", "reconstruido, que está incompleto" in d.pie.text(), True); foto(d, "10-reconstruido"); guarda(d, martin); v.elige(irene); app.processEvents(); es("también visto desde ella", ("Padre · 1.500 cM" in texto(), "Conviene" in texto()), (True, False)); v.elige(martin); app.processEvents(); es("se dice siempre", "Reconstruido con el ADN de sus parientes" in texto(), True)
# Quitar a alguien del árbol: el dato de ADN no se pierde
es("parentesco por su hija", ll(irene, martin), "padre"); b = todo(); w.separa(teresa, "quitar"); g = G.lee(A, clara)[0]["gente"]; es("vuelve a estar sin colocar", [(q["h"], q["cm"]) for q in g if q["id"] == "D-1"], [(None, 880.5)]); es("sin rastro suelto", suelto(), []); w.deshace(); es("deshacer", todo() == b, True); teresa = de("teresa valdorre")
# Quitar del árbol, quitar gente y quitar una prueba
d = abre(clara); d.vista.selectRow(next(k for k, q in enumerate(d.tabla.ver) if q["h"])); d.coloca(); guarda(d, clara); es("ya no es ella", len(G.uniones(A, clara)), 1); d = abre(clara); d.vista.selectAll(); d.quita_gente(); guarda(d, clara); es("lista vacía", (G.lee(A, clara)[0]["gente"], suelto()), ([], [])); d = abre(clara); d.lista.setCurrentRow(0); d.quita(); guarda(d, clara); es("queda la otra", [p["empresa"] for p in G.lee(A, clara)], ["AncestryDNA"]); es("nada suelto", suelto(), [])
d = abre(clara); d.quita(); guarda(d, clara); es("sin pruebas", (G.lee(A, clara), G.uniones(A, clara), suelto()), ([], [], []))
for _ in range(4): w.deshace()
# No sale en un GEDCOM si no se pide; en .gramps va entero y vuelve
g = os.path.join(D, "a.ged"); sale = lambda **q: (V.exportar.a_gedcom(A, g, **q), open(g, encoding="utf-8-sig").read())[1]; s = sale(vivos=True); es("GEDCOM sin ADN", [z for z in ("ADN", "MyHeritage", "Ancestry", "H1a", "Ibérica", "Prueba", "880", "inventado") if z in s], []); s = sale(vivos=True, adn=True); es("los parientes que no están en el árbol, aparte", "Nueva Prueba" in s, False); s = sale(vivos=True, adn=True, listas=True); es("si se pide, sí", all(z in s for z in ("MyHeritage", "H1a", "Nueva Prueba")), True); s = sale(adn=True); es("de los vivos, nunca sin pedirlo", "H1a" in s, False)
d = abre(clara); d.privado.setChecked(True); guarda(d, clara); s = sale(vivos=True, adn=True); es("privada", ("H1a" in s, "Nueva Prueba" in s, "Otro nombre" in s), (False, False, False)); es("se ve privada", "(privada)" in texto() or (v.elige(clara), app.processEvents(), "(privada)" in texto())[2], True); w.deshace()
antes = G.lee(A, clara); z = os.path.join(D, "vuelta.gramps"); V.exportar.a_gramps(A, z); FOTOS and V.exportar.a_gramps(A, os.path.join(FOTOS, "adn.gramps")); assert w.abre(z); A = v.arbol; db = A.db; es("vuelve igual", (G.lee(A, de("clara valdorre")), len(G.uniones(A, de("clara valdorre"))), len(G.uniones(A, de("teresa valdorre")))), (antes, 2, 1)); clara, teresa, jaime = de("clara valdorre"), de("teresa valdorre"), de("jaime valdorre")
# Lo que venga de Gramps o de otro programa: tramos en una asociación «DNA» y un dato «Prueba de ADN» sin nota
with DbTxn("x", db) as t:
    p = db.get_person_from_handle(jaime); r = PersonRef(); r.set_reference_handle(teresa); r.set_relation("DNA"); n = Note("Chromosome,Start Location,End Location,Centimorgans,SNPs\n6,6358001,18115715,19.6,74247\n7,1,2,30.4,5"); db.add_note(n, t); r.add_note(n.handle); p.add_person_ref(r); a = Attribute(); a.set_type("Prueba de ADN"); a.set_value("hecha en 2015"); p.add_attribute(a); db.commit_person(p, t)
A.olvida(); u = G.uniones(A, jaime); es("los tramos de Gramps", [(q[0], q[2]["cm"], q[2]["seg"]) for q in u if q[0] == teresa], [(teresa, 50.0, 2)]); es("el dato suelto sigue en los datos extra", A.extras(jaime)[0][1][-1][1], "hecha en 2015"); d = abre(jaime); d.anade("GEDmatch"); guarda(d, jaime); es("y no se toca", (len(G.uniones(A, jaime)), len(A.extras(jaime)[0][1]), len(G.lee(A, jaime))), (2, 2, 1))
# Adoptivos: no son de sangre
f = db.get_person_from_handle(clara).get_parent_family_handle_list()[0]
with DbTxn("x", db) as t:
    o = db.get_family_from_handle(f); c = next(c for c in o.get_child_ref_list() if c.ref == clara); c.set_father_relation(ChildRefType.ADOPTED); c.set_mother_relation(ChildRefType.ADOPTED); db.commit_family(o, t)
A.olvida(); es("adoptada", (ll(clara, jaime), ll(clara, de("irene escarpa"))), (None, "hija"))
# Una lista muy larga
FL = fich("larga.csv", "Name,Total cM\n" + "".join(f"Persona {i},{8 + i % 400}.5\n" for i in range(30000))); d = abre(clara); t0 = time.time(); d.importa(FL); t1 = time.time(); n = len(d.ps[0]["gente"]); w.guarda(clara, d.viejo, d.nuevo(), G.guarda); t2 = time.time(); d = abre(clara); t3 = time.time(); es("lista larga entera", (n > 28000, len(d.ps[0]["gente"])), (True, n)); d.busca.setText("persona 29999"); es("busca en ella", d.tabla.rowCount(), 1); d.busca.clear(); d.vista.sortByColumn(0, Qt.AscendingOrder); es("ordena por nombre", d.tabla.ver[0]["nombre"] < d.tabla.ver[-1]["nombre"], True); es("y al revés", (d.vista.sortByColumn(0, Qt.DescendingOrder), d.tabla.ver[0]["nombre"] > d.tabla.ver[-1]["nombre"])[1], True); d.solo.setChecked(True); es("solo los del árbol", all(q["h"] for q in d.tabla.ver), True); print(f"30.000 filas: importar {t1 - t0:.1f} s, guardar {t2 - t1:.1f} s, abrir {t3 - t2:.1f} s"); t3 = time.time(); v.elige(jaime); v.elige(clara); print(f"ficha {time.time() - t3:.2f} s")
es("original intacto", huella(V.puente.FAMILIA), origen); w.close(); print("PRUEBAS BIEN:", ok)
