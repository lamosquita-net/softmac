#!/usr/bin/env python3
"""Motor del editor de tipografías. La ventana le habla por la línea de órdenes y él contesta en JSON, una línea por suceso.

  motor.py abrir RUTA [--carpeta-temporal D]
  motor.py nueva --familia F --estilo E [--carpeta-temporal D]
  motor.py guardar PROYECTO CAMBIOS.json DESTINO_NUEVO
  motor.py svg RUTA
  motor.py convertir --formatos otf,ttf,woff2,ufo --salida CARPETA RUTA [RUTA ...]

Los originales solo se leen. La carpeta de salida es siempre nueva: si existe, se usa «Nombre 2», «Nombre 3»…"""
import argparse, io, json, multiprocessing, os, signal, sys, tempfile, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fabrica, tipo1
from nombres import nombrar, nombre_ps
from fontTools.ttLib import TTFont
from fontTools.misc.loggingTools import configLogger

MODERNA = {b'OTTO': 'OTF', b'\0\1\0\0': 'TTF', b'true': 'TTF', b'wOFF': 'WOFF', b'wOF2': 'WOFF2'}


def decir(t, **k):
    print(json.dumps(dict(t=t, **k), ensure_ascii=False), flush=True)


def corto(e):
    return str(e) if isinstance(e, tipo1.Problema) else f'fichero dañado o raro ({type(e).__name__}: {str(e)[:120]})'


# ---------------------------------------------------------------- 1. qué es cada fichero
def mirar(ruta):
    """-> (clase, dato). Clases: fuente, moderna, truetype (dentro de una maleta), ufo, metrica, problema, nada."""
    n = os.path.basename(ruta)
    try:
        if ruta.lower().endswith('.ufo'): return 'ufo', None
        if n.startswith(('._', 'Icon\r')) or n == '.DS_Store': return 'nada', None
        with open(ruta, 'rb') as f: cab = f.read(1024)
        if cab[:4] in MODERNA: return 'moderna', MODERNA[cab[:4]]
        if cab[:4] == b'ttcf': raise tipo1.Problema('es una colección TrueType (.ttc): todavía no')
        if cab[:4] == b'SIT!' or cab[:8] == b'StuffIt ': raise tipo1.Problema('es un archivo StuffIt: hay que descomprimirlo antes')
        if cab[:4] in (b'Cff1', b'Cff2'): raise tipo1.Problema('es un .fog de Fontographer: ábrelo allí y genera una Type 1')
        if cab.lstrip()[:16] == b'StartFontMetrics': return 'metrica', [tipo1.leer_afm(open(ruta, 'rb').read())[0]]
        if n.lower().endswith('.pfm'): return 'metrica', [tipo1.leer_pfm(open(ruta, 'rb').read())['ps']]
        if cab[:1] == b'\x80' or cab[:2] == b'%!':
            tipo1.abrir_contornos(ruta); return 'fuente', None
        b, q = tipo1.bifurcacion(ruta)
        if b is None:
            if q.startswith('vacío'): raise tipo1.Problema('está vacío (0 bytes): perdió su contenido en alguna copia. Busca otra')
            return 'nada', None
        rec = tipo1.recursos(b); tipos = {t for t, _ in rec}
        if 'CODE' in tipos: return 'nada', None                            # es un programa, no una fuente
        if 'POST' in tipos: return 'fuente', None
        ps = [p for (t, _), (nom, x) in rec.items() if t == 'FOND' for p in tipo1.leer_fond(nom, x)['ps'].values()] if 'FOND' in tipos else []
        if 'sfnt' in tipos: return 'truetype', ps
        return ('metrica', ps) if ps else ('nada', None)
    except tipo1.Problema as e:
        return ('nada', None) if 'es un dibujo' in str(e) else ('problema', str(e))
    except Exception as e: return 'problema', corto(e)


def listar(rutas):
    """Todos los ficheros de lo que se ha elegido -> [(ruta, carpeta relativa donde irá)]"""
    out = []
    for r in rutas:
        r = os.path.abspath(r)
        if os.path.isdir(r) and not r.lower().endswith('.ufo'):
            raiz = os.path.dirname(r)
            for d, sub, fs in os.walk(r):
                out += [(os.path.join(d, s), os.path.relpath(d, raiz)) for s in sorted(sub) if s.lower().endswith('.ufo')]
                sub[:] = sorted(s for s in sub if not s.lower().endswith('.ufo') and s not in ('.AppleDouble', 'resource.frk', '__MACOSX'))
                out += [(os.path.join(d, f), os.path.relpath(d, raiz)) for f in sorted(fs)]
        elif os.path.exists(r): out.append((r, ''))
        else: decir('problema', fichero=os.path.basename(r), ruta=r, motivo='no existe')
    return out


def vecinos(rutas):
    """Si se elige una fuente suelta, sus métricas estarán al lado o en una subcarpeta de AFM."""
    out = set()
    for d in {os.path.dirname(os.path.abspath(r)) for r in rutas if not os.path.isdir(r)}:
        for e in os.scandir(d):
            if e.is_file(): out.add(e.path)
            elif e.is_dir() and 'afm' in e.name.lower(): out |= {x.path for x in os.scandir(e.path) if x.is_file()}
    return sorted(out)


# ---------------------------------------------------------------- 2. cargar una fuente con sus métricas
def cercanas(ruta, metricas):
    """De cada clase de métrica, la que esté más cerca en las carpetas."""
    lejos = lambda m: -len(os.path.commonpath([ruta, m]))
    por = {}
    for m in sorted(metricas, key=lambda m: (lejos(m), m)): por.setdefault(os.path.splitext(m)[1].lower() if m.lower().endswith(('.afm', '.pfm')) else 'maleta', m)
    return por


def cargar(ruta, indice):
    datos, q = tipo1.abrir_contornos(ruta)
    if datos is None:
        b, q = tipo1.bifurcacion(ruta)
        datos = tipo1.contornos_de_post(tipo1.recursos(b)); origen = 'Type 1 de Mac'
    else: origen = 'Type 3 de Fontographer' if q == 'Type 3' else 'Type 1 de PC'
    f = tipo1.Fuente.tipo3(datos) if q == 'Type 3' else tipo1.Fuente(datos)
    limpio = lambda v: ''.join(c for c in v if c >= ' ' or c in '\n\t') if isinstance(v, str) else v   # textos con basura dentro
    f.info = {k: limpio(v) for k, v in f.info.items()}
    f.ruta = ruta; f.origen = origen; f.usadas = []; fam = None; bits = 0; upm = 1 / f.matriz[0]
    for clase, m in cercanas(ruta, indice.get(f.ps, [])).items():
        try:
            if clase == '.afm': f.sumar_kern('AFM', {p: v / 1000 * upm for p, v in tipo1.leer_afm(open(m, 'rb').read())[1].items()})
            elif clase == '.pfm':
                p = tipo1.leer_pfm(open(m, 'rb').read())
                f.sumar_kern('PFM', {(f.nombre_win(a, p['simbolos']), f.nombre_win(b, p['simbolos'])): v / 1000 * upm for (a, b), v in p['kern'].items()})
            else:
                for (t, _), (nom, x) in tipo1.recursos(tipo1.bifurcacion(m)[0]).items():
                    if t != 'FOND': continue
                    fo = tipo1.leer_fond(nom, x)
                    for e, ps in fo['ps'].items():
                        if ps == f.ps:
                            if fam is None or len(fo['ps']) > 1: fam, bits = fo['familia'], e
                            f.sumar_kern('maleta', {(f.nombre_mac(a, fo), f.nombre_mac(b, fo)): v * upm for (a, b), v in fo['kern'].get(e, {}).items()})
            f.usadas.append(os.path.basename(m))
        except Exception as e: f.usadas.append(f'{os.path.basename(m)} (no se ha podido leer)')
    f.kern = {p: round(v) for p, v in f.kern.items() if round(v)}
    f.nombre = nombrar(f.ps, f.info, fam, bits); f.ps = nombre_ps(f.ps)
    return f


# ---------------------------------------------------------------- 3. convertir
INDICE = {}


def _preparar(indice):
    global INDICE
    INDICE = indice; configLogger(level='CRITICAL')
    try: os.nice(5)
    except OSError: pass


def escribir(fuente_tt, salida, rel, ps, ext, varios, hechos):
    d = os.path.join(salida, ext.upper() if varios else '', rel); os.makedirs(d, exist_ok=True); k = 1
    while True:                                                    # «x» = crear solo si no existe: nunca se escribe encima
        r = os.path.join(d, f'{ps}{f" {k}" if k > 1 else ""}.{ext}')
        try:
            with open(r, 'xb') as s: fuente_tt.save(s) if fuente_tt else None
            hechos.append(r); return
        except FileExistsError: k += 1


def una(tarea):
    ruta, rel, clase, dato, formatos, salida = tarea; varios = len(formatos) > 1
    b = dict(fichero=os.path.basename(ruta), ruta=ruta); res = []
    try:
        if clase in ('moderna', 'truetype'):
            if clase == 'moderna': partes = [(open(ruta, 'rb').read(), dato)]
            else: partes = [(x, 'TTF') for (t, _), (_, x) in sorted(tipo1.recursos(tipo1.bifurcacion(ruta)[0]).items()) if t == 'sfnt']
            for x, d in partes:
                t = TTFont(io.BytesIO(x), lazy=False); natural = 'otf' if 'CFF ' in t or 'CFF2' in t else 'ttf'; hechos = []; no = []
                ps = nombre_ps(t['name'].getDebugName(6) or os.path.splitext(b['fichero'])[0])
                for f in formatos:
                    if f == 'woff2' and d != 'WOFF2': t.flavor = 'woff2'; escribir(t, salida, rel, ps, 'woff2', varios, hechos)
                    elif f == natural and (d in ('WOFF', 'WOFF2') or clase == 'truetype'): t.flavor = None; escribir(t, salida, rel, ps, natural, varios, hechos)
                    elif f == natural or (f == 'woff2' and d == 'WOFF2'): no.append(f'ya era {f.upper()}')
                    else: no.append(f'de {natural.upper()} a {f.upper()}, todavía no')
                res.append(('fuente' if hechos else 'problema', dict(b, ps=ps, familia=t['name'].getBestFamilyName() or ps, estilo=t['name'].getBestSubFamilyName() or '',
                            origen='TrueType de Mac' if clase == 'truetype' else d, letras=len(t.getGlyphOrder()), kerning=None, avisos=no, hechos=hechos, motivo='; '.join(no))))
            return res
        with tempfile.TemporaryDirectory(prefix='tipografia-') as tmp:
            if clase == 'ufo': u = ruta; av = []; f = None
            else:
                f = cargar(ruta, INDICE); u = os.path.join(tmp, 'f.ufo') if 'ufo' in formatos else fabrica.Memoria(); av = sorted(fabrica.a_ufo(f, u))
                if not f.fuentes_kern: av.append('sin kerning: no están ni la maleta ni el .afm')
            hechos = []; o = o2 = None; inf = fabrica.datos_ufo(u)
            if 'otf' in formatos or 'woff2' in formatos: o = fabrica.de_ufo(u, False)
            for ext in formatos:
                if ext == 'otf': escribir(o, salida, rel, inf['ps'], 'otf', varios, hechos)
                elif ext == 'ttf': o2 = fabrica.de_ufo(u, True); escribir(o2, salida, rel, inf['ps'], 'ttf', varios, hechos)
            if 'woff2' in formatos: o.flavor = 'woff2'; escribir(o, salida, rel, inf['ps'], 'woff2', varios, hechos)
            if 'ufo' in formatos: hechos.append(fabrica.copiar_ufo(u, os.path.join(salida, 'UFO' if varios else '', rel), inf['ps']))
            av = ((o or o2).avisos if o or o2 else fabrica.cruzadas(u)) + av
            return [('fuente', dict(b, ps=inf['ps'], familia=inf['familia'], estilo=inf['estilo'], origen=f.origen if f else 'UFO', letras=inf['letras'],
                                    kerning=inf['kerning'], avisos=av, hechos=hechos, metricas=f.usadas if f else []))]
    except Exception as e: return [('problema', dict(b, motivo=corto(e)))]


def carpeta_nueva(r):
    k = 1
    while True:
        c = r if k == 1 else f'{r} {k}'
        try: os.makedirs(c); return c
        except FileExistsError: k += 1


def convertir(rutas, formatos, salida):
    t0 = time.time(); decir('mirando')
    ficheros = listar(rutas); elegidos = {r for r, _ in ficheros}; extra = [r for r in vecinos(rutas) if r not in elegidos]
    nucleos = max(1, min(12, (os.cpu_count() or 2) - 2)); ctx = multiprocessing.get_context('spawn')
    if len(ficheros) + len(extra) < 60: que = [mirar(r) for r in [r for r, _ in ficheros] + extra]
    else:
        with ctx.Pool(nucleos) as p: que = p.map(mirar, [r for r, _ in ficheros] + extra, chunksize=20)
    indice = {}; tareas = []; problemas = []
    for i, (clase, dato) in enumerate(que):
        r, rel = ficheros[i] if i < len(ficheros) else (extra[i - len(ficheros)], None)
        if clase == 'metrica':
            for ps in set(dato): indice.setdefault(ps, []).append(r)
        elif rel is None: continue
        elif clase == 'problema': problemas.append(dict(fichero=os.path.basename(r), ruta=r, motivo=dato))
        elif clase != 'nada': tareas.append((r, rel, clase, dato, formatos, None))
    sueltas = {ps for (r, rel), (c, d) in zip(ficheros, que) if rel == '' and c == 'metrica' for ps in d}
    for r, (c, d) in zip(extra, que[len(ficheros):]):                 # han elegido solo la maleta: se añade su dibujo
        if sueltas and c == 'fuente':
            try:
                if nombre_ps(cargar(r, {}).ps) in map(nombre_ps, sueltas): tareas.append((r, '', c, d, formatos, None))
            except Exception: pass
    if not tareas:
        for p in problemas: decir('problema', **p)
        solo = any(c == 'metrica' for c, _ in que[:len(ficheros)])
        decir('fin', convertidas=0, problemas=len(problemas), segundos=round(time.time() - t0, 1), salida=None,
              motivo='Ahí solo hay maletas o métricas, sin el dibujo de las letras. Elige la carpeta entera.' if solo else 'No he encontrado ninguna fuente que convertir.')
        return
    salida = carpeta_nueva(salida); decir('inicio', total=len(tareas), salida=salida)
    tareas = [t[:-1] + (salida,) for t in tareas]; bien = 0; inf = []; vistos = {}

    def contar(res):
        nonlocal bien
        for t, d in res:
            if t == 'fuente':
                bien += 1; clave = (d['familia'].lower(), d['estilo'].lower())
                if vistos.setdefault(clave, d['ps']) != d['ps']: d['avisos'].append(f'mismo nombre de familia y estilo que {vistos[clave]}: no instales las dos a la vez')
                k = '' if d['kerning'] is None else f" · {d['kerning']} pares de kerning"
                inf.append((d['ruta'], f"BIEN  {d['familia']} {d['estilo']} · {d['origen']} · {d['letras']} letras{k}\n" + ''.join(f'        aviso: {a}\n' for a in d['avisos'])))
            else: inf.append((d['ruta'], f"MAL   {d['fichero']}: {d['motivo']}\n"))
            decir(t, **d)
    for p in problemas: contar([('problema', p)])
    if len(tareas) < 4:
        _preparar(indice)
        for t in tareas: contar(una(t)); decir('paso')
    else:
        with ctx.Pool(min(nucleos, len(tareas)), _preparar, (indice,)) as p:
            for r in p.imap_unordered(una, tareas, chunksize=1): contar(r); decir('paso')
    mal = sum(x[1].startswith('MAL') for x in inf)
    with open(os.path.join(salida, 'informe.txt'), 'x', encoding='utf-8') as s:
        s.write(f'{bien} fuentes convertidas y {mal} ficheros sin convertir\n\n')
        for r, x in sorted(inf, key=lambda x: (x[1][:3] != 'MAL', x[0])): s.write(f'{x}        {r}\n\n')
    decir('fin', convertidas=bien, problemas=mal, segundos=round(time.time() - t0, 1), salida=salida)


# ---------------------------------------------------------------- 4. abrir
def abrir(ruta, tmp):
    ruta = os.path.abspath(ruta); clase, dato = mirar(ruta)
    if clase == 'problema': raise tipo1.Problema(dato)
    if clase == 'nada': raise tipo1.Problema('no parece una fuente')
    if clase in ('moderna', 'truetype'):
        x = open(ruta, 'rb').read() if clase == 'moderna' else next(x for (t, _), (_, x) in sorted(tipo1.recursos(tipo1.bifurcacion(ruta)[0]).items()) if t == 'sfnt')
        t = TTFont(io.BytesIO(x)); d = fabrica.dibujos_sfnt(t); u = None; av = []
        if len(d['glifos']) > 6000: av.append('tiene demasiadas letras para editarla aquí; se puede ver y convertir')
        else:
            try: u = os.path.join(tempfile.mkdtemp(prefix='tipografia-', dir=tmp), nombre_ps(d['ps'] or d['familia']) + '.ufo'); av = fabrica.sfnt_a_ufo(t, d, u)
            except Exception as e: u = None; av.append(f'se puede ver, pero no editar ({corto(e)})')
        return dict(d, proyecto=u, origen=dato if clase == 'moderna' else 'TrueType de Mac', avisos=av, fichero=ruta)
    if clase == 'ufo': return dict(fabrica.dibujos_ufo(ruta), proyecto=ruta, origen='UFO', avisos=fabrica.cruzadas(ruta), fichero=ruta)
    indice = {}; fuentes = []
    for r in vecinos([ruta]):
        c, d = mirar(r)
        if c == 'metrica':
            for ps in set(d): indice.setdefault(ps, []).append(r)
        elif c == 'fuente': fuentes.append(r)
    if clase == 'metrica':                                             # han abierto la maleta o el .afm: se busca su dibujo
        for r in fuentes:
            try: f = cargar(r, indice)
            except Exception: continue
            if f.ps in map(nombre_ps, dato): break
        else: raise tipo1.Problema('esto solo lleva los nombres y el kerning. El dibujo va en otro fichero, y no está en esta carpeta')
    else: f = cargar(ruta, indice)
    u = os.path.join(tempfile.mkdtemp(prefix='tipografia-', dir=tmp), f.ps + '.ufo'); av = sorted(fabrica.a_ufo(f, u))
    if not f.fuentes_kern: av.append('sin kerning: no están ni la maleta ni el .afm')
    av = fabrica.cruzadas(u) + av
    return dict(fabrica.dibujos_ufo(u), proyecto=u, origen=f.origen, avisos=av, fichero=f.ruta)


def main():
    a = argparse.ArgumentParser(); s = a.add_subparsers(dest='orden', required=True)
    x = s.add_parser('abrir'); x.add_argument('ruta'); x.add_argument('--carpeta-temporal')
    x = s.add_parser('nueva'); x.add_argument('--familia', required=True); x.add_argument('--estilo', default='Regular'); x.add_argument('--carpeta-temporal')
    x = s.add_parser('guardar'); x.add_argument('base'); x.add_argument('cambios'); x.add_argument('destino')
    x = s.add_parser('svg'); x.add_argument('ruta')
    x = s.add_parser('convertir'); x.add_argument('--formatos', default='otf'); x.add_argument('--salida', required=True); x.add_argument('rutas', nargs='+')
    o = a.parse_args(); configLogger(level='CRITICAL'); signal.signal(signal.SIGTERM, lambda *_: sys.exit(143))
    try:
        if o.orden == 'abrir': decir('abierta', **abrir(o.ruta, o.carpeta_temporal))
        elif o.orden == 'nueva':
            u = os.path.join(tempfile.mkdtemp(prefix='tipografia-', dir=o.carpeta_temporal), fabrica.ps_de(o.familia, o.estilo) + '.ufo')
            fabrica.nueva(u, o.familia, o.estilo); decir('abierta', **dict(fabrica.dibujos_ufo(u), proyecto=u, origen='Fuente nueva', avisos=[], fichero=''))
        elif o.orden == 'guardar':
            with open(o.cambios, encoding='utf-8') as x: fabrica.guardar(o.base, json.load(x), o.destino)
            decir('guardada', ruta=o.destino)
        elif o.orden == 'svg': decir('dibujo', d=fabrica.leer_svg(o.ruta))
        else:
            fs = [f for f in ('otf', 'ttf', 'woff2', 'ufo') if f in o.formatos.split(',')]
            if not fs: raise tipo1.Problema('elige al menos un formato')
            if 'woff2' in fs:
                try: import brotli
                except ImportError: raise tipo1.Problema('en este Mac todavía no se puede crear WOFF2; los demás formatos sí')
            convertir(o.rutas, fs, os.path.abspath(o.salida))
    except Exception as e: decir('error', motivo=corto(e)); sys.exit(1)


if __name__ == '__main__': main()
