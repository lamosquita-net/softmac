"""Las fotos: leerlas, tener a mano una pequeña y la ventana para ponerlas y recortarlas. Nunca se escribe en los originales."""
import hashlib
import os

from PySide6.QtCore import QPointF, QRectF, QSize, Qt, QUrl, Signal
from PySide6.QtGui import QColor, QDesktopServices, QIcon, QImage, QImageReader, QPainter, QPainterPath, QPen, QPixmap
from PySide6.QtWidgets import QDialog, QFileDialog, QHBoxLayout, QLabel, QLineEdit, QListView, QListWidget, QListWidgetItem, QMessageBox, QPushButton, QSizePolicy, QVBoxLayout, QWidget

import editar
import puente

QImageReader.setAllocationLimit(1500)  # los escaneos grandes pasan del tope de Qt
EXT = ("jpg", "jpeg", "png", "tif", "tiff", "gif", "bmp", "webp", "heic", "heif", "jp2")
CHICA = 512
_caras = {}


def es_foto(ruta):
    return ruta.lower().rsplit(".", 1)[-1] in EXT


def es_documento(ruta):
    """Cualquier otro fichero que exista: un PDF, un texto… Los árboles no, que esos se importan."""
    return not es_foto(ruta) and os.path.isfile(ruta) and not ruta.lower().endswith((".ged", ".gramps", ".app"))


def lee(ruta, lado=None):
    """La imagen, derecha según la cámara. Con «lado», ya reducida: mucho más rápido."""
    r = QImageReader(ruta); r.setAutoTransform(True); r.setDecideFormatFromContent(True); t = r.size()
    if lado and t.isValid() and max(t.width(), t.height()) > lado:
        r.setScaledSize(t.scaled(lado, lado, Qt.KeepAspectRatio).expandedTo(QSize(1, 1)))
    return r.read()


def _vuelta(ruta):
    r = QImageReader(ruta); r.setDecideFormatFromContent(True); return r.transformation().value


def derecho(rect, t):
    """Gramps apunta el recorte sobre la foto tal como salió de la cámara; aquí se ve ya enderezada. «t»: el giro que pide la foto."""
    if not rect or not t:
        return rect
    a, b, c, d = rect
    if t & 1:
        a, c = 100 - c, 100 - a
    if t & 2:
        b, d = 100 - d, 100 - b
    return (100 - d, a, 100 - b, c) if t & 4 else (a, b, c, d)


def torcido(rect, t):
    """Lo contrario: de la foto enderezada a como lo guarda Gramps"""
    if not rect or not t:
        return rect
    a, b, c, d = rect
    if t & 4:
        a, b, c, d = b, 100 - c, d, 100 - a
    if t & 1:
        a, c = 100 - c, 100 - a
    if t & 2:
        b, d = 100 - d, 100 - b
    return a, b, c, d


def miniatura(ruta, rect=None):
    """Copia pequeña (o solo el recorte), guardada en este Mac: el árbol va rápido aunque la foto esté en un disco de red o no esté montado."""
    d = os.path.join(puente.DATOS, "cache", "fotos"); f = os.path.join(d, hashlib.sha1(f"{ruta}|{rect}".encode()).hexdigest()[:24] + ".jpg")
    try:
        cuando = int(os.stat(ruta).st_mtime)
    except OSError:
        cuando = None
    if os.path.exists(f) and cuando in (None, int(os.stat(f).st_mtime)):
        return QImage(f)
    if cuando is None:
        return QImage()
    rect = derecho(rect, _vuelta(ruta)) if rect else None; trozo = min(rect[2] - rect[0], rect[3] - rect[1]) / 100 if rect else 1; img = lee(ruta, int(CHICA / max(trozo, .02)))
    if img.isNull():
        return img
    if rect:
        a, h = img.width() / 100, img.height() / 100; img = img.copy(int(rect[0] * a), int(rect[1] * h), max(1, int((rect[2] - rect[0]) * a)), max(1, int((rect[3] - rect[1]) * h)))
    if max(img.width(), img.height()) > CHICA:
        img = img.scaled(CHICA, CHICA, Qt.KeepAspectRatio, Qt.SmoothTransformation)
    b = QImage(img.size(), QImage.Format_RGB32); b.fill(Qt.white); g = QPainter(b); g.drawImage(0, 0, img); g.end()
    try:
        os.makedirs(d, exist_ok=True); tmp = f + ".tmp"
        if b.save(tmp, "JPG", 88):
            os.utime(tmp, (cuando, cuando)); os.replace(tmp, f)
    except OSError:
        pass  # sin sitio en el disco: se ve igual, solo que más despacio
    return b


def cara(quien, lado):
    """Retrato cuadrado de quien tiene foto, recortado a la cara si el árbol dice dónde está."""
    if not quien.foto:
        return None
    clave = (quien.foto, lado)
    if clave not in _caras:
        ruta, r = quien.foto; r = tuple(r) if r and r[2] > r[0] and r[3] > r[1] and tuple(r) != (0, 0, 100, 100) else None; img = miniatura(ruta, r); px = None
        if not img.isNull():
            m = min(img.width(), img.height()); img = img.copy((img.width() - m) // 2, 0 if img.height() > m else (img.height() - m) // 2, m, m)
            px = QPixmap.fromImage(img.scaled(lado, lado, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        _caras[clave] = px
    return _caras[clave]


def icono(ruta, lado, dpr=2):
    """Para las listas: la foto entera, centrada en un cuadrado"""
    img = miniatura(ruta); n = int(lado * dpr); px = QPixmap(n, n); px.fill(Qt.transparent); g = QPainter(px)
    if img.isNull():  # un documento: se ve qué clase de fichero es
        e = "?" if es_foto(ruta) else os.path.splitext(ruta)[1][1:5].upper() or "DOC"
        g.fillRect(0, 0, n, n, QColor(128, 128, 128, 60)); g.setPen(QColor(128, 128, 128)); f = g.font(); f.setPixelSize(n // (3 if len(e) < 4 else 4)); g.setFont(f); g.drawText(px.rect(), Qt.AlignCenter, e)
    else:
        img = img.scaled(n, n, Qt.KeepAspectRatio, Qt.SmoothTransformation); g.drawImage((n - img.width()) // 2, (n - img.height()) // 2, img)
    g.end(); px.setDevicePixelRatio(dpr); return QIcon(px)


class Recorte(QWidget):
    """La foto, con un cuadrado para la cara: arrastrar fuera hace uno nuevo; dentro, lo mueve; en una esquina, cambia el tamaño."""
    cambia = Signal()

    def __init__(self):
        super().__init__(); self.setMinimumSize(420, 380); self.setSizePolicy(QSizePolicy.Expanding, QSizePolicy.Expanding); self.setMouseTracking(True); self.img = QImage(); self.q = None; self.mueve = None

    def pon(self, img, rect):
        self.img = img; a, h = img.width(), img.height(); self.q = None if img.isNull() or not rect else QRectF(rect[0] * a / 100, rect[1] * h / 100, (rect[2] - rect[0]) * a / 100, (rect[3] - rect[1]) * h / 100); self.mueve = None; self.update()

    def rect_(self):
        """(izquierda, arriba, derecha, abajo) en tanto por ciento, como lo guarda Gramps"""
        if not self.q:
            return None
        a, h = self.img.width() / 100, self.img.height() / 100; r = (round(self.q.left() / a), round(self.q.top() / h), round(self.q.right() / a), round(self.q.bottom() / h)); r = tuple(min(100, max(0, x)) for x in r)
        return r if r[2] > r[0] and r[3] > r[1] else None

    def _escala(self):
        return min(self.width() / self.img.width(), self.height() / self.img.height()) if not self.img.isNull() else 1

    def _origen(self):
        e = self._escala(); return QPointF((self.width() - self.img.width() * e) / 2, (self.height() - self.img.height() * e) / 2)

    def _en(self, p):
        q = (p - self._origen()) / self._escala(); return QPointF(min(self.img.width(), max(0, q.x())), min(self.img.height(), max(0, q.y())))

    def _esquina(self, p):
        """La esquina contraria a la que se coge"""
        if self.q:
            for a, b in ((self.q.topLeft(), self.q.bottomRight()), (self.q.topRight(), self.q.bottomLeft()), (self.q.bottomLeft(), self.q.topRight()), (self.q.bottomRight(), self.q.topLeft())):
                if (a - p).manhattanLength() * self._escala() < 20:
                    return b

    def mousePressEvent(self, e):
        if self.img.isNull() or e.button() != Qt.LeftButton:
            return
        p = self._en(e.position()); c = self._esquina(p); self.antes = self.q
        self.mueve = ("lado", c) if c else ("todo", p - self.q.topLeft()) if self.q and self.q.contains(p) else ("lado", p)

    def mouseMoveEvent(self, e):
        if self.img.isNull():
            return
        p = self._en(e.position()); W, H = self.img.width(), self.img.height()
        if not self.mueve:
            self.setCursor(Qt.SizeAllCursor if self.q and self.q.contains(p) and not self._esquina(p) else Qt.CrossCursor); return
        que, o = self.mueve
        if que == "todo":
            s = p - o; self.q = QRectF(min(W - self.q.width(), max(0, s.x())), min(H - self.q.height(), max(0, s.y())), self.q.width(), self.q.height())
        else:
            dx, dy = p.x() - o.x(), p.y() - o.y(); n = min(max(abs(dx), abs(dy)), W - o.x() if dx >= 0 else o.x(), H - o.y() if dy >= 0 else o.y()); self.q = QRectF(o.x() if dx >= 0 else o.x() - n, o.y() if dy >= 0 else o.y() - n, n, n)
        self.update()

    def mouseReleaseEvent(self, e):
        if self.mueve:
            self.mueve = None
            if self.q and self.q.width() < max(self.img.width(), self.img.height()) * .03:  # un clic sin arrastrar no recorta
                self.q = self.antes
            self.update(); self.cambia.emit()

    def paintEvent(self, _):
        g = QPainter(self); g.setRenderHints(QPainter.Antialiasing | QPainter.SmoothPixmapTransform)
        if self.img.isNull():
            return
        e, o = self._escala(), self._origen(); todo = QRectF(o.x(), o.y(), self.img.width() * e, self.img.height() * e); g.drawImage(todo, self.img)
        if self.q:
            r = QRectF(o.x() + self.q.x() * e, o.y() + self.q.y() * e, self.q.width() * e, self.q.height() * e); c = QPainterPath(); c.addRect(todo); d = QPainterPath(); d.addEllipse(r); g.fillPath(c.subtracted(d), QColor(0, 0, 0, 120))
            g.setPen(QPen(QColor("white"), 1.5)); g.setBrush(Qt.NoBrush); g.drawRect(r); g.setBrush(QColor("white")); g.setPen(QPen(QColor(0, 0, 0, 160), 1))
            for p in (r.topLeft(), r.topRight(), r.bottomLeft(), r.bottomRight()):
                g.drawEllipse(p, 5, 5)


class Fotos(QDialog):
    """Las fotos y los documentos de una persona. La primera foto es la del árbol. Nada se guarda hasta pulsar «Guardar»."""

    def __init__(self, v, h, nuevas=()):
        super().__init__(v); self.arbol = v.vista.arbol; self.viejo = editar.fotos(self.arbol, h); self.fotos = [dict(x) for x in self.viejo]; self.setWindowTitle(f"Fotos y documentos de {self.arbol.nombre_de(h) or 'esta persona'}"); self.resize(900, 640); self.setAcceptDrops(True)
        c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(12); b = QHBoxLayout(); b.setSpacing(18); c.addLayout(b, 1); i = QVBoxLayout(); i.setSpacing(8); b.addLayout(i); d = QVBoxLayout(); d.setSpacing(8); b.addLayout(d, 1)
        self.lista = QListWidget(); self.lista.setIconSize(QSize(120, 120)); self.lista.setViewMode(QListView.IconMode); self.lista.setMovement(QListView.Static); self.lista.setResizeMode(QListView.Adjust); self.lista.setWordWrap(True); self.lista.setSpacing(6); self.lista.setFixedWidth(184); i.addWidget(self.lista, 1); self.lista.currentRowChanged.connect(self._elige)
        m = self._boton("Añadir fotos o documentos…", self.busca); i.addWidget(m)
        self.foto = Recorte(); self.foto.cambia.connect(self._recorta); d.addWidget(self.foto, 1); self.pie = QLabel(); self.pie.setTextFormat(Qt.PlainText); self.pie.setWordWrap(True); d.addWidget(self.pie)
        self.titulo = QLineEdit(); self.titulo.setPlaceholderText("Título: quién sale, qué documento es, cuándo, dónde…"); self.titulo.textEdited.connect(self._titula); d.addWidget(self.titulo)
        a = QHBoxLayout(); d.addLayout(a); self.arbol_b = self._boton("Poner en el árbol", self.primera); self.entera = self._boton("Foto entera", self.sin_recorte); self.ver = self._boton("Abrir original", lambda: QDesktopServices.openUrl(QUrl.fromLocalFile(self._x()["ruta"]))); self.donde = self._boton("Buscar el fichero…", self.recoloca); self.fuera = self._boton("Quitar", self.quita)
        for x in (self.arbol_b, self.entera, self.ver, self.donde, self.fuera):
            a.addWidget(x)
        a.addStretch(1); p = QHBoxLayout(); q = QLabel("Las fotos y los documentos se quedan donde están: aquí solo se apunta el sitio."); q.setWordWrap(True); p.addWidget(q, 1); no = self._boton("Cancelar", self.reject); si = QPushButton("Guardar"); si.setDefault(True); si.clicked.connect(self.accept); p.addWidget(no); p.addWidget(si); c.addLayout(p)
        self._pinta(0); self.mete(nuevas)

    def _boton(self, t, fn):
        b = QPushButton(t); b.setAutoDefault(False); b.clicked.connect(lambda *_: fn()); return b

    def _x(self):
        k = self.lista.currentRow(); return self.fotos[k] if 0 <= k < len(self.fotos) else None

    def _pinta(self, k):
        self.lista.blockSignals(True); self.lista.clear(); prim = next((i for i, x in enumerate(self.fotos) if x["imagen"]), None)
        for i, x in enumerate(self.fotos):
            q = QListWidgetItem(icono(x["ruta"], 120), "En el árbol" if i == prim else x["titulo"][:24] or " "); q.setToolTip(x["ruta"]); self.lista.addItem(q)
        self.lista.setCurrentRow(min(k, len(self.fotos) - 1)); self.lista.blockSignals(False); self._elige()

    def _elige(self, *_):
        x = self._x(); esta = bool(x) and os.path.exists(x["ruta"]); img = lee(x["ruta"], 1600) if esta and x["imagen"] else QImage()
        if x and img.isNull() and x["imagen"] and not x["rect"]:
            img = miniatura(x["ruta"])
        self.giro = _vuelta(x["ruta"]) if esta and x["imagen"] else 0; self.foto.pon(img, derecho(x["rect"], self.giro) if x else None); self.foto.setEnabled(esta); self.titulo.setText(x["titulo"] if x else ""); self.titulo.setEnabled(bool(x)); prim = next((y for y in self.fotos if y["imagen"]), None)
        self.arbol_b.setEnabled(bool(x) and x["imagen"] and x is not prim); self.ver.setEnabled(esta); self.fuera.setEnabled(bool(x)); self.donde.setVisible(bool(x) and not esta); self._pie()

    def _pie(self):
        x = self._x(); self.entera.setEnabled(bool(x and x["rect"]))
        self.pie.setText("Todavía no hay fotos ni documentos. Pulsa «Añadir fotos o documentos…» o suéltalos aquí." if not x else f"No se encuentra el fichero: {x['ruta']}" if not os.path.exists(x["ruta"]) else "Es un documento, no una foto. Pulsa «Abrir original» para verlo." if not x["imagen"] else "No se ha podido leer esta imagen." if self.foto.img.isNull() else "Arrastra el círculo para ajustarlo a la cara." if x["rect"] else "Arrastra sobre la cara para recortarla.")

    def _recorta(self):
        if self._x():
            self._x()["rect"] = torcido(self.foto.rect_(), self.giro); self._pie()

    def _titula(self, t):
        if self._x():
            self._x()["titulo"] = t

    def sin_recorte(self):
        self._x()["rect"] = None; self._elige()

    def primera(self):
        self.fotos.insert(0, self.fotos.pop(self.lista.currentRow())); self._pinta(0)

    def quita(self):
        k = self.lista.currentRow(); self.fotos.pop(k); self._pinta(max(0, k - (k >= len(self.fotos))))

    def busca(self):
        self.mete(QFileDialog.getOpenFileNames(self, "Añadir fotos o documentos", "", f"Todo (*);;Fotos ({' '.join('*.' + x for x in EXT)});;Documentos (*.pdf *.doc *.docx *.odt *.rtf *.txt)")[0])

    def mete(self, rutas):
        """Añade fotos y documentos al final; lo que ya estaba no se repite."""
        ya = {x["ruta"] for x in self.fotos}; n = len(self.fotos)
        for r in rutas:
            r = os.path.abspath(r)
            if (es_foto(r) or es_documento(r)) and r not in ya:
                ya.add(r); self.fotos.append(dict(i=None, id=None, ruta=r, titulo="", rect=None, imagen=es_foto(r)))
        if len(self.fotos) > n:
            self._pinta(n)

    def recoloca(self):
        r, _ = QFileDialog.getOpenFileName(self, "¿Dónde está ahora este fichero?", "", "Todo (*)")
        if r:
            self.cambia_sitio(r)

    def cambia_sitio(self, r):
        self._x()["ruta"] = r; self._pinta(self.lista.currentRow())

    def dragEnterEvent(self, e):
        if any(es_foto(u.toLocalFile()) or es_documento(u.toLocalFile()) for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        e.acceptProposedAction(); self.mete([u.toLocalFile() for u in e.mimeData().urls()])

    def nuevo(self):
        return [dict(x, titulo=x["titulo"] if x["i"] is not None and x["titulo"] == next(y["titulo"] for y in self.viejo if y["i"] == x["i"]) else x["titulo"].strip()) for x in self.fotos]

    def reject(self):
        if self.nuevo() != self.viejo and not os.environ.get("GENEA_FOTO"):
            if QMessageBox.question(self, "Fotos", "Hay cambios sin guardar. ¿Los descartas?") != QMessageBox.Yes:
                return
        super().reject()
