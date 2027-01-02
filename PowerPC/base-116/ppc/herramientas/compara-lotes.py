"""Compara lotes de pruebas del G5 prueba a prueba. Uso: compara-lotes.py <nuevo.tgz> <referencia.tgz>...
En cada tgz, la repesca (suelto-*.txt) manda sobre los trozos: se ejecutó después."""
import collections, os, re, sys, tarfile
L = re.compile(r'^\[\d+/\d+\] ([\w./]+) \((.*)\)\s*$')
F = re.compile(r'^\[  FAILED  \] ([\w./]+?)(?:, where .*)? \(\d+ ms\)')
def lee(f):
    d = {}; t = tarfile.open(f)
    ms = [m for m in t.getmembers() if re.search(r'_unittests(-\d+)?\.txt$', m.name)]
    ms.sort(key=lambda m: 'suelto' in m.name or 'repesca/' in m.name)
    for m in ms:
        p = re.search(r'(\w+_unittests)', os.path.basename(m.name)).group(1).replace('suelto-', '')
        mal = set()
        for l in t.extractfile(m).read().decode('utf8', 'replace').split('\n'):
            y = F.match(l)   # el lanzador escribe un fallo como «(0 ms)»: el resultado está en esta línea, antes que la suya
            if y: mal.add(y.group(1)); continue
            x = L.match(l)
            if not x: continue
            r = x.group(2); r = 'FALLA' if x.group(1) in mal else 'bien' if re.fullmatch(r'\d+ ms', r) else 'FALLA' if r.startswith('FAIL') else r.split(' ')[0]
            d[(p, x.group(1))] = r
    return d
n = lee(sys.argv[1])
def cifras(d):
    c = collections.defaultdict(collections.Counter)
    for (p, _), r in d.items(): c[p][r] += 1
    for p in sorted(c): print('  %-32s %5d de %5d  %s' % (p, c[p]['bien'], sum(c[p].values()), {k: v for k, v in c[p].items() if k != 'bien'}))
    print('  total', sum(x['bien'] for x in c.values()), 'de', len(d))
print(sys.argv[1]); cifras(n)
for f in sys.argv[2:]:
    v = lee(f); print('\n== contra', f); cifras(v); ps = {p for p, _ in n}
    k = [x for x in v if x[0] in ps]
    for tit, s in (('PEOR', [x for x in k if v[x] == 'bien' and n.get(x, 'sin ejecutar') != 'bien']), ('mejor', [x for x in k if v[x] != 'bien' and n.get(x) == 'bien']),
                   ('cambia el fallo', [x for x in k if v[x] != 'bien' and n.get(x) not in ('bien', v[x])]), ('nuevas', [x for x in n if x not in v and x[0] in {p for p, _ in v}])):
        print(' %s: %d' % (tit, len(s)))
        for x in sorted(s)[:80]: print('    %s %s: %s -> %s' % (x[0], x[1], v.get(x, '-'), n.get(x, 'sin ejecutar')))
