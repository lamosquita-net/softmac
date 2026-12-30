#!/usr/bin/python
# -*- coding: utf-8 -*-
# Corredor de pruebas de V8 para el G5 (vale Python 2.5 y 3). Dentro de v8/ (con test/ y tools/):
#   python correr-lista.py ruta/d8 lista.tsv resultados.tsv [-t segundos] [-j procesos] [-x "opciones extra de d8"] [-p trozo/total] [-f texto]
# Reanudable: lo que ya está en resultados.tsv no se repite. Una línea por prueba: nombre, resultado, código, segundos, cola de la salida.
import os, re, signal, subprocess, sys, tempfile, time
a = sys.argv[1:]
def op(k, d):
    if k in a:
        i = a.index(k); v = a[i + 1]; del a[i:i + 2]; return v
    return d
limite = float(op("-t", "120")); nproc = int(op("-j", "2")); extra = op("-x", "").split(); trozo = op("-p", "0/1").split("/"); filtro = op("-f", "")
def entorno(args):   # como el corredor de V8: "// Environment Variables: TZ=Asia/Seoul LC_ALL=de" en la prueba
    e = dict(os.environ)
    for f in args:
        if f.startswith("test/") and f.endswith(".js") and not f.endswith("mjsunit.js"):
            for l in re.findall(r"//\s+Environment Variables:(.*)", open(f, "rb").read().decode("latin-1")):
                for v in l.split(): e.update([str(v).split("=", 1)])
    return e
d8, lista, res = os.path.abspath(a[0]), a[1], a[2]
hechas = {}
if os.path.exists(res):
    for l in open(res): hechas[l.split("\t")[0]] = 1
cola = []; i = 0
for l in open(lista):
    c = l.rstrip("\n").split("\t"); i += 1
    if i % int(trozo[1]) == int(trozo[0]) and filtro in c[0] and c[0] not in hechas: cola.append(c)
total = len(cola); print("%d pruebas por correr" % total); sys.stdout.flush()
out = open(res, "a"); vivas = []; n = 0; cuenta = {}; ini = time.time()
while cola or vivas:
    while cola and len(vivas) < nproc:
        c = cola.pop(0); t = tempfile.TemporaryFile()
        p = subprocess.Popen([d8] + extra + c[2:], stdin=open("/dev/null"), stdout=t, stderr=subprocess.STDOUT, preexec_fn=os.setsid, env=entorno(c[2:]))
        vivas.append((c, p, t, time.time()))
    time.sleep(0.01)
    for v in vivas[:]:
        c, p, t, t0 = v; r = p.poll(); s = time.time() - t0; fuera = False
        if r is None:
            if s < limite: continue
            fuera = True
            try: os.killpg(p.pid, signal.SIGKILL)
            except OSError: pass
            r = p.wait()
        t.seek(0); txt = t.read(); t.close(); vivas.remove(v)
        if not isinstance(txt, str): txt = txt.decode("latin-1")
        if fuera: e = "TIEMPO"
        elif r < 0: e = "SENAL"
        elif "malloc: ***" in txt: e = "MALLOC"
        elif r == 0: e = "BIEN"
        else: e = "FALLO"
        if e == "FALLO" and "FAIL" in c[1]: e = "FALLO-ESPERADO"
        if e == "BIEN" and c[1] != "PASS" and "PASS" not in c[1]: e = "BIEN-INESPERADO"
        k = ""
        if not e.startswith("BIEN"):
            k = txt[:700]
            if len(txt) > 1500: k += " [...] " + txt[-800:]
            elif len(txt) > 700: k = txt
        k = k.replace("\t", " ").replace("\r", "").replace("\n", " | ")
        out.write("%s\t%s\t%d\t%.2f\t%s\n" % (c[0], e, r, s, k)); out.flush()
        cuenta[e] = cuenta.get(e, 0) + 1; n += 1
        if n % 200 == 0: print("%d/%d %.0f s %s" % (n, total, time.time() - ini, cuenta)); sys.stdout.flush()
print("FIN %d pruebas, %.0f s, %s" % (n, time.time() - ini, cuenta))
