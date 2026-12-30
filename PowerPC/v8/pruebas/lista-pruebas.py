#!/usr/bin/env python3
"""Junta las órdenes apuntadas por d8-falso en una lista plana para el G5: nombre, esperado, argumentos.
Uso: lista-pruebas.py carpeta-de-ordenes lista.tsv resultados-del-corredor.json..."""
import glob, json, os, re, sys
B = os.environ["G5V8"]; V = B + "/v8-oficial/"
esperado = {}
for r in sys.argv[3:]:
    d = json.load(open(r)); d = d[0] if isinstance(d, list) else d
    for t in d["results"]:
        esperado[t["name"]] = ",".join(t["expected"])      # el falso siempre acaba bien: lo que sale aquí espera fallar
vistas = {}
for f in glob.glob(sys.argv[1] + "/*"):
    p = open(f, errors="surrogateescape").read().rstrip("\n").replace(V, "").split("\t")[1:]
    js = [a for a in p if re.match(r"test/(mjsunit|wasm-spec-tests/tests|wasm-js/tests)/", a) and a != "test/mjsunit/mjsunit.js"]
    n = re.sub(r"^test/(mjsunit|wasm-spec-tests|wasm-js)/(tests/)?|(\.any)?\.m?js$", lambda m: m.group(1) + "/" if m.group(1) else "", js[-1]) if js else "?" + os.path.basename(f)
    vistas.setdefault((n, "\t".join(p)), 0); vistas[(n, "\t".join(p))] += 1
with open(sys.argv[2], "w", errors="surrogateescape") as o:
    for (n, p) in sorted(vistas):
        o.write("%s\t%s\t%s\n" % (n, esperado.get(n, "PASS"), p))
print(len(vistas), "órdenes;", sum(1 for (n, _) in vistas if esperado.get(n)), "esperan fallar;", sum(v > 1 for v in vistas.values()), "repetidas;", sum(n[0] == "?" for n, _ in vistas), "sin nombre")
