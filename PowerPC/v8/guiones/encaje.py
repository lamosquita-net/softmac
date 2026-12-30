#!/usr/bin/env python3
"""encaje.py arbol serie: cuántos trozos de cada parche entran, fichero a fichero, con los anteriores ya puestos (lo que entre).
Usa `git apply --reject`. Cuenta como «no entra» cualquier trozo sin confirmar, no solo los que se anuncian como rechazados."""
import glob, os, re, subprocess, sys, tempfile
arbol, serie = sys.argv[1:3]
t = tempfile.mkdtemp(prefix="encaje"); subprocess.check_call(["cp", "-Rc", arbol + "/v8", t + "/v8"])
env = dict(os.environ, GIT_CEILING_DIRECTORIES="/", GIT_DIR="/nonexistent")
T = M = A = 0; porf = {}
for p in sorted(glob.glob(serie + "/00*.patch")):
    if os.path.basename(p).startswith("0000"): continue
    s = open(p, errors="surrogateescape").read(); tot = mal = 0
    for trozo in re.split(r"(?m)^(?=diff --git )", s)[1:]:
        trozo = re.sub(r"(?ms)^-- \n.*\Z", "", trozo)
        f = re.search(r"^\+\+\+ b/(\S+)", trozo, re.M); f = f.group(1) if f else "?"
        n = len(re.findall(r"(?m)^@@", trozo)); tot += n
        if not os.path.exists(t + "/" + f) and "new file" not in trozo: m = n
        else:
            env2 = {k: v for k, v in env.items() if k != "GIT_DIR"}
            r = subprocess.run(["git", "apply", "--reject", "-C2", "-"], input=trozo.encode(errors="surrogateescape"), cwd=t, env=env2, capture_output=True)
            e = r.stderr.decode(errors="replace"); ok = len(re.findall(r"Hunk #\d+ applied cleanly|Hunk #\d+ succeeded", e))
            m = 0 if r.returncode == 0 else len(re.findall(r"Rejected hunk #", e)) or n
        mal += m; porf[f] = porf.get(f, 0) + m
    ab = "abseil" in os.path.basename(p); T += tot; M += mal; A += mal if ab else 0
    if mal: print("%-62s %3d %3d" % (os.path.basename(p)[:60], tot, mal))
print("TOTAL %d trozos; no entran %d (abseil %d, en conflicto %d)" % (T, M, A, M - A))
for f, m in sorted(porf.items(), key=lambda x: -x[1])[:16]: print("  %3d %s" % (m, f)) if m else None
