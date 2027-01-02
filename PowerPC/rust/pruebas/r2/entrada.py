#!/usr/bin/env python3
"""Prepara la entrada de R2, la misma para Intel y para el G5.

  entrada.py <carpeta con los .zip de la release «shields»> <requests.json de brave/adblock-rust> <salida>

Salida: defecto.txt y adicional.txt (los dos motores de la 1.15.2), recursos.json, peticiones.tsv (tipo, página, URL), sitios.txt y nombres.txt.
"""
import glob, json, os, re, sys, zipfile
from urllib.parse import urlsplit
zips, banco, sal = sys.argv[1:4]; os.makedirs(sal, exist_ok=True)
saca = lambda z, f: zipfile.ZipFile(f"{zips}/{z}.zip").read(f).decode("utf-8")
defecto = saca("defecto", "list.txt")
# AdBlockFiltersProviderManager junta en un solo motor la lista de primera parte y las regionales activas. Aquí, las cuatro.
adicional = "\n".join([saca("primera-parte", "list.txt")] + [saca(os.path.basename(z)[:-4], "list.txt") for z in sorted(glob.glob(zips + "/lista-*.zip"))])
open(sal + "/defecto.txt", "w", newline="").write(defecto); open(sal + "/adicional.txt", "w", newline="").write(adicional)
open(sal + "/recursos.json", "w", newline="").write(saca("recursos", "resources.json"))

# 1. Peticiones de páginas de verdad: el banco de pruebas de adblock-rust, con los nombres de tipo que da ad_block_engine.cc.
TIPO = {"image": "image", "script": "script", "xhr": "xhr", "stylesheet": "stylesheet", "font": "font", "other": "other", "fetch": "xhr", "media": "media", "texttrack": "media", "eventsource": "xhr", "manifest": ""}
pet, vistas = [], set()
def pon(t, pag, url):
    k = f"{t}\t{pag}\t{url}"
    if k not in vistas and not re.search(r"[\t\r\n]", pag + url): vistas.add(k); pet.append(k)
for l in open(banco, encoding="utf-8"):
    d = json.loads(l); t = TIPO.get(d["cpt"]) if d["cpt"] != "document" else ("main_frame" if d["url"] == d["frameUrl"] else "sub_frame")
    pon(t, d["frameUrl"], d["url"])
reales = len(pet)
# 2. Una petición hecha a la medida de cada regla de red: así se usan todas, también las expresiones regulares.
OPC = {"script": "script", "image": "image", "stylesheet": "stylesheet", "css": "stylesheet", "xmlhttprequest": "xhr", "xhr": "xhr", "subdocument": "sub_frame", "frame": "sub_frame", "font": "font", "media": "media",
       "object": "object", "other": "other", "ping": "ping", "document": "main_frame", "doc": "main_frame", "popup": "main_frame", "websocket": "other", "csp": "sub_frame"}
clases, ids, sitios = [], [], []
for l in (defecto + "\n" + adicional).split("\n"):
    l = l.strip()
    if not l or l[0] in "![": continue
    m = re.match(r"^(.*?)#@?(?:\?|\$|\+)?#(.*)$", l)
    if m and not l.startswith(("|", "@@", "/")):
        if m[1]: sitios.append(next((h for h in m[1].split(",") if not h.startswith("~")), ""))
        else: (clases if m[2][:1] == "." else ids).extend(re.findall(r"^[.#]([\w-]+)", m[2]))
        continue
    r = l[2:] if l.startswith("@@") else l; opc = []
    if "$" in r and not (r.startswith("/") and r.endswith("/")): r, o = r.rsplit("$", 1); opc = re.split(r",(?![^(]*\))", o)
    t, pag = "script", "https://pagina-de-prueba.com/"
    for o in opc:
        if o in OPC: t = OPC[o]
        if o.startswith(("domain=", "from=")):
            h = [x for x in o.split("=", 1)[1].split("|") if x and x[0] not in "~/"]
            if h: pag = "https://" + h[0].replace(".*", ".com") + "/"
        if o in ("~third-party", "1p", "first-party"): pag = None
    if r.startswith("/") and r.endswith("/") and len(r) > 2:   # expresión regular: se intenta sacar un texto que encaje
        u = re.sub(r"\\[dw]\{?\d*,?(\d*)\}?[+*]?", lambda m: "7" * min(int(m[1] or 4), 24), r[1:-1]); u = re.sub(r"\[[^\]]*\](\{(\d+)[^}]*\}|[+*?])?", lambda m: "a" * min(int(m[2] or 3), 40), u)
        u = re.sub(r"\(\?[:!=]|[()^$?+*]|\{[^}]*\}", "", u).replace("\\", "").split("|")[0]
        u = u if u.startswith("http") else "https://ejemplo.net/" + u.lstrip("/")
    else:
        anclado = r.startswith("||"); u = r.strip("|").replace("*", "x").replace("^", "/")
        if anclado: u = "https://" + u
        elif not re.match(r"^(https?|wss?|data|blob):", u): u = "https://ejemplo.net/" + u.lstrip("/")
    if pag is None: pag = "https://" + (urlsplit(u).hostname or "x.com") + "/" if "[" not in u else "https://x.com/"
    pon(t, pag, u)
deregla = len(pet) - reales
# 3. Casos raros.
for u in ["https://EJEMPLO.com:8443/Ads/Banner.JS?X=1#frag", "https://ñandú.es/publicidad/año.js", "https://xn--and-6ma2c.es/ads.js", "https://usuario:clave@ads.example.com/x", "http://192.168.1.1/ads/", "http://[2001:db8::1]/ad.js",
          "data:text/javascript,alert(1)", "blob:https://example.com/123-456", "wss://stream.example.com/ads", "https://doubleclick.net./x", "https://a.b.c.d.e.f.doubleclick.net/%C3%B1/%E2%82%AC?utm_source=ñ&fbclid=1&gclid=2",
          "https://example.com/" + "ads-" * 3000, "https://example.com/?" + "&".join(f"utm_{i}=v{i}" for i in range(500)), "about:blank", "https:///", "https://localhost/ads.js", "https://co.uk/ads.js", "https://sitio.github.io/ads.js", "https://otro.github.io/ads.js"]:
    for t in ("script", "image", "main_frame", "sub_frame", "xhr", "ping", ""):
        for p in ("https://example.com/", "https://sitio.github.io/", "https://www.ñandú.es/", "", "file:///tmp/x.html"): pon(t, p, u)
open(sal + "/peticiones.tsv", "w", encoding="utf-8", newline="").write("\n".join(pet) + "\n")
# 4. Ocultación: todas las páginas del banco y una de cada doce de las que tienen regla propia; clases e identificadores, de las listas y otros inventados.
paginas = {urlsplit(k.split("\t")[1]).hostname for k in pet[:reales]}
propias = sorted({s.replace(".*", ".com") for s in sitios if re.fullmatch(r"[\w.*-]+", s)})
h = sorted({x for x in paginas if x} | set(propias[::12]) | {"www.youtube.com", "elpais.com", "www.google.es", "twitter.com", "ñandú.es"})
open(sal + "/sitios.txt", "w", encoding="utf-8").write("\n".join(h) + "\n")
n = ["." + x for x in sorted(set(clases))] + ["#" + x for x in sorted(set(ids))] + [f".inventada-{i}" for i in range(500)] + [f"#inventado{i}" for i in range(500)]
open(sal + "/nombres.txt", "w", encoding="utf-8").write("\n".join(n) + "\n")
print(f"peticiones: {reales} del banco, {deregla} de las reglas, {len(pet) - reales - deregla} casos raros; sitios: {len(h)}; clases e identificadores: {len(n)}")
