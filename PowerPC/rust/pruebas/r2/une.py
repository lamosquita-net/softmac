#!/usr/bin/env python3
"""Compila r2.cc y el wrapper.cc de brave-core con las opciones que usa GN para adblock_rust_ffi, y los une a la biblioteca de Rust y a base, url y net.
Solo lee de la carpeta de GN; todo lo que escribe va a la salida.
  une.py <src> <out/carpeta> <r2.cc> <carpeta de trabajo> <programa> <libr2.a> [lo que va delante de Rust...]
Con R2_CAPA=fichero.cc añade esa capa."""
import os, re, shlex, subprocess, sys
src, out, r2, obra, prog, rust, *delante = sys.argv[1:]; out = os.path.join(src, out); os.makedirs(obra, exist_ok=True)
lee = lambda f: open(os.path.join(out, f), errors="replace").read()
var = lambda t, n: (re.search(rf"^{n} = ?(.*)$", t, re.M) or [0, ""])[1].replace("$ ", " ")
regla = lambda n: re.search(rf"^rule {n}\n  command = (.*)$", lee("toolchain.ninja"), re.M)[1]
ffi, url = lee("obj/brave/components/adblock_rust_ffi/ffi.ninja"), lee("obj/url/url_unittests.ninja")
def orden(c, d): return [x for x in shlex.split(re.sub(r"\$\{(\w+)\}", lambda m: d.get(m[1], ""), c)) if not x.endswith("redirect_cc")]
def corre(c): r = subprocess.run(c, cwd=out); r.returncode and sys.exit(f"FALLO: {' '.join(c)[:400]}")
d = {n: var(ffi, n) for n in ("defines", "include_dirs", "cflags", "cflags_cc")}
f = [("wrapper", "../../brave/components/adblock_rust_ffi/src/wrapper.cc"), ("r2", os.path.abspath(r2))] + ([("capa", os.path.abspath(os.environ["R2_CAPA"]))] if os.environ.get("R2_CAPA") else [])
mios = []
for n, c in f:
    o = os.path.abspath(f"{obra}/{n}.o"); mios.append(o)
    corre(orden(regla("cxx"), {**d, "in": shlex.quote(c), "out": shlex.quote(o)}) + [f"-ffile-prefix-map={os.path.dirname(os.path.abspath(r2))}=r2", "-Wno-unused-parameter"])
# Lo que une url_unittests, sin sus pruebas, más net. Lo que no se usa se cae con -dead_strip.
enlace = [l for l in url.splitlines() if re.match(r"build .*: link ", l)][0].split(": link", 1)[1].split(" || ")[0].replace("|", " ").split()
cosas = [x for x in enlace if x.endswith((".o", ".a")) and not re.search(r"unittest|/test|test_|gtest|gmock|testing/|/mojo|ipc|libxml|perftest", x)]
capas = {"ldflags": var(url, "  ldflags"), "libs": var(url, "  libs"), "frameworks": var(url, "  frameworks")}
enlazador = [x for x in orden(regla("link"), {"ldflags": capas["ldflags"]})]
i = enlazador.index("-o"); enlazador = enlazador[:i]
enlazador = [x for x in enlazador if not x.startswith("TOOL_VERSION") and x != "-Wl,-fatal_warnings"]
rsp = os.path.abspath(f"{obra}/enlace.rsp")
open(rsp, "w").write("\n".join(shlex.quote(x) for x in mios + cosas + ["obj/net/libnet.a"] + delante + [os.path.abspath(rust)] + shlex.split(capas["frameworks"]) + shlex.split(capas["libs"])))
corre(enlazador + ["-o", os.path.abspath(prog), "@" + rsp])
