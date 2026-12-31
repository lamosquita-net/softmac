#!/usr/bin/env python3
# Batería de escritura sobre una carpeta montada (GPL 2 o posterior).
#   escribe.py hacer carpeta esperado.json     |  escribe.py mirar carpeta esperado.json
import sys, os, json, hashlib, random, mmap, threading, shutil, subprocess, errno, time
Q, R, J = sys.argv[1:4]; ok = mal = 0
def h(b): return hashlib.sha256(b).hexdigest()
def lee(p):
    with open(p, 'rb') as f: return f.read()
def todo():
    r = {}
    for d, ds, fs in os.walk(R):
        ds[:] = [x for x in ds if not x.startswith('.') and not (d == R and x == 'lost+found')]; k = os.path.relpath(d, R)
        if k != '.': r[k + '/'] = [0, '', 0]
        for n in fs:
            if n.startswith('._'): continue
            p = os.path.join(d, n); b = lee(p); r[os.path.relpath(p, R)] = [len(b), h(b), int(os.stat(p).st_mtime)]
    return r
if Q == 'mirar':
    e = json.load(open(J)); r = todo(); m = [k for k in sorted(set(e) | set(r)) if e.get(k) != r.get(k)]
    for k in m[:8]: print('   distinto:', k, e.get(k), r.get(k))
    print('%s: %d entradas, %d distintas' % ('BIEN' if not m else 'MAL', len(r), len(m))); sys.exit(bool(m))
S = {}                                    # lo que tiene que haber: ruta -> bytes
def P(n): return os.path.join(R, n)
def c(nombre, f):
    global ok, mal
    try: v = f(); v = True if v is None else v
    except Exception as x: v = False; nombre += ' (%s línea %s)' % (x, x.__traceback__.tb_next.tb_lineno if x.__traceback__.tb_next else '?')
    ok += bool(v); mal += not v; print(('BIEN ' if v else 'MAL  ') + nombre, flush=True)
def pon(n, b):
    with open(P(n), 'wb') as f: f.write(b)
    S[n] = b
def igual(*ns): return all(lee(P(n)) == S[n] for n in ns)
az = random.Random(7); rb = az.randbytes
def tam():
    for t in (0, 1, 511, 512, 700, 4095, 4096, 4097, 65536, 1000003): pon('t%d' % t, rb(t))
    return igual(*['t%d' % t for t in (0, 1, 511, 512, 700, 4095, 4096, 4097, 65536, 1000003)])
def anade():
    b = b''; pon('anade', b)
    for i in range(60):
        x = rb(az.randrange(1, 9000)); b += x
        with open(P('anade'), 'ab') as f: f.write(x)
    S['anade'] = b; return igual('anade')
def salteado():
    b = bytearray(3 << 20); fd = os.open(P('salteado'), os.O_RDWR | os.O_CREAT); t = 0
    for i in range(250):
        o = az.randrange(0, 3 << 20); x = rb(min(az.randrange(1, 40000), (3 << 20) - o)); os.pwrite(fd, x, o); b[o:o+len(x)] = x; t = max(t, o + len(x))
        if i % 60 == 59: os.fsync(fd)
    os.close(fd); S['salteado'] = bytes(b[:t]); return igual('salteado')
def hueco():
    fd = os.open(P('hueco'), os.O_RDWR | os.O_CREAT); os.pwrite(fd, b'fin', 5000001); os.close(fd); S['hueco'] = bytes(5000001) + b'fin'; return igual('hueco')
def corta():
    b = rb(300000); pon('corta', b)
    for t in (100001, 250000, 4097, 9000, 0, 12345):
        os.truncate(P('corta'), t); b = b[:t] + bytes(max(0, t - len(b)))
        if lee(P('corta')) != b: return False
    S['corta'] = b
def mapa():
    b = bytearray(rb(200000)); pon('mapa', bytes(b)); f = open(P('mapa'), 'r+b'); m = mmap.mmap(f.fileno(), 0); m[70000:70010] = b'0123456789'; m[199999:200000] = b'z'; m.flush(); m.close(); f.close()
    b[70000:70010] = b'0123456789'; b[199999:200000] = b'z'; S['mapa'] = bytes(b); return igual('mapa')
def dos():
    A, B = rb(12 << 20), rb(12 << 20)
    def w(n, b):
        with open(P(n), 'wb', 0) as f:
            for i in range(0, len(b), 100000): f.write(b[i:i+100000])
    t = [threading.Thread(target=w, args=x) for x in (('par1', A), ('par2', B))]; [x.start() for x in t]; [x.join() for x in t]; S['par1'], S['par2'] = A, B; return igual('par1', 'par2')
def borrado_abierto():
    b = rb(500000); pon('abierto', b); f = open(P('abierto'), 'rb'); os.unlink(P('abierto')); del S['abierto']; r = not os.path.exists(P('abierto')) and f.read() == b
    pon('abierto', b'otro'); f.seek(0); r = r and f.read() == b and igual('abierto'); f.close(); return r and igual('abierto')
def encima():
    v, n = rb(80000), rb(90000); pon('doc', v); pon('tmp', n); f = open(P('doc'), 'rb'); os.rename(P('tmp'), P('doc')); r = f.read() == v; f.close(); S['doc'] = S.pop('tmp'); return r and igual('doc')
def encima_varias():
    for i in range(80): pon('g.tmp', rb(3000 + i)); os.rename(P('g.tmp'), P('g')); S['g'] = S.pop('g.tmp')
    return igual('g')
def mayus():
    pon('Letra', b'x'); os.rename(P('Letra'), P('LETRA')); S['LETRA'] = S.pop('Letra'); n = os.listdir(R); return 'LETRA' in n and 'Letra' not in n and igual('LETRA')
def carpetas():
    os.makedirs(P('A/B/C')); os.mkdir(P('D')); pon('A/B/C/x', b'hondo'); os.rename(P('A/B'), P('D/B')); S['D/B/C/x'] = S.pop('A/B/C/x')
    for f, e in ((lambda: os.rename(P('D'), P('D/B/D')), errno.EINVAL), (lambda: os.rmdir(P('D')), errno.ENOTEMPTY), (lambda: os.rename(P('A'), P('D')), errno.ENOTEMPTY)):
        try: f(); return False
        except OSError as x:
            if x.errno != e: print('   da', x.errno, 'y esperaba', e); return False
    return igual('D/B/C/x')
def muchos():
    os.mkdir(P('M'))
    for i in range(400): open(P('M/niño %03d.txt' % i), 'wb').write(b'%d' % i)
    r = len(os.listdir(P('M'))) == 400; shutil.rmtree(P('M')); return r and not os.path.exists(P('M'))
def enlace():
    pon('e1', rb(5000)); os.link(P('e1'), P('e2')); S['e2'] = S['e1']; r = os.stat(P('e1')).st_nlink == 2 and igual('e1', 'e2'); os.unlink(P('e1')); del S['e1']; return r and igual('e2')
def fechas():
    pon('fecha', rb(9000)); os.utime(P('fecha'), (1e9, 1e9)); subprocess.check_call(['cp', '-p', P('fecha'), P('fecha2')]); S['fecha2'] = S['fecha']; return int(os.stat(P('fecha2')).st_mtime) == 10**9 and igual('fecha2')
def fecha_abierta():
    b = rb(3000000); f = open(P('fa'), 'wb'); f.write(b); f.flush(); os.utime(f.fileno(), (9e8, 9e8)); f.close(); S['fa'] = b; return int(os.stat(P('fa')).st_mtime) == 9 * 10**8 and igual('fa')
def lleno():
    f = open(P('lleno'), 'wb', 0); e = 0
    try:
        for i in range(600): f.write(bytes(1 << 20))
        os.fsync(f.fileno())
    except OSError as x: e = x.errno
    try: f.close()
    except OSError as x: e = e or x.errno
    os.unlink(P('lleno')); time.sleep(1); pon('tras', b'sigue'); print('   error al llenar:', e, 'a los', i, 'MB'); return e == errno.ENOSPC and igual('tras')
IMG = os.environ.get('FV_IMAGEN') == '1'      # sin esto, solo se trabaja en una carpeta propia y recién creada
if not IMG and (os.path.ismount(R) or not os.path.basename(os.path.abspath(R)).startswith('FlyFUSE-prueba-') or any(not n.startswith('.') for n in os.listdir(R))): sys.exit('MAL: me niego; tiene que ser una carpeta FlyFUSE-prueba-* vacía')
for n in os.listdir(R):                   # imagen de prueba reutilizada: se parte de cero
    if not n.startswith('.'): shutil.rmtree(P(n)) if os.path.isdir(P(n)) else os.unlink(P(n))
for n, f in (('tamaños', tam), ('añadir al final', anade), ('escribir salteado', salteado), ('hueco grande', hueco), ('cortar y crecer', corta), ('mapeado en memoria', mapa), ('dos a la vez', dos), ('borrado estando abierto', borrado_abierto),
    ('guardar encima, abierto', encima), ('guardar encima 80 veces', encima_varias), ('cambiar mayúsculas', mayus), ('carpetas', carpetas), ('400 ficheros y rm -r', muchos), ('enlace duro', enlace), ('fechas y cp -p', fechas), ('fecha puesta con el fichero abierto', fecha_abierta), ('disco lleno', lleno)):
    if IMG or f is not lleno: c(n, f)
c('todo sigue igual', lambda: igual(*S)); r = todo(); c('no sobra ni falta nada', lambda: set(k for k in r if k[-1] != '/') == set(S)); json.dump(r, open(J, 'w')); print('BIEN %d  MAL %d' % (ok, mal)); sys.exit(bool(mal))
