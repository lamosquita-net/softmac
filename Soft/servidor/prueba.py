#!/usr/bin/env python3
"""Pruebas sin red ni servidor de soft-web-auto: python3 -B prueba.py"""
import hashlib, json, os, tempfile, urllib.error
from importlib.machinery import SourceFileLoader

aqui = os.path.dirname(os.path.abspath(__file__))
t = tempfile.mkdtemp()
os.environ.update(SOFT_WEB=f"{t}/web", SOFT_EST=f"{t}/est", SOFT_AVISO="")
s = SourceFileLoader("soft_web_auto", os.path.join(aqui, "soft-web-auto")).load_module()

# Rutas de web: solo carpetas y nombres simples con extensión conocida; .js y descargas/ se saltan.
for r in ("index.html", "fontfly/index.html", "fontfly/img/icono.png", "fontfly/estilo.css", "robots.txt"):
    assert s.ruta_valida(r), r
for r in ("fontfly/app.js", "fontfly/descargas/x.dmg", "../x.html", "fontfly/.oculto.html", "a b.html", "x.sh", "fontfly/x", "a/b/c/d/e/f.html"):
    assert not s.ruta_valida(r), r
for f in ("FontFly-1.0.dmg", "alcurnia-0.2.3.tar.gz", "lib-3.7.12.dylib"):
    assert s.fichero_valido(f, f.rsplit("-", 1)[1].replace(".dmg", "").replace(".tar.gz", "").replace(".dylib", "")), f
for f in ("x-2.0.dmg", "../x-1.0.dmg", "x-1.0.sh", "x-1.0.dmg.html"):
    assert not s.fichero_valido(f, "1.0"), f

dmg = b"dmg de fontfly"


def otra():  # obliga a volver a mirar
    if os.path.exists(f"{t}/est/hecho"):
        os.remove(f"{t}/est/hecho")


suma = hashlib.sha256(dmg).hexdigest()
repo = {
    "VERSION": f"fontfly 1.0 FontFly-1.0.dmg {suma}\n".encode(),
    "index.html": b"portada",
    "fontfly/index.html": f"descargas/FontFly-1.0.dmg {suma}".encode(),
    "fontfly/icono.png": b"png",
    "fontfly/app.js": b"js que no se publica",
    "fontfly/descargas/otro.dmg": b"no",
}
urls = []


def bajar(u):
    urls.append(u)
    if u.endswith("/releases/download/fontfly-1.0/FontFly-1.0.dmg"):
        return dmg
    clave = u.split("/Soft/web/", 1)[1] if "/Soft/web/" in u else ""
    if clave not in repo:
        raise urllib.error.HTTPError(u, 404, "no", None, None)
    return repo[clave]


s.bajar = bajar
s.commit_main = lambda: "a" * 40
s.arbol = lambda c: [(r, "b" + str(i)) for i, r in enumerate(repo) if r != "VERSION"] + [("VERSION", "bv")]
s.viene_de_pr = lambda c_, r: False
assert s.main("ejecutar") == 1 and not os.path.exists(f"{t}/web/index.html")  # sin PR no publica nada
s.viene_de_pr = lambda c_, r: True
assert s.main("comprobar") == 0 and not os.path.exists(f"{t}/web/index.html")
assert s.main("ejecutar") == 0
assert open(f"{t}/web/fontfly/descargas/FontFly-1.0.dmg", "rb").read() == dmg
assert open(f"{t}/web/index.html", "rb").read() == b"portada" and os.path.exists(f"{t}/web/fontfly/icono.png")
assert not os.path.exists(f"{t}/web/fontfly/app.js") and not os.path.exists(f"{t}/web/fontfly/descargas/otro.dmg")  # ni JS ni descargas del repo
assert "app.js" in open(f"{t}/est/registro.log").read()
assert not any("otro.dmg" in u or "app.js" in u for u in urls)
# Una ficha cambiada solo la sustituye si viene de PR; una descarga existente con otro contenido para todo.
open(f"{t}/web/fontfly/descargas/FontFly-1.0.dmg", "wb").write(b"otro")
otra()
assert s.main("ejecutar") == 1  # nunca sustituye una descarga
open(f"{t}/web/fontfly/descargas/FontFly-1.0.dmg", "wb").write(dmg)
otra()
assert s.main("ejecutar") == 0
# La ficha debe enlazar el fichero con su SHA-256, y la release debe dar ese SHA-256.
repo["fontfly/index.html"] = b"sin enlace"
otra()
assert s.main("ejecutar") == 1
repo["fontfly/index.html"] = f"descargas/FontFly-1.0.dmg {suma}".encode()
dmg = b"otro contenido"
os.remove(f"{t}/web/fontfly/descargas/FontFly-1.0.dmg"); otra()
assert s.main("ejecutar") == 1 and not os.path.exists(f"{t}/web/fontfly/descargas/FontFly-1.0.dmg")
# Líneas raras en VERSION.
for mala in ("fontfly 1.0 ../FontFly-1.0.dmg " + suma, "FontFly 1.0 FontFly-1.0.dmg " + suma, "fontfly 1.0 FontFly-2.0.dmg " + suma,
             "fontfly 1.0 FontFly-1.0.dmg " + suma[:-1]):
    repo["VERSION"] = (mala + "\n").encode(); otra()
    assert s.main("ejecutar") == 1, mala
# --- alcurnia: índice JSON y zips de paneles, mismo guion con otra configuración
assert not s.ruta_valida("paneles/indice.json") and s.MAX_DESCARGA == 50_000_000
assert not s.fichero_valido("paneles-1.0.zip", "1.0")  # soft no admite zips
t2 = tempfile.mkdtemp()
entorno = dict(os.environ)
os.environ.update(SOFT_CARPETA="Alcurnia/web/", SOFT_SITIO="alcurnia", SOFT_WEB=f"{t2}/web", SOFT_EST=f"{t2}/est",
                  SOFT_EXTENSIONES="json", SOFT_DESCARGAS_EXTRA="zip", SOFT_MAX_DESCARGA="100")
al = SourceFileLoader("alcurnia_web_auto2", os.path.join(aqui, "soft-web-auto")).load_module()
os.environ.clear(), os.environ.update(entorno)
assert al.fichero_valido("paneles-1.0.zip", "1.0") and not al.fichero_valido("paneles-1.0.zip", "2.0") and not al.fichero_valido("x-1.0.exe", "1.0")
assert al.ruta_valida("paneles/indice.json") == "json" and al.MAX_DESCARGA == 100 and not al.ruta_valida("paneles/x.sh")
zipb = b"zip de paneles"
zsuma = hashlib.sha256(zipb).hexdigest()
repo2 = {"VERSION": b"", "paneles/indice.json": b"{}"}


def bajar2(u):
    if u.endswith("/releases/download/paneles-1.0/paneles-1.0.zip"):
        return zipb
    clave = u.split("/Alcurnia/web/", 1)[1] if "/Alcurnia/web/" in u else ""
    if clave not in repo2:
        raise urllib.error.HTTPError(u, 404, "no", None, None)
    return repo2[clave]


al.bajar, al.commit_main, al.viene_de_pr = bajar2, (lambda: "b" * 40), (lambda c_, r: True)
al.arbol = lambda c: [(r, "x" + str(i)) for i, r in enumerate(repo2)]
otra2 = lambda: os.path.exists(f"{t2}/est/hecho") and os.remove(f"{t2}/est/hecho")
assert al.main("ejecutar") == 0 and open(f"{t2}/web/paneles/indice.json", "rb").read() == b"{}"  # VERSION vacío: solo la web
repo2["paneles/indice.json"] = b"{ roto"
otra2()
assert al.main("ejecutar") == 1 and open(f"{t2}/web/paneles/indice.json", "rb").read() == b"{}"  # un índice roto no se publica
def indice(**e):
    return json.dumps({k: {"fichero": f, "version": v, "fecha": "2026-12-30", "sha256": x} for k, (f, v, x) in e.items()}).encode()


repo2["paneles/indice.json"] = indice(actual=("paneles-1.0.zip", "1.0", zsuma))
repo2["VERSION"] = f"paneles 1.0 paneles-1.0.zip {zsuma}\n".encode()
otra2()
assert al.main("ejecutar") == 0 and open(f"{t2}/web/paneles/descargas/paneles-1.0.zip", "rb").read() == zipb
assert b"paneles-1.0.zip" in open(f"{t2}/web/paneles/indice.json", "rb").read()
bueno = open(f"{t2}/web/paneles/indice.json", "rb").read()
for malo in (indice(actual=("paneles-1.0.zip", "1.0", "0" * 64)),            # SHA-256 distinto al de VERSION
             indice(actual=("otro-1.0.zip", "1.0", zsuma)),                  # fichero que no está en VERSION
             indice(actual=("a/b-1.0.zip", "1.0", zsuma)),                   # nombre con barras
             b"{}",                                                          # el zip nuevo no se anuncia
             b'[1]', b'{"actual": "x"}'):                                    # estructura que no es la de la aplicación
    repo2["paneles/indice.json"] = malo
    otra2()
    assert al.main("ejecutar") == 1 and open(f"{t2}/web/paneles/indice.json", "rb").read() == bueno, malo
# Segunda versión: el índice nombra la nueva (actual) y la anterior (antiguo); VERSION conserva las dos
zb2 = b"zip 2"
zs2 = hashlib.sha256(zb2).hexdigest()
bajar2_antes = bajar2
al.bajar = lambda u: zb2 if u.endswith("/releases/download/paneles-2.0/paneles-2.0.zip") else bajar2_antes(u)
repo2["VERSION"] += f"paneles 2.0 paneles-2.0.zip {zs2}\n".encode()
repo2["paneles/indice.json"] = indice(actual=("paneles-2.0.zip", "2.0", zs2), antiguo=("paneles-1.0.zip", "1.0", zsuma))
otra2()
assert al.main("ejecutar") == 0 and os.path.exists(f"{t2}/web/paneles/descargas/paneles-2.0.zip")
# Tercera: el índice ya solo nombra dos y VERSION tiene tres líneas: sigue valiendo
zb3 = b"zip 3"
zs3 = hashlib.sha256(zb3).hexdigest()
al.bajar = lambda u: zb3 if u.endswith("/releases/download/paneles-3.0/paneles-3.0.zip") else (zb2 if u.endswith("paneles-2.0.zip") else bajar2_antes(u))
repo2["VERSION"] += f"paneles 3.0 paneles-3.0.zip {zs3}\n".encode()
repo2["paneles/indice.json"] = indice(actual=("paneles-3.0.zip", "3.0", zs3), antiguo=("paneles-2.0.zip", "2.0", zs2))
otra2()
assert al.main("ejecutar") == 0 and os.path.exists(f"{t2}/web/paneles/descargas/paneles-3.0.zip")

# La web mínima real de Alcurnia/web (portada, VERSION vacío, indice.json con {}) se publica entera el primer día
raiz = os.path.join(aqui, "..", "..", "Alcurnia", "web")
real = {}
for d, _, fs in os.walk(raiz):
    for f in fs:
        real[os.path.relpath(os.path.join(d, f), raiz)] = open(os.path.join(d, f), "rb").read()
assert real["VERSION"] == b"" and real["paneles/indice.json"].strip() == b"{}" and b"<h1>Alcurnia</h1>" in real["index.html"]
t3 = tempfile.mkdtemp()
entorno = dict(os.environ)
os.environ.update(SOFT_CARPETA="Alcurnia/web/", SOFT_SITIO="alcurnia", SOFT_WEB=f"{t3}/web", SOFT_EST=f"{t3}/est",
                  SOFT_EXTENSIONES="json", SOFT_DESCARGAS_EXTRA="zip")
re3 = SourceFileLoader("alcurnia_web_auto3", os.path.join(aqui, "soft-web-auto")).load_module()
os.environ.clear(), os.environ.update(entorno)
re3.bajar = lambda u: real[u.split("/Alcurnia/web/", 1)[1]] if u.split("/Alcurnia/web/", 1)[1] in real else (_ for _ in ()).throw(urllib.error.HTTPError(u, 404, "no", None, None))
re3.commit_main, re3.viene_de_pr = (lambda: "c" * 40), (lambda c_, r: True)
re3.arbol = lambda c: [(r, "y" + str(i)) for i, r in enumerate(real)]
assert re3.main("ejecutar") == 0
assert sorted(os.path.relpath(os.path.join(d, f), f"{t3}/web") for d, _, fs in os.walk(f"{t3}/web") for f in fs) == ["index.html", "paneles/indice.json"]
assert "README.md" in open(f"{t3}/est/registro.log").read()  # el README no se publica y se anota

# Otra carpeta del repo para otro sitio (alcurnia) con el mismo guion; valores no válidos, rechazados
assert s.CARPETA == "Soft/web/" and s.SITIO == "soft"
entorno = dict(os.environ)
os.environ.update(SOFT_CARPETA="Alcurnia/web/", SOFT_SITIO="alcurnia")
otro = SourceFileLoader("alcurnia_web_auto", os.path.join(aqui, "soft-web-auto")).load_module()
assert otro.CARPETA == "Alcurnia/web/" and otro.SITIO == "alcurnia"
for malo in ("../x/", "Alcurnia/web", "/Alcurnia/", "a b/"):
    os.environ["SOFT_CARPETA"] = malo
    try:
        SourceFileLoader("malo_web_auto", os.path.join(aqui, "soft-web-auto")).load_module()
        raise AssertionError(malo)
    except SystemExit:
        pass

# FlyFUSE para Mac: etiqueta de la release (flyfusemac) distinta de la carpeta de la web (flyfuse), con un quinto campo en VERSION.
ffb = b"dmg de flyfuse mac"
ffs = hashlib.sha256(ffb).hexdigest()
dmg, dmg0 = b"dmg de fontfly", dmg  # FontFly sigue como estaba
repo3 = {
    "VERSION": f"fontfly 1.0 FontFly-1.0.dmg {suma}\nflyfusemac 1.0 FlyFUSE-1.0.dmg {ffs} flyfuse\n".encode(),
    "fontfly/index.html": f"descargas/FontFly-1.0.dmg {suma}".encode(),
    "flyfuse/index.html": f"descargas/FlyFUSE-1.0.dmg {ffs}".encode(),
}
urls3 = []


def bajar3(u):
    urls3.append(u)
    if u.endswith("/releases/download/flyfusemac-1.0/FlyFUSE-1.0.dmg"):
        return ffb
    if u.endswith("/releases/download/fontfly-1.0/FontFly-1.0.dmg"):
        return dmg
    clave = u.split("/Soft/web/", 1)[1] if "/Soft/web/" in u else ""
    if clave not in repo3:
        raise urllib.error.HTTPError(u, 404, "no", None, None)
    return repo3[clave]


s.bajar = bajar3
s.arbol = lambda c: [(r, "c" + str(i)) for i, r in enumerate(repo3) if r != "VERSION"] + [("VERSION", "cv")]
otra()
assert s.main("ejecutar") == 0
assert open(f"{t}/web/flyfuse/descargas/FlyFUSE-1.0.dmg", "rb").read() == ffb  # carpeta flyfuse, no flyfusemac
assert not os.path.exists(f"{t}/web/flyfusemac") and open(f"{t}/web/fontfly/descargas/FontFly-1.0.dmg", "rb").read() == dmg
assert any(u.endswith("/releases/download/flyfusemac-1.0/FlyFUSE-1.0.dmg") for u in urls3)  # la release lleva la etiqueta
assert not any("/flyfuse-1.0/" in u for u in urls3)
# Sin quinto campo, todo igual que antes: la carpeta es el primer campo. Un quinto campo raro, o seis campos, paran.
for mala in (f"flyfusemac 1.0 FlyFUSE-1.0.dmg {ffs} Flyfuse", f"flyfusemac 1.0 FlyFUSE-1.0.dmg {ffs} flyfuse x", f"flyfusemac 1.0 FlyFUSE-1.0.dmg {ffs} ../x"):
    repo3["VERSION"] = (mala + "\n").encode(); otra()
    assert s.main("ejecutar") == 1, mala
# La ficha de la carpeta (no la de la etiqueta) es la que debe enlazar el fichero.
repo3["VERSION"] = f"flyfusemac 1.0 FlyFUSE-1.0.dmg {ffs} flyfuse\n".encode()
repo3["flyfuse/index.html"] = b"sin enlace"; otra()
assert s.main("ejecutar") == 1
dmg = dmg0
os.environ.clear(), os.environ.update(entorno)
print("TODO BIEN")
