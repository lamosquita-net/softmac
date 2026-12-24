"""De Type 1 a UFO (el formato de trabajo) y de UFO a OTF, TTF y lo que haya que dibujar en pantalla."""
from fontTools import agl
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.misc.psCharStrings import T2CharString
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.pointPen import PointToSegmentPen, SegmentToPointPen
from fontTools.pens.recordingPen import DecomposingRecordingPen, RecordingPen, RecordingPointPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ufoLib import UFOReader, UFOWriter
import math, os, re, shutil, unicodedata
import fundir, tipo1
from nombres import nombrar, nombre_ps, tabla_de_nombres

HINTS = 'type1.hints'                       # clave propia dentro del UFO
NUEVAS = 'fontfly.nuevas'                   # las letras añadidas: versiones («A.alt1») y ligaduras («L_L»)
TURNOS = 'fontfly.turnos'                   # si las versiones se turnan solas al escribir
LEJOS = 6                                   # hasta qué distancia se mira si la letra ya ha salido; el mismo número está en Versiones.swift
SIGNOS = 'fontfly.signos'                   # grosor de los signos respecto al de las letras
ESCALA = 'fontfly.escala'                   # a qué tamaño se pega lo que viene de Illustrator
LINEA = 'type3.linea'                       # letra pintada por capas que no se ha podido calcular: solo lleva el contorno
LIGAS = {'f_f_i': 'f f i', 'ffi': 'f f i', 'f_f_l': 'f f l', 'ffl': 'f f l', 'ff': 'f f', 'fi': 'f i', 'fl': 'f l'}


class Obj:
    def __init__(s, **k): s.__dict__.update(k)


def lista(l): return ' '.join(l[:12]) + (f' … y {len(l) - 12} más' if len(l) > 12 else '')


def fundida(o, ops):
    """Las ops de la letra con los contornos fundidos -> (ops, de qué op viene cada una, qué ha pasado). Se calcula una sola vez."""
    if not hasattr(o, 'fund'):
        try: r = None if o.lib.get(LINEA) else fundir.fundir(ops)      # en esas, fundir se comería el diseño
        except fundir.NoSale: r = False
        if r == []: r = None                                          # todo sin grosor
        o.fund = ([x for x, _ in r], [i for _, i in r], 'sí') if r else (ops, None, None if r is None else 'no')
    return o.fund


def dibujo(gs, n):
    rec = DecomposingRecordingPen(gs); gs[n].draw(rec)
    return [({'moveTo': 'M', 'lineTo': 'L', 'curveTo': 'C', 'closePath': 'Z', 'endPath': 'Z'}[o], *[v for p in a for v in p]) for o, a in rec.value]


def avisos_fundir(si, no, hecho):
    r = []
    if si: r.append(('contornos que se cruzaban, ya fundidos: ' if hecho else 'contornos que se cruzan; se fundirán solos al convertir: ') + lista(si))
    if no: r.append('contornos que se cruzan y no se han podido fundir; macOS puede dejar huecos blancos: ' + lista(no))
    return r


def cruzadas(ruta):
    """Para avisar al abrir, sin cambiar nada."""
    gs = Leidas((ruta if isinstance(ruta, Memoria) else UFOReader(ruta)).getGlyphSet()); q = {}
    for n in sorted(gs):
        try: q.setdefault(fundida(gs[n], dibujo(gs, n))[2], []).append(n)
        except KeyError: pass                                    # curvas de otra clase o piezas que faltan
    return avisos_fundir(q.get('sí', []), q.get('no', []), False)


def enderezar(f):
    """Algunas fuentes guardan la inclinación, o un estrechado, en la escala y no en el dibujo. Un OTF no lo lleva así: se pasa al dibujo."""
    m = [v * 1000 for v in f.matriz]
    if not (m[1] or m[2] or m[4] or m[5] or abs(m[3] - m[0]) > 1e-6) and 0.1 < m[0] < 100: return set()
    if not (0.02 < abs(m[0] * m[3] - m[1] * m[2]) < 5000): raise tipo1.Problema(f'la escala de la fuente no tiene sentido (FontMatrix {f.matriz})')
    e = m[3] if 0.1 < m[3] < 100 else 1                          # se conserva el tamaño de la cuadrícula original
    a, b, c, d, tx, ty = [v / e for v in m[:4]] + [m[4], m[5]]
    r = lambda v: round(v, 2)
    for g in f.glifos.values():
        g.ops = [(o, *[r(v) for x, y in zip(p[::2], p[1::2]) for v in (a * x + c * y + tx, b * x + d * y + ty)]) for o, *p in g.ops]
        if g.partes: g.partes = [(n, r(a * x + c * y), r(b * x + d * y)) for n, x, y in g.partes]
        g.ancho = r(g.ancho * a)
        g.hints = [(i, set() if b else h, {(r(x * a), r(w * a)) for x, w in v} if not c else set()) for i, h, v in g.hints]
    f.kern = {p: round(v * a) for p, v in f.kern.items() if round(v * a)}
    f.matriz = [e / 1000, 0, 0, e / 1000, 0, 0]
    return {'la inclinación o el ancho iban aparte del dibujo: ya están dentro'}


# ------------------------------------------------- UFO en memoria
class Memoria:
    """Hace de UFO sin tocar el disco: se escribe y se lee igual que UFOWriter y UFOReader. Para convertir no hace falta más."""
    def __init__(s): s.letras = {}; s.info = None; s.kern = {}; s.fea = ''; s.lib = {}
    def getGlyphSet(s): return s
    def keys(s): return s.letras.keys()
    def __len__(s): return len(s.letras)
    def __iter__(s): return iter(s.letras)
    def __contains__(s, n): return n in s.letras
    def __getitem__(s, n): return s.letras[n]
    def writeGlyph(s, n, o, dibujar):
        rec = RecordingPen(); dibujar(PointToSegmentPen(rec)); s.letras[n] = Obj(width=o.width, unicodes=o.unicodes, lib=o.lib, draw=rec.replay)
    def writeContents(s): pass
    writeLayerContents = close = writeContents
    def writeInfo(s, i): s.info = i
    def writeKerning(s, k): s.kern = dict(k)
    def writeGroups(s, g): pass
    def writeFeatures(s, t): s.fea = t
    def writeLib(s, l): s.lib = l
    def readInfo(s, i): i.__dict__.update(s.info.__dict__)
    def readKerning(s): return s.kern
    def readGroups(s): return {}
    def readFeatures(s): return s.fea
    def readLib(s): return s.lib


# ------------------------------------------------- Type 1 -> UFO
def a_ufo(f, ruta):
    avisos = enderezar(f)
    if '.notdef' not in f.glifos: f.glifos['.notdef'] = tipo1.Glifo(); f.glifos['.notdef'].ancho = 500
    upm = round(1 / f.matriz[0]); p = f.priv; privado = 0xE000; sin_codigo = []; de_letra = {}
    def ent(l):                                                     # zonas de alineación: parejas en orden, o nada
        l = [int(v) for v in l if isinstance(v, (int, float))][:14]; l = l[:len(l) & ~1]
        return l if l == sorted(l) else []
    w = ruta if isinstance(ruta, Memoria) else UFOWriter(ruta); gs = w.getGlyphSet()
    for n, g in f.glifos.items():
        if g.ancho < 0: avisos.add(f'«{n}» tenía un ancho negativo: puesto a 0'); g.ancho = 0
        for x in g.avisos: de_letra.setdefault(x, []).append(n)
        uni = agl.toUnicode(n)
        cods = [ord(uni)] if len(uni) == 1 and n != '.notdef' else []
        if n == 'space': cods.append(0xA0)
        if n == 'hyphen': cods.append(0xAD)
        if not cods and n not in LIGAS and n != '.notdef' and '.' not in n:
            cods = [privado]; privado += 1; sin_codigo.append(n)
        lib = {LINEA: True} if tipo1.CAPAS in g.avisos else {}
        if any(h or v for _, h, v in g.hints):
            lib[HINTS] = [dict(desde=i, h=sorted(map(list, h)), v=sorted(map(list, v))) for i, h, v in g.hints]

        def dibujar(pp, g=g):
            if g.partes:
                for b, dx, dy in g.partes:
                    if b in f.glifos: pp.addComponent(b, (1, 0, 0, 1, dx, dy))
                    else: avisos.add(f'a «{n}» le falta la pieza «{b}», que no está en la fuente')
                return
            sp = SegmentToPointPen(pp, guessSmooth=True)
            for o, *a in g.ops:
                q = list(zip(a[::2], a[1::2]))
                {'M': sp.moveTo, 'L': sp.lineTo, 'C': sp.curveTo, 'Z': sp.closePath}[o](*q)
        gs.writeGlyph(n, Obj(width=g.ancho, unicodes=cods, lib=lib), dibujar)
    gs.writeContents(); w.writeLayerContents()
    ys = [v for g in f.glifos.values() for o in g.ops for v in o[2::2]] or [0]
    num = lambda k: sorted(int(v) for v in p.get(k, []) if isinstance(v, (int, float)))[:12]

    def cifra(k, d):
        v = f.info.get(k, d); return v if isinstance(v, (int, float)) and abs(v) < 32000 else d
    w.writeInfo(Obj(familyName=f.nombre['familia'], styleName=f.nombre['estilo'], postscriptFontName=f.ps, unitsPerEm=upm,
                    ascender=max(int(max(ys)), 1), descender=min(int(min(ys)), 0), copyright=str(f.info.get('Notice', '')),
                    postscriptFullName=str(f.info.get('FullName', f.ps)), postscriptWeightName=str(f.info.get('Weight', 'Regular')), openTypeOS2WeightClass=f.nombre['peso'],
                    italicAngle=cifra('ItalicAngle', 0), postscriptUnderlinePosition=cifra('UnderlinePosition', -100),
                    postscriptUnderlineThickness=cifra('UnderlineThickness', 50),
                    postscriptBlueValues=ent(p.get('BlueValues', [])), postscriptOtherBlues=ent(p.get('OtherBlues', []))[:10],
                    postscriptStemSnapH=num('StemSnapH') or num('StdHW'), postscriptStemSnapV=num('StemSnapV') or num('StdVW'),
                    postscriptForceBold=bool(p.get('ForceBold', False))))
    w.writeKerning(f.kern); w.writeGroups({})
    li = [f'  sub {LIGAS[n]} by {n};' for n in sorted(LIGAS, key=lambda n: -len(LIGAS[n])) if n in f.glifos and all(c in f.glifos for c in LIGAS[n].split())]
    w.writeFeatures('feature liga {\n' + '\n'.join(li) + '\n} liga;\n' if li else '')
    w.writeLib({'public.glyphOrder': sorted(f.glifos, key=lambda n: (n != '.notdef', n))}); w.close()
    for x, l in de_letra.items(): avisos.add(f'{x}: {lista(l)}')
    if sin_codigo: avisos.add('signos sin código Unicode, puestos en la zona privada desde U+E000: ' + lista(sin_codigo))
    return avisos


# ------------------------------------------------- UFO -> fuente
class Leidas(dict):
    """Todas las letras de un UFO, leídas del disco una sola vez."""
    def __init__(s, gs):
        if isinstance(gs, Memoria): s.update(gs.letras); return
        for n in gs.keys():
            o = Obj(width=0, lib={}, unicodes=[]); rec = RecordingPen(); gs.readGlyph(n, o, PointToSegmentPen(rec)); o.draw = rec.replay; s[n] = o


def charstring_t2(ancho, ops, grupos):
    """Dibujo CFF conservando los hints, también cuando cambian a mitad de letra."""
    H = sorted({tuple(x) for g in grupos for x in g['h']}); V = sorted({tuple(x) for g in grupos for x in g['v']})
    varios = len(grupos) > 1; pr = [ancho] if ancho else []

    def tallos(l, op):
        ant = 0
        for a, d in l: pr.extend([a - ant, d]); ant = a + d
        if l: pr.append(op)

    def mascara(g):
        bits = [t in {tuple(x) for x in g['h']} for t in H] + [t in {tuple(x) for x in g['v']} for t in V]
        bits += [False] * (-len(bits) % 8)
        return bytes(sum(b << 7 - i for i, b in enumerate(bits[k:k + 8])) for k in range(0, len(bits), 8))
    if len(H) + len(V) > 23: H = V = []; varios = False
    varios = varios and (H or V)
    tallos(H, 'hstemhm' if varios else 'hstem'); tallos(V, 'vstemhm' if varios else 'vstem')
    x = y = 0
    for i, (o, *a) in enumerate(ops):
        if varios:
            for g in grupos:
                if g['desde'] == i: pr.extend(['hintmask', mascara(g)])
        if o == 'Z': continue
        for u, v in zip(a[::2], a[1::2]): pr.extend([u - x, v - y]); x, y = u, v
        pr.append({'M': 'rmoveto', 'L': 'rlineto', 'C': 'rrcurveto'}[o])
    return T2CharString(program=pr + ['endchar'])


def de_ufo(ruta, ttf):
    r = ruta if isinstance(ruta, Memoria) else UFOReader(ruta); gs = Leidas(r.getGlyphSet()); inf = info_ufo(r); orden = orden_ufo(r, gs)
    datos = {}; cmap = {}
    for n in orden:
        o = datos[n] = gs[n]
        for u in getattr(o, 'unicodes', []): cmap[u] = n
    fb = FontBuilder(inf.unitsPerEm, isTTF=ttf); fb.setupGlyphOrder(orden); fb.setupCharacterMap(cmap); cs = {}; gl = {}; fund = {'sí': [], 'no': []}
    for n in orden:
        ops, de, que = fundida(gs[n], dibujo(gs, n))
        if que: fund[que].append(n)
        if ttf:
            tp = TTGlyphPen(None); q = Cu2QuPen(tp, inf.unitsPerEm / 1000, reverse_direction=True)
            for o, *a in ops: {'M': q.moveTo, 'L': q.lineTo, 'C': q.curveTo, 'Z': q.closePath}[o](*zip(a[::2], a[1::2]))
            gl[n] = tp.glyph(); continue
        grupos = list(getattr(datos[n], 'lib', {}).get(HINTS, []))
        comp = componentes(gs, n) if grupos == [] else []
        if comp:                                    # letra con acento: los hints de cada parte, desplazados
            grupos = []; k = 0
            for b, dx, dy in comp:
                for g in getattr(datos[b], 'lib', {}).get(HINTS, []):
                    grupos.append(dict(desde=k + g['desde'], h=[[a + dy, d] for a, d in g['h']], v=[[a + dx, d] for a, d in g['v']]))
                t = DecomposingRecordingPen(gs); gs[b].draw(t); k += len(t.value)
        if de and grupos:                           # cada trazo se queda con los hints que tenía
            de_op = lambda i: max((k for k, g in enumerate(grupos) if g['desde'] <= i), key=lambda k: grupos[k]['desde'], default=0)
            q = [de_op(i) for i in de]; grupos = [dict(grupos[k], desde=i) for i, k in enumerate(q) if i == 0 or k != q[i - 1]]
        cs[n] = charstring_t2(datos[n].width, ops, grupos)
    if ttf: fb.setupGlyf(gl)
    else:
        pv = dict(BlueValues=inf.postscriptBlueValues, OtherBlues=getattr(inf, 'postscriptOtherBlues', []),
                  StemSnapH=inf.postscriptStemSnapH, StemSnapV=inf.postscriptStemSnapV, ForceBold=int(inf.postscriptForceBold))
        for a, b in (('StdHW', 'StemSnapH'), ('StdVW', 'StemSnapV')):
            if pv[b]: pv[a] = pv[b][0]
        fb.setupCFF(inf.postscriptFontName, dict(FullName=inf.postscriptFullName, FamilyName=inf.familyName, Weight=inf.postscriptWeightName,
                    Notice=inf.copyright, UnderlinePosition=inf.postscriptUnderlinePosition), cs, {k: v for k, v in pv.items() if v})
    from fontTools.pens.boundsPen import BoundsPen
    iz = {}; ys = []
    con = set()
    for n in orden:
        bp = BoundsPen(gs); gs[n].draw(bp); iz[n] = round(bp.bounds[0]) if bp.bounds else 0
        if bp.bounds: con.add(n); ys += [bp.bounds[1], bp.bounds[3]]
    fb.setupHorizontalMetrics({n: (round(datos[n].width), iz[n]) for n in orden})
    asc, desc = inf.ascender, inf.descender; g = lambda k, d: d if getattr(inf, k, None) is None else getattr(inf, k)
    arr = math.ceil(max(ys)) if ys and max(ys) > asc + 1 else asc; aba = math.floor(min(ys)) if ys and min(ys) < desc - 1 else desc      # que «Á» no salga cortada
    fb.setupHorizontalHeader(ascent=g('openTypeHheaAscender', arr), descent=g('openTypeHheaDescender', aba))
    n = inf.nombre; nt = tabla_de_nombres(n, inf.postscriptFontName); fb.setupNameTable(dict(nt, copyright=inf.copyright, **({'designer': inf.openTypeNameDesigner} if getattr(inf, 'openTypeNameDesigner', None) else {})))
    cur, neg = 'Italic' in nt['styleName'], 'Bold' in nt['styleName']; fb.updateHead(macStyle=neg | cur << 1)
    fb.setupOS2(sTypoAscender=asc, sTypoDescender=desc, usWinAscent=g('openTypeOS2WinAscent', arr), usWinDescent=g('openTypeOS2WinDescent', -aba), usWeightClass=n['peso'], fsSelection=(cur | neg << 5) or 0x40, version=4,
                sCapHeight=round(getattr(inf, 'capHeight', None) or 0), sxHeight=round(getattr(inf, 'xHeight', None) or 0))
    fb.setupPost(italicAngle=inf.italicAngle, underlinePosition=inf.postscriptUnderlinePosition, underlineThickness=inf.postscriptUnderlineThickness)
    kern = {(a, b): v for (a, b), v in kerning_ufo(r, datos).items() if round(v)}; fea = r.readFeatures()
    fea += 'feature kern {\n' + ''.join(f'  pos \\{a} \\{b} {round(v)};\n' for (a, b), v in sorted(kern.items())) + '} kern;\n' if kern else ''
    fea += funciones(r.readLib(), con, orden)
    if fea: addOpenTypeFeaturesFromString(fb.font, 'languagesystem DFLT dflt;\nlanguagesystem latn dflt;\n' + fea)
    fb.font.avisos = avisos_fundir(fund['sí'], fund['no'], True); return fb.font


def funciones(lib, con, orden):
    """Ligaduras y versiones de las letras añadidas en FontFly, si están dibujadas."""
    q = lambda n: '\\' + n; hay = [n for n in lib.get(NUEVAS, []) if n in con]; ver = {}; ligas = []; fea = ''
    for n in hay:
        b, p, k = n.rpartition('.alt')
        if p and k.isdigit(): ver.setdefault(b, []).append((int(k), n))
        else: ligas.append((n.split('_'), n))
    ligas = [(p, n) for p, n in ligas if len(p) > 1 and all(x in orden for x in p)]
    if ligas: fea += 'feature liga {\n' + ''.join(f"  sub {' '.join(map(q, p))} by {q(n)};\n" for p, n in sorted(ligas, key=lambda x: -len(x[0]))) + '} liga;\n'
    ver = {b: [n for _, n in sorted(v)] for b, v in ver.items() if b in con}
    if not ver: return fea
    if lib.get(TURNOS, True):                                  # cada una mira cuál salió la última vez, y pone la siguiente
        fea += '@todas = [' + ' '.join(q(n) for n in orden if n != '.notdef') + '];\nfeature calt {\n  lookup turnos {\n'
        for b, v in ver.items():
            c = [b] + v
            for d in range(LEJOS):
                for j, m in enumerate(c):
                    s = c[(j + 1) % len(c)]; ante = f"{q(m)} {'@todas ' * d}{q(b)}'"
                    fea += f"    ignore sub {ante};\n" if s == b else f"    sub {ante} by {q(s)};\n"
        fea += '  } turnos;\n} calt;\n'
    fea += 'feature salt {\n' + ''.join(f"  sub {q(b)} from [{' '.join(map(q, v))}];\n" for b, v in ver.items()) + '} salt;\n'
    for k in range(min(20, max(map(len, ver.values())))): fea += f'feature ss{k + 1:02} {{\n' + ''.join(f'  sub {q(b)} by {q(v[k])};\n' for b, v in ver.items() if len(v) > k) + f'}} ss{k + 1:02};\n'
    return fea


def componentes(gs, n):
    p = RecordingPen(); gs[n].draw(p)
    c = [(a[0], *a[1]) for o, a in p.value if o == 'addComponent']
    return [(b, x, y) for b, *m, x, y in c] if all(m == [1, 0, 0, 1] for _, *m, x, y in c) else []        # girada o cambiada de tamaño: los hints no valen


# ------------------------------------------------- UFO: datos y dibujos
def info_ufo(r):
    inf = Obj(); r.readInfo(inf); d = inf.__dict__
    ps = d.get('postscriptFontName') or (str(d.get('familyName') or 'SinNombre') + '-' + str(d.get('styleName') or 'Regular')).replace(' ', '')
    for k, v in dict(unitsPerEm=1000, ascender=800, descender=-200, copyright='', familyName=ps, styleName='Regular', postscriptFontName=ps, postscriptFullName=ps,
                     postscriptWeightName='Regular', italicAngle=0, postscriptUnderlinePosition=-100, postscriptUnderlineThickness=50, postscriptBlueValues=[],
                     postscriptOtherBlues=[], postscriptStemSnapH=[], postscriptStemSnapV=[], postscriptForceBold=False).items():
        if d.get(k) is None: d[k] = v
    inf.unitsPerEm = round(inf.unitsPerEm); inf.ascender = round(inf.ascender); inf.descender = round(inf.descender)
    n = nombrar(ps, dict(FamilyName=inf.familyName, FullName=f'{inf.familyName} {inf.styleName}', ItalicAngle=inf.italicAngle))
    inf.nombre = dict(n, familia=inf.familyName, estilo=inf.styleName, peso=d.get('openTypeOS2WeightClass') or n['peso'])
    return inf


def orden_ufo(r, gs):
    o = [n for n in r.readLib().get('public.glyphOrder', []) if n in gs]; v = set(o); o += sorted(n for n in gs.keys() if n not in v)
    if '.notdef' not in gs: raise tipo1.Problema('al UFO le falta la letra .notdef')
    o.remove('.notdef'); return ['.notdef'] + o


def grupos_kern(r, gs):
    """letra -> su grupo de kerning, por la izquierda y por la derecha de la pareja."""
    d = [{}, {}]
    for g, ls in r.readGroups().items():
        for k in (0, 1):
            if g.startswith(f'public.kern{k + 1}.'): d[k].update({n: g for n in ls if n in gs})
    return d


def kerning_ufo(r, gs):
    """El kerning de un UFO letra a letra. Otros editores lo guardan por grupos; manda lo más concreto."""
    K = r.readKerning(); uno, dos = grupos_kern(r, gs); de = [{}, {}]; out = {}
    for k, g in enumerate((uno, dos)):
        for n, x in g.items(): de[k].setdefault(x, []).append(n)
    for nivel in ((1, 1), (1, 0), (0, 1), (0, 0)):                     # grupo-grupo, grupo-letra, letra-grupo, letra-letra
        for (a, b), v in K.items():
            if ((a in de[0]), (b in de[1])) != nivel: continue
            for x in de[0].get(a) or [a]:
                for y in de[1].get(b) or [b]:
                    if x in gs and y in gs: out[x, y] = v
    return {p: v for p, v in out.items() if v}


def datos_ufo(ruta):
    r = ruta if isinstance(ruta, Memoria) else UFOReader(ruta); i = info_ufo(r)
    return dict(ps=i.postscriptFontName, familia=i.familyName, estilo=i.styleName, letras=len(r.getGlyphSet()), kerning=len(kerning_ufo(r, r.getGlyphSet())))


def copiar_ufo(u, carpeta, ps):
    os.makedirs(carpeta, exist_ok=True); k = 1
    while True:
        d = os.path.join(carpeta, f'{ps}{f" {k}" if k > 1 else ""}.ufo')
        try: shutil.copytree(u, d); return d
        except FileExistsError: k += 1


def _ops(rec):
    """Dibujo en números: 0 mover, 1 línea, 2 curva, 3 curva TrueType, 4 cerrar, 5 acaba sin cerrar."""
    from fontTools.pens.basePen import decomposeQuadraticSegment
    out = []
    for o, a in rec.value:
        if o == 'moveTo': out.append([0, *a[0]])
        elif o == 'lineTo': out.append([1, *a[0]])
        elif o == 'curveTo': out.append([2, *[v for p in a for v in p]])
        elif o == 'qCurveTo':
            if a[-1] is None:                                    # contorno TrueType sin ningún punto en la curva
                a = a[:-1]; ini = ((a[-1][0] + a[0][0]) / 2, (a[-1][1] + a[0][1]) / 2); out.append([0, *ini]); a = (*a, ini)
            out += [[3, *p, *q] for p, q in (decomposeQuadraticSegment(a) if len(a) > 1 else [])] or [[1, *a[0]]]
        elif o == 'closePath': out.append([4])
        elif o == 'endPath': out.append([5])
    return out


def _dibujos(gs, orden, codigos, anchos, hints, piezas=False):
    L = []; orden = sorted(orden, key=lambda n: (n != '.notdef', not codigos.get(n), min(codigos.get(n) or [0])))      # por código Unicode
    for n in orden:
        rec = DecomposingRecordingPen(gs)
        try: gs[n].draw(rec)
        except Exception: rec.value = []
        d = _ops(rec); L.append(dict(n=n, u=codigos.get(n, []), a=anchos(n), d=d, p=sum(x[0] < 4 for x in d), h=hints(n)))
        if piezas:                                               # letra hecha con otras: á = a + acento
            q = RecordingPen(); gs[n].draw(q); c = [[a[0], *a[1]] for o, a in q.value if o == 'addComponent']
            if c: q.value = [x for x in q.value if x[0] != 'addComponent']; L[-1].update(c=c, o=_ops(q))
    return L


def dibujos_ufo(ruta):
    r = ruta if isinstance(ruta, Memoria) else UFOReader(ruta); gs = D = Leidas(r.getGlyphSet()); i = info_ufo(r); orden = orden_ufo(r, gs); K = kerning_ufo(r, gs)
    return dict(ps=i.postscriptFontName, familia=i.familyName, estilo=i.styleName, em=i.unitsPerEm, asc=i.ascender, desc=i.descender, may=getattr(i, 'capHeight', None), equis=getattr(i, 'xHeight', None), angulo=i.italicAngle, kerning=len(K), pares=[[a, b, v] for (a, b), v in K.items()],
                glifos=_dibujos(gs, orden, {n: list(D[n].unicodes) for n in orden}, lambda n: D[n].width, lambda n: HINTS in D[n].lib, True), escala=r.readLib().get(ESCALA), signos=r.readLib().get(SIGNOS), nuevas=r.readLib().get(NUEVAS, []), turnos=r.readLib().get(TURNOS, True),
                autor=getattr(i, 'openTypeNameDesigner', None) or '', copyright=i.copyright)


def dibujos_sfnt(t):
    gs = t.getGlyphSet(); orden = t.getGlyphOrder(); cod = {}; nom = t['name']
    for u, n in sorted((t.getBestCmap() or {}).items()): cod.setdefault(n, []).append(u)
    k = len(getattr(t['kern'].kernTables[0], 'kernTable', {})) if 'kern' in t else None
    return dict(autor=nom.getDebugName(9) or '', copyright=nom.getDebugName(0) or '', ps=nom.getDebugName(6) or '', familia=nom.getBestFamilyName() or '', estilo=nom.getBestSubFamilyName() or '', em=t['head'].unitsPerEm,
                asc=t['hhea'].ascent, desc=t['hhea'].descent, may=getattr(t.get('OS/2'), 'sCapHeight', None), equis=getattr(t.get('OS/2'), 'sxHeight', None), angulo=getattr(t.get('post'), 'italicAngle', 0), kerning=k, glifos=_dibujos(gs, orden, cod, lambda n: gs[n].width, lambda n: False))


# ------------------------------------------------- editar
BASICAS = [*range(0x20, 0x7F), *range(0xA0, 0x100), 0x131, 0x152, 0x153, 0x160, 0x161, 0x178, 0x17D, 0x17E, 0x192, 0x2C6, 0x2DC, 0x2013, 0x2014, 0x2018, 0x2019, 0x201A,
           0x2C7, 0x2DA, 0x201C, 0x201D, 0x201E, 0x2020, 0x2021, 0x2022, 0x2026, 0x2030, 0x2039, 0x203A, 0x20AC, 0x2122]


def ps_de(familia, estilo): return nombre_ps(unicodedata.normalize('NFKD', f'{familia}-{estilo}').replace(' ', ''))      # «í» se queda en «i»


def nueva(ruta, familia, estilo):
    """Una fuente vacía con el alfabeto latino, lista para dibujar."""
    ps = ps_de(familia, estilo); w = UFOWriter(ruta); gs = w.getGlyphSet(); orden = ['.notdef']
    gs.writeGlyph('.notdef', Obj(width=500, unicodes=[], lib={}), lambda pp: None)
    for u in BASICAS:
        if u in (0xA0, 0xAD): continue
        n = agl.UV2AGL.get(u) or f'uni{u:04X}'; orden.append(n)
        gs.writeGlyph(n, Obj(width=250 if u == 0x20 else 600, unicodes=[u] + {0x20: [0xA0], 0x2D: [0xAD]}.get(u, []), lib={}), lambda pp: None)
    gs.writeContents(); w.writeLayerContents(); cur = 'italic' in estilo.lower() or 'cursiva' in estilo.lower()
    w.writeInfo(Obj(familyName=familia, styleName=estilo, postscriptFontName=ps, postscriptFullName=f'{familia} {estilo}', unitsPerEm=1000, ascender=800, descender=-200, italicAngle=-12 if cur else 0))
    w.writeKerning({}); w.writeGroups({}); w.writeFeatures(''); w.writeLib({'public.glyphOrder': orden}); w.close()


def guardar(base, cambios, destino):
    """Copia el proyecto en una carpeta nueva y escribe encima solo las letras cambiadas. El de partida no se toca."""
    if os.path.exists(destino): raise tipo1.Problema('ya hay algo en el sitio donde guardar')
    shutil.copytree(base, destino); w = UFOWriter(destino); gs = w.getGlyphSet(); alto = []
    for n in cambios.get('quitadas', []):
        if n in gs: gs.deleteGlyph(n)
    for n, c in cambios['letras'].items():
        o = Obj(width=0, lib={}, unicodes=[]); rec = RecordingPointPen()
        if n in gs: gs.readGlyph(n, o, rec)
        o.width = c['a']; d = c.get('d'); piezas = c.get('c') or []
        if d is None: gs.writeGlyph(n, o, rec.replay); continue                 # solo ha cambiado el ancho
        o.lib = {k: v for k, v in (getattr(o, 'lib', None) or {}).items() if k not in (HINTS, LINEA)}      # los hints eran del dibujo de antes

        def dibujar(pp, d=d, piezas=piezas):
            for b, *m in piezas: pp.addComponent(b, tuple(m))
            sp = SegmentToPointPen(pp, guessSmooth=True)
            for op, *a in d:
                q = list(zip(a[::2], a[1::2])); alto.extend(y for _, y in q)
                (sp.moveTo, sp.lineTo, sp.curveTo, None, sp.closePath, sp.endPath)[op](*q)
        gs.writeGlyph(n, o, dibujar)
    gs.writeContents(); r = UFOReader(destino); lib = r.readLib(); inf = Obj(); r.readInfo(inf)
    if cambios.get('alturas'): inf.capHeight, inf.xHeight = cambios['alturas']
    if cambios.get('lineas'): inf.ascender, inf.descender = cambios['lineas']
    if cambios.get('escala'): lib[ESCALA] = cambios['escala']
    if cambios.get('signos') is not None: lib[SIGNOS] = cambios['signos']
    if 'nuevas' in cambios:
        lib[NUEVAS] = cambios['nuevas']; lib[TURNOS] = cambios.get('turnos', True); v = [n for n in lib.get('public.glyphOrder', []) if n not in cambios.get('quitadas', [])]
        lib['public.glyphOrder'] = v + [n for n in cambios['nuevas'] if n not in v]
    if cambios.get('datos'):
        x = cambios['datos']; e = x['estilo']
        if e != getattr(inf, 'styleName', None) or x['familia'] != getattr(inf, 'familyName', None):
            if e != getattr(inf, 'styleName', None): inf.__dict__.pop('openTypeOS2WeightClass', None)
            for k in [k for k in inf.__dict__ if k.startswith(('openTypeName', 'styleMap', 'macintoshFOND', 'postscriptUniqueID'))]: delattr(inf, k)
            inf.familyName = x['familia']; inf.styleName = e; inf.postscriptFontName = ps_de(x['familia'], e); inf.postscriptFullName = f"{x['familia']} {e}"; inf.postscriptWeightName = e.split()[0]
        inf.openTypeNameDesigner = x['autor']; inf.copyright = x['copyright']
    if cambios.get('estilo'):                                          # otro peso: misma familia, otro nombre, y fuera las medidas de los trazos de antes
        e = cambios['estilo']; autor = getattr(inf, 'openTypeNameDesigner', None); fam = getattr(inf, 'familyName', None) or info_ufo(r).familyName
        for k in [k for k in inf.__dict__ if k.startswith(('postscriptStemSnap', 'postscriptForceBold', 'openTypeName', 'styleMap', 'macintoshFOND', 'postscriptUniqueID'))]: delattr(inf, k)
        if autor: inf.openTypeNameDesigner = autor
        inf.familyName = fam; inf.styleName = e; inf.postscriptFontName = ps_de(fam, e); inf.postscriptFullName = f'{fam} {e}'; inf.postscriptWeightName = e.split()[0]; inf.openTypeOS2WeightClass = cambios['peso']
    if alto and getattr(inf, 'openTypeHheaAscender', None) is not None:      # vino de un OTF o TTF: que lo cambiado no quede cortado. En las demás se calcula al exportar
        a, b = round(max(alto)), round(min(alto)); inf.openTypeHheaAscender = max(inf.openTypeHheaAscender, a); inf.openTypeHheaDescender = min(inf.openTypeHheaDescender, b)
        inf.openTypeOS2WinAscent = max(inf.openTypeOS2WinAscent, a); inf.openTypeOS2WinDescent = max(inf.openTypeOS2WinDescent, -b)
    w.writeInfo(inf)
    if cambios.get('kern'):
        K = r.readKerning(); hay = gs.keys(); uno, dos = grupos_kern(r, hay)
        for a, b, v in cambios['kern']:
            K.pop((a, b), None); v = round(v) if v == round(v) else v
            grupo = next((K[p] for p in ((a, dos.get(b)), (uno.get(a), b), (uno.get(a), dos.get(b))) if p in K), 0)
            if v != grupo: K[a, b] = v                                 # si el grupo ya da ese valor, no hace falta apuntarla
        w.writeKerning(K)
    w.writeLib(lib); w.close()


def kerning_sfnt(t):
    """El kerning de un OTF o TTF, pareja a pareja."""
    K = {}
    if 'GPOS' in t:
        g = t['GPOS'].table; ls = {i for f in (g.FeatureList.FeatureRecord if g.FeatureList else []) if f.FeatureTag == 'kern' for i in f.Feature.LookupListIndex}
        for i in sorted(ls):
            for s in g.LookupList.Lookup[i].SubTable:
                s = getattr(s, 'ExtSubTable', s)
                if type(s).__name__ != 'PairPos': continue
                v = lambda r: getattr(r, 'XAdvance', 0) or 0
                if s.Format == 1:
                    for a, ps in zip(s.Coverage.glyphs, s.PairSet):
                        for r in ps.PairValueRecord: K.setdefault((a, r.SecondGlyph), v(r.Value1))
                else:
                    c2 = {}
                    for b in t.getGlyphOrder(): c2.setdefault(s.ClassDef2.classDefs.get(b, 0), []).append(b)
                    for a in s.Coverage.glyphs:
                        for j, r in enumerate(s.Class1Record[s.ClassDef1.classDefs.get(a, 0)].Class2Record):
                            if v(r.Value1):
                                for b in c2.get(j, []): K.setdefault((a, b), v(r.Value1))
    elif 'kern' in t:
        for x in t['kern'].kernTables: K.update(getattr(x, 'kernTable', {}))
    return {p: v for p, v in K.items() if v}


def sfnt_a_ufo(t, d, ruta):
    """Un OTF o TTF, a proyecto para editar. `d` es lo que ha dado dibujos_sfnt. -> avisos"""
    av = []; nom = t['name']; kern = {}
    try: kern = kerning_sfnt(t)
    except Exception: av.append('no se ha podido leer el kerning: al guardar o exportar no irá')
    w = UFOWriter(ruta); gs = w.getGlyphSet()
    for g in d['glifos']:
        def dibujar(pp, g=g):
            sp = SegmentToPointPen(pp, guessSmooth=True); u = (0, 0)
            for op, *a in g['d']:
                q = list(zip(a[::2], a[1::2]))
                if op == 3:                                      # curva TrueType: la misma, con dos manejadores
                    c, z = q; sp.curveTo(*[(p[0] + (c[0] - p[0]) * 2 / 3, p[1] + (c[1] - p[1]) * 2 / 3) for p in (u, z)], z)
                else: (sp.moveTo, sp.lineTo, sp.curveTo, None, sp.closePath, sp.endPath)[op](*q)
                if q: u = q[-1]
        gs.writeGlyph(g['n'], Obj(width=g['a'], unicodes=g['u'], lib={}), dibujar)
    gs.writeContents(); w.writeLayerContents(); o = t['OS/2'] if 'OS/2' in t else Obj(); p = t['post'] if 'post' in t else Obj()
    w.writeInfo(Obj(openTypeNameDesigner=d.get('autor') or '', openTypeHheaAscender=d['asc'], openTypeHheaDescender=d['desc'], openTypeOS2WinAscent=getattr(o, 'usWinAscent', d['asc']), openTypeOS2WinDescent=getattr(o, 'usWinDescent', -d['desc']),
                    familyName=d['familia'] or d['ps'] or 'SinNombre', styleName=d['estilo'] or 'Regular', postscriptFontName=nombre_ps(d['ps'] or d['familia']), postscriptFullName=nom.getDebugName(4) or d['ps'],
                    unitsPerEm=d['em'], ascender=d['asc'], descender=d['desc'], copyright=nom.getDebugName(0) or '', openTypeOS2WeightClass=max(1, min(1000, getattr(o, 'usWeightClass', 400))),
                    italicAngle=getattr(p, 'italicAngle', 0), postscriptUnderlinePosition=getattr(p, 'underlinePosition', -100), postscriptUnderlineThickness=getattr(p, 'underlineThickness', 50)))
    w.writeKerning(kern); w.writeGroups({}); hay = set(t.getGlyphOrder())
    li = [f'  sub {LIGAS[n]} by {n};' for n in sorted(LIGAS, key=lambda n: -len(LIGAS[n])) if n in hay and all(c in hay for c in LIGAS[n].split())]
    w.writeFeatures('feature liga {\n' + '\n'.join(li) + '\n} liga;\n' if li else ''); w.writeLib({'public.glyphOrder': t.getGlyphOrder()}); w.close(); d['kerning'] = len(kern); d['pares'] = [[a, b, v] for (a, b), v in kern.items()]
    if 'GSUB' in t and {f.FeatureTag for f in (t['GSUB'].table.FeatureList.FeatureRecord if t['GSUB'].table.FeatureList else [])} - {'liga'}:
        av.append('si la guardas o la exportas desde aquí, pierde las funciones OpenType (versalitas, alternativas…); quedan las ligaduras fi y fl')
    if 'fvar' in t: av.append('es una fuente variable: se edita solo su estilo principal')
    return av


def leer_svg(ruta):
    """Los contornos de un SVG, con la y hacia arriba. Lo que está movido o girado por grupos, en su sitio."""
    from xml.etree import ElementTree as ET
    from fontTools.misc.transform import Transform
    from fontTools.pens.transformPen import TransformPen
    from fontTools.svgLib.path import shapes
    from fontTools.svgLib.path import parse_path
    rec = RecordingPen()

    def mover(t):
        m = Transform()
        for f, a in re.findall(r'(\w+)\s*\(([^)]*)\)', t or ''):
            v = [float(x) for x in re.findall(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?', a)]
            if f == 'matrix' and len(v) == 6: m = m.transform(v)
            elif f == 'translate' and v: m = m.translate(*v[:2])
            elif f == 'scale' and v: m = m.scale(*v[:2])
            elif f == 'rotate' and v:
                c = v[1:3] if len(v) == 3 else (0, 0); m = m.translate(*c).rotate(math.radians(v[0])).translate(-c[0], -c[1])
            elif f == 'skewX' and v: m = m.skew(math.radians(v[0]), 0)
            elif f == 'skewY' and v: m = m.skew(0, math.radians(v[0]))
        return m

    def entrar(e, m):
        if not isinstance(e.tag, str) or e.tag.split('}')[-1] in ('defs', 'clipPath', 'mask', 'symbol', 'pattern', 'marker'): return
        m = m.transform(mover(e.attrib.pop('transform', ''))); b = shapes.PathBuilder(); b.add_path_from_element(e)
        for d in b.paths: parse_path(d, TransformPen(rec, m))
        for h in e: entrar(h, m)
    try: entrar(ET.parse(ruta).getroot(), Transform(1, 0, 0, -1, 0, 0))
    except Exception as e: raise tipo1.Problema(f'no se puede leer ese SVG ({type(e).__name__})')
    return _ops(rec)
