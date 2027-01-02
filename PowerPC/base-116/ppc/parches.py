#!/usr/bin/env python3
"""Cambios de código de Chromium para PowerPC y Leopard, un parche por tema.
  parches.py saca <src original> <src cambiado>       escribe parches/*.patch y comprueba que rehacen el árbol; falla si hay un cambio en otra parte
  parches.py pon <src>                                los aplica; no toca nada si alguno no entra
Los de aplicar.py (GN y cabeceras de compilación) no van aquí."""
import os, re, subprocess, sys, tempfile, shutil
AQUI = os.path.dirname(os.path.abspath(__file__)); DONDE = os.path.join(AQUI, "parches")
TEMAS = [("skia-leopard", ["third_party/skia", "skia"]), ("codecs-big-endian", ["third_party/ffmpeg", "third_party/libaom", "third_party/libvpx", "third_party/dav1d", "third_party/libpng", "third_party/pffft"]),
         ("angle-leopard", ["third_party/angle"]), ("blink-big-endian", ["third_party/blink", "brave/chromium_src/third_party/blink"]), ("media-leopard", ["media", "third_party/webrtc"]),
         ("ui-leopard", ["ui"]), ("gpu-leopard", ["gpu", "cc", "components/viz", "components/metal_util"]), ("crashpad-fuera", ["third_party/crashpad", "components/crash"]),
         ("device-content-leopard", ["device", "content", "sandbox", "services/device", "services/shape_detection", "components/system_media_controls", "printing", "components/metrics"]),
         ("boringssl-big-endian", ["third_party/boringssl/src"]), ("perfetto-big-endian", ["third_party/perfetto"]),
         ("quic-big-endian", ["net/third_party/quiche"]), ("net-leopard", ["net", "brave/net"]),
         ("mojo-leopard", ["mojo", "ipc", "crypto", "third_party/ipcz"]), ("base-leopard", ["base", "third_party/modp_b64", "chrome/browser/ui/webui/version"]),
         ("rust-cajas", ["third_party/rust", "brave/third_party/rust"]),
         ("pdfium-leopard", ["third_party/pdfium"]),
         ("otros", ["third_party/ocmock", "third_party/inspector_protocol", "third_party/sqlite", "third_party/skcms", "third_party/googletest", "third_party/highway", "third_party/distributed_point_functions", "third_party/tflite", "third_party/protobuf", "third_party/zlib", "third_party/libevent", "third_party/crc32c", "third_party/flac", "third_party/libsrtp", "third_party/snappy", "url", "testing", "services", "components"])]
# v8 y abseil los pone montar.sh, y su propio README comprueba las huellas; adblock y flyweb_g5, el README de rust/; lo demás no es código.
AJENOS = {"flyweb_g5", "brave/third_party/rust/adblock/v0_7/crate", "out", "v8", "third_party/abseil-cpp", "tools/clang/crashreports"}
def sobra(f): return f.endswith((".orig", ".rej", ".pyc")) or f == ".DS_Store"
def lee(p): return open(p, "rb").read()
def patch(src, f, *mas): return subprocess.run(["patch", "-p1", "-s", "-f", "-d", src, "-i", f, *mas], capture_output=True, text=True)
def pon(src):
    fs = [os.path.join(DONDE, f) for f in sorted(os.listdir(DONDE))]
    for f in fs:
        r = patch(src, f, "--dry-run")
        if r.returncode: sys.exit(f"no entra {f}\n{r.stdout}{r.stderr}")
    for f in fs: assert patch(src, f).returncode == 0, f
    print(len(fs), "parches puestos")
def igual(p, q):
    if os.path.islink(p) or os.path.islink(q): return os.path.islink(p) and os.path.islink(q) and os.readlink(p) == os.readlink(q)
    a = os.stat(p); b = os.stat(q)
    return (a.st_size, int(a.st_mtime)) == (b.st_size, int(b.st_mtime)) or (a.st_size == b.st_size and lee(p) == lee(q))
def olvidados(orig, src, conocidos):
    """Recorre los dos árboles: lo cambiado, nuevo o borrado que no está en ningún parche ni en aplicar.py."""
    r = []
    for uno, otro, compara in ((src, orig, True), (orig, src, False)):
        for d, ds, fs in os.walk(uno):
            rel = os.path.relpath(d, uno); rel = "" if rel == "." else rel + "/"
            fs += [x for x in ds if os.path.islink(os.path.join(d, x))]
            ds[:] = [x for x in ds if x not in (".git", "__pycache__") and rel + x not in AJENOS]
            for f in fs:
                if rel + f in conocidos or rel + f in AJENOS or f == ".git" or sobra(f): continue
                q = os.path.join(otro, rel + f)
                if not os.path.lexists(q) or (compara and not igual(os.path.join(d, f), q)): r.append(rel + f)
    return sorted(set(r))
def saca(orig, src):
    deaplicar = set(re.findall(r'^(?:cambia|pon)\("([^"]+)', open(os.path.join(AQUI, "aplicar.py")).read(), re.M))
    vistos = set(); os.makedirs(DONDE, exist_ok=True); tmp = tempfile.mkdtemp()
    for tema, raices in TEMAS:
        sale = b""; n = 0
        for raiz in raices:
            for d, ds, fs in os.walk(os.path.join(src, raiz)):
                ds[:] = sorted(x for x in ds if x != ".git" and os.path.relpath(os.path.join(d, x), src) not in AJENOS)
                for f in sorted(fs):
                    p = os.path.join(d, f); r = os.path.relpath(p, src); q = os.path.join(orig, r)
                    if r in vistos or r in deaplicar or os.path.islink(p) or sobra(f): continue
                    a = os.stat(p); b = os.stat(q) if os.path.exists(q) else None
                    if b and (a.st_size, int(a.st_mtime)) == (b.st_size, int(b.st_mtime)): continue
                    if b and lee(p) == lee(q): continue
                    vistos.add(r); n += 1
                    sale += subprocess.run(["diff", "-u", "--label", "a/" + r if b else "/dev/null", "--label", "b/" + r, q if b else "/dev/null", p], capture_output=True).stdout
                    if b: os.makedirs(os.path.dirname(os.path.join(tmp, r)), exist_ok=True); shutil.copy(q, os.path.join(tmp, r))
        f = os.path.join(DONDE, tema + ".patch")
        if sale: open(f, "wb").write(sale)
        print(f"{tema}: {n} ficheros")
    pon(tmp); mal = [r for r in vistos if lee(os.path.join(tmp, r)) != lee(os.path.join(src, r))]
    print(len(vistos), "ficheros rehechos,", len(mal), "mal", *mal)
    o = olvidados(orig, src, vistos | deaplicar)
    if o: print("CAMBIADOS Y SIN PARCHE (añadir su carpeta a TEMAS):", *o, sep="\n  ")
    # Un cambio a mano en un fichero de aplicar.py tampoco puede quedarse fuera (v8 no se mira: la pone montar.sh).
    t2 = tempfile.mkdtemp(); os.makedirs(os.path.join(t2, "v8/tools"))
    for r in deaplicar:
        os.makedirs(os.path.dirname(os.path.join(t2, r)), exist_ok=True)
        if os.path.exists(os.path.join(orig, r)): shutil.copy(os.path.join(orig, r), os.path.join(t2, r))   # los que pone nuevos no están
    subprocess.run([sys.executable, os.path.join(AQUI, "aplicar.py"), t2], check=True, capture_output=True)
    d = [r for r in sorted(deaplicar) if not r.startswith("v8/") and lee(os.path.join(t2, r)) != lee(os.path.join(src, r))]
    if d: print("CAMBIADOS A MANO Y NO EN aplicar.py:", *d, sep="\n  ")
    sys.exit(bool(mal or o or d))
if sys.argv[1] == "pon": pon(sys.argv[2])
else: saca(*sys.argv[2:4])
