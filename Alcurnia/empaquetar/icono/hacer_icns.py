"""Del SVG del autor al icono de Mac, en todos los tamaños. El dibujo no se cambia. hacer_icns.py CARPETA_TEMPORAL"""
import os, subprocess, sys
from PySide6.QtCore import Qt, QRectF
from PySide6.QtGui import QGuiApplication, QImage, QPainter
from PySide6.QtSvg import QSvgRenderer
os.environ["QT_QPA_PLATFORM"] = "offscreen"
A = os.path.dirname(os.path.abspath(__file__)); app = QGuiApplication(["x"]); r = QSvgRenderer(os.path.join(A, "Alcurnia-icon.svg")); assert r.isValid()
d = os.path.join(sys.argv[1], "Alcurnia.iconset"); os.makedirs(d, exist_ok=True)
def pinta(n):
    i = QImage(n, n, QImage.Format_ARGB32); i.fill(Qt.transparent); g = QPainter(i); g.setRenderHint(QPainter.Antialiasing); r.render(g, QRectF(0, 0, n, n)); g.end(); return i
for n in (16, 32, 128, 256, 512):
    pinta(n).save(f"{d}/icon_{n}x{n}.png"); pinta(2 * n).save(f"{d}/icon_{n}x{n}@2x.png")
a, b = pinta(512), QImage(os.path.join(A, "Alcurnia-icon.png")).convertToFormat(QImage.Format_ARGB32)
dif = sum(any(abs(x - y) > 60 for x, y in zip(a.pixelColor(p, q).getRgb(), b.pixelColor(p, q).getRgb())) for p in range(0, 512, 3) for q in range(0, 512, 3) if a.pixelColor(p, q).alpha() + b.pixelColor(p, q).alpha() > 100)
print("puntos distintos del PNG del autor:", dif, "de", 171 * 171)
subprocess.run(["iconutil", "-c", "icns", d, "-o", os.path.join(A, "Alcurnia.icns")], check=True)
