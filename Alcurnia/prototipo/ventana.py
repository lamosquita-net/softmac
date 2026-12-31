"""Alcurnia: la ventana principal, el árbol, la ficha y la edición de una persona."""
import html
import math
import os
import platform
import re
import sys

from PySide6.QtCore import QLibraryInfo, QPointF, QRectF, QEvent, QObject, QSettings, QSize, QStandardPaths, Qt, QTimer, QTranslator, QUrl, Signal, qVersion
from PySide6.QtGui import QAction, QColor, QDesktopServices, QFont, QFontMetricsF, QIcon, QImage, QKeySequence, QPainter, QPainterPath, QPalette, QPen, QPixmap
from PySide6.QtWidgets import (QApplication, QButtonGroup, QCheckBox, QComboBox, QCompleter, QDialog, QDockWidget, QFormLayout, QFileDialog, QFrame, QGraphicsItem, QGraphicsPathItem, QGraphicsScene, QGraphicsView,
                               QGridLayout, QHBoxLayout, QLabel, QLineEdit, QListWidget, QListWidgetItem, QMainWindow, QMessageBox, QPlainTextEdit, QPushButton, QRadioButton,
                               QScrollArea, QSizePolicy, QSlider, QSpinBox, QStackedWidget, QToolBar, QVBoxLayout, QWidget)

ARGS = list(sys.argv)  # el núcleo estropea sys.argv si no hay GTK
import puente  # noqa: E402
import editar  # noqa: E402
import exportar  # noqa: E402
import fotos  # noqa: E402
import adn  # noqa: E402
import resultados  # noqa: E402
import genes  # noqa: E402
import fuentes  # noqa: E402
import papel  # noqa: E402
from trazado import MODOS, Colores, Estado, Medidas, abanico, trazar

CLARO = ["#2563a8", "#2f7f4f", "#b5730c", "#9a3f7e"]
OSCURO = ["#6ea8ea", "#6cc08c", "#e3aa4e", "#d987bf"]

FOCO = {False: ("#0b6e84", "#ffffff"), True: ("#5cc2d6", "#08262c")}  # persona elegida: fondo y texto


def oscuro(w):
    return w.palette().color(QPalette.Window).lightness() < 128


def mezcla(a, b, t):
    return QColor(int(a.red() * (1 - t) + b.red() * t), int(a.green() * (1 - t) + b.green() * t), int(a.blue() * (1 - t) + b.blue() * t))


def fechas(p):
    if not p.nace and not p.muere:
        return ""
    return f"{p.nace or '?'} – {p.muere or ''}".rstrip()


def pinta_cara(g, p, centro, d, ramas, pal, noche, mitad=False, puntos=256):
    r = QRectF(centro.x() - d / 2, centro.y() - d / 2, d, d)
    texto, fondo = pal.color(QPalette.WindowText), pal.color(QPalette.Base)
    # Un color por rama; los descendientes llevan media corona gris.
    gris = mezcla(texto, fondo, .55); tonos = [QColor((OSCURO if noche else CLARO)[i]) for i in ramas]
    colores = [(c, (180 if mitad else 360) / len(tonos)) for c in tonos] + ([(gris, 180)] if mitad and tonos else []) or [(gris, 360)]
    solo = colores[0][0] if len(colores) == 1 else gris
    grueso = d * .065
    g.setPen(Qt.NoPen); g.setBrush(pal.color(QPalette.Window)); g.drawEllipse(r); g.setBrush(Qt.NoBrush); desde = 90
    for c, trozo in colores:
        g.setPen(QPen(c, grueso, Qt.SolidLine, Qt.FlatCap))
        g.drawArc(r.adjusted(grueso / 2, grueso / 2, -grueso / 2, -grueso / 2), round(desde * 16), round(trozo * 16)); desde += trozo
    dentro = r.adjusted(grueso * 1.7, grueso * 1.7, -grueso * 1.7, -grueso * 1.7)
    px = fotos.cara(p, puntos)
    if px:
        camino = QPainterPath(); camino.addEllipse(dentro)
        g.save(); g.setClipPath(camino, Qt.IntersectClip); g.drawPixmap(dentro, px, QRectF(px.rect())); g.restore()
    else:
        g.setPen(Qt.NoPen); g.setBrush(mezcla(fondo, solo, .2)); g.drawEllipse(dentro)
        f = QFont(); f.setPixelSize(max(1, int(d * .3))); f.setWeight(QFont.DemiBold); g.setFont(f); g.setPen(mezcla(texto, solo, .3) if len(colores) == 1 else texto)
        g.drawText(dentro, Qt.AlignCenter, "".join(x[0] for x in (p.nombre, p.apellido) if x and x[0].isalpha()).upper() or "?")


class Nodo(QGraphicsItem):
    def __init__(self, vista, h, ramas, mitad):
        super().__init__()
        self.vista, self.h, self.M = vista, h, vista.M
        self.ramas, self.mitad = (ramas, mitad) if vista.colores else ((), False)
        self.encima = False; self.setAcceptHoverEvents(True); self.setCursor(Qt.PointingHandCursor); self.apagado = vista.resalta is not None and vista.resalta not in ramas
        p = vista.arbol.persona(h); self.setToolTip(f"{p.nombre} {p.apellido}".strip())

    def boundingRect(self):
        M = self.M
        return QRectF(-M.ancho / 2 - 2, -M.alto / 2 - 6, M.ancho + 4, M.alto + 10)

    def paint(self, g, opt, w=None):
        v, M = self.vista, self.M
        lod = opt.levelOfDetailFromTransform(g.worldTransform()); pal = v.palette()
        c = QPointF(-M.ancho / 2 + M.cara / 2 + 8, 0) if M.bloques else QPointF(0, M.med)
        if self.apagado:  # fondo opaco, para que las líneas no crucen la cara
            g.setPen(Qt.NoPen); g.setBrush(v.fondo); g.drawEllipse(c, M.cara / 2, M.cara / 2); g.setOpacity(.25)
        if lod < .18:  # muy lejos: solo un punto de color
            g.setPen(Qt.NoPen); g.setBrush(QColor((OSCURO if v.noche else CLARO)[self.ramas[0]]) if len(self.ramas) == 1 or self.ramas and not self.mitad and len(self.ramas) == 2 else pal.color(QPalette.Mid)); g.drawEllipse(c, M.cara / 2, M.cara / 2); return
        p = v.arbol.persona(self.h); elegido = self.h == v.elegida
        fondo, letra = (QColor(x) for x in FOCO[v.noche])
        if M.bloques:
            g.setPen(QPen(fondo if elegido else v.linea, 2.5 if elegido else 1)); g.setBrush(pal.color(QPalette.Base)); g.drawRoundedRect(QRectF(-M.ancho / 2, -M.alto / 2, M.ancho, M.alto), 9, 9)
        elif elegido:
            g.setPen(QPen(fondo, 3)); g.setBrush(Qt.NoBrush); g.drawEllipse(c, M.cara / 2 + 4, M.cara / 2 + 4)
        pinta_cara(g, p, c, M.cara, self.ramas, pal, v.noche, self.mitad, v.puntos)
        if lod < .34:
            return
        if p.muerto:  # marca pequeña, en el borde: no tapa la foto
            q = QPointF(c.x() + M.cara * .4, c.y() + M.cara * .4); g.setPen(QPen(v.linea, 1)); g.setBrush(v.fondo if not M.bloques else pal.color(QPalette.Base)); g.drawEllipse(q, 8.5, 8.5)
            f = QFont(); f.setPixelSize(12); g.setFont(f); g.setPen(v.suave); g.drawText(QRectF(q.x() - 9, q.y() - 9.5, 18, 18), Qt.AlignCenter, "†")
        q = self._mas(); vivo = elegido or self.encima  # «+» para añadir un pariente: discreto hasta que se señala
        if not v.papel:
            self._pinta_mas(g, q, vivo, fondo, letra, pal)
        tx = pal.color(QPalette.WindowText); f, ch = v.fuentes, v.medidas
        if M.bloques:
            x, a = -M.ancho / 2 + M.cara + 18, M.ancho - M.cara - 26; y = -(M.l1 + M.l2 + M.l3) / 2
            lineas = [(p.nombre or "?", 0, M.l1), (p.apellido, 1, M.l2), (fechas(p), 2, M.l3)]; donde = Qt.AlignLeft | Qt.AlignVCenter
        else:
            x, a = -M.ancho / 2 + 4, M.ancho - 8; y = -M.alto / 2 + M.cara + 5; donde = Qt.AlignCenter
            lineas = [(p.nombre or "?", 0, M.l1)] + [(t, 1, M.l2) for t in self._apellidos(p.apellido, a)] + ([(fechas(p), 2, M.l3)] if fechas(p) else [])
            ocupa = min(a, max(ch[i].horizontalAdvance(t) for t, i, _ in lineas)) + 12
            g.setPen(Qt.NoPen); g.setBrush(fondo if elegido else v.fondo); g.drawRoundedRect(QRectF(-ocupa / 2, y - 1, ocupa, sum(l for _, _, l in lineas) + 3), 6, 6)
        for t, i, alto in lineas:
            g.setFont(f[i]); g.setPen(letra if elegido and not M.bloques else (v.suave if i == 2 else tx))
            g.drawText(QRectF(x, y, a, alto), donde, ch[i].elidedText(t, Qt.ElideRight, a)); y += alto

    def _pinta_mas(self, g, q, vivo, fondo, letra, pal):
        v, M = self.vista, self.M; g.setPen(QPen(fondo if vivo else v.linea, 1)); g.setBrush(fondo if vivo else (v.fondo if not M.bloques else pal.color(QPalette.Base))); g.drawEllipse(q, 10, 10)
        g.setPen(QPen(letra if vivo else v.suave, 1.8)); g.drawLine(QPointF(q.x() - 4.5, q.y()), QPointF(q.x() + 4.5, q.y())); g.drawLine(QPointF(q.x(), q.y() - 4.5), QPointF(q.x(), q.y() + 4.5))

    def _apellidos(self, t, a):
        """Una línea; si los dos apellidos no caben, uno en cada línea."""
        m = self.vista.medidas[1]
        if not t or m.horizontalAdvance(t) <= a:
            return [t] if t else []
        cortes = [i for i, c in enumerate(t) if c == " "]
        if not cortes:
            return [t]
        i = min(cortes, key=lambda i: max(m.horizontalAdvance(t[:i]), m.horizontalAdvance(t[i + 1:])))
        return [t[:i], t[i + 1:]]

    def _mas(self):
        M = self.M; return QPointF(-M.ancho / 2 + M.cara * .9 + 8, -M.cara * .4) if M.bloques else QPointF(M.cara * .4, M.med - M.cara * .4)

    def _en_mas(self, p):
        d = p - self._mas(); return d.x() ** 2 + d.y() ** 2 < 15 ** 2

    def hoverEnterEvent(self, e):
        self.encima = True; self.update()

    def hoverMoveEvent(self, e):
        p = self.vista.arbol.persona(self.h); n = f"{p.nombre} {p.apellido}".strip(); self.setToolTip(f"Añadir un pariente de {n}" if self._en_mas(e.pos()) else n)

    def hoverLeaveEvent(self, e):
        self.encima = False; self.update()

    def mousePressEvent(self, e):
        if e.button() == Qt.LeftButton:
            e.accept(); h, v = self.h, self.vista; v.elige(h)
            if self._en_mas(e.pos()):
                QTimer.singleShot(0, lambda: v.anade.emit(h))

    def mouseDoubleClickEvent(self, e):
        h, v = self.h, self.vista
        if not self._en_mas(e.pos()):
            QTimer.singleShot(0, lambda: v.centra(h))


ANTES = (("Padre", "Madre"), ("Abuelo", "Abuela"), ("Bisabuelo", "Bisabuela"), ("Tatarabuelo", "Tatarabuela"))


class Celda(Nodo):
    """Una persona en el abanico, o el hueco de alguien que falta."""

    def __init__(self, vista, h, de, lado, nivel, desde, abre, ramas, mitad):
        self.hueco = h is None; self.de, self.lado, self.nivel, self.abre = de, lado, nivel, abre; super().__init__(vista, h or de, ramas, mitad); self.r0, self.r1 = r0, r1 = vista.M.anillo(nivel); self.medio = desde - abre / 2; self.desde = desde
        self.arco = math.radians(abre) * (r0 + r1) / 2; self.camino = self._trozo(desde, abre); m = math.radians(self.medio); r = (r0 + r1) / 2; self.centro = QPointF(r * math.cos(m), -r * math.sin(m)); self.caja = self.camino.boundingRect().adjusted(-2, -2, 2, 2)
        a, n = vista.arbol, vista.arbol.persona(vista.foco).nombre or "la persona del centro"; self.que = (ANTES[nivel - 1][lado] if nivel < 5 else f"Generación {nivel}") + f" de {n}"
        if self.hueco:
            self.setToolTip(f"Falta {('el padre', 'la madre')[lado]} de {a.nombre_de(de) or 'esta persona'}. Pulsa para añadirl{'oa'[lado]}")

    def _trozo(self, desde, abre):
        f, d = (QRectF(-r, -r, 2 * r, 2 * r) for r in (self.r1, self.r0)); c = QPainterPath(); c.arcMoveTo(f, desde); c.arcTo(f, desde, -abre); c.arcTo(d, desde - abre, abre); c.closeSubpath(); return c

    def boundingRect(self):
        return self.caja

    def shape(self):
        return self.camino

    def _mas(self):
        """El «+», en la esquina de fuera"""
        r = self.r1 - 15; a = math.radians(self.desde) - 17 / r; return QPointF(r * math.cos(a), -r * math.sin(a))

    def _en_mas(self, p):
        return not self.hueco and self.arco > 60 and super()._en_mas(p)

    def paint(self, g, opt, w=None):
        v, M = self.vista, self.M; lod = opt.levelOfDetailFromTransform(g.worldTransform()); pal = v.palette(); base = pal.color(QPalette.Base)
        if self.apagado:
            g.setOpacity(.22)
        if self.hueco:
            g.setPen(QPen(v.linea, min(1.2, self.arco * .05), Qt.DashLine)); g.setBrush(mezcla(v.fondo, v.suave, .1) if self.encima else Qt.NoBrush); g.drawPath(self.camino)
            alto = min(M.fecha, self.arco * .6)
            if alto * lod > 5:
                self._gira(g); f = QFont(v.fuentes[2]); f.setPixelSize(max(1, round(alto))); g.setFont(f); g.setPen(v.suave); g.drawText(QRectF(-100, -20, 200, 40), Qt.AlignCenter, ("" if v.papel else "+ ") + ("padre", "madre")[self.lado])
            return
        elegido = self.h == v.elegida; tonos = [QColor((OSCURO if v.noche else CLARO)[i]) for i in self.ramas] or [v.suave]; fuerza = (.14 if self.mitad else .24) + (.1 if self.encima else 0)
        raya = QPen(v.fondo, min(2, self.arco * .05)); trozo = self.abre / len(tonos); b = min(4, self.arco * .2); borde = QRectF(-self.r1 + 1 + b / 2, -self.r1 + 1 + b / 2, 2 * self.r1 - 2 - b, 2 * self.r1 - 2 - b)  # en lo muy fino, rayas finas
        if len(tonos) > 1:  # quien reúne varias ramas lleva un trozo de cada color
            g.setPen(Qt.NoPen)
            for i, c in enumerate(tonos):
                g.setBrush(mezcla(base, c, fuerza)); g.drawPath(self._trozo(self.desde - i * trozo, trozo))
        g.setPen(raya); g.setBrush(mezcla(base, tonos[0], fuerza) if len(tonos) == 1 else Qt.NoBrush); g.drawPath(self.camino); g.setBrush(Qt.NoBrush)
        if self.arco * lod > 1.5:
            for i, c in enumerate(tonos):
                g.setPen(QPen(c, b, Qt.SolidLine, Qt.FlatCap)); g.drawArc(borde, round((self.desde - i * trozo) * 16), -round(trozo * 16))
        if elegido:
            g.save(); g.setClipPath(self.camino, Qt.IntersectClip); g.setPen(QPen(QColor(FOCO[v.noche][0]), 8)); g.drawPath(self.camino); g.restore()
        if lod < .1 or v.ligero and self.nivel > 4:
            return
        g.save(); self._letras(g, lod, v.arbol.persona(self.h)); g.restore()
        if (self.encima or elegido) and self.arco > 60 and lod > .34:
            q = self._mas(); fondo, letra = (QColor(x) for x in FOCO[v.noche]); g.setPen(Qt.NoPen); g.setBrush(fondo); g.drawEllipse(q, 10, 10); g.setPen(QPen(letra, 1.8)); g.drawLine(QPointF(q.x() - 4.5, q.y()), QPointF(q.x() + 4.5, q.y())); g.drawLine(QPointF(q.x(), q.y() - 4.5), QPointF(q.x(), q.y() + 4.5))

    def letra(self):
        """Tamaño de la letra más pequeña que lleva"""
        M = self.M; return M.fecha if self.nivel < 4 else min(M.fecha, math.radians(self.abre) * (self.r0 + 10) * .74)

    def _gira(self, g):
        """Pone el dibujo en el centro de la celda, con la letra derecha: a lo ancho en los anillos de dentro y hacia fuera en los demás."""
        g.translate(self.centro); g.rotate(90 - self.medio if self.nivel < 4 else -self.medio if self.medio <= 90 else 180 - self.medio)

    def _letras(self, g, lod, p):
        v, M = self.vista, self.M; pal = v.palette(); tx = pal.color(QPalette.WindowText); fe = ("† " if p.muerto else "") + fechas(p); m = math.radians(self.medio); todo = f"{p.nombre} {p.apellido}".strip() or "?"; f = v.fuentes
        if self.nivel < 4:
            r = self.r1 - 34; pinta_cara(g, p, QPointF(r * math.cos(m), -r * math.sin(m)), 46, self.ramas, pal, v.noche, self.mitad, v.puntos); self._gira(g); a = math.radians(self.abre) * (self.r0 + 22) - 10; x = -a / 2; ap = self._apellidos(p.apellido, a); y = -(self.r1 - self.r0) / 2 + 60 + (0 if len(ap) > 1 else M.l2 / 2); donde = Qt.AlignCenter
            lineas = [(p.nombre or "?", 0, M.l1)] + [(t, 1, M.l2) for t in ap] + [(fe, 2, M.l3)]
        else:
            alto = math.radians(self.abre) * (self.r0 + 10); d = min(42, alto * .62); cara = d > 24; largo = self.r1 - self.r0 - 16; a = largo - (d + 8 if cara else 0); izq = self.medio > 90
            if cara:
                r = self.r0 + 8 + d / 2; pinta_cara(g, p, QPointF(r * math.cos(m), -r * math.sin(m)), d, self.ramas, pal, v.noche, self.mitad, v.puntos)
            self._gira(g); x = -largo / 2 + (0 if izq or not cara else d + 8); donde = (Qt.AlignRight if izq else Qt.AlignLeft) | Qt.AlignVCenter
            if alto >= M.l1 + M.l2 + M.l3:
                lineas = [(p.nombre or "?", 0, M.l1), (p.apellido, 1, M.l2), (fe, 2, M.l3)]
            elif alto >= M.l1 + M.l3:
                lineas = [(todo, 0, M.l1), (fe, 2, M.l3)]
            else:  # muy estrecha: una línea, con la letra que quepa
                n = min(M.apellido, alto * .74); q = QFont(f[1]); q.setPixelSize(max(1, round(n)))
                if n * lod < 4.5:
                    return
                if n < 8:  # por debajo de eso Mac redondea mal: se dibuja grande y se encoge
                    k = n / 16; q.setPixelSize(16); g.scale(k, k); x, a, alto = x / k, a / k, alto / k
                g.setFont(q); g.setPen(tx); g.drawText(QRectF(x, -2 * alto, a, 4 * alto), donde, QFontMetricsF(q).elidedText(todo, Qt.ElideRight, a)); return
            y = -sum(z for _, _, z in lineas) / 2
        if M.apellido * lod < 4.5:
            return
        for t, i, alto in lineas:
            g.setFont(f[i]); g.setPen(v.suave if i == 2 else tx); g.drawText(QRectF(x, y, a, alto), donde, v.medidas[i].elidedText(t, Qt.ElideRight, a)); y += alto

    def hoverMoveEvent(self, e):
        if not self.hueco:
            p = self.vista.arbol.persona(self.h); n = f"{p.nombre} {p.apellido}".strip() or "Sin nombre"; self.setToolTip(f"Añadir un pariente de {n}" if self._en_mas(e.pos()) else "\n".join(x for x in (n, fechas(p), self.que) if x))

    def mousePressEvent(self, e):
        if not self.hueco:
            super().mousePressEvent(e)
        elif e.button() == Qt.LeftButton:
            e.accept(); v, de, rel = self.vista, self.de, ("padre", "madre")[self.lado]; QTimer.singleShot(0, lambda: v.falta.emit(de, rel))

    def mouseDoubleClickEvent(self, e):
        if not self.hueco:
            super().mouseDoubleClickEvent(e)


class Sigue(QGraphicsItem):
    """Flecha en el borde del abanico: esa persona tiene más antepasados."""

    def __init__(self, vista, h, nivel, medio, sitio):
        super().__init__(); self.vista, self.h, self.nivel = vista, h, nivel; r = vista.M.anillo(nivel)[1] + 6 + sitio / 2; m = math.radians(medio); self.setPos(r * math.cos(m), -r * math.sin(m)); self.setRotation(90 - medio); self.setScale(sitio / 20); self.setCursor(Qt.PointingHandCursor); self.setToolTip(f"Mostrar los padres de {vista.arbol.nombre_de(h) or 'esta persona'}"); self.setZValue(3)

    def boundingRect(self):
        return QRectF(-11, -11, 22, 22)

    def paint(self, g, opt, w=None):
        if opt.levelOfDetailFromTransform(g.worldTransform()) < .2:
            return
        v = self.vista; g.setPen(QPen(v.linea, 1)); g.setBrush(v.palette().color(QPalette.Base)); g.drawEllipse(QPointF(0, 0), 10, 10); g.setPen(QPen(v.palette().color(QPalette.WindowText), 1.8, Qt.SolidLine, Qt.RoundCap, Qt.RoundJoin)); g.setBrush(Qt.NoBrush); c = QPainterPath(QPointF(-4, 2)); c.lineTo(0, -2.5); c.lineTo(4, 2); g.drawPath(c)

    def mousePressEvent(self, e):
        if e.button() == Qt.LeftButton:
            e.accept(); v, h, n = self.vista, self.h, self.nivel; QTimer.singleShot(0, lambda: v.cambia_rama("padres", h, n, False))


class Boton(QGraphicsItem):
    """Píldora para mostrar u ocultar una rama."""

    def __init__(self, vista, que, h, nivel, texto, abierta, lado):
        super().__init__()
        self.vista, self.que, self.h, self.nivel, self.abierta = vista, que, h, nivel, abierta
        texto, _, ayuda = texto.partition("|"); self.texto = "–" if abierta else "+ " + texto
        alto = max(20, vista.M.fecha * 1.6); a = alto if abierta else vista.medidas[2].horizontalAdvance(self.texto) + 18
        self.r = QRectF({0: -a / 2, 1: 0, -1: -a}[lado], -alto / 2, a, alto); self.setZValue(3); self.setCursor(Qt.PointingHandCursor)
        self.setToolTip(("Ocultar " if abierta else "Mostrar ") + (ayuda or texto))

    def boundingRect(self):
        return self.r.adjusted(-2, -2, 2, 2)

    def paint(self, g, opt, w=None):
        if opt.levelOfDetailFromTransform(g.worldTransform()) < .34:
            return
        v = self.vista; radio = self.r.height() / 2; g.setPen(QPen(v.linea, 1)); g.setBrush(v.palette().color(QPalette.Base)); g.drawRoundedRect(self.r, radio, radio)
        g.setPen(v.palette().color(QPalette.WindowText)); g.setFont(v.fuentes[2]); g.drawText(self.r, Qt.AlignCenter, self.texto)

    def mousePressEvent(self, e):
        if e.button() == Qt.LeftButton:
            e.accept(); v, a = self.vista, (self.que, self.h, self.nivel, self.abierta)
            QTimer.singleShot(0, lambda: v.cambia_rama(*a))


class VistaArbol(QGraphicsView):
    elegida_cambia = Signal(str)
    foco_cambia = Signal()
    anade = Signal(str)
    falta = Signal(str, str)

    def __init__(self):
        super().__init__()
        self.setScene(QGraphicsScene(self)); self.setFrameShape(QFrame.NoFrame)
        self.setRenderHints(QPainter.Antialiasing | QPainter.SmoothPixmapTransform | QPainter.TextAntialiasing)
        self.setDragMode(QGraphicsView.ScrollHandDrag); self.setTransformationAnchor(QGraphicsView.AnchorUnderMouse)
        self.setHorizontalScrollBarPolicy(Qt.ScrollBarAlwaysOff); self.setVerticalScrollBarPolicy(Qt.ScrollBarAlwaysOff)
        self.setAccessibleName("Árbol")
        self.arbol = self.foco = self.elegida = None; self.est = Estado(); self.atras = []; self.visibles = 0
        self.letra, self.colores, self.sitio, self.resalta, self.rueda = 1.0, True, {}, None, True; self.papel = False; self.huecos = True; self.puntos = 256; self.tonos = None; self.ligero = False; self.calma = QTimer(self); self.calma.setSingleShot(True); self.calma.setInterval(140); self.calma.timeout.connect(self._calma)
        self._tema()

    def _tema(self):
        pal = self.palette(); self.noche = oscuro(self)
        self.fondo = pal.color(QPalette.Window); tx = pal.color(QPalette.WindowText)
        self.suave = mezcla(tx, self.fondo, .3); self.linea = mezcla(tx, self.fondo, .62)
        self.setBackgroundBrush(self.fondo); self.fuentes = []
        self.M = Medidas(self.letra, self.est.modo == "bloques")
        for tam, peso in ((self.M.nombre, QFont.DemiBold), (self.M.apellido, QFont.Normal), (self.M.fecha, QFont.Normal)):
            f = QFont(); f.setPixelSize(round(tam)); f.setWeight(peso); self.fuentes.append(f)
        self.medidas = [QFontMetricsF(f) for f in self.fuentes]

    def changeEvent(self, e):
        super().changeEvent(e)
        if e.type() == e.Type.PaletteChange and self.arbol:
            self.rehaz()

    def rehaz(self):
        self._tema()
        if self.arbol:
            self.dibuja(ancla=self.foco); self.foco_cambia.emit()

    def cambiado(self):
        """El árbol ha cambiado por dentro: se vuelve a leer sin mover la vista."""
        vive = self.arbol.db.has_person_handle; self.atras = [h for h in self.atras if vive(h)]  # al deshacer un alta, esa persona ya no está
        perdido = not vive(self.foco); self.foco = self.arbol.principal() if perdido else self.foco; self.elegida = self.elegida if vive(self.elegida) else self.foco
        self.tonos = Colores(self.arbol, self.arbol.principal()); self.rehaz(); self.elegida_cambia.emit(self.elegida)
        if perdido:
            self.ver_todo()

    def abre(self, arbol, foco=None):
        self.arbol, self.atras, self.resalta = arbol, [], None; self.est.tocado.clear()
        self.foco = self.elegida = foco or arbol.principal(); self.tonos = Colores(arbol, arbol.principal())
        self._avisa()

    def _avisa(self):
        self.dibuja(); self.ver_todo(); self.elegida_cambia.emit(self.elegida); self.foco_cambia.emit()

    def dibuja(self, ancla=None):
        """ancla: persona que no debe moverse de su sitio en la pantalla."""
        antes = self.mapFromScene(self.sitio[ancla]) if ancla in self.sitio else None
        s = self.scene(); s.clear(); self.sitio = {}; self.de_rama = {}
        (self._abanico if self.est.modo == "abanico" else self._arbol)(s)
        r = s.itemsBoundingRect(); self.contenido = r; s.setSceneRect(r.adjusted(-3000, -3000, 3000, 3000))
        if antes is not None and ancla in self.sitio:
            d = self.mapFromScene(self.sitio[ancla]) - antes
            self.horizontalScrollBar().setValue(self.horizontalScrollBar().value() + d.x()); self.verticalScrollBar().setValue(self.verticalScrollBar().value() + d.y())

    def _apunta(self, h, sitio, caja):
        """Dónde está cada persona y, si es de una sola rama, qué hay que encuadrar para verla"""
        r, mitad = self.tonos.de(h); self.sitio.setdefault(h, sitio)
        if len(r) == 1 and not mitad:
            self.de_rama[r[0]] = self.de_rama.get(r[0], QRectF()).united(caja)
        return r, mitad

    def _abanico(self, s):
        """La persona en el centro y sus antepasados alrededor, una generación por anillo"""
        k = 1.5; n = Nodo(self, self.foco, *self._apunta(self.foco, QPointF(0, 0), QRectF(-60, -60, 120, 120))); n.setScale(k); n.setPos(0, -self.M.med * k); n.setZValue(4); s.addItem(n); self.visibles = 1
        for h, de, lado, nivel, desde, abre, sigue in abanico(self.arbol, self.foco, self.est):
            if not h and not self.huecos:
                continue
            c = Celda(self, h, de, lado, nivel, desde, abre, *(self.tonos.de(h or de)))
            if h:
                self._apunta(h, c.centro, c.caja); self.visibles += 1
            s.addItem(c)
            if sigue and not self.papel:
                s.addItem(Sigue(self, h, nivel, desde - abre / 2, min(22, math.radians(abre) * c.r1 * .8)))

    def _arbol(self, s):
        b = trazar(self.arbol, self.foco, self.est, self.M); M = self.M
        camino = QPainterPath()
        for l in b.lineas:
            camino.moveTo(*l[0])
            for q in l[1:]:
                camino.lineTo(*q)
        li = QGraphicsPathItem(camino); li.setPen(QPen(self.linea, 1.8)); li.setZValue(-1); s.addItem(li)
        if b.puntos:  # medios hermanos
            camino = QPainterPath()
            for l in b.puntos:
                camino.moveTo(*l[0])
                for q in l[1:]:
                    camino.lineTo(*q)
            li = QGraphicsPathItem(camino); li.setPen(QPen(self.linea, 1.8, Qt.DashLine)); li.setZValue(-1); s.addItem(li)
        for h, x, y, _ in b.nodos:
            n = Nodo(self, h, *self._apunta(h, QPointF(x, y), QRectF(x - M.ancho, y - M.alto, 2 * M.ancho, 2 * M.alto))); n.setPos(x, y); s.addItem(n)
        for q, h, nivel, x, y, t, a, lado in () if self.papel else b.botones:
            n = Boton(self, q, h, nivel, t, a, lado if not a else 0); n.setPos(x, y); s.addItem(n)
        self.visibles = len(b.nodos)

    def busca_rama(self, i):
        """Deja encendida solo la rama de un abuelo y la encuadra. None: todas."""
        self.resalta = i; self.dibuja()
        caja = self.de_rama.get(i)
        if i is not None and not caja:  # no está a la vista: se va primero a la persona principal
            self.centra(self.arbol.principal()); self.resalta = i; self.dibuja(); caja = self.de_rama.get(i); self.foco_cambia.emit()
        if not caja:
            self.ver_todo(); return
        self.fitInView(caja, Qt.KeepAspectRatio)
        k = self.transform().m11(); k2 = min(1.1, max(.5, k))
        if k2 != k:
            self.resetTransform(); self.scale(k2, k2); self.centerOn(caja.center())

    def abuelos(self):
        """Los cuatro abuelos de la persona principal, por rama."""
        r = []
        for p in self.arbol.padres(self.arbol.principal()):
            r += list(self.arbol.padres(p)) if p else [None, None]
        return r

    def elige(self, h):
        self.elegida = h; self.viewport().update(); self.elegida_cambia.emit(h)

    def centra(self, h, recuerda=True):
        if recuerda and self.foco and self.foco != h:
            self.atras.append(self.foco)
        self.foco = self.elegida = h; self.resalta = None; self.est.tocado.clear(); self._avisa()

    def vuelve(self):
        if self.atras:
            self.centra(self.atras.pop(), False)

    def cambia_rama(self, que, h, nivel, abierta):
        if que == "origen":  # padres y hermanos, a la vez
            self.est.tocado["padres", h] = self.est.tocado["hermanos", h] = not abierta
        else:
            self.est.cambia(que, h, nivel)
        self.dibuja(ancla=h)

    def recoge(self):
        self.est.tocado.clear(); self.dibuja(); self.ver_todo()

    def generaciones(self, arriba=None, abajo=None):
        if arriba is not None:
            self.est.arriba = arriba
        if abajo is not None:
            self.est.abajo = abajo
        if self.arbol:
            self.recoge()

    def modo(self, m):
        self.est.modo = m; self._tema()
        if self.arbol:
            self.recoge(); self.foco_cambia.emit()

    def ver_todo(self, entero=False):
        """Encaja el árbol sin que la letra baje de un tamaño cómodo; con entero=True, todo a la fuerza."""
        self.fitInView(self.contenido.adjusted(-30, -30, 30, 30), Qt.KeepAspectRatio)
        k = self.transform().m11(); minimo = .03 if entero or self.est.modo == "abanico" else .8
        if k > 1.1 or k < minimo:
            self.resetTransform(); k2 = 1.1 if k > 1.1 else minimo; self.scale(k2, k2)
            self.centerOn(self.contenido.center() if k > 1.1 else self.sitio[self.foco])

    def zum(self, f):
        if .03 < self.transform().m11() * f < (9 if self.est.modo == "abanico" else 3):  # en el abanico, lo de fuera es pequeño
            if self.est.modo == "abanico" and self.visibles > 60:  # la letra girada cuesta: mientras se mueve el zoom, dibujo ligero
                self.ligero = True; self.setRenderHint(QPainter.Antialiasing, False); self.calma.start()
            self.scale(f, f)

    def _calma(self):
        self.ligero = False; self.setRenderHint(QPainter.Antialiasing, True); self.viewport().update()

    def wheelEvent(self, e):
        """La rueda acerca y aleja; con Cmd hace lo contrario (mover). Se cambia en Preferencias."""
        if self.rueda == bool(e.modifiers() & Qt.ControlModifier):
            super().wheelEvent(e); return
        e.accept()
        if e.phase() != Qt.ScrollMomentum:  # sin inercia: el zoom para cuando paras el dedo
            d = e.pixelDelta().y() * 2 if not e.pixelDelta().isNull() else e.angleDelta().y()
            self.zum(1.0015 ** max(-160, min(160, d)))

    def event(self, e):
        if e.type() == e.Type.NativeGesture and e.gestureType() == Qt.ZoomNativeGesture:
            self.zum(1 + e.value()); return True
        return super().event(e)


class Cara(QWidget):
    toca = Signal()

    def __init__(self, p, tono):
        super().__init__(); self.setCursor(Qt.PointingHandCursor); self.setToolTip("Fotos"); self.setAccessibleName("Fotos"); self.p, self.tono = p, tono; self.setFixedSize(84, 84)

    def mouseReleaseEvent(self, e):
        if self.rect().contains(e.position().toPoint()):
            self.toca.emit()

    def paintEvent(self, _):
        g = QPainter(self); g.setRenderHints(QPainter.Antialiasing | QPainter.SmoothPixmapTransform)
        pinta_cara(g, self.p, QPointF(42, 42), 82, self.tono[0], self.palette(), oscuro(self), self.tono[1])


FIABLE = ("Muy baja", "Baja", "Normal", "Alta", "Muy alta")
DIRECCION = re.compile(r"https?://[^\s<>\"«»]+[^\s<>\"«».,;:)\]]")


def enlace(texto, fn):
    """Un botón que parece un enlace, para lo que se usa menos"""
    b = QPushButton(texto); b.setProperty("enlace", True); b.setAutoDefault(False); b.setCursor(Qt.PointingHandCursor); b.clicked.connect(lambda *_: fn()); return b


class Panel(QScrollArea):
    pide = Signal(str)
    principal = Signal(str)
    edita = Signal(str)
    anade = Signal(str)
    quita = Signal(str)
    fotos = Signal(str)
    adn = Signal(str)
    ve_adn = Signal(str)

    def __init__(self):
        super().__init__(); self.setWidgetResizable(True); self.setFrameShape(QFrame.NoFrame); self.setHorizontalScrollBarPolicy(Qt.ScrollBarAlwaysOff)

    def muestra(self, arbol, h, tono):
        p = arbol.persona(h); w = QWidget(); v = QVBoxLayout(w); v.setContentsMargins(18, 18, 18, 18); v.setSpacing(12)
        k = Cara(p, tono); k.toca.connect(lambda: self.fotos.emit(h)); v.addWidget(k, 0, Qt.AlignLeft)
        n = QLabel(f"{p.nombre} {p.apellido}".strip()); f = n.font(); f.setPointSizeF(f.pointSizeF() * 1.4); f.setBold(True); n.setFont(f); n.setWordWrap(True); v.addWidget(n)
        if fechas(p):
            v.addWidget(self._gris(("† " if p.muerto else "") + fechas(p)))
        b = QPushButton("Editar…"); b.clicked.connect(lambda: self.edita.emit(h)); v.addWidget(b, 0, Qt.AlignLeft)
        b = QPushButton("Añadir pariente…"); b.clicked.connect(lambda: self.anade.emit(h)); v.addWidget(b, 0, Qt.AlignLeft)
        j = QHBoxLayout(); b = QPushButton("Fotos y documentos…"); b.clicked.connect(lambda: self.fotos.emit(h)); j.addWidget(b); b = QPushButton("ADN…"); b.clicked.connect(lambda: self.adn.emit(h)); j.addWidget(b); j.addStretch(1); v.addLayout(j)
        b = QPushButton("Centrar el árbol aquí"); b.clicked.connect(lambda: self.pide.emit(h)); v.addWidget(b, 0, Qt.AlignLeft)
        if h == arbol.principal():
            v.addWidget(self._gris("Es la persona principal de este árbol."))
        else:
            b = QPushButton("Hacer persona principal"); b.setToolTip("El árbol se abrirá siempre por esta persona"); b.clicked.connect(lambda: self.principal.emit(h)); v.addWidget(b, 0, Qt.AlignLeft)
        g = QGridLayout(); g.setHorizontalSpacing(12); g.setVerticalSpacing(10); g.setColumnStretch(1, 1)
        for i, (anio, fecha, que, texto, lugar, prueba) in enumerate(arbol.hechos(h)):
            g.addWidget(self._gris("" if anio == 9999 else str(anio)), i, 0, Qt.AlignTop); c = QVBoxLayout(); c.setSpacing(1)
            t = QLabel(que); ft = t.font(); ft.setWeight(QFont.DemiBold); t.setFont(ft); c.addWidget(t)
            for x in (texto, fecha if fecha != str(anio) else "", lugar, "" if prueba["fuentes"] else "Sin fuente"):
                if x:
                    c.addWidget(self._gris(x))
            self._apuntes(c, prueba)
            g.addLayout(c, i, 1)
        v.addLayout(g)
        for t, a in arbol.apuntes_de(h):
            q = QLabel(t); q.setWordWrap(True); f = q.font(); f.setBold(True); q.setFont(f); v.addWidget(q); k = QVBoxLayout(); k.setSpacing(4); v.addLayout(k); self._apuntes(k, a)
        for con, lista in arbol.extras(h):
            t = QLabel("Datos extra" + (f" de la familia con {con}" if con else "")); t.setWordWrap(True); f = t.font(); f.setBold(True); t.setFont(f); v.addWidget(t)
            for k, x, priv in lista:
                v.addWidget(self._gris(f"{k}: {x}" + ("  (privado)" if priv else "")))
        adn.resumen(self, v, arbol, h)
        fs = editar.fotos(arbol, h)
        if len(fs) > 1 or fs and not p.foto:  # con una sola ya se ve arriba
            t = QLabel("Fotos y documentos"); f = t.font(); f.setBold(True); t.setFont(f); v.addWidget(t); g = QGridLayout(); g.setSpacing(6); g.setColumnStretch(3, 1); v.addLayout(g)
            for i, x in enumerate(fs[:12]):
                b = QPushButton(); b.setProperty("enlace", True); b.setIcon(fotos.icono(x["ruta"], 80)); b.setIconSize(QSize(80, 80)); b.setToolTip(html.escape(x["titulo"] or os.path.basename(x["ruta"]))); b.clicked.connect(lambda *_: self.fotos.emit(h)); g.addWidget(b, i // 3, i % 3)
            if len(fs) > 12:
                v.addWidget(self._gris(f"Y {len(fs) - 12} más"))
        b = QPushButton("Quitar o separar…"); b.clicked.connect(lambda: self.quita.emit(h)); v.addSpacing(8); v.addWidget(b, 0, Qt.AlignLeft); v.addStretch(1); self.setWidget(w)

    def _gris(self, t):
        q = QLabel(); q.setTextFormat(Qt.PlainText); q.setText(t); q.setWordWrap(True); pal = q.palette(); pal.setColor(QPalette.WindowText, mezcla(pal.color(QPalette.WindowText), pal.color(QPalette.Window), .3)); q.setPalette(pal); q.setTextInteractionFlags(Qt.TextSelectableByMouse); return q


    def _apuntes(self, c, a):
        """Fuentes y notas, debajo de lo que explican"""
        for x in a["fuentes"]:
            t = "Fuente: " + ", ".join(y for y in (x["titulo"] or "sin título", x["pagina"].strip()) if y) + (f". Fiabilidad {FIABLE[x['fiable']].lower()}" if x["fiable"] in (0, 1, 3, 4) else "") + ("  (privada)" if x["privado"] else "")
            self._largo(c, t); x["detalle"] and self._largo(c, x["detalle"])
            for y in x["textos"]:
                self._largo(c, f"«{y.strip()}»")
            x.get("dice") and self._largo(c, f"Dice: «{x['dice'].strip()}»")
            for y in x.get("docs", []):
                if os.path.exists(y["ruta"]):
                    k = enlace("Abrir " + os.path.basename(y["ruta"]), lambda r=y["ruta"]: QDesktopServices.openUrl(QUrl.fromLocalFile(r))); k.setToolTip(html.escape(y["ruta"])); c.addWidget(k, 0, Qt.AlignLeft)
                else:
                    self._largo(c, "No se encuentra el documento: " + y["ruta"])
        for x in a["notas"]:
            self._largo(c, "Nota: " + x["texto"].strip() + ("  (privada)" if x["privado"] else ""))

    def _largo(self, c, t, tope=260):
        """Lo largo, recortado y con «Ver entero»; si hay una dirección web, un enlace para abrirla."""
        q = self._gris(t if len(t) <= tope + 60 else t[:tope].rsplit(" ", 1)[0] + "…"); c.addWidget(q); b = enlace("Ver entero", lambda: (q.setText(t), b.hide())); b.setVisible(len(t) > tope + 60); c.addWidget(b, 0, Qt.AlignLeft)
        for u in list(dict.fromkeys(DIRECCION.findall(t)))[:3]:
            k = enlace("Abrir " + QUrl(u).host(), lambda u=u: QDesktopServices.openUrl(QUrl(u))); k.setToolTip(html.escape(u)); c.addWidget(k, 0, Qt.AlignLeft)


class Leyenda(QWidget):
    """Explica los colores y sirve para encontrar una rama: un botón por abuelo."""

    def __init__(self, vista):
        super().__init__(); self.vista = vista; self.caja = QHBoxLayout(self); self.caja.setContentsMargins(16, 6, 16, 8); self.caja.setSpacing(8); self.botones = {}

    def pon(self):
        while self.caja.count():
            w = self.caja.takeAt(0).widget()
            if w:
                w.hide(); w.deleteLater()
        v = self.vista; a = v.abuelos(); self.botones = {}
        self.setVisible(v.colores and v.est.modo != "descendientes" and v.est.arriba > 1 and any(a))
        self.caja.addWidget(QLabel("Buscar la rama de:"))
        for i, (h, c) in enumerate(zip(a, OSCURO if v.noche else CLARO)):
            if h:
                p = v.arbol.persona(h); px = QPixmap(24, 24); px.setDevicePixelRatio(2); px.fill(Qt.transparent); g = QPainter(px); g.setRenderHint(QPainter.Antialiasing); g.setPen(Qt.NoPen); g.setBrush(QColor(c)); g.drawEllipse(1, 1, 10, 10); g.end()
                b = QPushButton(QIcon(px), f"{p.nombre} {p.apellido}".strip()); b.setCheckable(True); b.setChecked(v.resalta == i); b.setFocusPolicy(Qt.NoFocus); b.setToolTip("Resalta esta rama y te lleva a ella. Otra vez: ver todas")
                b.clicked.connect(lambda *_, i=i, b=b: self.elige(i if b.isChecked() else None)); self.caja.addWidget(b); self.botones[i] = b
        self.caja.addStretch(1)

    def elige(self, i):
        for k, b in self.botones.items():
            b.setChecked(k == i)
        self.vista.busca_rama(i)


class Exportar(QDialog):
    """Qué sale y qué no, antes de escribir nada."""

    def __init__(self, v):
        super().__init__(v); self.setWindowTitle("Exportar"); self.v = v; c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 20); c.setSpacing(10); self.setMinimumWidth(560)
        self.ged = QRadioButton("GEDCOM (.ged): para compartir con otros programas"); self.gra = QRadioButton("Gramps (.gramps): copia completa, sin quitar nada"); self.ged.setChecked(True); c.addWidget(self.ged)
        self.caja = QWidget(); k = QVBoxLayout(self.caja); k.setContentsMargins(24, 0, 0, 6); k.addWidget(QLabel("Incluir también:")); self.que = {}; self.gente = None
        for clave, t in (("vivos", "Datos de personas vivas"), ("adn", "Datos de ADN, solo de quien haya dado permiso"), ("privado", "Lo marcado como privado"), ("fotos", "Fotos: solo dónde están en este Mac, con la ruta completa")):
            q = QCheckBox(t); k.addWidget(q); self.que[clave] = q
            if clave == "adn":
                k.addWidget(self._permisos())
        t = "Sin marcar nada, las personas vivas salen como «Persona viva», sin nombre ni fechas. Los nombres escritos dentro de una nota de otra persona no se detectan."
        p = exportar.perdidas(v.vista.arbol.db)
        if p:
            t += "\n\nUn GEDCOM no conserva: " + "; ".join(p) + "."
        if v.vista.arbol.total() > 10000:
            t += "\n\nEste árbol es muy grande: puede tardar un minuto o más, y la ventana no responderá mientras tanto."
        q = QLabel(t); q.setWordWrap(True); k.addWidget(q); c.addWidget(self.caja); c.addWidget(self.gra); self.ged.toggled.connect(self.caja.setEnabled)
        self.ojo = QLabel("Lleva todo: personas vivas, lo privado y el ADN de todos. Es tu copia de seguridad: no se la des a nadie sin pensarlo."); self.ojo.setWordWrap(True); self.ojo.setContentsMargins(24, 0, 0, 0); self.ojo.hide(); self.gra.toggled.connect(self.ojo.setVisible); c.addWidget(self.ojo)
        b = QHBoxLayout(); b.addStretch(1); no = QPushButton("Cancelar"); no.clicked.connect(self.reject); self.si = QPushButton("Exportar…"); self.si.setDefault(True); self.si.clicked.connect(self.accept); b.addWidget(no); b.addWidget(self.si); c.addSpacing(8); c.addLayout(b)
        self.que["adn"].toggled.connect(self._con_adn); self.ged.toggled.connect(self._mira)

    def _permisos(self):
        """De quién sale el ADN. Empieza sin nadie marcado y no se recuerda: se pregunta cada vez."""
        self.permiso = QWidget(); k = QVBoxLayout(self.permiso); k.setContentsMargins(24, 0, 0, 6); self.dice = QLabel(); self.dice.setWordWrap(True); k.addWidget(self.dice)
        self.lista = QListWidget(); self.lista.setAccessibleName("Personas que han dado permiso"); self.lista.setMaximumHeight(150); self.lista.itemChanged.connect(self._mira); k.addWidget(self.lista)
        self.otros = QCheckBox("También los parientes que no están en el árbol"); self.otros.setToolTip("Son nombres de otras personas, de las listas de la empresa"); k.addWidget(self.otros)
        self.consta = QCheckBox("Las personas marcadas me han dado su permiso"); self.consta.toggled.connect(self._mira); k.addWidget(self.consta); self.permiso.hide(); return self.permiso

    def _con_adn(self, si):
        if si and self.gente is None:
            a = self.v.vista.arbol; QApplication.setOverrideCursor(Qt.WaitCursor)
            try:
                vive = exportar.viven(a.db); self.gente = sorted((a.nombre_de(h) or "Sin nombre", h, vive(h)) for h in exportar.con_adn(a.db))
            finally:
                QApplication.restoreOverrideCursor()
            self.lista.blockSignals(True)
            for n, h, viva in self.gente:
                i = QListWidgetItem(n + ("  (vive o es privada)" if viva else "")); i.setData(Qt.UserRole, h); i.setFlags(Qt.ItemIsEnabled | Qt.ItemIsSelectable | Qt.ItemIsUserCheckable); i.setCheckState(Qt.Unchecked); self.lista.addItem(i)
            self.lista.blockSignals(False)
            for x in (self.lista, self.otros, self.consta):
                x.setVisible(bool(self.gente))
            self.dice.setText("Marca a quien te haya dado permiso. Lo que comparten dos personas solo sale si están marcadas las dos. De quien vive, hay que marcar además «Datos de personas vivas»; de quien es privado, «Lo marcado como privado»." if self.gente else "En este árbol no hay datos de ADN.")
        self.permiso.setVisible(si); self._mira(); self.adjustSize()

    def marcadas(self):
        return {i.data(Qt.UserRole) for i in map(self.lista.item, range(self.lista.count())) if i.checkState() == Qt.Checked}

    def _mira(self, *_):
        falta = self.ged.isChecked() and self.que["adn"].isChecked() and bool(self.gente) and not (self.marcadas() and self.consta.isChecked())
        self.si.setEnabled(not falta); self.si.setToolTip("Falta marcar quién ha dado permiso, y que te consta" if falta else "")

    def opciones(self):
        r = {k: q.isChecked() for k, q in self.que.items()}
        if r["adn"]:
            r["adn"] = self.marcadas() if self.consta.isChecked() else set(); r["listas"] = self.otros.isChecked()
        return r


class Privacidad(QDialog):
    TEXTO = (("Tus datos se quedan en este Mac", "Alcurnia no tiene cuentas, ni publicidad, ni estadísticas de uso. No envía nada a nadie: ni el árbol, ni las fotos, ni el ADN."),
             ("No se conecta a internet", "El programa lleva cerrada la conexión. Si pulsas un enlace que hayas apuntado en una fuente, se abre en tu navegador."),
             ("El ADN solo sale si tú quieres", "Al exportar a GEDCOM, el ADN está apagado. Si lo enciendes, marcas de quién sale y confirmas que te ha dado permiso. No se recuerda: se pregunta siempre."),
             ("Las personas vivas, tampoco", "En un GEDCOM salen como «Persona viva», sin nombre ni fechas, si no pides lo contrario."),
             ("Lo que depende de ti", "La copia .gramps lo lleva todo, sin filtros. Los ficheros no van cifrados: quien use tu Mac con tu usuario puede leerlos. Si haces copias de seguridad en otro disco o en la nube, tus datos también estarán allí."))

    def __init__(self, v):
        super().__init__(v); self.setWindowTitle("Privacidad"); c = QVBoxLayout(self); c.setContentsMargins(24, 20, 24, 20); c.setSpacing(4); self.setFixedWidth(540)
        for t, x in self.TEXTO:
            q = QLabel(t); f = q.font(); f.setBold(True); q.setFont(f); c.addWidget(q); q = QLabel(x); q.setWordWrap(True); c.addWidget(q); c.addSpacing(10)
        b = QHBoxLayout(); a = QPushButton("Enseñar mis datos en el Finder"); a.setAutoDefault(False); a.clicked.connect(lambda: QDesktopServices.openUrl(QUrl.fromLocalFile(puente.DATOS))); b.addWidget(a); b.addStretch(1); s = QPushButton("Cerrar"); s.setDefault(True); s.clicked.connect(self.accept); b.addWidget(s); c.addLayout(b)


class Preferencias(QDialog):
    def __init__(self, v):
        super().__init__(v); self.setWindowTitle("Preferencias"); f = QFormLayout(self); f.setContentsMargins(24, 20, 24, 20); f.setVerticalSpacing(14)
        for titulo, clave in (("Letra del árbol:", "letra_arbol"), ("Letra de la ventana:", "letra_ventana")):
            fila = QHBoxLayout(); s = QSlider(Qt.Horizontal); s.setRange(80, 180); s.setSingleStep(5); s.setPageStep(10); s.setFixedWidth(240); s.setValue(v.pref(clave)); n = QLabel(f"{s.value()} %"); n.setMinimumWidth(60)
            s.valueChanged.connect(lambda x, n=n, c=clave: (n.setText(f"{x} %"), v.pon_pref(c, x))); s.setAccessibleName(titulo); fila.addWidget(s); fila.addWidget(n); f.addRow(titulo, fila)
        c = QCheckBox("Un color por cada abuelo"); c.setChecked(bool(v.pref("colores"))); c.toggled.connect(lambda x: v.pon_pref("colores", int(x))); f.addRow("Colores:", c)
        c = QCheckBox("Acerca y aleja (con Cmd, mueve el árbol)"); c.setChecked(bool(v.pref("rueda"))); c.toggled.connect(lambda x: v.pon_pref("rueda", int(x))); f.addRow("Rueda del ratón:", c)
        c = QComboBox(); c.addItems(["En la pantalla «ADN»", "En una ventana aparte"]); c.setCurrentIndex(v.pref("adn_forma")); c.currentIndexChanged.connect(lambda x: v.pon_pref("adn_forma", x)); c.setAccessibleName("Resultados de ADN"); f.addRow("Resultados de ADN:", c)
        b = QPushButton("Cerrar"); b.setDefault(True); b.clicked.connect(self.accept); f.addRow("", b)


# Con letra grande macOS dibuja los botones cuadrados: se dibujan aquí, redondeados y con los colores del sistema.
ESTILO = """QMainWindow::separator { width: 1px; }
QPushButton { border: 1px solid palette(mid); border-radius: 6px; padding: 4px 12px; background: palette(base); color: palette(window-text); }
QPushButton:hover { border-color: palette(window-text); }
QPushButton:checked { border: 2px solid palette(window-text); padding: 3px 11px; }
QPushButton:default { font-weight: 600; }
QPushButton:pressed { background: palette(mid); }
QPushButton:disabled { color: rgba(128, 128, 128, 170); border-color: rgba(128, 128, 128, 70); background: transparent; }
QPushButton[enlace="true"] { border: none; padding: 2px 0px; background: transparent; color: palette(link); }
QPushButton[enlace="true"]:hover, QPushButton[enlace="true"]:focus { border: none; padding: 2px 0px; text-decoration: underline; }
QPushButton:focus { border: 2px solid palette(highlight); padding: 3px 11px; }"""


class Hoja(QPlainTextEdit):
    """Un texto que crece con lo que se escribe, hasta un tope"""

    def __init__(self, t):
        super().__init__(); self.setPlainText(t); self.setTabChangesFocus(True); self.setPlaceholderText("Nota"); self.document().documentLayout().documentSizeChanged.connect(self._alto); self._alto()

    def _alto(self, *_):
        f = self.fontMetrics().lineSpacing(); self.setFixedHeight(int(min(14, max(2, self.document().size().height())) * f + 14))


class Apuntes(QWidget):
    """Las fuentes y las notas de un dato, con «Añadir» siempre a mano. Si hay muchas, se enseñan al pedirlas."""

    def __init__(self, ed, a):
        super().__init__(); self.ed, self.a = ed, {k: a.get(k, []) for k in ("fuentes", "notas")}; self.filas = {"fuentes": [], "notas": []}; self.abierto = False
        v = QVBoxLayout(self); v.setContentsMargins(0, 0, 0, 0); v.setSpacing(4); self.caja = QVBoxLayout(); self.caja.setSpacing(8); v.addLayout(self.caja); b = QHBoxLayout(); b.setSpacing(18); v.addLayout(b)
        n = len(self.a["fuentes"]) + len(self.a["notas"]); self.ver = enlace(f"Ver las {n} notas y fuentes", self.abre); b.addWidget(self.ver); b.addWidget(enlace("+ Fuente", lambda: self.pon("fuentes"))); b.addWidget(enlace("+ Nota", lambda: self.pon("notas"))); b.addStretch(1)
        self.ver.setVisible(n > 3) if n > 3 else self.abre()

    def abre(self):
        if not self.abierto:
            self.abierto = True; self.ver.hide()
            for k in self.filas:
                for x in self.a[k]:
                    self._fila(k, x)

    def pon(self, k):
        self.abre(); f = self._fila(k, dict(id=None, texto="", privado=False, veces=0) if k == "notas" else dict(id=None, titulo="", pagina="", fiable=2, privado=False, detalle="", dice="", docs=[], textos=[], veces=0)); (f["texto"] if k == "notas" else f["titulo"]).setFocus(); return f

    def _fila(self, k, x):
        w = QWidget(); g = QGridLayout(w); g.setContentsMargins(0, 0, 0, 0); g.setVerticalSpacing(4); g.setColumnStretch(0, 3); g.setColumnStretch(1, 2); fila = dict(x=x, w=w); pie = QLabel(); pie.setTextFormat(Qt.PlainText); pie.setWordWrap(True); b = QPushButton("Quitar"); b.setAutoDefault(False); b.clicked.connect(lambda *_: self.ed._quita(self.filas[k], fila)); pv = QCheckBox("Privada"); pv.setToolTip("No sale al exportar a GEDCOM, salvo que lo marques"); pv.setChecked(x["privado"]); fila["privado"] = pv
        aqui = f"También está en {x['veces']} sitio{'s' * (x['veces'] > 1)} más: lo que cambies aquí no cambia allí." if x["veces"] > 0 else ""
        if k == "notas":
            t = fila["texto"] = Hoja(x["texto"]); t.setAccessibleName("Nota"); fila["era"] = t.toPlainText(); g.addWidget(t, 0, 0, 2, 2); g.addWidget(pv, 0, 2, Qt.AlignTop); g.addWidget(b, 1, 2, Qt.AlignTop); pie.setText(aqui)
        else:
            t, p, q = QLineEdit(x["titulo"]), QLineEdit(x["pagina"]), QComboBox(); t.setPlaceholderText("Fuente: Registro Civil, padrón, libro…"); p.setPlaceholderText("Página, folio, acta o enlace"); t.setCompleter(self.ed.titulos); q.addItems([f"Fiabilidad {y.lower()}" for y in FIABLE]); q.setCurrentIndex(x["fiable"] if 0 <= x["fiable"] < 5 else 2); fila.update(titulo=t, pagina=p, fiable=q, era=(t.text(), p.text(), q.currentIndex())); a = self.ed.arbol

            def mira(s):
                ya = a.fuentes().get(puente.llano(" ".join(s.split()))); mia = s == fila["era"][0]
                d = a.detalle_fuente(ya) if ya else ""; d = x["detalle"] if mia else "" if not ya else f"Ya está en el árbol: {d}" if d else "Ya está en el árbol."; pie.setText("\n".join(y for y in (d, aqui) if y)); pie.setVisible(bool(pie.text()))
            g.addWidget(t, 0, 0, 1, 2); g.addWidget(b, 0, 2); g.addWidget(p, 1, 0); g.addWidget(q, 1, 1); g.addWidget(pv, 1, 2); t.textChanged.connect(mira); mira(t.text())
            dc = fila["dice"] = Hoja(x.get("dice", "")); dc.setPlaceholderText("Lo que dice el documento, copiado tal cual (si quieres)"); dc.setAccessibleName("Lo que dice el documento"); fila["era_dice"] = dc.toPlainText(); g.addWidget(dc, 2, 0, 1, 2)
            fila["docs"] = [dict(y) for y in x.get("docs", [])]; caja = QHBoxLayout(); caja.setSpacing(10); g.addLayout(caja, 3, 0, 1, 3)

            def pinta():
                while caja.count():
                    i = caja.takeAt(0); i.widget() and i.widget().deleteLater()
                for y in fila["docs"]:
                    n = QLabel(); n.setTextFormat(Qt.PlainText); n.setText(os.path.basename(y["ruta"])); n.setToolTip(html.escape(y["ruta"])); caja.addWidget(n)
                    e = enlace("Quitar", lambda y=y: (fila["docs"].remove(y), pinta())); e.setToolTip("Lo quita de esta fuente. El fichero no se borra."); caja.addWidget(e)
                caja.addWidget(enlace("+ Documento", busca)); caja.addStretch(1)

            def adjunta(rutas):
                ya = {y["ruta"] for y in fila["docs"]}
                for r in map(os.path.abspath, rutas):
                    if os.path.isfile(r) and r not in ya:
                        ya.add(r); fila["docs"].append(dict(id=None, ruta=r, titulo=""))
                pinta()

            def busca():
                adjunta(QFileDialog.getOpenFileNames(self, "Documento de esta fuente: la partida escaneada, un PDF…", "", "Todo (*)")[0])
            fila["adjunta"] = adjunta; pinta()
        g.addWidget(pie, 4, 0, 1, 3); pie.setVisible(bool(pie.text())); self.filas[k].append(fila); self.caja.insertWidget(self.caja.count() if k == "notas" else len(self.filas["fuentes"]) - 1, w); return fila

    def valor(self):
        """Lo que no se ha tocado sale tal cual estaba, aunque la ventana lo enseñe algo distinto."""
        if not self.abierto:
            return self.a
        ns, fs = [], []
        for f in self.filas["notas"]:
            t = f["texto"].toPlainText()
            if t.strip():  # una nota vaciada es una nota quitada
                ns.append(dict(f["x"], texto=f["x"]["texto"] if t == f["era"] else t.rstrip(), privado=f["privado"].isChecked()))
        for f in self.filas["fuentes"]:
            t, p, q = f["titulo"].text(), f["pagina"].text(), f["fiable"].currentIndex(); x, era = f["x"], f["era"]
            d = f["dice"].toPlainText()
            if x["id"] or t.strip() or p.strip() or d.strip() or f["docs"]:
                fs.append(dict(x, dice=x.get("dice", "") if d == f["era_dice"] else d.strip(), docs=f["docs"], titulo=x["titulo"] if t == era[0] or not t.strip() else " ".join(t.split()), pagina=x["pagina"] if p == era[1] else p.strip(), fiable=x["fiable"] if q == era[2] else q, privado=f["privado"].isChecked()))
        return dict(notas=ns, fuentes=fs)


class Editar(QDialog):
    """Todo lo de una persona en una hoja. Nada se guarda hasta pulsar «Guardar»."""

    def __init__(self, v, h, alta=False):
        super().__init__(v); a = self.arbol = v.vista.arbol; self.viejo = d = editar.vacia() if alta else editar.datos(a, h); self.h = "" if alta else h; self.setWindowTitle(f"{'Añadir pariente de' if alta else 'Editar a'} {a.nombre_de(h)}"); self.resize(760, 780)
        a.lugares(); self.sitios = QCompleter(a.nombres_lugar, self); self.sitios.setCaseSensitivity(Qt.CaseInsensitive); self.sitios.setFilterMode(Qt.MatchContains); a.fuentes(); self.titulos = QCompleter(a.nombres_fuente, self); self.titulos.setCaseSensitivity(Qt.CaseInsensitive); self.titulos.setFilterMode(Qt.MatchContains); self.apuntes = {}; self.tipos_h, self.tipos_d = editar.tipos_de_hecho(a), editar.tipos_de_dato(a)
        fuera = QVBoxLayout(self); fuera.setContentsMargins(0, 0, 0, 0); z = QScrollArea(); z.setWidgetResizable(True); z.setFrameShape(QFrame.NoFrame); w = QWidget(); c = QVBoxLayout(w); c.setContentsMargins(24, 20, 24, 12); c.setSpacing(12); z.setWidget(w); fuera.addWidget(z, 1)
        self.arriba(c); self.cuerpo = QWidget(); dentro = QVBoxLayout(self.cuerpo); dentro.setContentsMargins(0, 0, 0, 0); dentro.setSpacing(12); c.addWidget(self.cuerpo, 1); c = dentro
        f = QFormLayout(); f.setVerticalSpacing(8); f.setFieldGrowthPolicy(QFormLayout.ExpandingFieldsGrow); c.addLayout(f)
        self.nom, self.ap1, self.ap2 = QLineEdit(d["nombre"]), QLineEdit(d["ap1"]), QLineEdit(d["ap2"]); f.addRow("Nombre:", self.nom); f.addRow("Primer apellido:", self.ap1); f.addRow("Segundo apellido:", self.ap2)
        self.sexo = QComboBox()
        for t, k in (("Mujer", 0), ("Hombre", 1), ("Sin indicar", 2), ("Otro", 3)):
            self.sexo.addItem(t, k)
        self.sexo.setCurrentIndex(max(0, self.sexo.findData(d["sexo"]))); f.addRow("Sexo:", self.sexo); f.addRow("", self._apuntes("nombre")); self.hechos, self.extras = [], []
        clases = {x["clase"]: x for x in d["hechos"] if x["clase"]}
        self._titulo(c, "Nacimiento"); self._hecho(c, clases.get("nace") or self._vacio("nace"))
        self.murio = QCheckBox("Ha fallecido"); self.murio.setChecked("muere" in clases); self._titulo(c, "Fallecimiento"); c.addWidget(self.murio); m = self._hecho(c, clases.get("muere") or self._vacio("muere")); m.setVisible(self.murio.isChecked()); self.murio.toggled.connect(m.setVisible)
        self._titulo(c, "Otros hechos"); self.caja_h = QVBoxLayout(); self.caja_h.setSpacing(12); c.addLayout(self.caja_h)
        for x in d["hechos"]:
            if not x["clase"]:
                self._hecho(self.caja_h, x)
        self._mas(c, "Añadir hecho", lambda: self._hecho(self.caja_h, self._vacio("")))
        self._titulo(c, "Notas y fuentes de la persona"); c.addWidget(self._apuntes("persona"))
        for de, t in [(self.h, "Datos extra")] + [(k, f"Datos extra de la familia con {con}") for k, con in d["familias"]]:
            self._titulo(c, t); caja = QVBoxLayout(); caja.setSpacing(6); c.addLayout(caja)
            for x in d["extras"]:
                if x["de"] == de:
                    self._extra(caja, x)
            self._mas(c, "Añadir dato", lambda caja=caja, de=de: self._extra(caja, dict(de=de, i=None, tipo="", valor="", privado=False)))
            if de != self.h:
                self._titulo(c, t.replace("Datos extra", "Notas y fuentes")); c.addWidget(self._apuntes(de))
        c.addStretch(1)
        b = QHBoxLayout(); b.setContentsMargins(24, 10, 24, 16); b.addStretch(1); no = QPushButton("Cancelar"); no.setAutoDefault(False); no.clicked.connect(self.reject); self.si = si = QPushButton("Añadir" if alta else "Guardar"); si.setDefault(True); si.clicked.connect(self.accept); b.addWidget(no); b.addWidget(si); fuera.addLayout(b)

    def arriba(self, c):
        """Lo que va antes de la ficha; aquí, nada."""

    def _apuntes(self, clave):
        self.apuntes[clave] = Apuntes(self, self.viejo["apuntes"][clave]); return self.apuntes[clave]

    def _vacio(self, clase):
        return dict(id=None, clase=clase, tipo="", fecha="", lugar="", detalle="", con="", notas=[], fuentes=[])

    def _titulo(self, c, t):
        q = QLabel(t); f = q.font(); f.setBold(True); q.setFont(f); q.setWordWrap(True); c.addSpacing(4); c.addWidget(q)

    def _mas(self, c, t, fn):
        b = QPushButton(t); b.setAutoDefault(False); b.clicked.connect(lambda *_: fn()); c.addWidget(b, 0, Qt.AlignLeft)

    def _tipo(self, lista, t, pista):
        q = QComboBox(); q.setEditable(True); q.addItems(lista); q.setCurrentText(t); q.lineEdit().setPlaceholderText(pista); q.setMinimumWidth(190); return q

    def _hecho(self, donde, x):
        w = QWidget(); g = QGridLayout(w); g.setContentsMargins(0, 0, 0, 0); g.setVerticalSpacing(5); g.setColumnStretch(1, 2); g.setColumnStretch(2, 3); fila = dict(x=x, w=w, tipo=None)
        if not x["clase"]:
            fila["tipo"] = self._tipo(self.tipos_h, x["tipo"], "Qué pasó"); g.addWidget(fila["tipo"], 0, 0, 1, 2)
            if x["con"]:
                g.addWidget(QLabel(f"con {x['con']}"), 0, 2)
            else:
                b = QPushButton("Quitar"); b.setAutoDefault(False); b.clicked.connect(lambda *_: self._quita(self.hechos, fila)); g.addWidget(b, 0, 2, Qt.AlignRight)
        fe, lu, de, ok = QLineEdit(x["fecha"]), QLineEdit(x["lugar"]), QLineEdit(x["detalle"]), QLabel(); fe.setPlaceholderText("21/06/1855, junio 1855, hacia 1850…"); lu.setPlaceholderText("Lugar"); lu.setCompleter(self.sitios); de.setPlaceholderText("Detalle"); fe.setMinimumWidth(270); ok.setWordWrap(True)

        def mira(t):
            bien, como = editar.entiende(t); ok.setText("" if not t.strip() or como == t.strip() and bien else (f"Se entiende: {como}" if bien else "No parece una fecha: se guardará como texto")); ok.setVisible(bool(ok.text()))
        fe.textChanged.connect(mira); mira(x["fecha"])
        g.addWidget(fe, 1, 0, 1, 2); g.addWidget(lu, 1, 2); g.addWidget(ok, 2, 0, 1, 3); g.addWidget(de, 3, 0, 1, 3); fila["apuntes"] = Apuntes(self, x); g.addWidget(fila["apuntes"], 4, 0, 1, 3); fila.update(fecha=fe, lugar=lu, detalle=de); self.hechos.append(fila); donde.addWidget(w); return w

    def _extra(self, donde, x):
        w = QWidget(); g = QHBoxLayout(w); g.setContentsMargins(0, 0, 0, 0); fila = dict(x=x, w=w, tipo=self._tipo(self.tipos_d, x["tipo"], "Dato"), valor=QLineEdit(x["valor"]), privado=QCheckBox("Privado")); fila["valor"].setPlaceholderText("Valor"); fila["privado"].setChecked(x["privado"])
        b = QPushButton("Quitar"); b.setAutoDefault(False); b.clicked.connect(lambda *_: self._quita(self.extras, fila)); g.addWidget(fila["tipo"]); g.addWidget(fila["valor"], 1); g.addWidget(fila["privado"]); g.addWidget(b); self.extras.append(fila); donde.addWidget(w)

    def _quita(self, lista, fila):
        lista.remove(fila); fila["w"].hide(); fila["w"].deleteLater()

    def nuevo(self):
        h = []
        for f in self.hechos:
            x = dict(f["x"], fecha=f["fecha"].text().strip(), lugar=f["lugar"].text().strip(), detalle=f["detalle"].text(), **f["apuntes"].valor())
            if f["tipo"]:
                x["tipo"] = f["tipo"].currentText().strip() or x["tipo"]
            if x["clase"] == "muere" and not self.murio.isChecked():
                continue
            if x["id"] or x["clase"] == "muere" or any(x[k].strip() for k in ("fecha", "lugar", "detalle")) or x["tipo"] or x["notas"] or x["fuentes"]:
                h.append(dict(x, tipo=x["tipo"] or ("" if x["clase"] else "Hecho")))
        e = [dict(f["x"], tipo=f["tipo"].currentText().strip() or f["x"]["tipo"] or "Dato", valor=f["valor"].text(), privado=f["privado"].isChecked()) for f in self.extras if f["x"]["i"] is not None or f["tipo"].currentText().strip() or f["valor"].text().strip()]
        orden = {k: i for i, k in enumerate([self.h] + [k for k, _ in self.viejo["familias"]])}; e.sort(key=lambda x: orden[x["de"]])
        antes = {x["id"]: i for i, x in enumerate(self.viejo["hechos"])}; h.sort(key=lambda x: antes.get(x["id"], 9999))
        return dict(self.viejo, nombre=self.nom.text().strip(), ap1=self.ap1.text().strip(), ap2=self.ap2.text().strip(), sexo=self.sexo.currentData(), hechos=h, extras=e, apuntes={k: a.valor() for k, a in self.apuntes.items()})

    def reject(self):
        if self.nuevo() != self.viejo and not os.environ.get("GENEA_FOTO"):
            if QMessageBox.question(self, "Editar", "Hay cambios sin guardar. ¿Los descartas?") != QMessageBox.Yes:
                return
        super().reject()


class Anadir(Editar):
    """Primero el parentesco, luego la misma ficha de siempre, con los apellidos ya propuestos."""

    def __init__(self, v, h):
        self.de, self.rel, self.puesto = h, None, None; super().__init__(v, h, alta=True)
        self.cuerpo.setEnabled(False); self.si.setEnabled(False); self.nom.setPlaceholderText("Elige antes el parentesco")

    def arriba(self, c):
        n = self.arbol.persona(self.de).nombre or "esta persona"; self._titulo(c, f"¿Qué es de {n}?"); g = QGridLayout(); g.setHorizontalSpacing(22); g.setVerticalSpacing(8); g.setColumnStretch(4, 1); c.addLayout(g); self.grupo = QButtonGroup(self); self.radios = {}
        for (k, t), (f, col) in zip(editar.PARENTESCOS, ((0, 0), (1, 0), (0, 1), (1, 1), (0, 3), (0, 2), (1, 2))):
            r = QRadioButton(t); self.radios[k] = r; self.grupo.addButton(r); g.addWidget(r, f, col); r.toggled.connect(lambda si, k=k: si and self.elige(k))
            if not editar.opciones(self.arbol, self.de, k):
                r.setEnabled(False); r.setToolTip(f"{n} ya tiene {t.lower()}")
        self.cual = QComboBox(); self.cual.setSizeAdjustPolicy(QComboBox.AdjustToMinimumContentsLengthWithIcon); self.cual.setMinimumContentsLength(30); self.cual.hide(); c.addWidget(self.cual); self.cual.currentIndexChanged.connect(self._propone)
        self.caja_boda = QWidget(); b = QVBoxLayout(self.caja_boda); b.setContentsMargins(0, 0, 0, 0); b.setSpacing(6); self.tipo_union = QComboBox()
        for t, k in (("Casados", 0), ("Pareja sin casar", 1), ("No se sabe", 3)):
            self.tipo_union.addItem(t, k)
        b.addWidget(self.tipo_union, 0, Qt.AlignLeft); self.hechos = []; w = self._hecho(b, self._vacio("boda")); self.boda = self.hechos.pop(); self.boda["fecha"].setPlaceholderText("Fecha de la boda"); self.tipo_union.currentIndexChanged.connect(lambda *_: w.setVisible(self.tipo_union.currentData() == 0)); self.caja_boda.hide(); c.addWidget(self.caja_boda)
        self.ya = QCheckBox("Ya está en el árbol: buscarlo en vez de crear a alguien nuevo"); self.ya.setEnabled(False); self.ya.toggled.connect(self._cambia_ya); c.addWidget(self.ya)
        self.caja_ya = QWidget(); b = QVBoxLayout(self.caja_ya); b.setContentsMargins(0, 0, 0, 0); b.setSpacing(6); self.texto = QLineEdit(); self.texto.setPlaceholderText("Nombre o apellidos"); self.texto.setClearButtonEnabled(True); self.gente = QListWidget(); self.gente.setMinimumHeight(300); self.motivo = QLabel(); self.motivo.setWordWrap(True)
        for x in (self.texto, self.gente, self.motivo):
            b.addWidget(x)
        self.texto.textChanged.connect(self._busca); self.gente.currentItemChanged.connect(lambda *_: self._elegido()); self.caja_ya.hide(); c.addWidget(self.caja_ya)

    def elige(self, rel):
        self.rel = rel; self.caja_boda.setVisible(rel == "pareja"); self.ya.setEnabled(True); self.cuerpo.setEnabled(True); self.nom.setPlaceholderText(""); self._elegido(); (self.texto if self.ya.isChecked() else self.nom).setFocus()

    def quien(self):
        i = self.gente.currentItem() if self.ya.isChecked() else None
        return i.data(Qt.UserRole) if i else None

    def _lista(self):
        x = self.quien(); return editar.opciones_con(self.arbol, self.de, self.rel, x) if x else editar.opciones(self.arbol, self.de, self.rel)

    def _elegido(self):
        """Las opciones dependen del parentesco y, si ya está en el árbol, de quién sea."""
        l = self._lista(); self.cual.blockSignals(True); self.cual.clear()
        for o, t in l:
            self.cual.addItem(t, o)
        self.cual.blockSignals(False); self.cual.setVisible(any(t for _, t in l)); self._propone()

    def _cambia_ya(self, si):
        self.cuerpo.setVisible(not si); self.caja_ya.setVisible(si); self._elegido(); (self.texto if si else self.nom).setFocus()

    def _busca(self, t):
        self.gente.clear(); a = self.arbol
        for h, n in a.buscar(t) if len(t) > 1 else []:
            ps = " y ".join(a.persona(p).nombre or "?" for p in a.padres(h) if p); fe = fechas(a.persona(h)); i = QListWidgetItem(n + (f"   {fe}" if fe else "") + (f"   de {ps}" if ps else "")); i.setData(Qt.UserRole, h); self.gente.addItem(i)
        self.gente.setCurrentRow(-1); self._elegido()

    def opcion(self):
        l = self._lista(); return l[max(0, min(self.cual.currentIndex(), len(l) - 1))][0]

    def _propone(self, *_):
        """Rellena apellidos y sexo, sin pisar lo que se haya escrito a mano."""
        if not self.rel:
            return
        p = editar.propuesta(self.arbol, self.de, self.rel, self.opcion()); antes = self.puesto or ("", "", 2)
        if self.ap1.text() == antes[0]:
            self.ap1.setText(p[0])
        if self.ap2.text() == antes[1]:
            self.ap2.setText(p[1])
        if self.sexo.currentData() == antes[2] or self.rel != "pareja":
            self.sexo.setCurrentIndex(self.sexo.findData(p[2]))
        self.puesto = p; x = self.quien(); m = editar.impide(self.arbol, self.de, self.rel, self.opcion(), x) if x else ""
        self.motivo.setText(f"No se puede: {m}." if m else ""); self.si.setEnabled(bool(x) and not m if self.ya.isChecked() else True); self.si.setText("Unir" if self.ya.isChecked() else "Añadir")

    def union(self):
        if self.rel != "pareja":
            return None
        k = self.tipo_union.currentData(); x = {c: self.boda[c].text().strip() for c in ("fecha", "lugar", "detalle")}; x.update(self.boda["apuntes"].valor())
        return k, x if k == 0 and any(x.values()) else None

    def accept(self):
        if not self.ya.isChecked() and not (self.nom.text().strip() or self.ap1.text().strip() or self.ap2.text().strip()):
            self.nom.setPlaceholderText("Escribe al menos el nombre o un apellido"); self.nom.setFocus(); return
        super().accept()

    def reject(self):
        x, (a, b, s) = self.nuevo(), self.puesto or ("", "", 2); limpio = x == dict(self.viejo, ap1=a, ap2=b, sexo=s) and not (self.union() or (0, None))[1]
        if not limpio and not self.ya.isChecked() and not os.environ.get("GENEA_FOTO") and QMessageBox.question(self, "Añadir pariente", "Aún no has añadido a esta persona. ¿Descartas lo escrito?") != QMessageBox.Yes:
            return
        QDialog.reject(self)


class Quitar(QDialog):
    """Separar sin borrar, o borrar a la persona. Antes de hacerlo dice qué va a pasar."""

    def __init__(self, v, h):
        super().__init__(v); a = v.vista.arbol; n = a.nombre_de(h) or "esta persona"; self.setWindowTitle(f"Quitar o separar a {n}"); self.resize(760, 520); self.efecto = {}
        fuera = QVBoxLayout(self); fuera.setContentsMargins(24, 20, 24, 16); fuera.setSpacing(12); z = QScrollArea(); z.setWidgetResizable(True); z.setFrameShape(QFrame.NoFrame); w = QWidget(); c = QVBoxLayout(w); c.setContentsMargins(0, 0, 0, 0); c.setSpacing(9); z.setWidget(w); fuera.addWidget(z, 1); self.grupo = QButtonGroup(self); self.radios = {}
        ls = editar.separaciones(a, h); self._titulo(c, f"Separar a {a.persona(h).nombre or n} de… (no se borra a nadie)")
        for clave, t, que in ls:
            self._opcion(c, clave, t, que)
        if not ls:
            c.addWidget(QLabel("No está unida a nadie."))
        c.addSpacing(8); self._titulo(c, "Borrar"); puede, que = editar.que_pasa(a, h); self._opcion(c, "quitar", f"Quitar a {n} del árbol", que).setEnabled(puede)
        if not puede:
            q = QLabel(que); q.setWordWrap(True); c.addWidget(q)
        c.addStretch(1); self.que = QLabel(); self.que.setWordWrap(True); self.que.setMinimumHeight(84); self.que.setAlignment(Qt.AlignTop); fuera.addWidget(self.que)
        b = QHBoxLayout(); b.addStretch(1); no = QPushButton("Cancelar"); no.setDefault(True); no.clicked.connect(self.reject); self.si = QPushButton("Separar"); self.si.setAutoDefault(False); self.si.setEnabled(False); self.si.clicked.connect(self.accept); b.addWidget(no); b.addWidget(self.si); fuera.addLayout(b)

    def _titulo(self, c, t):
        q = QLabel(t); f = q.font(); f.setBold(True); q.setFont(f); q.setWordWrap(True); c.addWidget(q)

    def _opcion(self, c, clave, t, que):
        r = QRadioButton(t); self.radios[clave] = r; self.grupo.addButton(r); c.addWidget(r)
        r.toggled.connect(lambda si: si and (self.que.setText(que + " Se puede deshacer con Cmd+Z."), self.si.setEnabled(True), self.si.setText("Quitar" if clave == "quitar" else "Separar"))); return r

    def clave(self):
        return next((k for k, r in self.radios.items() if r.isChecked()), None)


BASE = {"anillos": 5, "letra_arbol": 100, "letra_ventana": 115, "colores": 1, "rueda": 1, "arriba": 3, "abajo": 2, "adn_forma": 0}


class Ventana(QMainWindow):
    def __init__(self):
        super().__init__(); self.setWindowTitle("Alcurnia"); z = QApplication.primaryScreen().availableGeometry(); self.resize(min(1900, int(z.width() * .9)), min(1250, int(z.height() * .9))); self.setUnifiedTitleAndToolBarOnMac(True); self.setStyleSheet(ESTILO)
        self.guardado = QSettings(os.path.join(puente.DATOS, "preferencias.ini"), QSettings.IniFormat); self.letra_base = QApplication.font().pointSizeF()
        self._letra_ventana(); self.vista = VistaArbol(); self.panel = Panel(); self.leyenda = Leyenda(self.vista); self.vista.letra = self.pref("letra_arbol") / 100; self.vista.colores, self.vista.rueda = bool(self.pref("colores")), bool(self.pref("rueda")); self.vista._tema()
        c = QWidget(); v = QVBoxLayout(c); v.setContentsMargins(0, 0, 0, 0); v.setSpacing(0); v.addWidget(self.vista, 1); v.addWidget(self.leyenda); self.pantalla = resultados.Pantalla(self); self.pila = QStackedWidget(); self.pila.addWidget(c); self.pila.addWidget(self.pantalla); self.setCentralWidget(self.pila); self.setAcceptDrops(True); self.vista.setAcceptDrops(False)
        self.aviso = QWidget(); k = QHBoxLayout(self.aviso); k.setContentsMargins(16, 4, 14, 8); self.aviso_t = QLabel(); self.aviso_t.setWordWrap(True); self.aviso_t.setTextInteractionFlags(Qt.TextSelectableByMouse); x = QPushButton("Entendido"); x.clicked.connect(self.aviso.hide); k.addWidget(self.aviso_t, 1); k.addWidget(x); v.insertWidget(0, self.aviso); self.aviso.hide()
        self.muelle = QDockWidget("Persona", self); self.muelle.setWidget(self.panel); self.muelle.setFeatures(QDockWidget.NoDockWidgetFeatures); self.muelle.setTitleBarWidget(QWidget()); self.panel.setMinimumWidth(310); self.addDockWidget(Qt.RightDockWidgetArea, self.muelle)
        self.vista.elegida_cambia.connect(self._ficha); self.vista.foco_cambia.connect(self.leyenda.pon); self.panel.pide.connect(self.vista.centra); self.panel.principal.connect(self._principal); self.panel.edita.connect(self.edita); self.panel.anade.connect(self.anade); self.panel.quita.connect(self.quita); self.panel.fotos.connect(self.fotos); self.panel.adn.connect(self.adn); self.panel.ve_adn.connect(self.ve_adn); self.vista.anade.connect(self.anade); self.vista.falta.connect(self.anade)
        self._mandos(); self._ordenes(); self.lista = QListWidget(self); self.lista.hide(); self.lista.itemActivated.connect(self._elige_resultado); self.lista.itemClicked.connect(self._elige_resultado)

    # Preferencias
    def pref(self, clave):
        return int(self.guardado.value(clave, BASE[clave]))

    def pon_pref(self, clave, x):
        self.guardado.setValue(clave, x)
        if clave == "letra_ventana":
            self._letra_ventana(); self._ficha(self.vista.elegida)
        elif clave == "letra_arbol":
            self.vista.letra = x / 100; self.vista.rehaz()
        elif clave == "rueda":
            self.vista.rueda = bool(x)
        elif clave == "adn_forma":
            x and self.a_arbol()
        elif clave == "colores":
            self.vista.colores = bool(x); self.vista.rehaz()
        else:
            self.vista.generaciones(**{"arriba" if clave == "anillos" else clave: x}); self.vista.arbol and self.leyenda.pon()

    def _letra_ventana(self):
        f = QApplication.font(); f.setPointSizeF(self.letra_base * self.pref("letra_ventana") / 100); QApplication.setFont(f)

    def _ficha(self, h):
        if h and self.vista.arbol:
            self.panel.muestra(self.vista.arbol, h, self.vista.tonos.de(h) if self.vista.colores else ((), False))
        if self.pila.currentIndex():
            QTimer.singleShot(0, self.pantalla.rehaz)

    def _principal(self, h):
        self.vista.arbol.pon_principal(h); self.vista.resalta = None; self.vista.cambiado()

    # Una sola barra, solo para mirar el árbol. Lo demás, en los menús.
    def _mandos(self):
        t = QToolBar("Visualización"); t.setMovable(False); self.addToolBar(t); self.setContextMenuPolicy(Qt.NoContextMenu); t.layout().setSpacing(7); t.layout().setContentsMargins(10, 6, 10, 6); v = self.vista

        def boton(texto, ayuda, fn):
            b = QPushButton(texto); b.setToolTip(ayuda); b.setAccessibleName(ayuda); b.clicked.connect(lambda *_: fn()); b.setFocusPolicy(Qt.NoFocus); t.addWidget(b); return b
        boton("‹", "Persona anterior", v.vuelve); self.inicio = boton("Inicio", "Volver a la persona principal", self.a_inicio); self._casita(); v.foco_cambia.connect(self._casita)
        self.modos = QComboBox(); self.modos.addItems([x for _, x in MODOS]); self.modos.currentIndexChanged.connect(self._modo); self.modos.setAccessibleName("Tipo de vista"); t.addWidget(self.modos)
        t.addWidget(QLabel(" Generaciones:")); self.gen = {}
        for clave in ("arriba", "abajo"):
            s = QSpinBox(); s.setRange(0, 15); s.setValue(self.pref(clave)); v.generaciones(**{clave: s.value()}); s.valueChanged.connect(lambda x, k=clave: self.pon_pref("anillos" if k == "arriba" and v.est.modo == "abanico" else k, x)); s.setAccessibleName("Generaciones " + clave); t.addWidget(QLabel(clave)); t.addWidget(s); self.gen[clave] = s
        for x, ayuda, fn in (("−", "Alejar", lambda: v.zum(.8)), ("+", "Acercar", lambda: v.zum(1.25)), ("Ver todo", "Encajar el árbol entero", lambda: v.ver_todo(True)), ("Recoger ramas", "Volver a las generaciones elegidas", v.recoge)):
            boton(x, ayuda, fn)
        self.b_adn = boton("ADN", "Ver los resultados de ADN de la persona elegida", self.cambia_adn)
        hueco = QWidget(); hueco.setSizePolicy(QSizePolicy.Expanding, QSizePolicy.Preferred); t.addWidget(hueco)
        self.busca = QLineEdit(); self.busca.setPlaceholderText("Buscar persona"); self.busca.setClearButtonEnabled(True); self.busca.setMinimumWidth(150); self.busca.setMaximumWidth(290); self.busca.textChanged.connect(self._busca); self.busca.returnPressed.connect(lambda: self.lista.count() and self._elige_resultado(self.lista.item(0))); t.addWidget(self.busca)

    def _modo(self, i):
        """El abanico recuerda sus propias generaciones: luce con más que el árbol."""
        m = MODOS[i][0]; ab = m == "abanico"; self.gen["abajo"].setEnabled(not ab); s = self.gen["arriba"]; s.blockSignals(True); s.setRange(int(ab), 10 if ab else 15); s.setValue(self.pref("anillos" if ab else "arriba")); s.blockSignals(False); self.vista.est.arriba = s.value(); self.vista.modo(m)

    def _casita(self):
        """Dibujada aquí: la letra de Mojave no trae ese símbolo."""
        px = QPixmap(32, 32); px.setDevicePixelRatio(2); px.fill(Qt.transparent); g = QPainter(px); g.setRenderHint(QPainter.Antialiasing); p = QPen(self.palette().color(QPalette.WindowText), 1.6); p.setJoinStyle(Qt.RoundJoin); p.setCapStyle(Qt.RoundCap); g.setPen(p)
        c = QPainterPath(QPointF(1.5, 8)); c.lineTo(8, 2); c.lineTo(14.5, 8); c.moveTo(3.5, 6.8); c.lineTo(3.5, 14); c.lineTo(12.5, 14); c.lineTo(12.5, 6.8); c.moveTo(8, 14); c.lineTo(8, 10); g.drawPath(c); g.end(); self.inicio.setIcon(QIcon(px))

    def a_inicio(self):
        if self.vista.arbol:
            self.vista.centra(self.vista.arbol.principal())

    def edita(self, h=None):
        h = h or self.vista.elegida
        if not h or not self.vista.arbol:
            return
        d = Editar(self, h)
        if d.exec() == QDialog.Accepted:
            self.guarda(h, d.viejo, d.nuevo())

    def quita(self, h=None):
        h = h or self.vista.elegida
        if not h or not self.vista.arbol:
            return
        d = Quitar(self, h)
        if d.exec() == QDialog.Accepted:
            self.separa(h, d.clave())

    def fotos(self, h=None, nuevas=()):
        h = h or self.vista.elegida
        if not h or not self.vista.arbol:
            return
        d = fotos.Fotos(self, h, nuevas)
        if d.exec() == QDialog.Accepted:
            self.guarda_fotos(h, d.viejo, d.nuevo())

    def adn(self, h=None):
        h = h or self.vista.elegida
        if not h or not self.vista.arbol:
            return
        d = adn.Adn(self, h)
        if d.exec() == QDialog.Accepted:
            self.guarda(h, d.viejo, d.nuevo(), genes.guarda)

    def ve_adn(self, h=None):
        """Los resultados de ADN: en la pantalla «ADN» o en una ventana aparte, según las preferencias."""
        h = h or self.vista.elegida
        if not h or not self.vista.arbol:
            return
        if self.pref("adn_forma"):
            d = self.aparte = resultados.Aparte(self, h)
            if not os.environ.get("GENEA_FOTO"):
                d.exec()
            return
        self.pantalla.muestra(self.vista.arbol, h); self.pila.setCurrentIndex(1); self.muelle.hide(); self.b_adn.setText("Volver al árbol"); self.b_adn.setToolTip("Volver al árbol")

    def a_arbol(self):
        self.pantalla.cierra(); self.pila.setCurrentIndex(0); self.muelle.show(); self.b_adn.setText("ADN"); self.b_adn.setToolTip("Ver los resultados de ADN de la persona elegida")

    def cambia_adn(self):
        self.a_arbol() if self.pila.currentIndex() else self.ve_adn()

    def ve_en_arbol(self, h):
        if getattr(self, "aparte", None) and self.aparte.isVisible():
            self.aparte.accept()
        self.a_arbol(); self.vista.centra(h)

    def guarda_fotos(self, h, viejo, nuevo):
        self.guarda(h, viejo, nuevo, editar.guarda_fotos)

    def fuentes(self):
        if self.vista.arbol:
            d = fuentes.Fuentes(self); d.ve.connect(self.vista.centra); d.cambiado.connect(lambda t: (self.vista.cambiado(), self.avisa(t + " Con Cmd+Z se deshace."))); d.exec()

    def separa(self, h, clave):
        """clave: una de editar.separaciones, o «quitar» para borrar a la persona."""
        v = self.vista; n = v.arbol.nombre_de(h) or "la persona"; QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            editar.quita(v.arbol, h) if clave == "quitar" else editar.separa(v.arbol, h, clave)
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor(); v.arbol.olvida()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Quitar o separar", f"No se ha cambiado nada.\n\n{e}"); return
        QApplication.restoreOverrideCursor(); v.cambiado(); self.avisa((f"Quitado del árbol: {n}." if clave == "quitar" else f"Separado: {n}.") + " Con Cmd+Z se deshace.")

    def anade(self, h=None, rel=None):
        h = h or self.vista.elegida
        if not h or not self.vista.arbol:
            return
        d = Anadir(self, h)
        if rel:
            d.radios[rel].setChecked(True)
        if d.exec() == QDialog.Accepted:
            self.alta(h, d.rel, d.opcion(), d.nuevo(), d.union(), d.quien())

    def alta(self, h, rel, opcion, nuevo, union=None, quien=None):
        v = self.vista; QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            n = editar.une(v.arbol, h, rel, opcion, quien, union) if quien else editar.alta(v.arbol, h, rel, opcion, nuevo, union)
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor(); v.arbol.olvida()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Añadir pariente", f"No se ha añadido.\n\n{e}"); return
        QApplication.restoreOverrideCursor(); que = {"padre": "padres", "madre": "padres", "hermano": "hermanos", "hermana": "hermanos", "hijo": "hijos", "hija": "hijos"}.get(rel)
        if que:
            v.est.tocado[que, h] = True
        v.elegida = n; v.cambiado()
        if n in v.sitio:
            v.ensureVisible(QRectF(v.sitio[n].x() - v.M.ancho / 2, v.sitio[n].y() - v.M.alto / 2, v.M.ancho, v.M.alto), 40, 40)
        else:  # con lo que hay a la vista no se vería
            v.centra(n)
        self.avisa(f"{'Unido' if quien else 'Añadido al árbol'}: {v.arbol.nombre_de(n)}. Con Cmd+Z se deshace.")

    def guarda(self, h, viejo, nuevo, como=editar.guarda):
        QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            hecho = como(self.vista.arbol, h, viejo, nuevo)
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor(); self.vista.arbol.olvida()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Editar", f"No se ha guardado el cambio.\n\n{e}"); return
        QApplication.restoreOverrideCursor()
        if hecho:
            self.vista.cambiado(); self.avisa(f"Guardado: {self.vista.arbol.nombre_de(h)}. Con Cmd+Z se deshace.")

    def deshace(self, rehacer=False):
        a = self.vista.arbol
        if a and (a.rehacer() if rehacer else a.deshacer()):
            self.vista.cambiado(); self.avisa("Cambio rehecho." if rehacer else "Cambio deshecho. Con Mayúsculas+Cmd+Z vuelve.")
        else:
            self.avisa("No hay nada que rehacer." if rehacer else "No hay nada que deshacer.")

    def _accion(self, menu, texto, fn, atajo=None):
        a = QAction(texto, self); a.triggered.connect(lambda *_: fn())
        if atajo:
            a.setShortcut(QKeySequence(atajo))
        menu.addAction(a); return a

    def _ordenes(self):
        m, v = self.menuBar(), self.vista
        ar = m.addMenu("Archivo"); self._accion(ar, "Importar árbol (GEDCOM o Gramps)…", self.elige_fichero, QKeySequence.Open); self.recientes = ar.addMenu("Árboles ya importados"); self.recientes.aboutToShow.connect(self._recientes); self._accion(ar, "Exportar…", self.exporta, "Ctrl+E"); self._accion(ar, "Guardar en PDF o imprimir…", self.pdf, QKeySequence.Print); ej = ar.addMenu("Ejemplos"); self._accion(ej, "Familia española inventada", lambda: self.abre(puente.FAMILIA)); self._accion(ej, "Árbol de ejemplo de Gramps", lambda: self.abre(puente.EJEMPLO)); ar.addSeparator(); self._accion(ar, "Cerrar ventana", self.close, QKeySequence.Close)
        pr = self._accion(ar, "Preferencias…", lambda: Preferencias(self).exec(), QKeySequence.Preferences); pr.setMenuRole(QAction.PreferencesRole)
        ed = m.addMenu("Edición"); self._accion(ed, "Deshacer", self.deshace, QKeySequence.Undo); self._accion(ed, "Rehacer", lambda: self.deshace(True), QKeySequence.Redo); ed.addSeparator(); self._accion(ed, "Editar persona…", self.edita, "Ctrl+I"); self._accion(ed, "Añadir pariente…", self.anade, "Ctrl+N"); self._accion(ed, "Fotos y documentos…", self.fotos, "Ctrl+Shift+I"); self._accion(ed, "ADN…", self.adn, "Ctrl+D"); self._accion(ed, "Quitar o separar…", self.quita); ed.addSeparator(); self._accion(ed, "Fuentes del árbol…", self.fuentes, "Ctrl+Shift+F")
        ve = m.addMenu("Visualización")
        for i, (_, t) in enumerate(MODOS):
            self._accion(ve, t, lambda i=i: self.modos.setCurrentIndex(i), f"Ctrl+{i + 1}")
        ve.addSeparator(); self._accion(ve, "Acercar", lambda: v.zum(1.25), QKeySequence.ZoomIn); self._accion(ve, "Alejar", lambda: v.zum(.8), QKeySequence.ZoomOut); self._accion(ve, "Ver todo", lambda: v.ver_todo(True), "Ctrl+0"); self._accion(ve, "Tamaño cómodo", v.ver_todo, "Ctrl+9"); ve.addSeparator(); self._accion(ve, "Recoger ramas", v.recoge, "Ctrl+R"); ve.addSeparator(); self._accion(ve, "Resultados de ADN", self.ve_adn, "Ctrl+Shift+D"); self._accion(ve, "Volver al árbol", self.a_arbol, "Ctrl+Shift+A")
        ir = m.addMenu("Ir"); self._accion(ir, "Persona anterior", v.vuelve, "Ctrl+["); self._accion(ir, "Inicio: persona principal", self.a_inicio, "Ctrl+Shift+H"); self._accion(ir, "Buscar", lambda: self.busca.setFocus(), QKeySequence.Find)
        ay = m.addMenu("Ayuda"); self._accion(ay, "Privacidad…", lambda: Privacidad(self).exec())

    def _busca(self, t):
        r = self.vista.arbol.buscar(t) if len(t) > 1 and self.vista.arbol else []; self.lista.clear()
        for h, n in r:
            i = QListWidgetItem(f"{n}   {fechas(self.vista.arbol.persona(h))}"); i.setData(Qt.UserRole, h); self.lista.addItem(i)
        if not r:
            i = QListWidgetItem("No hay nadie con ese nombre"); i.setFlags(Qt.NoItemFlags); self.lista.addItem(i)
        p = self.busca.mapTo(self, self.busca.rect().bottomLeft()); fila = max(20, self.lista.sizeHintForRow(0))
        self.lista.setGeometry(self.width() - 432, p.y() + 6, 420, min(12, max(1, len(r))) * fila + 8); self.lista.setVisible(len(t) > 1); self.lista.raise_()

    def _elige_resultado(self, i):
        h = i.data(Qt.UserRole)
        if h:
            self.lista.hide(); self.busca.blockSignals(True); self.busca.clear(); self.busca.blockSignals(False); self.vista.centra(h); self.vista.setFocus()

    def keyPressEvent(self, e):
        if e.key() == Qt.Key_Escape:
            self.lista.hide()
        super().keyPressEvent(e)

    def dragEnterEvent(self, e):
        if any(u.toLocalFile().lower().endswith((".ged", ".gramps")) or (fotos.es_foto(u.toLocalFile()) or fotos.es_documento(u.toLocalFile())) for u in e.mimeData().urls()):
            e.acceptProposedAction()

    def dropEvent(self, e):
        r = [u.toLocalFile() for u in e.mimeData().urls() if u.toLocalFile().lower().endswith((".ged", ".gramps"))]
        fs = [u.toLocalFile() for u in e.mimeData().urls() if fotos.es_foto(u.toLocalFile()) or fotos.es_documento(u.toLocalFile())]  # las fotos y los documentos, a la persona elegida
        e.acceptProposedAction(); QTimer.singleShot(0, lambda: self.abre(r[0]) if r else self.fotos(None, fs))

    def _recientes(self):
        self.recientes.clear()
        for carpeta, nombre in puente.importados():
            self._accion(self.recientes, nombre, lambda c=carpeta: self.abre(c))

    def avisa(self, t):
        self.aviso_t.setText(t); self.aviso.show()

    def pdf(self):
        if self.vista.arbol:
            papel.Papel(self).exec()

    def exporta(self):
        if not self.vista.arbol:
            return
        d = Exportar(self)
        if d.exec() != QDialog.Accepted:
            return
        ged = d.ged.isChecked(); ext = ".ged" if ged else ".gramps"
        ruta, _ = QFileDialog.getSaveFileName(self, "Exportar", os.path.join(QStandardPaths.writableLocation(QStandardPaths.DocumentsLocation), self.vista.arbol.nombre + ext), "GEDCOM (*.ged)" if ged else "Gramps (*.gramps)")
        if ruta:
            self.escribe(ruta if ruta.lower().endswith(ext) else ruta + ext, d.opciones() if ged else None)

    def escribe(self, ruta, opciones):
        QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            n = exportar.a_gramps(self.vista.arbol, ruta) if opciones is None else exportar.a_gedcom(self.vista.arbol, ruta, **opciones)
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Exportar", f"No se ha podido exportar. Tu árbol no ha cambiado.\n\n{e}"); return
        QApplication.restoreOverrideCursor(); self.avisa(f"Exportado: {n} personas en «{os.path.basename(ruta)}».")

    def elige_fichero(self):
        ruta, _ = QFileDialog.getOpenFileName(self, "Importar un árbol: elige un fichero .ged o .gramps", "", "Árboles (*.gramps *.ged);;Gramps (*.gramps);;GEDCOM (*.ged)")
        if ruta:
            self.abre(ruta)

    def abre(self, ruta):
        QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            nuevo = puente.Arbol.abre(ruta)
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Alcurnia", f"No se ha podido abrir este árbol. El fichero original no se ha tocado.\n\n{e}"); return False
        QApplication.restoreOverrideCursor()
        self.a_arbol(); viejo = self.vista.arbol; fotos._caras.clear(); self.vista.abre(nuevo)
        if viejo:
            viejo.cerrar()
        self.guardado.setValue("ultimo", nuevo.carpeta); self.setWindowTitle(nuevo.nombre); self.aviso.hide()
        if nuevo.recien and ruta != puente.FAMILIA and ruta != puente.EJEMPLO:
            p = nuevo.persona(nuevo.principal()); self.avisa(f"Importado: {nuevo.total()} personas. El árbol empieza por {(p.nombre + ' ' + p.apellido).strip()}. Para que empiece por otra, búscala y pulsa «Hacer persona principal».")
        return True

    def closeEvent(self, e):
        self.pantalla.cierra()
        if self.vista.arbol:
            self.vista.arbol.cerrar(); self.vista.arbol = None
        super().closeEvent(e)


class Ficheros(QObject):
    """Ficheros que manda el Finder: doble clic o soltados en el icono."""

    def __init__(self, v):
        super().__init__(v); self.v = v; self.ruta = None; self.lista = False

    def eventFilter(self, o, e):
        if e.type() == QEvent.FileOpen and e.file():
            if self.lista:
                self.v.abre(e.file())
            else:
                self.ruta = e.file()
            return True
        return False


def main():
    foto = os.environ.get("GENEA_FOTO")  # prueba: pinta la ventana en un fichero, sin enseñarla
    if foto:
        os.environ["QT_MAC_DISABLE_FOREGROUND_APPLICATION_TRANSFORM"] = "1"
    app = QApplication(ARGS[:1]); app.setApplicationName("Alcurnia"); app.setOrganizationName("Alcurnia")
    tr = QTranslator(app)
    if tr.load("qtbase_es", QLibraryInfo.path(QLibraryInfo.TranslationsPath)):
        app.installTranslator(tr)
    v = Ventana()
    ruta = ARGS[1] if len(ARGS) > 1 and os.path.exists(ARGS[1]) else v.guardado.value("ultimo", "")
    if not ruta or not os.path.exists(ruta):
        ruta = puente.FAMILIA
    if foto:
        v.setAttribute(Qt.WA_DontShowOnScreen); v.show(); v.abre(ruta); v.modos.setCurrentIndex(int(os.environ.get("GENEA_MODO", 0))); app.processEvents()
        ok = v.grab().save(foto); print("foto", ok, "| Qt", qVersion(), "| macOS", platform.mac_ver()[0], platform.machine(), "| personas", v.vista.arbol.total(), "| a la vista", v.vista.visibles)
        if os.environ.get("GENEA_PDF"):
            print("pdf", papel.escribe(os.environ["GENEA_PDF"], papel.Hoja(papel.lamina(v.vista), (297, 420), "Prueba"), True), "hojas")
        v.close(); return
    fi = Ficheros(v); app.installEventFilter(fi)

    def empieza():
        fi.lista = True
        v.abre(fi.ruta or ruta) or v.vista.arbol or v.abre(puente.FAMILIA)
    v.show(); QTimer.singleShot(150, empieza)
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
