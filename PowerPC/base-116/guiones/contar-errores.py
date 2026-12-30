#!/usr/bin/env python3
"""Cuenta y agrupa los errores de una pasada con -k 0. Uso: contar-errores.py <registro de ninja>"""
import re, sys, collections
t = re.sub(r'\x1b\[[0-9;]*m', '', open(sys.argv[1], encoding='utf-8', errors='replace').read())
fallos = re.findall(r'^FAILED: (\S+)', t, re.M)
err = re.compile(r'^(\S+?):(\d+):(\d+): (?:fatal )?error: (.*)$', re.M)
unicos = {}; veces = collections.Counter()
for f, l, c, m in err.findall(t):
    f = re.sub(r'^(\.\./)+', '', f); unicos[(f, l, m)] = 1; veces[(f, l, m)] += 1
print(f'pasos fallidos: {len(fallos)}; errores: {sum(veces.values())}; distintos (fichero, línea y texto): {len(unicos)}')
def grupo(f):
    p = f.split('/')
    return '/'.join(p[:4]) if f.startswith('third_party/blink') else 'gen ' + '/'.join(p[1:4]) if p[0] == 'gen' else '/'.join(p[:2])
print('\nPasos fallidos por zona')
for k, n in collections.Counter('/'.join(x.split('/')[1:5] if x.startswith('obj/') else x.split('/')[:3]) for x in fallos).most_common(40): print(f'{n:6} {k}')
print('\nErrores distintos por fichero')
for k, n in collections.Counter(k[0] for k in unicos).most_common(60): print(f'{n:6} {k}')
print('\nErrores por texto (veces, sin nombres propios repetidos)')
tx = collections.defaultdict(lambda: [0, set()])
for (f, l, m), n in veces.items(): tx[m][0] += n; tx[m][1].add(f'{f}:{l}')
for m, (n, s) in sorted(tx.items(), key=lambda x: -x[1][0])[:80]: print(f'{n:6} {m}\n         ' + ' '.join(sorted(s)[:3]))
otros = [b for b in re.findall(r'^FAILED: .*?(?=^\[|\Z)', t, re.M | re.S) if not err.search(b)]
print(f'\nFallos sin error de compilador: {len(otros)}')
for b in otros[:20]: print('---', b[:200].replace('\n', ' '), '…', b[-900:])
