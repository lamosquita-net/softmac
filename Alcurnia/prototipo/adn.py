"""El ADN en la ficha y su ventana: pruebas de cualquier empresa, orígenes y parientes por ADN."""
import os

from PySide6.QtCore import QAbstractTableModel, QModelIndex, QRectF, QThread, Qt, Signal
from PySide6.QtGui import QColor, QPainter, QPainterPath, QPalette
from PySide6.QtWidgets import (QAbstractItemView, QButtonGroup, QCheckBox, QComboBox, QDialog, QFileDialog, QFormLayout, QGridLayout, QHBoxLayout, QHeaderView, QLabel, QLineEdit, QListWidget, QListWidgetItem,
                               QMessageBox, QPlainTextEdit, QProgressBar, QPushButton, QScrollArea, QFrame, QSpinBox, QStackedWidget, QTableView, QVBoxLayout, QWidget)

import genes
from genes import cantidad, cifra, compartido
from puente import llano

# Ocho colores que se distinguen también con daltonismo, en este orden, en claro y en oscuro.
TONOS = {False: ["#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac", "#008a17", "#6a4ce2", "#ec4647"], True: ["#338ced", "#e76624", "#00a888", "#d28e05", "#e24d8b", "#0aac23", "#9887ef", "#eb6263"]}
CORTE = "Orientativo: son las cantidades más corrientes, no una prueba. En familias con primos casados entre sí se comparte más."


def _noche(w):
    return w.palette().color(QPalette.Window).lightness() < 128


def _prueba():
    return bool(os.environ.get("GENEA_FOTO"))


def _boton(t, fn):
    b = QPushButton(t); b.setAutoDefault(False); b.clicked.connect(lambda *_: fn()); return b


def _texto(t="", negrita=False):
    q = QLabel(); q.setTextFormat(Qt.PlainText); q.setText(t); q.setWordWrap(True); f = q.font(); f.setBold(negrita); q.setFont(f); return q


def _pct(p):
    return "" if p is None else cifra(p, 1) + " %"


class Barra(QWidget):
    """Los orígenes, en una barra. Los colores se repiten en la lista de debajo, siempre con su nombre."""

    def __init__(self, origenes):
        super().__init__(); self.o = [p or 0 for _, p in origenes]; self.setFixedHeight(16); self.setAccessibleName("Orígenes: " + ", ".join(f"{n} {_pct(p)}" for n, p in origenes))

    def paintEvent(self, _):
        g = QPainter(self); g.setRenderHint(QPainter.Antialiasing); c = QPainterPath(); c.addRoundedRect(QRectF(self.rect()), 5, 5); g.setClipPath(c); g.fillRect(self.rect(), self.palette().color(QPalette.Mid)); x = 0; t = max(100, sum(self.o)); l = TONOS[_noche(self)]
        for i, p in enumerate(self.o):
            a = p / t * self.width(); g.fillRect(QRectF(x, 0, max(1, a - 1.5), self.height()), QColor(l[i % len(l)])); x += a


class Punto(QWidget):
    def __init__(self, i):
        super().__init__(); self.i = i; self.setFixedSize(12, 12)

    def paintEvent(self, _):
        g = QPainter(self); g.setRenderHint(QPainter.Antialiasing); l = TONOS[_noche(self)]; g.setPen(Qt.NoPen); g.setBrush(QColor(l[self.i % len(l)])); g.drawRoundedRect(QRectF(0, 0, 12, 12), 3, 3)


def resumen(panel, v, arbol, h):
    """La parte de ADN de la ficha. Si no hay nada, no ocupa sitio."""
    ps, us = genes.lee(arbol, h), genes.uniones(arbol, h)
    if not ps and not us:
        return
    v.addWidget(_texto("ADN", True)); b = QPushButton("Ver los resultados de ADN"); b.setProperty("enlace", True); b.setCursor(Qt.PointingHandCursor); b.clicked.connect(lambda *_: panel.ve_adn.emit(h)); v.addWidget(b, 0, Qt.AlignLeft)
    for x in ps:
        q = _texto(x["empresa"] or "Prueba de ADN"); f = q.font(); f.setWeight(f.Weight.DemiBold); q.setFont(f); v.addWidget(q)
        for t in ("Reconstruido con el ADN de sus parientes" if x["clase"] == "reconstruido" else "", x["fecha"], f"Grupo paterno: {x['paterno']}" if x["paterno"] else "", f"Grupo materno: {x['materno']}" if x["materno"] else "", "(privada)" if x["privado"] else ""):
            if t:
                v.addWidget(panel._gris(t))
        o = sorted(x["origenes"], key=lambda y: -(y[1] or 0))
        if o:
            v.addWidget(Barra(o)); g = QGridLayout(); g.setHorizontalSpacing(8); g.setVerticalSpacing(3); g.setColumnStretch(1, 1); v.addLayout(g)
            for i, (n, p) in enumerate(o[:12]):
                g.addWidget(Punto(i), i, 0); g.addWidget(_texto(n), i, 1); g.addWidget(QLabel(_pct(p)), i, 2, Qt.AlignRight)
            if len(o) > 12:
                v.addWidget(panel._gris(f"Y {len(o) - 12} más"))
        if x["notas"]:
            panel._largo(v, x["notas"])
        n = sum(1 for y in x["gente"] if not y["h"])
        if n:
            b = QPushButton(f"{cifra(n)} pariente{'s' * (n > 1)} por ADN sin colocar"); b.setProperty("enlace", True); b.setCursor(Qt.PointingHandCursor); b.clicked.connect(lambda *_: panel.adn.emit(h)); v.addWidget(b, 0, Qt.AlignLeft)
    if us:
        v.addWidget(panel._gris("Comparte ADN con:"))
    mio = any(x["clase"] == "reconstruido" for x in ps)
    for otro, empresa, d, rehecho in us[:30]:
        k = genes.parentesco(arbol, h, otro); b = QPushButton(arbol.nombre_de(otro) or "Sin nombre"); b.setProperty("enlace", True); b.setCursor(Qt.PointingHandCursor); b.clicked.connect(lambda *_, o=otro: panel.pide.emit(o)); b.setToolTip("Verlo en el árbol"); j = QVBoxLayout(); j.setSpacing(0); v.addLayout(j); j.addWidget(b, 0, Qt.AlignLeft)
        bien, por = genes.encaja(k, cantidad(d)[0], rehecho or mio); que = genes.como_se_llama(k, arbol.persona(otro).sexo).capitalize() if k else ""
        j.addWidget(panel._gris(" · ".join(t for t in (que, compartido(d), empresa) if t) + (f"\n{por}" if bien is False or k is None and por else "")))
    if len(us) > 30:
        v.addWidget(panel._gris(f"Y {len(us) - 30} más"))


class Tabla(QAbstractTableModel):
    """Los parientes por ADN. Ordena y filtra aquí mismo: con listas de miles, el filtro de Qt tarda segundos."""
    COLS = ("Nombre", "En el árbol", "ADN", "%", "Tramos", "Mayor", "Qué puede ser")
    CLAVE = (lambda s, x: llano(x["nombre"]), lambda s, x: llano(s.arbol.nombre_de(x["h"])) if x["h"] else "", lambda s, x: cantidad(x)[0] or 0, lambda s, x: x["pct"] or 0, lambda s, x: x["seg"] or 0, lambda s, x: x["mayor"] or 0, lambda s, x: cantidad(x)[0] or 0)

    def __init__(self, arbol):
        super().__init__(); self.arbol, self.l, self.ver = arbol, [], []; self.trozos, self.solo, self.orden = [], False, (2, True)

    def pon(self, l):
        self.l = l; self.busca(self.trozos, self.solo)

    def busca(self, trozos, solo):
        self.trozos, self.solo = trozos, solo; self.beginResetModel()
        r = [x for x in self.l if x["h"]] if solo else list(self.l)
        if trozos:
            r = [x for x in r if all(p in t for t in (llano(x["nombre"] + " " + x["nota"]),) for p in trozos)]
        k, abajo = self.orden; r.sort(key=lambda x: self.CLAVE[k](self, x), reverse=abajo); self.ver = r; self.endResetModel()

    def sort(self, k, orden=Qt.AscendingOrder):
        if (k, orden == Qt.DescendingOrder) != self.orden:
            self.orden = (k, orden == Qt.DescendingOrder); self.busca(self.trozos, self.solo)

    def rowCount(self, i=QModelIndex()):
        return 0 if i.isValid() else len(self.ver)

    def columnCount(self, i=QModelIndex()):
        return 0 if i.isValid() else len(self.COLS)

    def headerData(self, k, o, papel=Qt.DisplayRole):
        return self.COLS[k] if o == Qt.Horizontal and papel == Qt.DisplayRole else None

    def data(self, i, papel=Qt.DisplayRole):
        x, c = self.ver[i.row()], i.column()
        if papel == Qt.DisplayRole:
            return x["nombre"] if c == 0 else (self.arbol.nombre_de(x["h"]) if x["h"] else "") if c == 1 else compartido(x) if c == 2 else _pct(x["pct"]) if c == 3 else cifra(x["seg"]) if c == 4 else cifra(x["mayor"], 1) if c == 5 else (genes.podria(cantidad(x)[0]) or [""])[0].capitalize()
        if papel == Qt.TextAlignmentRole and 1 < c < 6:
            return int(Qt.AlignRight | Qt.AlignVCenter)
        return None


class Quien(QDialog):
    """Quién es, en el árbol, ese pariente por ADN"""

    def __init__(self, padre, arbol, x, fuera):
        super().__init__(padre); self.arbol, self.fuera = arbol, fuera; self.setWindowTitle("¿Quién es en el árbol?"); self.resize(560, 480); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(10)
        c.addWidget(_texto(" · ".join(t for t in (x["nombre"], compartido(x)) if t), True)); r = genes.podria(cantidad(x)[0]); r and c.addWidget(_texto("Puede ser: " + "; ".join(r) + "."))
        self.busca = QLineEdit(); self.busca.setPlaceholderText("Nombre o apellidos"); self.busca.setClearButtonEnabled(True); c.addWidget(self.busca); self.gente = QListWidget(); c.addWidget(self.gente, 1); self.pie = _texto("Si aún no está en el árbol, añádelo antes con «Añadir pariente…» y vuelve aquí."); c.addWidget(self.pie)
        b = QHBoxLayout(); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Es esta persona"); self.si.setDefault(True); self.si.setEnabled(False); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b)
        self.busca.textChanged.connect(self._busca); self.gente.currentItemChanged.connect(lambda *_: self.si.setEnabled(bool(self.elegido()))); self.gente.itemDoubleClicked.connect(lambda *_: self.elegido() and self.accept()); self.busca.setText(x["nombre"] if arbol.buscar(x["nombre"]) else ""); self.busca.setFocus()

    def _busca(self, t):
        self.gente.clear()
        for h, n in self.arbol.buscar(t) if len(t) > 1 else []:
            if h not in self.fuera:
                p = self.arbol.persona(h); ps = " y ".join(self.arbol.persona(q).nombre or "?" for q in self.arbol.padres(h) if q); fe = f"{p.nace or ''}–{p.muere or ''}" if p.nace or p.muere else ""; i = QListWidgetItem("   ".join(y for y in (n, fe, f"de {ps}" if ps else "") if y)); i.setData(Qt.UserRole, h); self.gente.addItem(i)
        self.gente.setCurrentRow(-1); self.si.setEnabled(False)

    def elegido(self):
        i = self.gente.currentItem(); return i.data(Qt.UserRole) if i else None


class Pariente(QDialog):
    """Apuntar a mano, o corregir, a un pariente por ADN"""

    def __init__(self, padre, x):
        super().__init__(padre); self.x = x; self.setWindowTitle("Pariente por ADN"); self.setMinimumWidth(540); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(12); f = QFormLayout(); f.setVerticalSpacing(8); f.setFieldGrowthPolicy(QFormLayout.ExpandingFieldsGrow); c.addLayout(f); self.c = {}
        for k, t in genes.CAMPOS[:-1]:
            e = self.c[k] = QLineEdit(x[k] if k not in genes.NUMEROS else "" if x[k] is None else f"{x[k]:.4f}".rstrip("0").rstrip(".").replace(".", ",")); e.setPlaceholderText({"nombre": "Como sale en la empresa", "cm": "870,5", "pct": "12,3", "dice": "Primo hermano, tío…"}.get(k, "")); f.addRow(t + ":", e); e.textChanged.connect(self._mira)
        self.pie = _texto(); self.pie.setMinimumHeight(70); self.pie.setAlignment(Qt.AlignTop); c.addWidget(self.pie); b = QHBoxLayout(); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Aceptar"); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b); self.era = {k: e.text() for k, e in self.c.items()}; self._mira()

    def valor(self):
        d = {}
        for k, e in self.c.items():
            t = e.text().strip()
            if e.text() == self.era[k]:
                d[k] = self.x[k]
            elif k in genes.NUMEROS:
                n = genes._numeros([t], k != "pct")[0]; d[k] = None if n is None else int(n) if k == "seg" else n
            else:
                d[k] = t
        return dict(self.x, **d)

    def _mira(self, *_):
        x = self.valor(); mal = [t for k, t in genes.CAMPOS[:-1] if k in genes.NUMEROS and self.c[k].text().strip() and x[k] is None] + (["Porcentaje"] if (x["pct"] or 0) > 100 else []) + (["ADN compartido"] if (x["cm"] or 0) > 8000 else []); r = genes.podria(cantidad(x)[0])
        self.pie.setText("No se entiende: " + ", ".join(mal) + "." if mal else "Puede ser: " + "; ".join(r) + "." if r else "Con el ADN compartido se calcula qué parentesco puede ser."); self.si.setEnabled(bool(x["nombre"]) and not mal)


class Pegar(QDialog):
    """Los orígenes, copiados de la web de la empresa"""

    def __init__(self, padre):
        super().__init__(padre); self.setWindowTitle("Pegar los orígenes"); self.resize(560, 460); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(10); c.addWidget(_texto("En la web de la empresa, selecciona la lista de regiones con sus porcentajes, cópiala y pégala aquí."))
        self.t = QPlainTextEdit(); self.t.setPlaceholderText("Península Ibérica 62,5 %\nVasco 12 %"); c.addWidget(self.t, 1); self.pie = _texto(); c.addWidget(self.pie); b = QHBoxLayout(); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Usar estos"); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b); self.t.textChanged.connect(self._mira); self._mira()

    def valor(self):
        return genes.lee_origenes(self.t.toPlainText())

    def _mira(self):
        l = self.valor(); self.si.setEnabled(bool(l)); self.pie.setText(f"Se entienden {len(l)}: " + ", ".join(f"{n} {_pct(p)}" for n, p in l[:8]) + ("…" if len(l) > 8 else "") if l else "Aún no se entiende ninguna región." if self.t.toPlainText().strip() else "")


HECHO_AQUI = "Comparado en este ordenador, con los dos ficheros de ADN."
SIRVEN = "ADN en bruto (*.zip *.gz *.txt *.csv *.tsv)"


def puede_ser(cm):
    """Al comparar aquí dos ficheros solo se ve si coinciden por un lado: un hermano no pasa de unos 3.000 cM, y padre e hijo no se distinguen de la misma persona."""
    return ["padre, madre o hijo", "la misma persona, o un gemelo"] if cm >= 3200 else genes.podria(cm)


class _Hilo(QThread):
    """Leer los ficheros de ADN tarda: va aparte para que la ventana no se quede parada. Con dos ficheros los compara; con uno, saca sus grupos."""
    listo = Signal(object, str)

    def __init__(self, *rutas):
        super().__init__(); self.rutas = rutas

    def run(self):
        dos = len(self.rutas) == 2
        try:
            if dos:
                import comparar; r = comparar.compara(*self.rutas)
            else:
                import haplo; r = haplo.haplogrupos(self.rutas[0])
            self.listo.emit(r, "")
        except ValueError as e:
            self.listo.emit(None, str(e).rstrip(".") + ".")
        except OSError:
            self.listo.emit(None, "No se puede leer uno de los dos ficheros." if dos else "No se puede leer el fichero.")
        except Exception:
            self.listo.emit(None, "No se han podido comparar estos dos ficheros." if dos else "No se ha podido mirar este fichero.")


class Comparar(QDialog):
    """Dos ficheros de ADN en bruto, comparados aquí. No se copian ni se guardan: solo se apunta el resultado."""

    def __init__(self, padre, quien, ruta=""):
        super().__init__(padre); self.rutas = ["", ""]; self.r = None; self.hilo = None; self.setWindowTitle("Comparar dos ADN"); self.setMinimumWidth(640); self.setAcceptDrops(True); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(12)
        c.addWidget(_texto("Elige el fichero de ADN de cada uno, tal como lo da la empresa (el .zip o .txt grande). Se comparan solos y sale cuánto ADN comparten."))
        g = QGridLayout(); g.setHorizontalSpacing(10); g.setVerticalSpacing(8); g.setColumnStretch(1, 1); c.addLayout(g); self.donde, self.b_elige = [], []
        for k, t in enumerate((f"ADN de {quien}:", "ADN de la otra persona:")):
            q = _texto("Sin elegir"); b = _boton("Elegir…", lambda k=k: self.elige(k)); self.donde.append(q); self.b_elige.append(b); g.addWidget(QLabel(t), k, 0, Qt.AlignRight | Qt.AlignVCenter); g.addWidget(q, k, 1); g.addWidget(b, k, 2)
        self.nombre = QLineEdit(); self.nombre.setPlaceholderText("Para apuntarla en la lista"); self.nombre.textChanged.connect(self._mira); g.addWidget(QLabel("Nombre de la otra persona:"), 2, 0, Qt.AlignRight | Qt.AlignVCenter); g.addWidget(self.nombre, 2, 1, 1, 2)
        self.sale = _texto(); self.sale.setAlignment(Qt.AlignTop); self.sale.setMinimumHeight(self.fontMetrics().lineSpacing() * 6); c.addWidget(self.sale); c.addWidget(_texto("Los dos ficheros se leen en este ordenador. No se copian, no se guardan y no salen de aquí."))
        b = QHBoxLayout(); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Apuntar en la lista"); self.si.setMinimumWidth(180); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b); self._mira(); ruta and self.pon(0, ruta)

    def elige(self, k):
        r = QFileDialog.getOpenFileName(self, "Fichero de ADN en bruto", "", SIRVEN)[0]; r and self.pon(k, r)

    def pon(self, k, ruta):
        self.rutas[k] = ruta; self.donde[k].setText(os.path.basename(ruta)); self.r = None; self.lanza()

    def lanza(self):
        if all(self.rutas) and not self.hilo:
            self.hilo = _Hilo(*self.rutas); self.hilo.listo.connect(self._listo); self.setCursor(Qt.BusyCursor); self.sale.setText("Comparando… Tarda unos segundos."); self.hilo.start()
        self._mira()

    def _listo(self, r, mal):
        self.hilo.wait(); self.hilo = None; self.unsetCursor(); self.r = r
        if mal:
            self.sale.setText(mal + "\nElige otro fichero.")
        elif not r["tramos"]:
            self.sale.setText("No comparten ningún tramo largo de ADN. No son parientes cercanos; si lo son de lejos, aquí no se ve.")
        else:
            n = r["tramos"]; self.sale.setText(f"Comparten {cifra(r['cm_total'], 0 if r['cm_total'] >= 100 else 1)} cM en {cifra(n)} tramo{'s' if n > 1 else ''}. El tramo mayor mide {cifra(r['tramo_mayor'], 1)} cM.\nPuede ser: " + "; ".join(puede_ser(r["cm_total"])) + ".\n" + CORTE)
        self._mira()

    def _mira(self, *_):
        libre = not self.hilo
        for b in self.b_elige:
            b.setEnabled(libre)
        if libre and not all(self.rutas):
            self.sale.setText("Falta elegir " + ("los dos ficheros." if not any(self.rutas) else "el otro fichero."))
        self.si.setEnabled(libre and bool(self.r and self.r["tramos"]) and bool(self.nombre.text().strip()))
        if libre and self.r and self.r["tramos"] and not self.nombre.text().strip():
            self.si.setToolTip("Escribe antes el nombre de la otra persona")
        else:
            self.si.setToolTip("")

    def valor(self):
        return genes.vacio(nombre=" ".join(self.nombre.text().split()), cm=round(self.r["cm_total"], 1), seg=self.r["tramos"], mayor=round(self.r["tramo_mayor"], 1), nota=HECHO_AQUI)

    def dragEnterEvent(self, e):
        if not self.hilo and any(u.isLocalFile() for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        e.acceptProposedAction()
        for u in e.mimeData().urls()[:2]:
            self.pon(0 if not self.rutas[0] else 1, u.toLocalFile())

    def done(self, c):
        if self.hilo:
            self.hilo.listo.disconnect(self._listo); self.hilo.wait(); self.hilo = None
        super().done(c)


SEGURO = {"alta": "bastante seguro", "media": "probable", "baja": "poco seguro: no lo des por definitivo"}
LINEAS = (("paterno", "Línea paterna (de padre a padre)"), ("materno", "Línea materna (de madre a madre)"))


class Grupos(QDialog):
    """El grupo paterno y el materno, sacados aquí del fichero de ADN en bruto. El fichero no se copia ni se guarda: solo se apunta el resultado."""

    def __init__(self, padre, quien, ruta=""):
        super().__init__(padre); self.ruta = ""; self.r = None; self.hilo = None; self.setWindowTitle("Grupos paterno y materno"); self.setMinimumWidth(640); self.setAcceptDrops(True); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(12)
        c.addWidget(_texto("Elige el fichero de ADN tal como lo da la empresa (el .zip o .txt grande). Aquí se mira a qué gran rama de la humanidad pertenecen su línea paterna y su línea materna."))
        g = QHBoxLayout(); g.setSpacing(10); c.addLayout(g); self.donde = _texto("Sin elegir"); self.b_elige = _boton("Elegir…", self.elige); g.addWidget(QLabel(f"ADN de {quien}:")); g.addWidget(self.donde, 1); g.addWidget(self.b_elige)
        self.sale = _texto(); self.sale.setAlignment(Qt.AlignTop); self.sale.setMinimumHeight(self.fontMetrics().lineSpacing() * 9); c.addWidget(self.sale); c.addWidget(_texto("Es una estimación orientativa: estos ficheros traen pocos datos de las dos líneas y solo dan la rama general. El fichero se lee en este ordenador. No se copia, no se guarda y no sale de aquí."))
        b = QHBoxLayout(); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Poner en la ficha"); self.si.setMinimumWidth(180); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b); self._mira(); ruta and self.pon(ruta)

    def elige(self):
        r = QFileDialog.getOpenFileName(self, "Fichero de ADN en bruto", "", SIRVEN)[0]; r and self.pon(r)

    def pon(self, ruta):
        if self.hilo:
            return
        self.ruta = ruta; self.donde.setText(os.path.basename(ruta)); self.r = None; self.hilo = _Hilo(ruta); self.hilo.listo.connect(self._listo); self.setCursor(Qt.BusyCursor); self.sale.setText("Mirando el fichero…"); self.hilo.start(); self._mira()

    def _listo(self, r, mal):
        self.hilo.wait(); self.hilo = None; self.unsetCursor(); self.r = r
        if mal:
            self.sale.setText(mal + "\nElige otro fichero.")
        else:
            t = [f"{que}: {r[k]['nombre']} ({SEGURO.get(r[k]['fiabilidad'], 'poco seguro')}).\n{r[k]['explica']}" if r[k] else f"{que}: no se puede saber con este fichero." for k, que in LINEAS]; self.sale.setText("\n\n".join(t + ["\n".join(r["avisos"])] * bool(r["avisos"])))
        self._mira()

    def _mira(self):
        libre = not self.hilo; self.b_elige.setEnabled(libre)
        if libre and not self.ruta:
            self.sale.setText("Falta elegir el fichero.")
        self.si.setEnabled(libre and any(self.valor()))

    def valor(self):
        """El grupo paterno y el materno; vacío el que no se ha podido saber."""
        return tuple(self.r[k]["nombre"] if self.r and self.r[k] else "" for k, _ in LINEAS)

    def dragEnterEvent(self, e):
        if not self.hilo and any(u.isLocalFile() for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        e.acceptProposedAction(); self.pon(e.mimeData().urls()[0].toLocalFile())

    def done(self, c):
        if self.hilo:
            self.hilo.listo.disconnect(self._listo); self.hilo.wait(); self.hilo = None
        super().done(c)


CALCULADO = "Alcurnia (calculado aquí)"
ORIENTATIVO = "Es una estimación estadística orientativa: depende de los marcadores de tu fichero y de las poblaciones de referencia. El fichero se lee en este ordenador. No se copia, no se guarda y no sale de aquí."
SIN_PANEL = "Esta versión todavía no trae el panel de poblaciones. Si tienes uno, ponlo con «Elegir panel…»."


class _Tarea(QThread):
    """Algo lento, aparte, para que la ventana no se quede parada: fn(avance) da el resultado. Se puede parar."""
    listo = Signal(object, str); va = Signal(float)

    def __init__(self, fn, mal):
        super().__init__(); self.fn, self.mal, self.para = fn, mal, False

    def _va(self, x):
        self.va.emit(float(x)); return not self.para

    def run(self):
        try:
            self.listo.emit(self.fn(self._va), "")
        except InterruptedError:
            self.listo.emit(None, "")
        except ValueError as e:
            self.listo.emit(None, str(e).rstrip(".") + ".")
        except Exception:
            self.listo.emit(None, self.mal)


class Origenes(QDialog):
    """Los orígenes, calculados aquí con el fichero de ADN en bruto y los paneles de poblaciones. El fichero no se copia ni se guarda: solo se apunta el resultado."""

    def __init__(self, padre, quien, ruta=""):
        super().__init__(padre); self.ruta = ""; self.r = None; self.hilo = None; self.setWindowTitle("Orígenes calculados aquí"); self.resize(780, 700); self.setAcceptDrops(True); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(10)
        c.addWidget(_texto("Elige el fichero de ADN tal como lo da la empresa (el .zip o .txt grande). Se compara aquí con poblaciones de referencia de todo el mundo, y sale a cuáles se parece más."))
        g = QHBoxLayout(); g.setSpacing(10); c.addLayout(g); self.donde = _texto("Sin elegir"); self.b_elige = _boton("Elegir…", self.elige); g.addWidget(QLabel(f"ADN de {quien}:")); g.addWidget(self.donde, 1); g.addWidget(self.b_elige)
        self.barra = QProgressBar(); self.barra.setRange(0, 100); self.barra.setTextVisible(False); self.barra.setFixedHeight(8); self.barra.hide(); c.addWidget(self.barra); self.sale = _texto(); c.addWidget(self.sale)
        self.zona = QScrollArea(); self.zona.setWidgetResizable(True); self.zona.setFrameShape(QFrame.NoFrame); c.addWidget(self.zona, 1); c.addWidget(_texto(ORIENTATIVO))
        p = QHBoxLayout(); p.setSpacing(14); c.addLayout(p); self.que_panel = _texto(); p.addWidget(self.que_panel, 1); self.b_panel, self.b_nuevo, self.b_fuentes = (_boton(*x) for x in (("Elegir panel…", self.elige_panel), ("Buscar actualizaciones de paneles", self.actualiza), ("Fuentes…", self.fuentes)))
        for b in (self.b_panel, self.b_nuevo, self.b_fuentes):
            b.setProperty("enlace", True); b.setFlat(True); b.setCursor(Qt.PointingHandCursor); p.addWidget(b)
        self.b_nuevo.setToolTip("Solo entonces se conecta a internet, para bajar un fichero público. No se envía nada de tu árbol ni de tu ADN.")
        b = QHBoxLayout(); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Guardar en la ficha"); self.si.setMinimumWidth(180); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b); self._paneles(); ruta and self.pon(ruta)

    # Los paneles
    def _paneles(self):
        import paneles
        self.pa, self.pv = paneles.busca("actual"), paneles.busca("antiguo"); self.que_panel.setText(" · ".join(f"{x['nombre']}, versión {x['version']}" for _, x in (self.pa, self.pv) if x) if self.pa[0] else SIN_PANEL); self._mira()

    def elige_panel(self):
        r = QFileDialog.getOpenFileName(self, "Panel de poblaciones", "", "Paneles (*.zip)")[0]; r and self.pon_panel(r)

    def pon_panel(self, ruta):
        import paneles
        try:
            clase = paneles.instala(ruta)
        except (ValueError, OSError) as e:
            self.sale.setText(f"{e}." if isinstance(e, ValueError) else "No se ha podido guardar el panel."); return
        self._paneles(); self.sale.setText("Puesto el panel de poblaciones " + ("antiguas." if clase == "antiguo" else "actuales."))

    def actualiza(self):
        if self.hilo or not _prueba() and QMessageBox.question(self, "Paneles de poblaciones", "Alcurnia se va a conectar a internet solo para mirar si hay paneles más nuevos y bajarlos. No se envía nada de tu árbol ni de tu ADN. ¿Seguir?") != QMessageBox.Yes:
            return
        import paneles
        self._lanza(lambda _: paneles.pon_al_dia(), "No se ha podido conectar para mirar si hay paneles más nuevos.", self._al_dia, "Mirando si hay paneles más nuevos…")

    def _al_dia(self, l, mal):
        self._fin(); self._paneles(); self.sale.setText(mal or ("Puestos al día: " + " y ".join("poblaciones " + ("antiguas" if x == "antiguo" else "actuales") for x in l) + "." if l else "Ya tienes los paneles más nuevos."))

    def texto_fuentes(self):
        return "\n\n".join(f"{x['nombre']}, versión {x['version']} ({x['fecha']})\n" + "\n".join(f"• {f['nombre']}. {f['version']}. {f['licencia']}.\n  {f['cita']}" for f in x["fuentes"]) for _, x in (self.pa, self.pv) if x) or SIN_PANEL

    def fuentes(self):
        m = QMessageBox(self); m.setIcon(QMessageBox.Information); m.setText("De dónde salen las poblaciones de referencia"); m.setInformativeText(self.texto_fuentes()); m.exec()

    # El cálculo
    def elige(self):
        r = QFileDialog.getOpenFileName(self, "Fichero de ADN en bruto", "", SIRVEN)[0]; r and self.pon(r)

    def pon(self, ruta):
        if self.hilo or not self.pa[0]:
            return
        import ancestria
        self.ruta = ruta; self.donde.setText(os.path.basename(ruta)); self.r = None; self.zona.setWidget(QWidget()); a, v = self.pa[0], self.pv[0] or None
        self._lanza(lambda va: ancestria.analiza(ruta, a, v, va), "No se ha podido mirar este fichero.", self._listo, "Calculando… Tarda unos segundos.")

    def _lanza(self, fn, mal, al_acabar, que):
        self.hilo = _Tarea(fn, mal); self.hilo.va.connect(lambda x: self.barra.setValue(int(x * 100))); self.hilo.listo.connect(al_acabar); self.al_acabar = al_acabar; self.barra.setValue(0); self.barra.show(); self.setCursor(Qt.BusyCursor); self.sale.setText(que); self.hilo.start(); self._mira()

    def _fin(self):
        self.hilo.wait(); self.hilo = None; self.unsetCursor(); self.barra.hide()

    def _listo(self, r, mal):
        self._fin(); self.r = r
        if mal or not r:
            self.sale.setText((mal or "Parado.") + "\nElige otro fichero.")
        elif not r["componentes"]:
            self.sale.setText("\n".join(r["avisos"]) or "Con este fichero no se pueden calcular los orígenes.")
        else:
            self.sale.setText(f"Han coincidido {cifra(r['marcadores'])} de los {cifra(r['de'])} marcadores del panel."); self._pinta(r)
        self._mira()

    def _pinta(self, r):
        w = QWidget(); v = QVBoxLayout(w); v.setContentsMargins(0, 0, 8, 0); v.setSpacing(6); o = self.valor()[0]; v.addWidget(_texto("Orígenes", True)); v.addWidget(Barra(o)); g = QGridLayout(); g.setHorizontalSpacing(8); g.setVerticalSpacing(3); g.setColumnStretch(1, 1); v.addLayout(g)
        for i, (n, p) in enumerate(o):
            g.addWidget(Punto(i), i, 0); g.addWidget(_texto(n), i, 1); g.addWidget(QLabel(_pct(p)), i, 2, Qt.AlignRight)
        for que, l in (("Poblaciones de hoy más parecidas", r["cercanas"]), ("Poblaciones antiguas más parecidas", r["antiguas"] or [])):
            if l:
                v.addSpacing(8); v.addWidget(_texto(que, True)); v.addWidget(_texto("\n".join(f"{k + 1}. {x['nombre']}" + " (" + "; ".join(t for t in (x.get("zona"), x.get("epoca")) if t) + ")" for k, x in enumerate(l))))
        if r["avisos"]:
            v.addSpacing(8); v.addWidget(_texto("\n".join(r["avisos"])))
        v.addStretch(1); self.zona.setWidget(w)

    def _mira(self):
        libre = not self.hilo; self.b_elige.setEnabled(libre and bool(self.pa[0]))
        for b in (self.b_panel, self.b_nuevo):
            b.setEnabled(libre)
        if libre and not self.ruta and not self.sale.text():
            self.sale.setText("Falta elegir el fichero." if self.pa[0] else "")
        self.si.setEnabled(libre and bool(self.r and self.r["componentes"]))

    def valor(self):
        """Los orígenes y la nota que se guardan en la ficha. Del fichero no se guarda nada más."""
        r = self.r; t = [f"Calculado en este ordenador con el fichero de ADN en bruto. Panel: {r['panel']['nombre']}, versión {r['panel']['version']}. Es una estimación orientativa."]
        for que, l in (("Poblaciones de hoy más parecidas", r["cercanas"]), ("Poblaciones antiguas más parecidas", r["antiguas"] or [])):
            if l:
                t.append(que + ": " + "; ".join(x["nombre"] for x in l[:5]) + ".")
        return [(n, p) for n, p in r["componentes"] if p >= 0.1], "\n".join(t)

    def dragEnterEvent(self, e):
        if not self.hilo and any(u.isLocalFile() for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        e.acceptProposedAction(); self.pon(e.mimeData().urls()[0].toLocalFile())

    def done(self, c):
        if self.hilo:
            self.hilo.para = True; self.hilo.listo.disconnect(self.al_acabar); self.hilo.wait(); self.hilo = None
        super().done(c)


class Importar(QDialog):
    """Las columnas se reconocen solas y solo se enseña el resultado; «Cambiar columnas…» deja corregirlas."""

    def __init__(self, padre, ruta, hay):
        super().__init__(padre); self.cab, self.filas, cols = genes.lee_lista(ruta); self.hay = hay; self.tramo = cols.pop("tramo", None); self.setWindowTitle("Importar lista de parientes por ADN"); self.resize(820, 620); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(12)
        c.addWidget(_texto(os.path.basename(ruta), True)); self.cabeza = _texto("Este fichero trae una fila por cada tramo de ADN: se suman los de cada persona." if self.tramo is not None else "Las columnas se han elegido solas."); c.addWidget(self.cabeza); self.columnas = QWidget(); f = QFormLayout(self.columnas); f.setContentsMargins(0, 0, 0, 0); f.setVerticalSpacing(7); f.setFieldGrowthPolicy(QFormLayout.ExpandingFieldsGrow); self.c = {}
        for k, t in genes.CAMPOS:
            if self.tramo is not None and k not in ("nombre", "cm", "id"):
                continue
            q = self.c[k] = QComboBox(); q.addItem("(no está)", None); q.setSizeAdjustPolicy(QComboBox.AdjustToMinimumContentsLengthWithIcon); q.setMinimumContentsLength(24)
            for i, n in enumerate(self.cab):
                ej = next((x[i] for x in self.filas[:50] if x[i]), ""); q.addItem(f"{n or f'Columna {i + 1}'}" + (f"   ({ej[:30]})" if ej and k != "id" else ""), i)
            q.setCurrentIndex(max(0, q.findData(cols.get(k)))); q.currentIndexChanged.connect(self._mira); f.addRow(t + ":", q)
        self.desde = QSpinBox(); self.desde.setRange(0, 400); self.desde.setValue(20); self.desde.setSuffix(" cM"); self.desde.valueChanged.connect(self._mira); f = QHBoxLayout(); f.addWidget(QLabel("Solo a partir de:")); f.addWidget(self.desde); f.addStretch(1); c.addLayout(f); c.addWidget(_texto("Por debajo de 20 cM suelen ser parientes muy lejanos o casualidad, y son miles."))
        self.pie = _texto(); self.pie.setAlignment(Qt.AlignTop); c.addWidget(self.pie); c.addWidget(self.columnas); self.columnas.hide(); c.addStretch(1); b = QHBoxLayout(); self.cambia = _boton("Cambiar columnas…", lambda: self.columnas.setVisible(self.columnas.isHidden())); b.addWidget(self.cambia); b.addStretch(1); b.addWidget(_boton("Cancelar", self.reject)); self.si = QPushButton("Importar"); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(self.si); c.addLayout(b); self._mira()
        if not self.l:
            self.cabeza.setText("No encuentro en este fichero los nombres de los parientes ni el ADN que compartís. Seguramente no es la lista de parientes: puedes cancelar. Si estás seguro de que lo es, pulsa «Cambiar columnas…».")

    def _mira(self, *_):
        cols = {k: q.currentData() for k, q in self.c.items() if q.currentData() is not None}
        if self.tramo is not None:
            cols["tramo"] = self.tramo
        self.l = genes.convierte(self.filas, cols) if ("nombre" in cols or "id" in cols) and ("cm" in cols or "pct" in cols) else []
        self.valor, n, m = genes.mezcla(self.hay, self.l, self.desde.value()); top = sorted(self.l, key=lambda x: -(cantidad(x)[0] or 0))[:4]; raro = any((cantidad(x)[0] or 0) > 8000 or (x["pct"] or 0) > 100 for x in top)
        t = ["No hay nada que importar."] if not self.l else [f"En el fichero: {cifra(len(self.l))}. Entran nuevos: {cifra(n)}." + (f" Ya estaban y se ponen al día: {cifra(m)}." if m else ""), "Los de más ADN:"] + [f"    {x['nombre']}: {compartido(x) or _pct(x['pct'])}" for x in top] + (["Hay cantidades imposibles: revisa qué columna es cada cosa."] if raro else [])
        self.pie.setText("\n".join(t)); self.si.setEnabled(bool(n or m) and not raro)


class Adn(QDialog):
    """Las pruebas de ADN de una persona, de una o de varias empresas. Nada se guarda hasta pulsar «Guardar»."""

    def __init__(self, v, h):
        super().__init__(v); self.arbol, self.h = v.vista.arbol, h; self.viejo = genes.lee(self.arbol, h); self.ps = [dict(x, origenes=list(x["origenes"]), gente=[dict(y) for y in x["gente"]]) for x in self.viejo]; self.k = -1; self.setWindowTitle(f"ADN de {self.arbol.nombre_de(h) or 'esta persona'}"); z = v.screen().availableGeometry() if v.screen() else self.geometry(); self.resize(min(1120, z.width() - 60), min(760, z.height() - 60)); self.setAcceptDrops(True)
        c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(12); m = QHBoxLayout(); m.setSpacing(20); c.addLayout(m, 1); i = QVBoxLayout(); i.setSpacing(8); m.addLayout(i); i.addWidget(_texto("Pruebas", True)); self.lista = QListWidget(); self.lista.setFixedWidth(210); self.lista.currentRowChanged.connect(self._elige); i.addWidget(self.lista, 1); i.addWidget(_boton("Añadir prueba…", lambda: self._elige(-1))); self.fuera = _boton("Quitar esta prueba", self.quita); i.addWidget(self.fuera)
        self.hojas = QStackedWidget(); m.addWidget(self.hojas, 1); self.hojas.addWidget(self._empresas()); self.hojas.addWidget(self._hoja()); p = QHBoxLayout(); p.addWidget(_texto("El ADN se queda en tu árbol, en este Mac. No sale en un GEDCOM si no lo marcas al exportar."), 1); p.addWidget(_boton("Cancelar", self.reject)); si = QPushButton("Guardar"); si.setDefault(True); si.clicked.connect(self.accept); p.addWidget(si); c.addLayout(p); self._pinta(0)

    # Elegir empresa
    def _empresas(self):
        w = QWidget(); c = QVBoxLayout(w); c.setContentsMargins(0, 0, 0, 0); c.setSpacing(12); c.addWidget(_texto("¿De dónde es la prueba?", True)); g = QGridLayout(); g.setSpacing(8); g.setColumnStretch(3, 1); c.addLayout(g); self.empresas = {}
        for k, e in enumerate(list(genes.EMPRESAS) + ["Otra empresa"]):
            b = self.empresas[e] = _boton(e, lambda e=e: self.anade("" if e == "Otra empresa" else e)); b.setMinimumWidth(170); g.addWidget(b, k // 3, k % 3)
        c.addSpacing(10); c.addWidget(_texto("¿No es una prueba de laboratorio?", True)); self.rehecho = _boton("ADN reconstruido con el de sus parientes", lambda: self.anade("", "reconstruido")); c.addWidget(self.rehecho, 0, Qt.AlignLeft); c.addWidget(_texto("Para quien no pudo hacerse la prueba y su ADN se ha calculado, en parte, con el de sus hijos, hermanos u otros parientes. Se guarda aparte y siempre se dice que es reconstruido."))
        c.addSpacing(10); c.addWidget(_texto("¿Tienes el fichero de ADN en bruto?", True)); self.b_calc0 = _boton("Calcular los orígenes aquí…", self.origenes); c.addWidget(self.b_calc0, 0, Qt.AlignLeft); c.addWidget(_texto("Con el .zip o .txt grande que da la empresa, Alcurnia calcula en este ordenador a qué poblaciones del mundo se parece. No se sube a ninguna web.")); c.addStretch(1); return w

    # Una prueba
    def _hoja(self):
        w = QWidget(); c = QVBoxLayout(w); c.setContentsMargins(0, 0, 0, 0); c.setSpacing(10); g = QGridLayout(); g.setHorizontalSpacing(10); g.setVerticalSpacing(8); g.setColumnStretch(1, 1); g.setColumnStretch(3, 1); c.addLayout(g)
        self.empresa = QComboBox(); self.empresa.setEditable(True); self.empresa.addItems(list(genes.EMPRESAS)); self.empresa.lineEdit().setPlaceholderText("Empresa o programa"); self.clase = QComboBox(); self.fecha, self.paterno, self.materno = QLineEdit(), QLineEdit(), QLineEdit(); self.privado = QCheckBox("Privada"); self.privado.setToolTip("No sale al exportar a GEDCOM, ni aunque marques el ADN")
        for k, t in genes.CLASES:
            self.clase.addItem(t, k)
        self.fecha.setPlaceholderText("2019"); self.paterno.setPlaceholderText("Línea del padre: R-M269…"); self.materno.setPlaceholderText("Línea de la madre: H1a…")
        for k, (t, e) in enumerate((("Hecha con:", self.empresa), ("Tipo:", self.clase), ("Grupo paterno:", self.paterno), ("Grupo materno:", self.materno), ("Fecha:", self.fecha), ("", self.privado))):
            g.addWidget(QLabel(t), k // 2, k % 2 * 2, Qt.AlignRight | Qt.AlignVCenter); g.addWidget(e, k // 2, k % 2 * 2 + 1)
        self.b_grupos = _boton("Sacar los grupos del fichero de ADN…", self.grupos); self.b_grupos.setToolTip("El grupo paterno y el materno, con el fichero de ADN en bruto, aquí mismo y sin subirlo a ninguna web"); g.addWidget(self.b_grupos, 3, 1, 1, 3, Qt.AlignLeft)
        self.que_da = _texto(); c.addWidget(self.que_da); p = QHBoxLayout(); p.setSpacing(8); c.addLayout(p); self.hojitas = QStackedWidget(); c.addWidget(self.hojitas, 1); self.grupo = QButtonGroup(self); self.grupo.idClicked.connect(self.hojitas.setCurrentIndex); self.hojitas.currentChanged.connect(lambda k: self.grupo.button(k) and self.grupo.button(k).setChecked(True))
        for k, t in enumerate(("Orígenes", "Parientes por ADN", "Observaciones")):
            b = _boton(t, lambda: None); b.setCheckable(True); b.setChecked(k == 0); self.grupo.addButton(b, k); p.addWidget(b)
        p.addStretch(1); self.b_imp = _boton("Importar fichero…", self.importa); self.b_imp.setToolTip("La lista de parientes que da la empresa, en CSV"); p.addWidget(self.b_imp); self.hojitas.addWidget(self._h_origenes()); self.hojitas.addWidget(self._h_gente()); self.notas = QPlainTextEdit(); self.notas.setTabChangesFocus(True); self.notas.setPlaceholderText("Lo que quieras recordar: el número del kit, con quién se reconstruyó, qué programa se usó…"); self.hojitas.addWidget(self.notas)
        self.empresa.currentTextChanged.connect(self._cabecera); self.clase.currentIndexChanged.connect(self._cabecera); return w

    def _h_origenes(self):
        w = QWidget(); c = QVBoxLayout(w); c.setContentsMargins(0, 6, 0, 0); c.setSpacing(8); z = QScrollArea(); z.setWidgetResizable(True); z.setFrameShape(QFrame.NoFrame); d = QWidget(); self.caja_o = QVBoxLayout(d); self.caja_o.setSpacing(6); self.caja_o.setContentsMargins(0, 0, 8, 0); self.caja_o.addStretch(1); z.setWidget(d); c.addWidget(z, 1); self.suma = _texto(); c.addWidget(self.suma)
        b = QHBoxLayout(); b.addWidget(_boton("Añadir región", lambda: self._region("", None).setFocus())); b.addWidget(_boton("Pegar de la web…", self.pega)); self.b_calc = _boton("Calcular aquí con el fichero de ADN…", self.origenes); self.b_calc.setToolTip("Los orígenes, con el fichero de ADN en bruto, aquí mismo y sin subirlo a ninguna web. Se guardan aparte de los de la empresa."); b.addWidget(self.b_calc); b.addStretch(1); c.addLayout(b); self.regiones = []; return w

    def _region(self, n, p):
        w = QWidget(); g = QHBoxLayout(w); g.setContentsMargins(0, 0, 0, 0); a, b = QLineEdit(n), QLineEdit("" if p is None else f"{p:.4f}".rstrip("0").rstrip(".").replace(".", ",")); a.setPlaceholderText("Región"); b.setPlaceholderText("%"); b.setFixedWidth(90); b.setAlignment(Qt.AlignRight); fila = dict(w=w, n=a, p=b, x=(n, p), era=b.text())
        g.addWidget(a, 1); g.addWidget(b); g.addWidget(QLabel("%")); g.addWidget(_boton("Quitar", lambda: self._sin_region(fila))); b.textChanged.connect(self._suma); a.textChanged.connect(self._suma); self.regiones.append(fila); self.caja_o.insertWidget(self.caja_o.count() - 1, w); self._suma(); return a

    def _sin_region(self, f):
        self.regiones.remove(f); f["w"].hide(); f["w"].deleteLater(); self._suma()

    def _origenes(self):
        return [(f["n"].text().strip() or "Sin nombre", f["x"][1] if f["p"].text() == f["era"] else genes._numeros([f["p"].text()], False)[0]) for f in self.regiones if f["n"].text().strip() or f["p"].text().strip()]

    def _suma(self, *_):
        o = self._origenes(); s = sum(p or 0 for _, p in o); self.suma.setText("Todavía no hay regiones. Pégalas de la web de la empresa o escríbelas." if not o else f"Suman {_pct(s)}." + (" Es más de 100: quizá hay un total de grupo repetido, como «Europa»." if s > 101.5 else ""))

    def pega(self, texto=None):
        d = Pegar(self); d.t.setPlainText(texto if texto is not None else "")
        if (texto is not None or d.exec() == QDialog.Accepted) and d.valor():
            ya = {llano(f["n"].text()): f for f in self.regiones}
            for n, p in d.valor():
                if llano(n) in ya:
                    ya[llano(n)]["p"].setText(f"{p:g}".replace(".", ","))
                else:
                    self._region(n, p)

    def _h_gente(self):
        w = QWidget(); c = QVBoxLayout(w); c.setContentsMargins(0, 6, 0, 0); c.setSpacing(8); a = QHBoxLayout(); c.addLayout(a); self.busca = QLineEdit(); self.busca.setPlaceholderText("Buscar en la lista"); self.busca.setClearButtonEnabled(True); self.solo = QCheckBox("Solo los del árbol"); a.addWidget(self.busca, 1); a.addWidget(self.solo)
        self.tabla = Tabla(self.arbol); t = self.vista = QTableView(); t.setModel(self.tabla); t.horizontalHeader().setSortIndicator(2, Qt.DescendingOrder); t.setSortingEnabled(True); t.setSelectionBehavior(QAbstractItemView.SelectRows); t.setSelectionMode(QAbstractItemView.ExtendedSelection); t.setEditTriggers(QAbstractItemView.NoEditTriggers); t.verticalHeader().hide(); t.setShowGrid(False); t.setWordWrap(False); t.verticalHeader().setDefaultSectionSize(self.fontMetrics().height() + 10); r = t.horizontalHeader(); r.setSectionResizeMode(QHeaderView.Interactive); r.setHighlightSections(False); u = self.fontMetrics().averageCharWidth()
        for k, n in enumerate((19, 17, 11, 8, 9, 8, 18)):
            t.setColumnWidth(k, n * u)
        r.setStretchLastSection(True); c.addWidget(t, 1); self.pie = _texto(); self.pie.setAlignment(Qt.AlignTop); self.pie.setMinimumHeight(self.fontMetrics().lineSpacing() * 4); c.addWidget(self.pie); b = QHBoxLayout(); c.addLayout(b)
        self.b_mano, self.b_arbol, self.b_edita, self.b_quita = (_boton(*x) for x in (("Apuntar a mano…", self.apunta), ("Es del árbol…", self.coloca), ("Corregir…", self.corrige), ("Quitar", self.quita_gente)))
        b.addWidget(self.b_mano); self.b_comp = _boton("Comparar dos ADN…", self.compara); self.b_comp.setToolTip("Con los ficheros de ADN en bruto de dos personas, aquí mismo y sin subirlos a ninguna web"); b.addWidget(self.b_comp)
        b.addStretch(1)
        for x in (self.b_arbol, self.b_edita, self.b_quita):
            b.addWidget(x)
        self.busca.textChanged.connect(self._filtra); self.solo.toggled.connect(self._filtra); t.selectionModel().selectionChanged.connect(lambda *_: self._pie()); t.doubleClicked.connect(lambda *_: self.corrige()); return w

    def _filtra(self, *_):
        self.tabla.busca(llano(self.busca.text()).split(), self.solo.isChecked()); self._pie()

    # Entre lo que se ve y lo que se guardará
    def _pinta(self, k):
        self._recoge(); self.k = -1; self.lista.blockSignals(True); self.lista.clear()
        for x in self.ps:
            self.lista.addItem(self._nombre(x))
        self.lista.setCurrentRow(min(k, len(self.ps) - 1)); self.lista.blockSignals(False); self._elige(self.lista.currentRow())

    def _nombre(self, x):
        return (x["empresa"] or "Prueba sin nombre") + ("\nreconstruido" if x["clase"] == "reconstruido" else "") + (f"\n{x['fecha']}" if x["fecha"] else "")

    def _elige(self, k):
        self._recoge(); self.k = -1; self.lista.blockSignals(True); self.lista.setCurrentRow(k); self.lista.blockSignals(False); self.fuera.setEnabled(k >= 0); self.hojas.setCurrentIndex(int(k >= 0))
        if k < 0:
            return
        x = self.ps[k]; self.empresa.setCurrentText(x["empresa"]); self.clase.setCurrentIndex(max(0, self.clase.findData(x["clase"]))); self.privado.setChecked(x["privado"])
        for e, c in ((self.fecha, "fecha"), (self.paterno, "paterno"), (self.materno, "materno")):
            e.setText(x[c])
        for f in list(self.regiones):
            self._sin_region(f)
        for n, p in x["origenes"]:
            self._region(n, p)
        self._suma(); self.notas.setPlainText(x["notas"]); self.eran = self.notas.toPlainText(); self.busca.clear(); self.solo.setChecked(False); self.tabla.pon(x["gente"]); self.k = k; self._cabecera(); self._pie()

    def _recoge(self):
        if self.k >= 0:
            x = self.ps[self.k]; t = self.notas.toPlainText(); x.update(empresa=" ".join(self.empresa.currentText().split()), clase=self.clase.currentData(), privado=self.privado.isChecked(), fecha=self.fecha.text().strip(), paterno=self.paterno.text().strip(), materno=self.materno.text().strip(), origenes=self._origenes())
            if t != self.eran:
                x["notas"] = t.strip("\n")

    def _cabecera(self, *_):
        if self.k >= 0:
            r = self.clase.currentData() == "reconstruido"; self._recoge(); self.lista.item(self.k).setText(self._nombre(self.ps[self.k])); self.que_da.setText("Es un ADN incompleto: puede compartir menos de lo normal con sus parientes, y se tiene en cuenta. En «Hecha con» pon el programa que lo calculó." if r else genes.EMPRESAS.get(self.empresa.currentText().strip(), genes.OTRA) + "\n" + genes.NO_SIRVE); self._pie()

    def anade(self, empresa, clase="laboratorio"):
        self._recoge(); self.ps.append(genes.prueba(empresa, clase)); self._pinta(len(self.ps) - 1); empresa or self.empresa.setFocus()

    def quita(self):
        x = self.ps[self.k]; n = len(x["gente"])
        if (n or x["origenes"]) and not _prueba() and QMessageBox.question(self, "ADN", f"¿Quitar la prueba de {x['empresa'] or 'ADN'}" + (f" con sus {n} parientes" if n > 1 else "") + "? No se hace hasta que pulses «Guardar».") != QMessageBox.Yes:
            return
        k = self.k; self.k = -1; self.ps.pop(k); self._pinta(max(0, k - 1))

    # Los parientes
    def elegidos(self):
        return [self.tabla.ver[i.row()] for i in self.vista.selectionModel().selectedRows()]

    def _cambia(self, l, x=None):
        self.ps[self.k]["gente"] = l; self.tabla.pon(l)
        k = next((k for k, y in enumerate(self.tabla.ver) if y is x), None)
        if k is not None:
            self.vista.selectRow(k); self.vista.scrollTo(self.tabla.index(k, 0))
        self._pie()

    def _pie(self):
        e = self.elegidos(); x = e[0] if len(e) == 1 else None; n = len(self.tabla.l); self.b_arbol.setEnabled(bool(x)); self.b_arbol.setText("No es esa persona" if x and x["h"] else "Es del árbol…"); self.b_edita.setEnabled(bool(x)); self.b_quita.setEnabled(bool(e))
        if not x:
            v = len(self.tabla.ver); self.pie.setText("Todavía no hay parientes. Apúntalos a mano, con el nombre y los cM que da la empresa. Si tienes la lista en CSV, impórtala o suéltala aquí. Y si tienes el fichero de ADN de dos personas, compáralos aquí mismo con «Comparar dos ADN…»." if not n else (f"{cifra(v)} de {cifra(n)} parientes. " if v != n else f"{cifra(n)} parientes. ") + "Elige uno para ver qué puede ser."); return
        c = cantidad(x)[0]; t = []; r = genes.podria(c)
        if x["h"]:
            k = genes.parentesco(self.arbol, self.h, x["h"]); t += [f"En el árbol es {self.arbol.nombre_de(x['h'])}" + (f", su {genes.como_se_llama(k, self.arbol.persona(x['h']).sexo)}." if k else "."), genes.encaja(k, c, self.clase.currentData() == "reconstruido")[1]]
        else:
            t += ["Puede ser: " + "; ".join(r) + ".", CORTE] if r else []
        t += [f"Según la empresa: {x['dice']}."] if x["dice"] else []; t += [x["nota"]] if x["nota"] else []; self.pie.setText("\n".join(y for y in t if y))

    def importa(self, ruta=None):
        ruta = ruta or QFileDialog.getOpenFileName(self, "Importar la lista de parientes por ADN", "", "Listas (*.csv *.tsv *.txt *.zip)")[0]
        if not ruta:
            return
        try:
            d = Importar(self, ruta, self.ps[self.k]["gente"])
        except genes.Bruto:
            self.aviso = self._bruto()
            if not _prueba():
                self.aviso.exec(); que = self.aviso.clickedButton()
                if que is self.aviso.pegar:
                    self.hojitas.setCurrentIndex(0); self.pega()
                elif que is self.aviso.mano:
                    self.hojitas.setCurrentIndex(1); self.apunta()
                elif que is self.aviso.comp:
                    self.compara(ruta)
                elif que is self.aviso.grupos:
                    self.grupos(ruta)
                elif que is self.aviso.calc:
                    self.origenes(ruta)
            return
        except (ValueError, OSError) as e:
            if _prueba():
                raise
            QMessageBox.warning(self, "Importar lista", f"{e}."); return
        if _prueba() or d.exec() == QDialog.Accepted:
            self.hojitas.setCurrentIndex(1); self._cambia(d.valor)

    def _bruto(self):
        """El fichero que casi todos tienen a mano no sirve aquí: se explica por qué y se ofrece lo que sí se puede hacer."""
        m = QMessageBox(self); m.setIcon(QMessageBox.Information); m.setText("Este fichero lleva tu ADN en bruto, sin nombres de parientes"); m.setInformativeText("Los parientes los busca la empresa, comparándote con sus otros clientes. Por eso no se pueden sacar de este fichero. No se ha guardado nada.\n\nLo que sí puedes hacer:\n• Compararlo aquí con el fichero de ADN de otra persona, sin subirlo a ninguna web.\n• Sacar de él el grupo paterno y el materno, también aquí.\n• Calcular con él tus orígenes, también aquí. O pegar los que te da la web de la empresa.\n• Apuntar a tus parientes, con los cM que compartís.")
        m.comp = m.addButton("Comparar…", QMessageBox.ActionRole); m.grupos = m.addButton("Sacar grupos…", QMessageBox.ActionRole); m.calc = m.addButton("Calcular orígenes…", QMessageBox.ActionRole)
        m.pegar = m.addButton("Pegar orígenes…", QMessageBox.ActionRole); m.mano = m.addButton("Apuntar pariente…", QMessageBox.ActionRole); m.setDefaultButton(m.addButton("Cerrar", QMessageBox.RejectRole)); return m

    def compara(self, ruta=""):
        """Comparar aquí dos ficheros de ADN en bruto y apuntar el resultado como un pariente más."""
        d = self.comparador = Comparar(self, self.arbol.nombre_de(self.h) or "esta persona", ruta)
        if not _prueba() and d.exec() == QDialog.Accepted:
            self.apunta_comparado(d.valor())

    def origenes(self, ruta=""):
        """Calcular aquí los orígenes con el fichero de ADN en bruto, y guardarlos como una prueba aparte."""
        d = self.calculador = Origenes(self, self.arbol.nombre_de(self.h) or "esta persona", ruta)
        if not _prueba() and d.exec() == QDialog.Accepted:
            self.pon_origenes(*d.valor())

    def pon_origenes(self, origenes, nota):
        """Van a su propia prueba, «Alcurnia (calculado aquí)», para no mezclarse con los que da cada empresa. Si ya estaba, se pone al día."""
        self._recoge(); self.k = -1; k = next((k for k, x in enumerate(self.ps) if x["empresa"] == CALCULADO), None)
        if k is None:
            self.ps.append(genes.prueba(CALCULADO)); k = len(self.ps) - 1
        self.ps[k].update(origenes=list(origenes), notas=nota); self._pinta(k); self.hojitas.setCurrentIndex(0)

    def grupos(self, ruta=""):
        """Sacar aquí, del fichero de ADN en bruto, el grupo paterno y el materno, y ponerlos en la ficha."""
        d = self.agrupador = Grupos(self, self.arbol.nombre_de(self.h) or "esta persona", ruta)
        if not _prueba() and d.exec() == QDialog.Accepted:
            self.pon_grupos(*d.valor())

    def pon_grupos(self, paterno, materno):
        """Lo que ya estaba escrito a mano no se pisa sin preguntar: puede ser más fino que lo que sale de aquí."""
        for e, n, t in ((self.paterno, paterno, "paterno"), (self.materno, materno, "materno")):
            ya = e.text().strip()
            if n and ya != n and (not ya or _prueba() or QMessageBox.question(self, "ADN", f"En «Grupo {t}» ya pone {ya}. ¿Lo cambias por {n}?") == QMessageBox.Yes):
                e.setText(n)

    def apunta_comparado(self, x):
        l = genes.mezcla(self.ps[self.k]["gente"], [x])[0]; y = next(z for z in l if llano(z["nombre"]) == llano(x["nombre"]) and z["cm"] == x["cm"]); self.hojitas.setCurrentIndex(1); self.busca.clear(); self.solo.setChecked(False); self._cambia(l, y)
        if not y["h"] and not _prueba() and self.arbol.buscar(y["nombre"]):
            self.coloca()

    def apunta(self):
        d = Pariente(self, genes.vacio())
        if d.exec() == QDialog.Accepted:
            x = d.valor(); self._cambia(self.ps[self.k]["gente"] + [x], x)

    def corrige(self):
        e = self.elegidos()
        if len(e) == 1:
            d = Pariente(self, e[0])
            if d.exec() == QDialog.Accepted:
                e[0].update(d.valor()); self._cambia(self.ps[self.k]["gente"], e[0])

    def coloca(self, h=None):
        e = self.elegidos(); x = e[0] if len(e) == 1 else None
        if not x:
            return
        if x["h"]:
            x["h"] = x["r"] = None
        else:
            if not h:
                d = Quien(self, self.arbol, x, {self.h} | {y["h"] for y in self.ps[self.k]["gente"] if y["h"]})
                if d.exec() != QDialog.Accepted:
                    return
                h = d.elegido()
            x["h"] = h
        self._cambia(self.ps[self.k]["gente"], x)

    def quita_gente(self):
        e = {id(x) for x in self.elegidos()}; self._cambia([x for x in self.ps[self.k]["gente"] if id(x) not in e])

    def dragEnterEvent(self, e):
        if self.k >= 0 and any(u.toLocalFile().lower().endswith((".csv", ".tsv", ".txt", ".zip")) for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        e.acceptProposedAction(); self.importa(e.mimeData().urls()[0].toLocalFile())

    def nuevo(self):
        """Una prueba recién añadida y sin rellenar no cuenta."""
        self._recoge(); return [x for x in self.ps if x["i"] is not None or x["empresa"] or x["origenes"] or x["gente"] or x["notas"] or x["paterno"] or x["materno"] or x["fecha"]]

    def reject(self):
        if self.nuevo() != self.viejo and not _prueba() and QMessageBox.question(self, "ADN", "Hay cambios sin guardar. ¿Los descartas?") != QMessageBox.Yes:
            return
        super().reject()
