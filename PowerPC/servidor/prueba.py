#!/usr/bin/env python3
"""Pruebas sin red ni servidor: python3 -B prueba.py"""
import datetime, hashlib, os, tempfile
from importlib.machinery import SourceFileLoader

aqui = os.path.dirname(os.path.abspath(__file__))
t = tempfile.mkdtemp()
os.environ.update(PPC_WEB=f"{t}/web", PPC_EST=f"{t}/est", PPC_REG=f"{t}/reg", PPC_LOGS=f"{t}/access.log", PPC_AVISO="")
os.makedirs(f"{t}/web/descargas"), os.makedirs(f"{t}/reg")
cargar = lambda n: SourceFileLoader(n.replace("-", "_"), os.path.join(aqui, n)).load_module()
c, p = cargar("ppc-descargas"), cargar("ppc-web-auto")

open(f"{t}/web/descargas/A-1.0.dmg", "wb").write(b"x" * 1000)


def l(ip, estado, n, ua="Safari", metodo="GET", dia=15):
    return (f'{ip} - - [{dia}/Dec/2026:10:00:00 +0100] "{metodo} /descargas/A-1.0.dmg HTTP/1.1" '
            f'{estado} {n} "-" "{ua}"\n')


open(f"{t}/access.log", "w").write("".join([
    l("198.51.100.1", 200, 1400), l("198.51.100.1", 200, 1400), l("198.51.100.2", 200, 500),  # cortada
    l("198.51.100.3", 206, 600), l("198.51.100.3", 206, 600), l("198.51.100.4", 206, 600),
    l("198.51.100.5", 200, 1400, metodo="HEAD"), l("198.51.100.6", 200, 1400, "Googlebot"),
    l("127.0.0.1", 200, 1400), l("198.51.100.7", 200, 1400, dia=16)]))  # hoy: aún no
cuenta = {"A-1.0.dmg": 7}
c.github = lambda: cuenta
for _ in range(2):  # repetir no duplica
    c.main(datetime.date(2026, 12, 16))
assert c.leer("totales.tsv")[1:] == [["2026-12-15", "A-1.0.dmg", "3", "2", "1", "7"]], c.leer("totales.tsv")
assert len(c.leer("descargas-ip-2026.tsv")) == 4
assert [x[0] for x in c.leer("cifras-software.csv")][1:] == ["2026-12-15,sw,A-1.0.dmg,3", "2026-12-15,gh,A-1.0.dmg,7"]
cuenta = {"A-1.0.dmg": 9}
c.main(datetime.date(2027, 6, 1))  # meses después: no se borra nada
assert len(c.leer("descargas-ip-2026.tsv")) == 5 and len(c.leer("totales.tsv")) == 4
assert c.leer("totales.tsv")[-1] == ["2027-05-31", "A-1.0.dmg", "0", "0", "0", "2"]
cuenta = None
c.main(datetime.date(2027, 6, 2))  # GitHub caído: no se pierde el contador
assert c.leer("github.tsv") == [["A-1.0.dmg", "9"]]

dmg = b"dmg nuevo"
suma = hashlib.sha256(dmg).hexdigest()
repo = {"VERSION": f"b 2.0 B-2.0.dmg {suma}\n".encode(), "index.html": f"descargas/B-2.0.dmg {suma}".encode()}
p.bajar = lambda u: dmg if u.endswith(".dmg") else repo.get(u.rsplit("/", 1)[1], b"i")
p.commit_main = lambda: "a" * 40
p.viene_de_pr = lambda c_, r: False
assert p.main("ejecutar") == 1 and not os.path.exists(f"{t}/web/index.html")  # sin PR no publica
p.viene_de_pr = lambda c_, r: True
assert p.main("comprobar") == 0 and not os.path.exists(f"{t}/web/index.html")
assert p.main("ejecutar") == 0 and open(f"{t}/web/descargas/B-2.0.dmg", "rb").read() == dmg
open(f"{t}/web/descargas/B-2.0.dmg", "wb").write(b"otro")
open(f"{t}/est/hecho", "w").write("")  # obliga a volver a mirar
assert p.main("ejecutar") == 1  # nunca sustituye un DMG

# Carpeta: PowerPC/web si existe; si no (main de antes del cambio de nombre), G5/web
vistas = []
p.viene_de_pr = lambda c_, r: vistas.append(r) or True
def sin_powerpc(u):
    if "/PowerPC/web/" in u:
        raise p.urllib.error.HTTPError(u, 404, "Not Found", {}, None)
    return dmg if u.endswith(".dmg") else repo.get(u.rsplit("/", 1)[1], b"i")
p.bajar = sin_powerpc
assert p.carpeta_web("a" * 40)[0] == "G5/web/"
p.bajar = lambda u: dmg if u.endswith(".dmg") else repo.get(u.rsplit("/", 1)[1], b"i")
assert p.carpeta_web("a" * 40)[0] == "PowerPC/web/"
os.remove(f"{t}/web/index.html")
open(f"{t}/web/descargas/B-2.0.dmg", "wb").write(dmg)
p.bajar = sin_powerpc
vistas.clear()
assert p.preparar("a" * 40) and vistas and all(r.startswith("G5/web/") for r in vistas), vistas
print("TODO BIEN")
