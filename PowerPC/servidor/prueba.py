#!/usr/bin/env python3
"""Pruebas sin red ni servidor: python3 -B prueba.py"""
import datetime, hashlib, os, tempfile, urllib.error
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

# .tar.gz y .dylib cuentan igual; otra extensión, no
for f in ("lib-x-3.7.12.tar.gz", "libz.0.dylib", "nota.txt"):
    open(f"{t}/web/descargas/{f}", "wb").write(b"x" * 10)
    assert bool(c.LINEA.match(l("198.51.100.9", 200, 400).replace("A-1.0.dmg", f))) == (f != "nota.txt"), f

dmg = b"dmg nuevo"
suma = hashlib.sha256(dmg).hexdigest()
repo = {"VERSION": f"b 2.0 B-2.0.dmg {suma}\n".encode(), "index.html": f"descargas/B-2.0.dmg {suma}".encode()}
def bajar(u, hay="G5/web/"):
    if u.endswith(".dmg"):
        return dmg
    if f"/{hay}" not in u:
        raise urllib.error.HTTPError(u, 404, "no", None, None)
    return repo.get(u.rsplit("/", 1)[1], b"i")


for hay in p.CARPETAS:  # con la carpeta nueva y con la vieja
    p.bajar = lambda u: bajar(u, hay)
    assert p.carpeta_web("https://x/")[0] == hay
p.bajar = bajar
p.commit_main = lambda: "a" * 40
p.viene_de_pr = lambda c_, r: False
assert p.main("ejecutar") == 1 and not os.path.exists(f"{t}/web/index.html")  # sin PR no publica
p.viene_de_pr = lambda c_, r: True
assert p.main("comprobar") == 0 and not os.path.exists(f"{t}/web/index.html")
assert p.main("ejecutar") == 0 and open(f"{t}/web/descargas/B-2.0.dmg", "rb").read() == dmg
open(f"{t}/web/descargas/B-2.0.dmg", "wb").write(b"otro")
open(f"{t}/est/hecho", "w").write("")  # obliga a volver a mirar
assert p.main("ejecutar") == 1  # nunca sustituye un DMG
# Nombres admitidos en VERSION: con guiones, .tar.gz y .dylib, siempre con la versión en el nombre
for f in ("RatonG5-0.4.dmg", "libsqlite3-ppc64-3.7.12.tar.gz", "libsqlite3-3.7.12.dylib"):
    assert p.fichero_valido(f, f.rsplit("-", 1)[1].rsplit(".tar.gz", 1)[0].rsplit(".dmg", 1)[0].rsplit(".dylib", 1)[0]), f
for f in ("libsqlite3.0.dylib", "../x-1.0.dmg", "x-1.0.sh", "x-2.0.dmg", "x-1.0.dmg.html"):
    assert not p.fichero_valido(f, "1.0"), f
repo["VERSION"] = f"lib-ppc64 3.7.12 lib-ppc64-3.7.12.tar.gz {suma}\n".encode()
repo["index.html"] = f"descargas/lib-ppc64-3.7.12.tar.gz {suma}".encode()
urls = []
p.bajar = lambda u: urls.append(u) or (dmg if u.endswith(".tar.gz") else repo.get(u.rsplit("/", 1)[1], b"i"))
assert "descargas/lib-ppc64-3.7.12.tar.gz" in [f for f, _ in p.preparar("a" * 40)]
assert any(u.endswith("/releases/download/lib-ppc64-3.7.12/lib-ppc64-3.7.12.tar.gz") for u in urls), urls
print("TODO BIEN")
