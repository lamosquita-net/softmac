#!/usr/bin/env python3
"""Pasa al formato de brave-core (patches/) los cambios de un árbol montado y comprueba que lo reproducen.
Uso: V8ORIG=<V8 13.6 sin parches> sacar-parches.py <src de control> <src cambiado> <brave-core> <carpeta de trabajo nueva>
La base de cada fichero es la original de Chromium: la del árbol con el parche de brave-core, si lo hay, deshecho."""
import os, re, subprocess, sys
ctl, src, brave, tmp = map(os.path.abspath, sys.argv[1:5])
REPOS = ('v8', 'third_party/pdfium')
def git(d, *a, **k): return subprocess.run(['git', '-C', d, *a], check=True, capture_output=True, **k).stdout
def lee(p): return open(p, 'rb').read()
nuevos = {'gin', 'third_party/blink', 'extensions', 'third_party/pdfium', 'content'}
cambiados = []
for raiz in sorted(nuevos):
    for d, _, fs in os.walk(os.path.join(src, raiz)):
        for f in fs:
            p = os.path.join(d, f); r = os.path.relpath(p, src); q = os.path.join(ctl, r)
            if os.path.islink(p) or not os.path.exists(q): continue
            a, b = os.stat(p), os.stat(q)
            if (a.st_size, int(a.st_mtime)) != (b.st_size, int(b.st_mtime)) and lee(p) != lee(q): cambiados.append(r)
cambiados += ['v8/BUILD.gn', 'v8/src/objects/elements.cc']
os.makedirs(tmp); mal = 0
for r in cambiados:
    repo = next((x for x in REPOS if r.startswith(x + '/')), '')
    rel = r[len(repo) + 1:] if repo else r
    pat = os.path.join(brave, 'patches', repo, rel.replace('/', '-') + '.patch')
    w = os.path.join(tmp, r.replace('/', '-')); f = os.path.join(w, rel); os.makedirs(os.path.dirname(f)); git(w, 'init', '-q')
    if repo == 'v8':  # no hay control de esta versión: la original va en V8ORIG
        orig = lee(os.path.join(os.environ['V8ORIG'], rel))
    else: orig = lee(os.path.join(ctl, r))
    open(f, 'wb').write(orig)
    if os.path.exists(pat) and repo != 'v8': git(w, 'apply', '-R', '--ignore-whitespace', pat)
    git(w, 'add', '-A'); git(w, '-c', 'user.name=x', '-c', 'user.email=x@x', 'commit', '-qm', 'x')
    open(f, 'wb').write(lee(os.path.join(src, r)))
    dif = git(w, 'diff', '--src-prefix=a/', '--dst-prefix=b/', '--full-index')
    os.makedirs(os.path.dirname(pat), exist_ok=True); ya = os.path.exists(pat); open(pat, 'wb').write(dif)
    git(w, 'checkout', '-q', '.'); git(w, 'apply', pat)
    ok = lee(f) == lee(os.path.join(src, r)); mal += not ok
    print('bien' if ok else 'MAL ', 'rehecho' if ya else 'nuevo  ', os.path.relpath(pat, brave))
print(len(cambiados), 'ficheros;', mal, 'mal'); sys.exit(mal > 0)
