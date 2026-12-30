#!/usr/bin/env python3
# Órdenes apuntadas por el d8 de mentira -> lista para correr-lista.py, con rutas relativas y semilla fija. Uso: lista-test262.py ordenes r262.json raiz > lista.tsv
import json, os, re, sys
d, rj, raiz = sys.argv[1:4]; raiz = os.path.abspath(raiz) + "/"
def limpia(a): return ["--random-seed=1" if x.startswith("--random-seed") else x.replace(raiz, "") for x in a]
def clave(a):
    js = [x for x in a if "data/test/" in x]
    n = "test262/" + js[-1].split("data/test/")[1][:-3] if js else None
    return n, " strict" if "--use-strict" in a else ""
r = json.load(open(rj)); r = r[0] if isinstance(r, list) else r
esp = {}
lee = lambda v: eval(v) if isinstance(v, str) else v
for x in r["results"]:
    a = limpia(lee(x["flags"])); esp["\t".join(a)] = ",".join(lee(x["expected"]))
vistos = {}; raros = 0
for f in os.listdir(d):
    c = open(os.path.join(d, f)).read().rstrip("\n").split("\t")[1:]; a = limpia(c); n, m = clave(a)
    if not n: raros += 1; continue
    linea = "\t".join(a)
    if linea in vistos: continue
    k = n + m
    vistos[linea] = (k, esp.get(linea, "PASS"))
nombres = {}
for l, (k, e) in sorted(vistos.items(), key=lambda t: t[1][0]):
    nombres[k] = nombres.get(k, 0) + 1
    print("\t".join([k + ("" if nombres[k] == 1 else " #%d" % nombres[k]), e, l]))
print(len(vistos), "órdenes;", raros, "sin prueba;", sum(1 for v in nombres.values() if v > 1), "nombres repetidos", file=sys.stderr)
