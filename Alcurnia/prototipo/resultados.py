"""Los resultados de ADN de una persona, de un vistazo: en una pantalla propia o en una ventana aparte.

Aquí solo se enseña lo que ya está guardado en el árbol. Los cálculos los hacen otros módulos (haplo, ancestria, comparar)
y aquí solo se les llama. El fichero de ADN en bruto se lee en este ordenador: no se copia, no se guarda y no sale de aquí.
"""
import types

from PySide6.QtCore import QRectF, Qt, Signal
from PySide6.QtGui import QColor, QFont, QPainter, QPainterPath, QPalette, QPen
from PySide6.QtWidgets import (QDialog, QFileDialog, QFrame, QGridLayout, QHBoxLayout, QLabel, QListWidget, QListWidgetItem, QProgressBar, QPushButton, QScrollArea, QTabWidget, QVBoxLayout, QWidget)

import adn as N
import exportar
import genes
from genes import cantidad, cifra, compartido

FOCO = {False: "#0b6e84", True: "#5cc2d6"}
TOPE = 8  # colores distintos; lo demás se junta en «Otros»
HOY, ANTES = "Poblaciones de hoy más parecidas", "Poblaciones antiguas más parecidas"
SUELTA = "Arrastra aquí el fichero de ADN tal como lo da la empresa (el .zip o .txt grande), o elígelo. Se sacan la línea paterna, la materna y los orígenes."
AQUI = "Todo se calcula en este ordenador. El fichero no se copia, no se guarda y no sale de aquí."
SIN_PANEL = "Esta versión todavía no trae el panel de poblaciones: los orígenes no se pueden calcular aún."


def _gris(t, chico=False):
    q = N._texto(t); pal = q.palette(); c, f = pal.color(QPalette.WindowText), pal.color(QPalette.Window); pal.setColor(QPalette.WindowText, QColor((c.red() * 7 + f.red() * 3) // 10, (c.green() * 7 + f.green() * 3) // 10, (c.blue() * 7 + f.blue() * 3) // 10)); q.setPalette(pal)
    if chico:
        l = q.font(); l.setPointSizeF(l.pointSizeF() * .9); q.setFont(l)
    return q


def _titulo(t, f=1.15):
    q = N._texto(t, True); l = q.font(); l.setPointSizeF(l.pointSizeF() * f); q.setFont(l); return q


def _enlace(t, fn):
    b = N._boton(t, fn); b.setProperty("enlace", True); b.setCursor(Qt.PointingHandCursor); return b


def pliega(o):
    """Los orígenes, de mayor a menor. Si hay más de ocho, o varios que no llegan al 1 %, los pequeños se juntan en «Otros»: así cada color es siempre de una sola zona."""
    o = sorted(((n, p or 0) for n, p in o), key=lambda x: -x[1]); k = min(TOPE - 1, sum(1 for _, p in o if p >= 1)) if len(o) > TOPE or sum(1 for _, p in o if p < 1) > 1 else len(o)
    return o if k == len(o) else o[:k] + [("Otros", round(sum(p for _, p in o[k:]), 1))]


def junta(arbol, h):
    """Todo lo que hay guardado del ADN de una persona, ya ordenado para enseñarlo."""
    ps = genes.lee(arbol, h); con = [x for x in ps if x["origenes"]]; suya = next((x for x in con if x["empresa"] == N.CALCULADO), con[0] if con else None)
    r = dict(pruebas=ps, origenes=pliega(suya["origenes"]) if suya else [], de=(suya["empresa"] or "Prueba de ADN") if suya else "", hoy=[], antes=[], gente=[])
    for k in ("paterno", "materno"):
        r[k] = next((x[k] for x in ps if x[k]), "")
    for x in ps:
        for linea in x["notas"].split("\n"):
            for que, clave in ((HOY, "hoy"), (ANTES, "antes")):
                if linea.startswith(que + ":") and not r[clave]:
                    r[clave] = [t.strip() for t in linea[len(que) + 1:].rstrip(". ").split(";") if t.strip()]
    for otro, empresa, d, _ in genes.uniones(arbol, h):
        k = genes.parentesco(arbol, h, otro); r["gente"].append((arbol.nombre_de(otro) or "Sin nombre", cantidad(d)[0], genes.como_se_llama(k, arbol.persona(otro).sexo).capitalize() if k else "", compartido(d), otro))
    for x in ps:
        for y in x["gente"]:
            if not y["h"]:
                c = cantidad(y)[0]; pos = genes.podria(c) if c else []; r["gente"].append((y["nombre"] or "Sin nombre", c, "Puede ser: " + pos[0] if pos else "Sin colocar en el árbol", compartido(y), None))
    r["gente"].sort(key=lambda x: -(x[1] or 0)); return r


def con_adn(arbol):
    """Las personas del árbol con algún dato de ADN, por orden de nombre."""
    return sorted(exportar.con_adn(arbol.db), key=lambda x: genes.llano(arbol.nombre_de(x) or ""))


# --- Las piezas ---

class Rosca(QWidget):
    """Los orígenes, en una rosca. Los colores se repiten en la lista de al lado, siempre con su nombre."""

    def __init__(self, o, lado=190):
        super().__init__(); self.o = o; self.setFixedSize(lado, lado); self.setAccessibleName("Orígenes: " + ", ".join(f"{n} {N._pct(p)}" for n, p in o))

    def paintEvent(self, _):
        g = QPainter(self); g.setRenderHint(QPainter.Antialiasing); d = self.width(); gr = d * .13; r = QRectF(gr / 2 + 1, gr / 2 + 1, d - gr - 2, d - gr - 2); l = N.TONOS[N._noche(self)]; total = max(100, sum(p for _, p in self.o)); desde = 90.0
        g.setPen(QPen(self.palette().color(QPalette.Mid), gr, Qt.SolidLine, Qt.FlatCap)); g.drawEllipse(r)
        for i, (_, p) in enumerate(self.o):
            a = p / total * 360; g.setPen(QPen(QColor(l[i % len(l)]), gr, Qt.SolidLine, Qt.FlatCap)); g.drawArc(r, round(desde * 16), -round(max(.5, a - 1.6) * 16)); desde -= a
        if self.o:
            g.setPen(self.palette().color(QPalette.WindowText)); f = QFont(self.font()); f.setPixelSize(int(d * .17)); f.setBold(True); g.setFont(f); g.drawText(QRectF(0, d * .30, d, d * .24), Qt.AlignCenter, N._pct(round(self.o[0][1])))
            f = QFont(self.font()); f.setPixelSize(max(9, int(d * .062))); g.setFont(f); m = g.fontMetrics(); g.drawText(QRectF(gr * 1.6, d * .54, d - gr * 3.2, d * .12), Qt.AlignCenter, m.elidedText(self.o[0][0], Qt.ElideRight, int(d - gr * 3.4)))


class Via(QWidget):
    """Una barra: qué parte del total, de 0 a 1."""

    def __init__(self, parte):
        super().__init__(); self.parte = max(0, min(1, parte)); self.setFixedHeight(8); self.setMinimumWidth(70)

    def paintEvent(self, _):
        g = QPainter(self); g.setRenderHint(QPainter.Antialiasing); g.setPen(Qt.NoPen); g.setBrush(self.palette().color(QPalette.Mid)); g.drawRoundedRect(QRectF(self.rect()), 4, 4)
        g.setBrush(QColor(FOCO[N._noche(self)])); g.drawRoundedRect(QRectF(0, 0, max(8, self.width() * self.parte), 8), 4, 4)


def tarjeta(titulo, lado=""):
    f = QFrame(); f.setObjectName("tarjeta"); f.setStyleSheet("#tarjeta { background: palette(base); border: 1px solid palette(mid); border-radius: 10px; }"); v = QVBoxLayout(f); v.setContentsMargins(16, 13, 16, 16); v.setSpacing(9)
    c = QHBoxLayout(); c.addWidget(_titulo(titulo), 1); v.addLayout(c)
    if lado:
        q = _gris(lado, True); q.setWordWrap(False); c.addWidget(q)
    return f, v


def _lista(v, o):
    g = QGridLayout(); g.setHorizontalSpacing(9); g.setVerticalSpacing(6); g.setColumnStretch(1, 1); v.addLayout(g)
    for i, (n, p) in enumerate(o):
        g.addWidget(N.Punto(i), i, 0); g.addWidget(N._texto(n), i, 1); q = QLabel(N._pct(p)); f = q.font(); f.setBold(True); q.setFont(f); g.addWidget(q, i, 2, Qt.AlignRight)


def t_origenes(d, rosca=True):
    f, v = tarjeta("Orígenes", d["de"] and f"según {d['de']}")
    if not d["origenes"]:
        v.addWidget(_gris("Todavía no hay orígenes. Se calculan aquí con el fichero de ADN, o se apuntan los que da la empresa."))
    elif rosca:
        j = QHBoxLayout(); j.setSpacing(22); j.addWidget(Rosca(d["origenes"]), 0, Qt.AlignTop); k = QVBoxLayout(); _lista(k, d["origenes"]); k.addStretch(1); j.addLayout(k, 1); v.addLayout(j)
    else:
        b = N.Barra(d["origenes"]); b.setFixedHeight(24); v.addWidget(b); _lista(v, d["origenes"])
    if d["origenes"]:
        v.addWidget(_gris("Es una estimación orientativa.", True))
    return f


def t_lineas(d):
    f, v = tarjeta("Línea paterna y línea materna"); j = QHBoxLayout(); j.setSpacing(10); v.addLayout(j)
    for k, que in (("paterno", "Línea paterna · de padre a padre"), ("materno", "Línea materna · de madre a madre")):
        c = QFrame(); c.setObjectName("grupo"); c.setStyleSheet("#grupo { background: palette(window); border-radius: 8px; }"); w = QVBoxLayout(c); w.setContentsMargins(12, 10, 12, 12); w.setSpacing(3); w.addWidget(_gris(que, True))
        q = _titulo(d[k] or "Sin datos", 1.7 if d[k] else 1.0); q.setTextInteractionFlags(Qt.TextSelectableByMouse); w.addWidget(q); w.addStretch(1); j.addWidget(c, 1)
    return f


def t_puestos(titulo, l, vacio):
    f, v = tarjeta(titulo, "de más a menos parecida" if l else "")
    if not l:
        v.addWidget(_gris(vacio))
    for i, n in enumerate(l):
        j = QHBoxLayout(); j.setSpacing(10); q = _gris(f"{i + 1}."); q.setFixedWidth(26); j.addWidget(q); j.addWidget(N._texto(n), 1); v.addLayout(j)
    return f


def t_gente(d, pide, cuantos=None):
    l = d["gente"]; n = len(l); f, v = tarjeta("Parientes de ADN", f"{cifra(n)} persona{'s' * (n != 1)}" if n else "")
    if not l:
        v.addWidget(_gris("Todavía no hay parientes de ADN apuntados."))
    g = QGridLayout(); g.setHorizontalSpacing(12); g.setVerticalSpacing(8); g.setColumnStretch(0, 5); g.setColumnStretch(1, 4); v.addLayout(g); tope = max((x[1] or 0 for x in l), default=0) or 1
    for i, (nombre, cm, que, cuanto, h) in enumerate(l[:cuantos]):
        c = QVBoxLayout(); c.setSpacing(0); b = _enlace(nombre, lambda h=h: pide(h)) if h else N._texto(nombre)
        if h:
            b.setToolTip("Verlo en el árbol")
        c.addWidget(b, 0, Qt.AlignLeft) if h else c.addWidget(b)
        if que:
            c.addWidget(_gris(que, True))
        g.addLayout(c, i, 0); g.addWidget(Via(((cm or 0) / tope) ** .5), i, 1, Qt.AlignVCenter); q = QLabel(cuanto); k = q.font(); k.setBold(True); q.setFont(k); g.addWidget(q, i, 2, Qt.AlignRight | Qt.AlignVCenter)
    if cuantos and n > cuantos:
        v.addWidget(_gris(f"Y {cifra(n - cuantos)} más", True))
    return f


# --- La hoja de una persona ---

class Hoja(QWidget):
    """Los resultados de una persona. «mando» es la ventana principal: guarda, abre «ADN…» y lleva al árbol."""
    cambia = Signal()

    def __init__(self, mando, arbol, h, pestanas=False, aviso=""):
        super().__init__(); self.mando, self.arbol, self.h, self.pestanas, self.aviso = mando, arbol, h, pestanas, aviso; self.hilo = None; self.ruta = ""; self.setAcceptDrops(True); self.c = QVBoxLayout(self); self.c.setContentsMargins(22, 18, 22, 22); self.c.setSpacing(14); self.d = junta(arbol, h); self._cabecera(); self._cuerpo()

    def _cabecera(self):
        j = QHBoxLayout(); j.setSpacing(10); k = QVBoxLayout(); k.setSpacing(2); k.addWidget(_titulo(self.arbol.nombre_de(self.h) or "Sin nombre", 1.6)); e = [x["empresa"] or "Prueba de ADN" for x in self.d["pruebas"]]; k.addWidget(_gris(" · ".join(e) if e else "Sin datos de ADN todavía")); j.addLayout(k, 1)
        self.b_calc = N._boton("Calcular con el fichero de ADN…", self.elige); self.b_edita = N._boton("Apuntar o corregir…", lambda: (self.mando.adn(self.h), self.cambia.emit())); self.b_edita.setToolTip("Las pruebas, los orígenes que da la empresa y los parientes"); j.addWidget(self.b_calc, 0, Qt.AlignTop); j.addWidget(self.b_edita, 0, Qt.AlignTop); self.c.addLayout(j)
        # Mientras calcula: los pasos, a la vista
        self.marcha, v = tarjeta("Calculando los resultados"); self.pasos = [N._texto(), N._texto()]; self.barra = QProgressBar(); self.barra.setRange(0, 100); self.barra.setTextVisible(False); self.barra.setFixedHeight(8)
        for q in (self.pasos[0], self.pasos[1], self.barra):
            v.addWidget(q)
        p = QHBoxLayout(); p.addWidget(_gris(AQUI, True), 1); self.b_para = N._boton("Parar", self.para); p.addWidget(self.b_para); v.addLayout(p); self.c.addWidget(self.marcha); self.marcha.hide(); self.dice = _gris(""); self.c.addWidget(self.dice); self.dice.setText(self.aviso); self.dice.setVisible(bool(self.aviso))

    def vacia(self):
        d = self.d; return not (d["origenes"] or d["paterno"] or d["materno"] or d["gente"])

    def _cuerpo(self):
        d = self.d; pide = self.mando.ve_en_arbol
        if self.vacia():
            f = QFrame(); f.setObjectName("suelta"); f.setStyleSheet("#suelta { border: 2px dashed palette(mid); border-radius: 12px; }"); v = QVBoxLayout(f); v.setContentsMargins(28, 30, 28, 30); v.setSpacing(10); t = _titulo(f"Todavía no hay resultados de ADN de {self.arbol.nombre_de(self.h) or 'esta persona'}", 1.3); t.setAlignment(Qt.AlignHCenter); v.addWidget(t)
            for x in (SUELTA, AQUI):
                q = _gris(x); q.setAlignment(Qt.AlignHCenter); v.addWidget(q)
            b = N._boton("Elegir fichero…", self.elige); b.setDefault(True); b.setMinimumWidth(190); v.addWidget(b, 0, Qt.AlignHCenter); q = _gris("Si no tienes ese fichero, apunta a mano lo que te dio la empresa con «Apuntar o corregir…».", True); q.setAlignment(Qt.AlignHCenter); v.addWidget(q); self.c.addWidget(f); self.c.addStretch(1); return
        hoy, antes = (t_puestos(HOY, d["hoy"], "Salen al calcular los orígenes aquí, con el fichero de ADN."), t_puestos(ANTES, d["antes"], "Salen al calcular los orígenes aquí, con el panel de poblaciones antiguas."))
        if self.pestanas:
            p = QTabWidget(); p.setDocumentMode(True); self.hojas = p
            for t, piezas in (("Resumen", (t_origenes(d, False), t_lineas(d), t_gente(d, pide, 3))), ("Orígenes", (t_origenes(d), hoy)), ("Orígenes antiguos", (antes,)), ("Líneas paterna y materna", (t_lineas(d),)), ("Parientes", (t_gente(d, pide),))):
                w = QWidget(); v = QVBoxLayout(w); v.setContentsMargins(4, 14, 4, 4); v.setSpacing(14)
                for x in piezas:
                    v.addWidget(x)
                v.addStretch(1); z = QScrollArea(); z.setWidgetResizable(True); z.setFrameShape(QFrame.NoFrame); z.setWidget(w); p.addTab(z, t)
            self.c.addWidget(p, 1); return
        g = QHBoxLayout(); g.setSpacing(14); self.c.addLayout(g, 1)
        for piezas, peso in (((t_origenes(d), hoy, antes), 6), ((t_lineas(d), t_gente(d, pide, 8)), 5)):
            v = QVBoxLayout(); v.setSpacing(14)
            for x in piezas:
                v.addWidget(x)
            v.addStretch(1); g.addLayout(v, peso)

    # Calcular con el fichero en bruto: primero las dos líneas, luego los orígenes
    def elige(self):
        r = "" if N._prueba() else QFileDialog.getOpenFileName(self, "Fichero de ADN en bruto", "", N.SIRVEN)[0]; r and self.calcula(r)

    def calcula(self, ruta):
        if self.hilo:
            return
        self.ruta = ruta; self.sale = {}; self.aviso = ""; self.dice.hide(); self.marcha.show(); self.barra.setRange(0, 0); self.pasos[0].setText("1. Línea paterna y línea materna: mirando el fichero…"); self.pasos[1].setText("2. Orígenes: esperando"); self._libre(False)
        self.hilo = N._Hilo(ruta); self.al_acabar = self._lineas; self.hilo.listo.connect(self._lineas); self.hilo.start()

    def _libre(self, si):
        for b in (self.b_calc, self.b_edita):
            b.setEnabled(si)
        self.b_para.setEnabled(not si)

    def _lineas(self, r, mal):
        self.hilo.wait(); self.hilo = None
        if mal or not r:
            return self._fin(mal or "No se ha podido mirar este fichero.")
        self.sale["lineas"] = tuple(r[k]["nombre"] if r[k] else "" for k, _ in N.LINEAS); self.pasos[0].setText("1. Línea paterna y línea materna: hecho")
        import paneles
        a, v = paneles.busca("actual")[0], paneles.busca("antiguo")[0] or None
        if not a:
            return self._fin(SIN_PANEL)
        import ancestria
        ruta = self.ruta; self.pasos[1].setText("2. Orígenes: calculando… Tarda unos segundos."); self.barra.setRange(0, 100); self.barra.setValue(0)
        self.hilo = N._Tarea(lambda va: ancestria.analiza(ruta, a, v, va), "No se han podido calcular los orígenes con este fichero."); self.al_acabar = self._origenes; self.hilo.va.connect(lambda x: self.barra.setValue(int(x * 100))); self.hilo.listo.connect(self._origenes); self.hilo.start()

    def _origenes(self, r, mal):
        self.hilo.wait(); self.hilo = None
        if r and r["componentes"]:
            self.sale["origenes"] = N.Origenes.valor(types.SimpleNamespace(r=r))  # lo mismo que guarda «Orígenes calculados aquí»
        self._fin("" if r and r["componentes"] else mal or ("\n".join(r["avisos"]) if r else "Parado."))

    def _fin(self, mal=""):
        """Se guarda lo que haya salido, en la prueba «Alcurnia (calculado aquí)». Del fichero no se guarda nada más."""
        self.marcha.hide(); self._libre(True); pat, mat = self.sale.get("lineas", ("", "")); o = self.sale.get("origenes")
        if not (pat or mat or o):
            self.dice.setText((mal or "Con este fichero no se ha podido sacar nada.") + " No se ha cambiado nada."); self.dice.show(); return
        viejo = genes.lee(self.arbol, self.h); nuevo = [dict(x, origenes=list(x["origenes"]), gente=[dict(y) for y in x["gente"]]) for x in viejo]; x = next((x for x in nuevo if x["empresa"] == N.CALCULADO), None)
        if x is None:
            x = genes.prueba(N.CALCULADO); nuevo.append(x)
        x.update(paterno=pat or x["paterno"], materno=mat or x["materno"])
        if o:
            x.update(origenes=list(o[0]), notas=o[1])
        self.aviso = mal; self.mando.guarda(self.h, viejo, nuevo, genes.guarda); self.cambia.emit()

    def para(self):
        if isinstance(self.hilo, N._Tarea):
            self.hilo.para = True

    def cierra(self):
        if self.hilo:
            self.hilo.para = True; self.hilo.listo.disconnect(self.al_acabar); self.hilo.wait(); self.hilo = None

    def dragEnterEvent(self, e):
        if not self.hilo and any(u.isLocalFile() for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        e.acceptProposedAction(); self.calcula(e.mimeData().urls()[0].toLocalFile())


class Pantalla(QWidget):
    """La pantalla «ADN»: a la izquierda, quién tiene datos de ADN; a la derecha, los de la persona elegida."""

    def __init__(self, mando):
        super().__init__(); self.mando = mando; self.arbol = self.h = self.hoja = None; c = QHBoxLayout(self); c.setContentsMargins(0, 0, 0, 0); c.setSpacing(0)
        i = QVBoxLayout(); i.setContentsMargins(14, 16, 10, 14); i.setSpacing(8); i.addWidget(_gris("PERSONAS CON ADN", True)); self.lista = QListWidget(); self.lista.setFrameShape(QFrame.NoFrame); self.lista.setAccessibleName("Personas con ADN"); self.lista.currentItemChanged.connect(self._elige); i.addWidget(self.lista, 1)
        i.addWidget(_gris("Para ver a otra persona, elígela en el árbol y pulsa «ADN» arriba.", True)); w = QWidget(); w.setLayout(i); w.setFixedWidth(290); c.addWidget(w); self.zona = QScrollArea(); self.zona.setWidgetResizable(True); self.zona.setFrameShape(QFrame.NoFrame); c.addWidget(self.zona, 1)

    def muestra(self, arbol, h):
        self.hoja and self.hoja.cierra(); self.arbol, self.h, self.hoja = arbol, h, None; self.rehaz()

    def rehaz(self, *_):
        """Vuelve a leer del árbol: al entrar, al guardar y al deshacer."""
        if self.hoja and self.hoja.hilo or not self.arbol:
            return
        a = self.arbol; vive = a.db.has_person_handle; self.h = self.h if self.h and vive(self.h) else a.principal(); gente = con_adn(a)
        if self.h not in gente:
            gente.insert(0, self.h)
        self.lista.blockSignals(True); self.lista.clear()
        for x in gente:
            ps = genes.lee(a, x); i = QListWidgetItem((a.nombre_de(x) or "Sin nombre") + "\n" + (" · ".join(p["empresa"] or "Prueba de ADN" for p in ps) if ps else "Sin prueba propia" if x != self.h or genes.uniones(a, x) else "Sin datos todavía")); i.setData(Qt.UserRole, x); self.lista.addItem(i)
            if x == self.h:
                self.lista.setCurrentItem(i)
        self.lista.blockSignals(False); self._hoja()

    def _hoja(self):
        aviso = self.hoja.aviso if self.hoja and self.hoja.h == self.h else ""; self.hoja = Hoja(self.mando, self.arbol, self.h, aviso=aviso); self.hoja.cambia.connect(self.rehaz, Qt.QueuedConnection); self.zona.setWidget(self.hoja)

    def _elige(self, i, _=None):
        if i and not (self.hoja and self.hoja.hilo):
            self.h = i.data(Qt.UserRole); self._hoja()

    def cierra(self):
        if self.hoja:
            self.hoja.cierra()
        self.arbol = None


class Aparte(QDialog):
    """Lo mismo, en una ventana aparte y con pestañas, para quien lo prefiera así."""

    def __init__(self, mando, h):
        super().__init__(mando); self.mando, self.arbol, self.h = mando, mando.vista.arbol, h; self.hoja = None; self.setWindowTitle(f"ADN de {self.arbol.nombre_de(h) or 'esta persona'}"); z = mando.screen().availableGeometry() if mando.screen() else self.geometry(); self.resize(min(980, z.width() - 60), min(800, z.height() - 60))
        self.c = QVBoxLayout(self); self.c.setContentsMargins(0, 0, 0, 12); p = QHBoxLayout(); p.setContentsMargins(22, 0, 22, 0); p.addWidget(_gris(AQUI, True), 1); b = QPushButton("Cerrar"); b.setDefault(True); b.clicked.connect(self.accept); p.addWidget(b); self.c.addLayout(p); self.rehaz()

    def rehaz(self):
        vieja = self.hoja; self.hoja = Hoja(self.mando, self.arbol, self.h, True, vieja.aviso if vieja else ""); self.hoja.cambia.connect(self.rehaz, Qt.QueuedConnection); self.c.insertWidget(0, self.hoja, 1)
        if vieja:
            vieja.hide(); vieja.deleteLater()

    def done(self, c):
        self.hoja.cierra(); super().done(c)
