"""La ventana con todas las fuentes del árbol: corregirlas de una vez, ver quién las usa y unir las repetidas."""
import os

from PySide6.QtCore import Qt, Signal
from PySide6.QtWidgets import QApplication, QCompleter, QDialog, QFormLayout, QHBoxLayout, QLabel, QLineEdit, QListWidget, QListWidgetItem, QMessageBox, QPushButton, QVBoxLayout

import editar
from puente import llano

CAMPOS = (("titulo", "Título:", "Registro Civil, padrón, libro de bautismos…"), ("autor", "Autor:", "Quién la hizo"), ("publicacion", "Publicación:", "Editorial, año, dirección web…"), ("archivo", "Dónde se guarda:", "Archivo, parroquia, biblioteca…"), ("signatura", "Signatura:", "Caja, libro o número en ese archivo"))


class Fuentes(QDialog):
    ve = Signal(str)       # ir a una persona
    cambiado = Signal(str)  # se ha guardado algo

    def __init__(self, v):
        super().__init__(v); self.arbol = v.vista.arbol; self.h = None; self.viejo = {}; self.setWindowTitle("Fuentes del árbol"); self.resize(980, 660)
        c = QHBoxLayout(self); c.setContentsMargins(24, 20, 24, 16); c.setSpacing(22); i = QVBoxLayout(); i.setSpacing(8); c.addLayout(i, 2); d = QVBoxLayout(); d.setSpacing(10); c.addLayout(d, 3)
        self.busca = QLineEdit(); self.busca.setPlaceholderText("Buscar fuente"); self.busca.setClearButtonEnabled(True); self.busca.textChanged.connect(self._filtra); i.addWidget(self.busca); self.lista = QListWidget(); self.lista.setTextElideMode(Qt.ElideMiddle); self.lista.currentItemChanged.connect(lambda *_: self._elige()); i.addWidget(self.lista, 1); self.cuantas = QLabel(); i.addWidget(self.cuantas)
        f = QFormLayout(); f.setVerticalSpacing(8); f.setFieldGrowthPolicy(QFormLayout.ExpandingFieldsGrow); d.addLayout(f); self.c = {}
        for k, t, pista in CAMPOS:
            e = self.c[k] = QLineEdit(); e.setPlaceholderText(pista); e.textChanged.connect(self._mira); f.addRow(t, e)
        self.pie = QLabel(); self.pie.setTextFormat(Qt.PlainText); self.pie.setWordWrap(True); d.addWidget(self.pie); b = QHBoxLayout(); d.addLayout(b); self.unir = self._boton("Unir las repetidas", lambda: self.guarda(True)); self.fuera = self._boton("Quitar fuente", self.quita); self.no = self._boton("Descartar cambios", self._elige); self.si = self._boton("Guardar", self.guarda)
        b.addWidget(self.fuera); b.addWidget(self.unir); b.addStretch(1); b.addWidget(self.no); b.addWidget(self.si)
        self.quien_t = QLabel(); q = self.quien_t.font(); q.setBold(True); self.quien_t.setFont(q); d.addSpacing(6); d.addWidget(self.quien_t); self.quien = QListWidget(); self.quien.itemActivated.connect(self._ir); d.addWidget(self.quien, 1)
        z = QHBoxLayout(); z.addWidget(QLabel("Doble clic en una persona para verla en el árbol."), 1); self.cierra = self._boton("Cerrar", self.reject); z.addWidget(self.cierra); d.addLayout(z); self.carga()

    def _boton(self, t, fn):
        b = QPushButton(t); b.setAutoDefault(False); b.clicked.connect(lambda *_: fn()); return b

    def carga(self, h=None):
        self.todas = editar.fuentes(self.arbol); self.iguales = {}
        for x, t, _ in self.todas:
            self.iguales.setdefault(llano(t), []).append(x)
        s = QCompleter(editar.archivos(self.arbol), self); s.setCaseSensitivity(Qt.CaseInsensitive); s.setFilterMode(Qt.MatchContains); self.c["archivo"].setCompleter(s); self._filtra(self.busca.text(), h)

    def _filtra(self, t, h=None):
        h = h or self.h; ps = llano(t).split(); l = [x for x in self.todas if all(p in llano(x[1]) for p in ps)]; self.lista.blockSignals(True); self.lista.clear(); fila = 0
        for k, (x, titulo, n) in enumerate(l):
            i = QListWidgetItem(f"{titulo}   ({n})"); i.setData(Qt.UserRole, x); i.setToolTip(f"{titulo}: {n} dato{'s' * (n != 1)}"); self.lista.addItem(i); fila = k if x == h else fila
        self.cuantas.setText(f"{len(l)} de {len(self.todas)} fuentes" if ps else f"{len(l)} fuente{'s' * (len(l) != 1)}. Entre paréntesis, los datos que la usan."); self.cuantas.setWordWrap(True); self.lista.setCurrentRow(fila if l else -1); self.lista.blockSignals(False); self._elige()

    def _elige(self):
        i = self.lista.currentItem(); self.h = i.data(Qt.UserRole) if i else None; self.viejo = editar.datos_fuente(self.arbol, self.h) if self.h else {}
        for k, e in self.c.items():
            e.blockSignals(True); e.setText(self.viejo.get(k, "")); e.setCursorPosition(0); e.setEnabled(bool(self.h)); e.blockSignals(False)
        self.era = {k: e.text() for k, e in self.c.items()}; us = editar.usos(self.arbol, self.h) if self.h else []; self.n = len(us); self.quien.clear()
        for p, t in us:
            q = QListWidgetItem(t); q.setData(Qt.UserRole, p); self.quien.addItem(q)
        self.quien_t.setText(("La usan" if us else "No la usa nadie") + (" (los primeros 300)" if len(us) >= 300 else "") if self.h else "Este árbol aún no tiene fuentes. Se añaden al editar a una persona, con «+ Fuente»."); self.quien_t.setWordWrap(True); self._mira()

    def nuevo(self):
        return {k: self.viejo[k] if e.text() == self.era[k] else e.text().strip() for k, e in self.c.items()} if self.h else {}

    def _mira(self, *_):
        """Mientras hay algo sin guardar no se cambia de fuente: así no se pierde nada por un clic."""
        n = self.nuevo(); sucio = n != self.viejo; self.otras = [x for x in self.iguales.get(llano(" ".join(n["titulo"].split())), []) if x != self.h] if self.h and n["titulo"] else []; otro = bool(self.h) and llano(n["titulo"]) != llano(self.viejo["titulo"])
        for x in (self.lista, self.busca, self.quien, self.cierra):
            x.setEnabled(not sucio)
        self.si.setEnabled(sucio and bool(n["titulo"])); self.si.setText("Guardar y unir" if sucio and otro and self.otras else "Guardar"); self.no.setEnabled(sucio); self.unir.setVisible(bool(self.otras) and not sucio); self.fuera.setVisible(bool(self.h) and not self.n and not sucio)
        k = len(self.otras); self.pie.setText("" if not k else ("Ya hay otra fuente con ese título. Al guardar, las dos pasan a ser una." if k == 1 else f"Ya hay otras {k} fuentes con ese título. Al guardar, pasan a ser una.") if sucio and otro else f"Hay {k + 1} fuentes con este título. Se pueden unir en una; no se pierde ningún dato." if not sucio else ""); self.pie.setVisible(bool(self.pie.text()))

    def _haz(self, fn, dicho, h=None):
        QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            fn()
        except Exception as e:  # noqa: BLE001 - el usuario debe ver el motivo
            QApplication.restoreOverrideCursor(); self.arbol.olvida()
            if os.environ.get("GENEA_FOTO"):
                raise
            QMessageBox.warning(self, "Fuentes", f"No se ha cambiado nada.\n\n{e}"); return
        QApplication.restoreOverrideCursor(); self.h = h; self.cambiado.emit(dicho); self.carga(h)

    def guarda(self, unir=False):
        h, v, n = self.h, self.viejo, self.nuevo(); otras = self.otras if unir or llano(n["titulo"]) != llano(v["titulo"]) else []
        self._haz(lambda: editar.guarda_fuente(self.arbol, h, v, n, otras), f"Fuente guardada: {n['titulo']}.", h)

    def quita(self):
        h, t = self.h, self.viejo["titulo"]; self._haz(lambda: editar.quita_fuente(self.arbol, h), f"Fuente quitada: {t}.")

    def _ir(self, i):
        if i.data(Qt.UserRole):
            self.ve.emit(i.data(Qt.UserRole)); self.accept()

    def reject(self):
        if self.nuevo() != self.viejo and not os.environ.get("GENEA_FOTO") and QMessageBox.question(self, "Fuentes", "Hay cambios sin guardar. ¿Los descartas?") != QMessageBox.Yes:
            return
        super().reject()
