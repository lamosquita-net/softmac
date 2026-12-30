#!/usr/bin/env python3
"""Pone nombre a las pilas de las caídas. Uso: pilas.py d8-con-simbolos resultados.tsv [texto]"""
import bisect, collections, os, re, subprocess, sys
nm = os.environ["G5"] + "/cadena/bin/powerpc-apple-darwin9-nm"
s = sorted((int(l.split()[0], 16), l.split(None, 2)[2].strip()) for l in subprocess.run([nm, "-n", sys.argv[1]], capture_output=True, text=True).stdout.splitlines() if len(l.split()) >= 3 and l.split()[1] in "tT")
A = [a for a, _ in s]
def nombre(x):
    i = bisect.bisect_right(A, x) - 1
    return s[i][1] if i >= 0 else "?"
g = collections.defaultdict(list)
for l in open(sys.argv[2], errors="replace"):
    c = l.rstrip("\n").split("\t")
    if c[1] != "SENAL" or "Contradictory" in c[4] or (len(sys.argv) > 3 and sys.argv[3] not in c[4]): continue
    d = [nombre(int(x, 16)) for x in re.findall(r"d8 +0x([0-9a-f]+)", c[4])]
    d = subprocess.run(["c++filt", "-_"] + d, capture_output=True, text=True).stdout.split("\n") if d else []
    g[(c[2], tuple(x[:150] for x in d if x and "Fatal" not in x and "StackTrace" not in x))].append(c[0])
for (r, d), v in g.items():
    print("==", r, " ".join(v)); print("\n".join("     " + x for x in d))
