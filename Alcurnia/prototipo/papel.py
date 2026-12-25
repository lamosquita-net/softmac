"""Guardar la vista en PDF: en una hoja del tamaño que se quiera o repartida en hojas A4 para pegarlas."""
import copy
import math
import os
import sys
from datetime import date

from PySide6.QtCore import QMarginsF, QPointF, QRectF, QSaveFile, QIODevice, QSizeF, QStandardPaths, Qt, QTimer, QUrl
from PySide6.QtGui import QColor, QDesktopServices, QFont, QFontMetricsF, QImage, QPageLayout, QPageSize, QPainter, QPalette, QPdfWriter, QPen, QPixmap
from PySide6.QtWidgets import QApplication, QCheckBox, QComboBox, QDialog, QFileDialog, QFormLayout, QHBoxLayout, QLabel, QLineEdit, QMessageBox, QPushButton, QSizePolicy, QVBoxLayout

import exportar
import fotos

PAPELES = (("A4", 210, 297), ("A3", 297, 420), ("A2", 420, 594), ("A1", 594, 841), ("A0", 841, 1189))
VIVOS = (("todo", "Con todos sus datos"), ("nombre", "Solo el nombre, sin fechas ni foto"), ("nada", "Como «Persona viva»"))
MESES = "enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre".split()
BORDE = 10  # mm que muchas impresoras no llegan a imprimir
U = 10      # se dibuja en décimas de milímetro: Qt solo admite letras de tamaño entero


class Discreto:
    """El mismo árbol, pero de las personas vivas (y de lo marcado como privado) solo cuenta lo que se ha elegido."""

    def __init__(self, arbol, que):
        self._a, self._que, self._vive, self._p = arbol, que, exportar.viven(arbol.db), {}

    def __getattr__(self, n):
        return getattr(self._a, n)

    def persona(self, h):
        p = self._a.persona(h)
        if not self._vive(h):
            return p
        if h not in self._p:
            q = self._p[h] = copy.copy(p); q.nace = q.muere = q.foto = None
            if self._que == "nada":
                q.nombre, q.apellido = "Persona viva", ""
        return self._p[h]

    def nombre_de(self, h):
        p = self.persona(h); return f"{p.nombre} {p.apellido}".strip()


def lamina(vista, vivos="todo", huecos=False):
    """Otra vista igual que la de la ventana, en claro y sin nada que se pulse."""
    n = type(vista)(); pal = QPalette(QColor("#ffffff"))
    for papel, c in ((QPalette.Window, "#ffffff"), (QPalette.Base, "#ffffff"), (QPalette.WindowText, "#1c1c1e"), (QPalette.Text, "#1c1c1e"), (QPalette.Mid, "#9a9a9e")):
        pal.setColor(papel, QColor(c))
    n.setPalette(pal); n.papel, n.huecos = True, huecos; n.est, n.letra, n.colores, n.resalta, n.tonos = vista.est, vista.letra, vista.colores, vista.resalta, vista.tonos
    n._tema(); n.arbol = vista.arbol if vivos == "todo" else Discreto(vista.arbol, vivos); n.foco = vista.foco; n.dibuja(); return n


def titulo(lam):
    n = lam.arbol.nombre_de(lam.foco); m = lam.est.modo
    if not n or n == "Persona viva":
        return "Árbol familiar"
    return {"abanico": "Antepasados de ", "antepasados": "Antepasados de ", "descendientes": "Descendientes de "}.get(m, "Familia de ") + n


class Hoja:
    """Qué va en el papel y dónde. Medidas en milímetros."""

    def __init__(self, lam, papel, titulo="", leyenda=True):
        self.lam, self.titulo = lam, titulo.strip(); o = lam.contenido.adjusted(-6, -6, 6, 6); self.origen = o; a = lam.abuelos(); m = sys.modules[type(lam).__module__]
        self.leyenda = [(c, lam.arbol.nombre_de(h)) for h, c in zip(a, m.CLARO) if h] if leyenda and lam.colores and lam.est.modo != "descendientes" and lam.est.arriba > 1 else []
        if papel is None:  # a medida: letra de libro, sin pasar de lo que admite un PDF
            k = min(.22, 4600 / max(o.width(), o.height())); w, h = max(150, o.width() * k), max(60, o.height() * k); c = min(w, h * 1.4)
            self.tit, self.pie = self._altos(c); self.w, self.h = w + 2 * BORDE, h + 2 * BORDE + self.tit + self.pie
        else:
            w, h = papel; self.tit, self.pie = self._altos(min(w, h)); m = 2 * max(BORDE, min(w, h) * .035); q = m + self.tit + self.pie
            cabe = lambda w, h: min((w - m) / o.width(), (h - q) / o.height()); self.w, self.h = (h, w) if cabe(h, w) > cabe(w, h) else (w, h)  # como salga más grande
        m = self.margen = max(BORDE, min(self.w, self.h) * .035) if papel else BORDE; caja = QRectF(m, m + self.tit, self.w - 2 * m, self.h - 2 * m - self.tit - self.pie)
        self.k = min(caja.width() / o.width(), caja.height() / o.height()); z = QSizeF(o.width() * self.k, o.height() * self.k)
        self.dibujo = QRectF(caja.center().x() - z.width() / 2, caja.center().y() - z.height() / 2, z.width(), z.height())

    def _altos(self, corto):
        return (corto * .075 if self.titulo else 0), corto * .04

    def letra(self):
        """La letra más pequeña del dibujo, en puntos"""
        return min((n.letra() for n in self.lam.items() if hasattr(n, "letra")), default=self.lam.M.fecha) * self.k / 25.4 * 72

    def trozos(self):
        """En cuántas hojas A4 cabe, y de qué forma salen menos: (columnas, filas, ancho, alto, ¿apaisada?)"""
        r = []
        for tumbada in (False, True):
            a, b = (297, 210) if tumbada else (210, 297); a, b = a - 2 * BORDE, b - 2 * BORDE; r.append((math.ceil(self.w / a - .001), math.ceil(self.h / b - .001), a, b, tumbada))
        return min(r, key=lambda x: x[0] * x[1])

    def pinta(self, g, parte=None):
        """Pinta la hoja, o solo una parte, en un dibujo cuya unidad es el milímetro."""
        g.save(); g.setRenderHints(QPainter.Antialiasing | QPainter.SmoothPixmapTransform | QPainter.TextAntialiasing); d = self.dibujo
        v = d if parte is None else d.intersected(parte)
        if not v.isEmpty():
            g.save(); o, k = self.origen, self.k; self.lam.puntos = 256 if self.lam.M.cara * k * 1.5 < 22 else fotos.CHICA  # a 300 puntos por pulgada
            if parte is not None:
                g.setClipRect(v, Qt.IntersectClip)
            self.lam.scene().render(g, v, QRectF(o.x() + (v.x() - d.x()) / k, o.y() + (v.y() - d.y()) / k, v.width() / k, v.height() / k), Qt.IgnoreAspectRatio); g.restore()
        g.scale(1 / U, 1 / U); tx = QColor("#1c1c1e"); m, a = self.margen * U, (self.w - 2 * self.margen) * U
        if self.titulo:
            f = self._f(self.tit * .6 * U, QFont.DemiBold, self.titulo, a); g.setFont(f); g.setPen(tx); g.drawText(QRectF(m, m, a, self.tit * .8 * U), Qt.AlignHCenter | Qt.AlignTop, self.titulo)
        n = self.pie * .42 * U; y = (self.h - self.margen) * U - n * 1.4; hoy = date.today(); fe = f"{hoy.day} de {MESES[hoy.month - 1]} de {hoy.year}"; f = self._f(n); mm = QFontMetricsF(f); sitio = a - mm.horizontalAdvance(fe) - 2 * n
        g.setFont(f); g.setPen(QColor("#6b6b70")); g.drawText(QRectF(m, y, a, n * 1.4), Qt.AlignRight | Qt.AlignVCenter, fe)
        if self.leyenda:
            largo = sum(mm.horizontalAdvance(t) + n * 2.4 for _, t in self.leyenda); s = min(1, sitio / largo); g.save(); g.translate(m, y + n * .7); g.scale(s, s); x = 0
            for c, t in self.leyenda:
                g.setPen(Qt.NoPen); g.setBrush(QColor(c)); g.drawEllipse(QPointF(x + n * .4, 0), n * .4, n * .4); g.setPen(tx); w = mm.horizontalAdvance(t) + n; g.drawText(QRectF(x + n, -n, w, 2 * n), Qt.AlignLeft | Qt.AlignVCenter, t); x += w + n * 1.4
            g.restore()
        g.restore()

    def _f(self, alto, peso=QFont.Normal, t="", ancho=0):
        f = QFont(); f.setPixelSize(max(1, round(alto))); f.setWeight(peso); w = QFontMetricsF(f).horizontalAdvance(t)
        if t and w > ancho:
            f.setPixelSize(max(1, int(alto * ancho / w)))
            while f.pixelSize() > 1 and QFontMetricsF(f).horizontalAdvance(t) > ancho:  # la letra de Mac se ensancha al encoger
                f.setPixelSize(f.pixelSize() - 1)
        return f


def escribe(ruta, hoja, a4=False):
    """Escribe el PDF; si algo falla, el fichero que hubiera se queda como estaba. Devuelve cuántas hojas tiene."""
    s = QSaveFile(ruta)
    if not s.open(QIODevice.WriteOnly):
        raise OSError(s.errorString())
    col, fil, a, b, tumbada = hoja.trozos() if a4 else (1, 1, hoja.w, hoja.h, False); w, h = ((297, 210) if tumbada else (210, 297)) if a4 else (hoja.w, hoja.h)
    p = QPdfWriter(s); p.setCreator("Alcurnia"); p.setTitle(hoja.titulo or "Árbol familiar"); p.setResolution(600)
    p.setPageLayout(QPageLayout(QPageSize(QSizeF(min(w, h), max(w, h)), QPageSize.Millimeter, "", QPageSize.ExactMatch), QPageLayout.Landscape if w > h else QPageLayout.Portrait, QMarginsF(0, 0, 0, 0)))
    g = QPainter()
    if not g.begin(p):
        s.cancelWriting(); raise OSError("no se puede escribir en ese sitio")
    e = 600 / 25.4; dx, dy = ((a * col - hoja.w) / 2, (b * fil - hoja.h) / 2) if a4 else (0, 0)
    for i in range(col * fil):
        if i:
            p.newPage()
        g.save(); g.scale(e, e)
        if a4:
            x, y = i % col * a - dx, i // col * b - dy; g.save(); g.setClipRect(QRectF(BORDE, BORDE, a, b)); g.translate(BORDE - x, BORDE - y); hoja.pinta(g, QRectF(x, y, a, b)); g.restore(); marcas(g, i, col, fil, a, b)
        else:
            hoja.pinta(g)
        g.restore()
    bien = g.end()
    if not bien or not s.commit():
        raise OSError(s.errorString() or "no se ha podido terminar el fichero")
    return col * fil


def marcas(g, i, col, fil, a, b):
    """Por dónde recortar y qué hoja es"""
    g.setPen(QPen(QColor("#8a8a8e"), .2))
    for x in (BORDE, BORDE + a):
        for y in (BORDE, BORDE + b):
            sx, sy = (-1 if x == BORDE else 1), (-1 if y == BORDE else 1); g.drawLine(QPointF(x + sx, y), QPointF(x + 5 * sx, y)); g.drawLine(QPointF(x, y + sy), QPointF(x, y + 5 * sy))
    g.save(); g.scale(1 / U, 1 / U); f = QFont(); f.setPixelSize(28); g.setFont(f); g.drawText(QRectF(BORDE * U, (BORDE + b + 1) * U, a * U, 5 * U), Qt.AlignCenter, f"Fila {i // col + 1} de {fil}, hoja {i % col + 1} de {col}. Recorta por las marcas de las esquinas."); g.restore()


class Papel(QDialog):
    """Elegir el papel viendo cómo queda."""

    def __init__(self, v):
        super().__init__(v); self.v = v; self.setWindowTitle("Guardar en PDF"); self.lam = self.hoja = None; self.clave = None; self.suyo = False; self.resize(1060, 640)
        c = QHBoxLayout(self); c.setContentsMargins(24, 20, 24, 20); c.setSpacing(24); i = QVBoxLayout(); i.setSpacing(12); c.addLayout(i, 2)
        self.ve = QLabel(); self.ve.setAlignment(Qt.AlignCenter); self.ve.setMinimumSize(480, 400); self.ve.setSizePolicy(QSizePolicy.Ignored, QSizePolicy.Ignored); self.ve.setAccessibleName("Cómo queda"); c.addWidget(self.ve, 3)
        f = QFormLayout(); f.setFieldGrowthPolicy(QFormLayout.ExpandingFieldsGrow); f.setLabelAlignment(Qt.AlignLeft); f.setVerticalSpacing(12); i.addLayout(f)
        self.tit = QLineEdit(); self.tit.setPlaceholderText("Sin título"); f.addRow("Título:", self.tit)
        self.papel = QComboBox(); self.papel.addItems([f"{n} ({a / 10:g} × {b / 10:g} cm)".replace(".", ",") for n, a, b in PAPELES] + ["A medida del dibujo"]); f.addRow("Papel:", self.papel)
        self.viv = QComboBox(); self.viv.addItems([t for _, t in VIVOS]); self.viv.setToolTip("Vale también para lo que hayas marcado como privado"); f.addRow("Personas vivas:", self.viv)
        self.a4 = QCheckBox("Repartir en hojas A4 para pegarlas"); i.addWidget(self.a4)
        self.hue = QCheckBox("Dejar huecos para quien falta"); i.addWidget(self.hue); self.hue.setVisible(v.vista.est.modo == "abanico")
        self.nota = QLabel(); self.nota.setWordWrap(True); self.nota.setAlignment(Qt.AlignTop); i.addWidget(self.nota, 1)
        self.abre = QCheckBox("Abrirlo al terminar"); self.abre.setChecked(True); i.addWidget(self.abre)
        b = QHBoxLayout(); b.addStretch(1); no = QPushButton("Cancelar"); no.clicked.connect(self.reject); si = QPushButton("Guardar…"); si.setDefault(True); si.clicked.connect(self.guarda); b.addWidget(no); b.addWidget(si); i.addLayout(b)
        self.reloj = QTimer(self); self.reloj.setSingleShot(True); self.reloj.setInterval(150); self.reloj.timeout.connect(self.pon)
        self.tit.textEdited.connect(self._escrito); self.papel.currentIndexChanged.connect(self.pon); self.viv.currentIndexChanged.connect(self.pon); self.a4.toggled.connect(self.pon); self.hue.toggled.connect(self.pon); self.pon()

    def _escrito(self, _):
        self.suyo = True; self.reloj.start()

    def _hoja(self, i):
        return Hoja(self.lam, PAPELES[i][1:] if i < len(PAPELES) else None, self.tit.text())

    def pon(self, *_):
        clave = (VIVOS[self.viv.currentIndex()][0], self.hue.isChecked())
        if clave != self.clave:
            self.lam = lamina(self.v.vista, *clave); self.clave = clave
            if not self.suyo:
                self.tit.setText(titulo(self.lam))
        n = self.papel.currentIndex(); h = self.hoja = self._hoja(n); grande = 0 < n < len(PAPELES); self.a4.setEnabled(grande); self.a4.setToolTip("" if grande else "Elige antes un papel más grande que A4"); t = [f"{h.w / 10:.0f} × {h.h / 10:.0f} cm."]
        if self.junta():
            col, fil, *_ = h.trozos(); t = [f"{col * fil} hojas A4: {fil} {'fila' if fil == 1 else 'filas'} de {col}. Imprímelas al 100 %, sin ajustar al papel, y recorta por las marcas."]
        p = h.letra()
        if p < 5:
            mejor = next((PAPELES[i][0] for i in range(n + 1, len(PAPELES)) if self._hoja(i).letra() >= 5), None) if n < len(PAPELES) else None
            t.append("La letra más pequeña costará leerla en papel. " + (f"En {mejor} se leería bien." if mejor else "Con menos generaciones se leería mejor."))
        self.nota.setText("\n\n".join(t)); self._muestra()

    def junta(self):
        return self.a4.isEnabled() and self.a4.isChecked()

    def _muestra(self):
        if not self.isVisible():
            return  # se pinta al enseñarla, con su tamaño
        h, r = self.hoja, 2; z = self.ve.size(); k = min((z.width() - 8) / h.w, (z.height() - 8) / h.h); w, a = h.w * k, h.h * k
        img = QPixmap(math.ceil(w * r) + 2, math.ceil(a * r) + 2); img.fill(QColor("#ffffff")); g = QPainter(img); g.scale(k * r, k * r); h.pinta(g)
        if self.junta():
            col, fil, x, y, _ = h.trozos(); dx, dy = (x * col - h.w) / 2, (y * fil - h.h) / 2; g.setPen(QPen(QColor("#0b6e84"), 1.2 / k, Qt.DashLine))
            for i in range(1, col):
                g.drawLine(QPointF(i * x - dx, 0), QPointF(i * x - dx, h.h))
            for i in range(1, fil):
                g.drawLine(QPointF(0, i * y - dy), QPointF(h.w, i * y - dy))
        g.end(); img.setDevicePixelRatio(r); self.ve.setPixmap(img)

    def showEvent(self, e):
        super().showEvent(e); self.reloj.start()

    def resizeEvent(self, e):
        super().resizeEvent(e); self.reloj.start()

    def guarda(self):
        self.pon(); n = "".join("-" if x in '/:\\' else x for x in self.hoja.titulo or "Árbol familiar").strip(". ") or "Árbol familiar"
        ruta, _ = QFileDialog.getSaveFileName(self, "Guardar en PDF", os.path.join(QStandardPaths.writableLocation(QStandardPaths.DocumentsLocation), n[:120] + ".pdf"), "PDF (*.pdf)")
        if ruta and self.escribe(ruta if ruta.lower().endswith(".pdf") else ruta + ".pdf"):
            self.accept()

    def escribe(self, ruta):
        QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            n = escribe(ruta, self.hoja, self.junta())
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Guardar en PDF", f"No se ha podido guardar.\n\n{e}"); return False
        QApplication.restoreOverrideCursor(); self.v.avisa(f"Guardado: «{os.path.basename(ruta)}»" + (f", {n} hojas." if n > 1 else "."))
        if self.abre.isChecked() and not os.environ.get("GENEA_FOTO"):
            QDesktopServices.openUrl(QUrl.fromLocalFile(ruta))
        return True
