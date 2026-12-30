#!/usr/bin/env python3
"""Reparte lo que no sale bien entre causas. Uso: causas.py salida.tsv resultados.tsv...  Lo que no encaja en ninguna regla queda «SIN CLASIFICAR»."""
import collections, re, sys
R = [  # (causa, expresión sobre "nombre TAB resultado TAB texto"); manda la primera que encaje
 ("opción que esta compilación no tiene", r"Contradictory value|--liftoff-only|conflicts with explicit"),
 ("sin SIMD", r"SIMD unsupported|spec-tests/(relaxed-)?simd|/regress-10309\t"),
 ("la prueba lee la memoria del typed array desde C++ sin darle la vuelta", r"fast-api-sequences"),
 ("typed arrays en big-endian", r"must be run on a little-endian|wasm/(asm-wasm-heap|atomic-wait-multi-memory|atomics|atomics-memory64|compiled-module-serialization|futex|import-memory|imported-dataview|indirect-tables|instance-gc|instantiate-module-basic|lazy-compilation|memory64)\t"),
 ("atómicos wasm de 8 y 16 bits (instrucción ilegal)", r"\tSENAL.*signal 4 "),
 ("atómicos wasm de 64 bits (sin hacer)", r"/(regress-(1079449|14116|14118|14171|1519091|329706236|crbug-1520311)|atomics64-stress|regress-crbug-1513580)\t"),
 ("textos de wasm (stringref), sin hacer en big-endian", r"wasm/stringref"),
 ("JSPI, sin portar a 32 bits", r"wasm/stack-switching"),
 ("NaN señalizador que no se silencia", r"spec-tests/(f32|f64|conversions)\t|float-constant-folding"),
 ("desnormales: no se pueden apagar", r"denormals"),
 ("la prueba exige Liftoff", r"code-flushing|enter-and-leave-debug|serialization-with-compilation-hints\t"),
 ("espacio para código o memoria de 32 bits", r"maximum wasm code space|JavaScript out of memory"),
 ("cambio propio de Node", r"es6/iterator-prototype|exception/constructor"),
 ("inestable según la propia V8", r"array-literal-feedback"),
 ("resumen del módulo wasm distinto en big-endian (inofensivo)", r"wasm/stack\t"),
 ("la prueba espera caerse", r"verify-check-false"),
 ("tiempo", r"\tTIEMPO\t"),
]
g = collections.OrderedDict((c, []) for c, _ in R + [("SIN CLASIFICAR", "")]); tot = collections.Counter()
for f in sys.argv[2:]:
    for l in open(f, errors="replace"):
        n, e, r, s, k = l.rstrip("\n").split("\t"); tot[e] += 1
        if e.startswith("BIEN") or e == "FALLO-ESPERADO": continue
        t = "%s\t%s\t%s" % (n, e, k)
        g[next((c for c, x in R if re.search(x, t)), "SIN CLASIFICAR")].append((n, e, r, re.sub(r"\s+", " ", k)[:160]))
print(sum(tot.values()), dict(tot))
with open(sys.argv[1], "w") as o:
    for c, v in g.items():
        print("%4d  %s%s" % (len(v), c, "" if len(v) > 8 else ": " + " ".join(x[0].split("/", 1)[1] for x in v)))
        for x in sorted(v): o.write("\t".join((c,) + x) + "\n")
