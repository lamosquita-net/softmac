"""Lector de fuentes PostScript Type 1 (Mac clásico y PC). Solo usa fontTools (MIT).

Escrito desde las especificaciones públicas: «Adobe Type 1 Font
Format», «Inside Macintosh: Text» (FOND) y «More Macintosh Toolbox» (recursos).
"""
import binascii, os, re, struct
from fontTools import agl
from fontTools.encodings.MacRoman import MacRoman
from fontTools.encodings.StandardEncoding import StandardEncoding
from fontTools.misc import eexec
from fontTools.misc.psCharStrings import T1CharString
from fontTools.t1Lib import T1Font, decryptType1
import fundir


class Problema(Exception):
    """Algo que hay que contarle al usuario con palabras normales."""


# ================================================== 1. envases de Mac
def _applefile(b):
    """AppleSingle (00051600) y AppleDouble (00051607)."""
    if len(b) < 26 or struct.unpack('>I', b[:4])[0] not in (0x00051600, 0x00051607): return None
    n = struct.unpack('>H', b[24:26])[0]
    ent = {}
    for i in range(n):
        t, o, l = struct.unpack('>III', b[26 + 12 * i:38 + 12 * i]); ent[t] = b[o:o + l]
    return ent.get(1, b''), ent.get(2, b'')


def _macbinary(b):
    if len(b) < 128 or b[0] or b[74] or not 1 <= b[1] <= 63: return None
    d, r = struct.unpack('>II', b[83:91])
    pad = lambda n: (n + 127) & ~127
    if binascii.crc_hqx(b[:124], 0) != struct.unpack('>H', b[124:126])[0] and (b[82] or 128 + pad(d) + r > len(b)):
        return None
    p = 128 + pad(struct.unpack('>H', b[120:122])[0])
    q = p + pad(d)
    if d + r == 0 or q + r > len(b): return None
    return b[p:p + d], b[q:q + r]


HQX = {c: i for i, c in enumerate(b'!"#$%&\'()*+,-012345689@ABCDEFGHIJKLMNPQRSTUVXYZ[`abcdefhijklmpqr')}


def _binhex(b):
    m = re.search(rb'BinHex 4\.0[^\r\n]*[\r\n]+\s*:', b)
    if not m: return None
    fin = b.find(b':', m.end())
    acc = bits = 0; crudo = bytearray()
    for c in b[m.end():fin if fin > 0 else len(b)]:
        if c in b' \t\r\n': continue
        if c not in HQX: raise Problema('BinHex dañado: contiene un carácter que no debería estar')
        acc = (acc << 6 | HQX[c]) & 0xffffff; bits += 6
        if bits >= 8: bits -= 8; crudo.append(acc >> bits & 255)
    out = bytearray(); i = 0
    while i < len(crudo):                                        # repeticiones con 0x90
        if crudo[i] == 0x90 and i + 1 < len(crudo):
            k = crudo[i + 1]; i += 2
            out += b'\x90' if k == 0 else out[-1:] * (k - 1)
        else: out.append(crudo[i]); i += 1
    n = out[0]; p = 1 + n + 1 + 4 + 4 + 2
    d, r = struct.unpack('>II', out[p:p + 8]); p += 8 + 2
    tr = []
    for l in (d, r):
        x = bytes(out[p:p + l]); crc = struct.unpack('>H', out[p + l:p + l + 2])[0]
        if binascii.crc_hqx(x, 0) != crc: raise Problema('BinHex dañado: no cuadra la suma de control')
        tr.append(x); p += l + 2
    return tuple(tr)


def _es_mapa(b):
    """¿Son estos bytes, tal cual, una bifurcación de recursos?"""
    if len(b) < 46: return False
    d, m, ld, lm = struct.unpack('>IIII', b[:16])
    return d >= 16 and m == d + ld and m + lm <= len(b) and lm >= 28


def bifurcacion(ruta):
    """Busca la bifurcación de recursos esté donde esté. Devuelve (bytes, de dónde salió) o (None, motivo)."""
    try:
        with open(os.path.join(ruta, '..namedfork', 'rsrc'), 'rb') as f:
            if b := f.read(): return b, 'bifurcación de recursos del propio fichero'
    except OSError: pass
    c, n = os.path.split(ruta)
    for cand, q in ((os.path.join(c, '._' + n), 'fichero ._ que lo acompaña'),
                    (os.path.join(c, '.AppleDouble', n), 'carpeta .AppleDouble (Netatalk)'),
                    (os.path.join(c, 'resource.frk', n), 'carpeta resource.frk (disco de PC)')):
        if not n.startswith('._') and os.path.isfile(cand):
            b = open(cand, 'rb').read(); a = _applefile(b)
            if a and a[1]: return a[1], q
            if _es_mapa(b): return b, q
    b = open(ruta, 'rb').read()
    if not b: return None, 'vacío: 0 bytes y sin bifurcación de recursos'
    for f, q in ((_applefile, 'AppleSingle/AppleDouble'), (_binhex, 'BinHex'), (_macbinary, 'MacBinary')):
        r = f(b)
        if r and r[1]: return r[1], q
    if _es_mapa(b): return b, 'bifurcación guardada como fichero normal'
    return None, 'sin recursos de Mac'


def recursos(b):
    """Mapa de recursos -> {(tipo, id): (nombre, datos)}."""
    d, m = struct.unpack('>II', b[:8]); tl, nl = struct.unpack('>HH', b[m + 24:m + 28])
    out = {}; t0 = m + tl
    for i in range((struct.unpack('>H', b[t0:t0 + 2])[0] + 1) & 0xffff):
        t, n, o = struct.unpack('>4sHH', b[t0 + 2 + 8 * i:t0 + 10 + 8 * i])
        for k in range(n + 1):
            r = t0 + o + 12 * k; rid, no, at = struct.unpack('>hhI', b[r:r + 8]); p = d + (at & 0xffffff)
            nom = b[m + nl + no + 1:m + nl + no + 1 + b[m + nl + no]] if no != -1 else b''
            out[t.decode('mac_roman'), rid] = nom.decode('mac_roman'), b[p + 4:p + 4 + struct.unpack('>I', b[p:p + 4])[0]]
    return out


def contornos_de_post(rec):
    """Une los trozos POST *por número* (fontTools los une en el orden del fichero, que no está garantizado)."""
    ids = sorted(i for t, i in rec if t == 'POST'); out = b''; fin = False
    for a, i in zip(range(ids[0], ids[0] + len(ids)), ids):
        if a != i: raise Problema(f'falta un trozo de la fuente (recurso POST {a})')
        x = rec['POST', i][1]
        if x[0] in (1, 2): out += x[2:]
        elif x[0] in (3, 5): fin = True; break
        elif x[0] == 4: raise Problema('los contornos están en la bifurcación de datos (POST tipo 4), sin probar')
    if not fin: raise Problema('la fuente está cortada: falta la marca de final')
    return out


# ================================================== 2. maleta: FOND
def leer_fond(nombre, b):
    pri, ult = struct.unpack('>HH', b[4:8]); an, ke, es = struct.unpack('>III', b[16:28])
    H = lambda p: struct.unpack('>H', b[p:p + 2])[0]
    h = lambda p: struct.unpack('>h', b[p:p + 2])[0]
    valor = lambda v: v if v > -0x4000 else -(v & 0x7fff)               # algunas antiguas escriben el signo aparte
    f = dict(familia=nombre, pantalla=[struct.unpack('>HHH', b[54 + 6 * i:60 + 6 * i]) for i in range(H(52) + 1 & 0xffff)],
             anchos={}, kern={}, ps={}, codificacion={})
    if an:
        p = an + 2
        for _ in range(H(an) + 1 & 0xffff):
            if p + 2 + 2 * (ult - pri + 1) > len(b): break             # tabla de anchos cortada; no se usa para convertir
            f['anchos'][H(p)] = {pri + k: h(p + 2 + 2 * k) / 4096 for k in range(ult - pri + 1)}; p += 2 + 2 * (ult - pri + 3)
    if ke and ke + 2 <= len(b):
        p = ke + 2
        for _ in range(H(ke) + 1 & 0xffff):            # 0xffff quiere decir «ninguna tabla»
            if p + 4 > len(b): break                   # tabla de kerning cortada: se aprovecha lo que haya
            e, n = H(p), H(p + 2); p += 4; n = min(n, (len(b) - p) // 4)
            f['kern'][e] = {(b[p + 4 * k], b[p + 4 * k + 1]): valor(h(p + 4 * k + 2)) / 4096 for k in range(n)}; p += 4 * n
    if es:
        ind = b[es + 10:es + 58]; n = H(es + 58); p = es + 60; cad = []
        for _ in range(n): cad.append(b[p + 1:p + 1 + b[p]]); p += 1 + b[p]
        for e in {e for _, e, _ in f['pantalla']} | set(f['anchos']) | set(f['kern']):
            k = ind[(e & 3) | ((e & ~7) >> 1 & 0x2f)]                # la tabla de nombres no cuenta el subrayado
            s = cad[0] + b''.join(cad[j - 1] for j in (cad[k - 1] if k > 1 else b''))
            f['ps'][e] = s.decode('mac_roman')
        ge = struct.unpack('>I', b[es + 2:es + 6])[0]                 # caracteres con nombre propio
        if ge and es + ge + 2 <= len(b):                               # algunas maletas apuntan fuera: se pasa por alto
            p = es + ge; n = H(p); p += 2                             # dos bytes de número y luego código + nombre
            for _ in range(n):
                f['codificacion'][b[p]] = b[p + 2:p + 2 + b[p + 1]].decode('mac_roman'); p += 2 + b[p + 1]
    return f


# ================================================== 3. PFM de Windows
def leer_pfm(b):
    if struct.unpack('<H', b[:2])[0] != 0x100: raise Problema('no es un .pfm')
    juego = b[85]; pri, ult = b[95], b[96]
    ext, driver = struct.unpack('<I', b[123:127])[0], struct.unpack('<I', b[139:143])[0]
    par = struct.unpack('<I', b[131:135])[0]; k = {}
    if par:
        for i in range(struct.unpack('<H', b[par:par + 2])[0]):
            x, y, v = struct.unpack('<BBh', b[par + 2 + 4 * i:par + 6 + 4 * i]); k[x, y] = v
    an = {pri + i: struct.unpack('<H', b[ext + 2 * i:ext + 2 + 2 * i])[0] for i in range(ult - pri + 1)} if ext else {}
    return dict(ps=b[driver:b.index(b'\0', driver)].decode('latin-1'), kern=k, anchos=an, simbolos=juego == 2)


def leer_afm(b):
    """Solo lo que hace falta (nombre y kerning), sin tropezar con acentos ni líneas raras."""
    t = b.decode('latin-1'); m = re.search(r'FontName\s+([^\r\n]+)', t)
    if not m: raise Problema('el .afm no dice de qué fuente es')
    k = {(x[1], x[2]): float(x[3]) for x in re.finditer(r'(?:^|[\r\n])[ \t]*KPX?[ \t]+(\S+)[ \t]+(\S+)[ \t]+(-?[\d.]+)', t)}
    return m[1].strip(), k


# ================================================== 4. contornos y hints
class Glifo:
    """ancho; ops = [('M',x,y) ('L',x,y) ('C',x1,y1,x2,y2,x3,y3) ('Z',)]; hints = [(desde qué op, {hstem}, {vstem})]"""
    def __init__(s): s.ancho = 0; s.sb = 0; s.ops = []; s.hints = [(0, set(), set())]; s.partes = None; s.avisos = set(); s.flex = 0; s.caja = None


def quitar_sueltos(g):
    """Puntos sueltos (un «mover» sin trazo): no pintan nada y estorban al generar la fuente."""
    ab = None; sobra = set()
    for i, o in enumerate(g.ops):                                           # cierres dobles y finales repetidos
        if o[0] == 'M': ab = i
        elif o[0] == 'Z':
            if ab is None: sobra.add(i)
            else:
                k = i - 1
                while k > ab and g.ops[k][0] == 'L' and g.ops[k][1:] == g.ops[ab][1:]: sobra.add(k); k -= 1
            ab = None
    if sobra:
        g.hints = [(d - sum(k < d for k in sobra), h, v) for d, h, v in g.hints]
        g.ops = [o for i, o in enumerate(g.ops) if i not in sobra]
    fuera = {k for i, o in enumerate(g.ops) if o[0] == 'M' and (i + 1 == len(g.ops) or g.ops[i + 1][0] in 'MZ')
             for k in ((i, i + 1) if i + 1 < len(g.ops) and g.ops[i + 1][0] == 'Z' else (i,))}
    if fuera:
        g.hints = [(d - sum(k < d for k in fuera), h, v) for d, h, v in g.hints]
        g.ops = [o for i, o in enumerate(g.ops) if i not in fuera]


def interpretar(cs, subrs):
    g = Glifo(); st = []; ps = []; x = y = 0; flex = None; abierto = False

    def mover(dx, dy):
        nonlocal x, y, abierto
        x += dx; y += dy
        if flex is None:
            if abierto and g.ops[-1][0] != 'M': g.ops.append(('Z',)); g.avisos.add('trazo sin cerrar: se ha cerrado')
            g.ops.append(('M', x, y)); abierto = True

    def empezar():                                                          # seguir dibujando tras cerrar, sin «mover»
        nonlocal abierto
        if not abierto: g.ops.append(('M', x, y)); abierto = True

    def linea(dx, dy):
        nonlocal x, y; empezar(); x += dx; y += dy; g.ops.append(('L', x, y))

    def curva(a, b, c, d, e, f):
        nonlocal x, y; empezar()
        p = (x + a, y + b, x + a + c, y + b + d); x, y = p[2] + e, p[3] + f; g.ops.append(('C', *p, x, y))

    def ejecutar(c):
        nonlocal st, x, y, flex, abierto
        c.decompile()
        for t in c.program:
            if not isinstance(t, str): st.append(t); continue
            a = st
            if t == 'hsbw': g.sb, g.ancho = a; x = g.sb; st = []
            elif t == 'sbw': g.sb, y, g.ancho, _ = a; x = g.sb; st = []
            elif t == 'rmoveto': mover(*a[-2:]); st = []
            elif t == 'hmoveto': mover(a[-1], 0); st = []
            elif t == 'vmoveto': mover(0, a[-1]); st = []
            elif t == 'rlineto': linea(*a); st = []
            elif t == 'hlineto': linea(a[0], 0); st = []
            elif t == 'vlineto': linea(0, a[0]); st = []
            elif t == 'rrcurveto': curva(*a); st = []
            elif t == 'vhcurveto': curva(0, a[0], a[1], a[2], a[3], 0); st = []
            elif t == 'hvcurveto': curva(a[0], 0, a[1], a[2], 0, a[3]); st = []
            elif t == 'closepath':
                if abierto:
                    ini = max(i for i, o in enumerate(g.ops) if o[0] == 'M')
                    if g.ops[-1][0] == 'L' and g.ops[-1][1:] == g.ops[ini][1:]: g.ops.pop()   # cierre repetido
                    g.ops.append(('Z',)); abierto = False
                st = []
            elif t in ('hstem', 'vstem'): g.hints[-1][1 if t == 'hstem' else 2].add((a[0] + (g.sb if t == 'vstem' else 0), a[1])); st = []
            elif t in ('hstem3', 'vstem3'):
                for i in (0, 2, 4): g.hints[-1][1 if t == 'hstem3' else 2].add((a[i] + (g.sb if t == 'vstem3' else 0), a[i + 1]))
                g.avisos.add('hints triples guardados como sencillos'); st = []
            elif t == 'dotsection': st = []
            elif t == 'div': d = st.pop(); st[-1] = st[-1] / d
            elif t == 'callsubr': ejecutar(subrs[int(st.pop())])
            elif t == 'return': return
            elif t == 'pop': st.append(ps.pop() if ps else 0)
            elif t == 'setcurrentpoint': st = []          # tras un flex ya estamos ahí; en letras con acento el número guardado es de otra letra
            elif t == 'callothersubr':
                k = st.pop(); n = int(st.pop()); arg = [st.pop() for _ in range(n)]       # arg[0] es el último
                if k == 1: flex = []
                elif k == 2: flex.append((x, y))
                elif k == 0:
                    p = flex; flex = None; g.flex += 1
                    g.ops += [('C', *p[1], *p[2], *p[3]), ('C', *p[4], *p[5], *p[6])]; ps = [arg[0], arg[1]]
                elif k == 3: ps = [arg[0]]; g.hints.append((len(g.ops), set(), set()))
                else:
                    ps = arg
                    if k not in (12, 13): g.avisos.add(f'usa una rutina PostScript no prevista (OtherSubr {k})')
            elif t == 'seac':
                asb, adx, ady, b, ac = a[-5:]
                g.partes = [(StandardEncoding[int(b)], 0, 0), (StandardEncoding[int(ac)], adx + g.sb - asb, ady)]; return
            elif t == 'endchar': return
            else: raise Problema(f'instrucción de dibujo desconocida: {t}')
    ejecutar(cs)
    if abierto: g.ops.append(('Z',)); g.avisos.add('trazo sin cerrar: se ha cerrado')
    g.hints = [h for i, h in enumerate(g.hints) if h[1] or h[2] or i == 0]
    quitar_sueltos(g)
    return g


def analizar_a_mano(b):
    """Segundo lector, para fuentes que el de fontTools no traga. No ejecuta PostScript: busca cada pieza por su forma."""
    i = b.find(b'currentfile eexec')
    if re.search(rb'/FontType\s+3', b): raise Problema('es PostScript Type 3 y no la hizo Fontographer: sin probar')
    if i < 0: raise Problema('no es una fuente Type 1: falta la parte cifrada')
    cl = b[:i]; q = b[i + 17:].lstrip(b' \t\r\n') if b[i + 17:i + 18] != b'\r' or b[i + 18:i + 19] == b'\n' else b[i + 18:]
    if re.match(rb'[0-9A-Fa-f\s]{8}', q): q = re.sub(rb'[^0-9A-Fa-f]', b'', q); q = binascii.unhexlify(q[:len(q) & ~1])
    pr = eexec.decrypt(q, 55665)[0][4:]; j = pr.find(b'/CharStrings')
    if j < 0: raise Problema('la parte cifrada de la fuente está dañada')

    def lista(z, k):
        m = re.search(rb'/' + k + rb'\s*[\[{]([^\]}]*)[\]}]', z); return [float(v) for v in m[1].split()] if m else []

    def num(z, k, d): m = re.search(rb'/' + k + rb'\s+(-?[\d.]+)', z); return float(m[1]) if m else d
    iv = int(num(pr[:j], b'lenIV', 4)); f = {}
    des = lambda x: eexec.decrypt(x, 4330)[0][iv:] if iv >= 0 else x
    m = re.search(rb'/FontName\s*/(\S+)', cl)
    if m: f['FontName'] = m[1].decode('latin-1')
    f['FontMatrix'] = lista(cl, b'FontMatrix')
    if len(f['FontMatrix']) != 6: raise Problema('la fuente no dice su escala')
    f['FontInfo'] = {k.decode(): v.decode('latin-1') for k, v in re.findall(rb'/(version|Notice|FullName|FamilyName|Weight)\s*\(((?:[^()\\]|\\.|\([^()]*\))*)\)', cl)}
    f['FontInfo']['ItalicAngle'] = num(cl, b'ItalicAngle', 0)
    if re.search(rb'/Encoding\s+StandardEncoding', cl): f['Encoding'] = list(StandardEncoding)
    else:
        f['Encoding'] = ['.notdef'] * 256
        for n, g in re.findall(rb'dup\s+(\d+)\s*/(\S+)\s+put', cl): f['Encoding'][int(n) & 255] = g.decode('latin-1')
    P = f['Private'] = {k: lista(pr[:j], k.encode()) for k in ('BlueValues', 'OtherBlues', 'StdHW', 'StdVW', 'StemSnapH', 'StemSnapV')}
    P['Subrs'] = []; sub = {}; cs = {}; p = pr.find(b'/Subrs')

    def trozos(patron, desde, hasta):
        z = re.compile(patron)
        while (m := z.search(pr, desde, hasta)):
            n = int(m[2]); fin = m.end() + n; yield m[1], pr[m.end():fin]; desde = fin
    if 0 <= p < j:
        for n, x in trozos(rb'dup\s+(\d+)\s+(\d+)\s+\S+ ', p, j): sub[int(n)] = x
    P['Subrs'] = [T1CharString(des(sub.get(k, b'')) if k in sub else b'\x0b') for k in range(max(sub, default=-1) + 1)]
    for n, x in trozos(rb'/(\S+)\s+(\d+)\s+(?:RD|-\||\S{1,3}) ', j + 12, len(pr)):
        cs.setdefault(n.decode('latin-1'), T1CharString(des(x)))
    if not cs: raise Problema('la fuente no trae letras')
    f['CharStrings'] = cs
    return f


class Fuente:
    def __init__(s, datos):
        t = T1Font.__new__(T1Font); t.encoding = 'latin-1'; t.data = datos
        try: t.parse()
        except Exception as e:
            if b'/BlendDesignPositions' in datos: raise Problema('es una fuente Multiple Master: sin probar')
            t.font = analizar_a_mano(datos); s.a_mano = f'{type(e).__name__}: {e}'
        f = t.font
        if 'BlendDesignPositions' in f.get('FontInfo', {}): raise Problema('es una fuente Multiple Master: sin probar')
        if 'FontName' not in f: raise Problema('la fuente no lleva nombre PostScript')
        s.ps = f['FontName']; s.info = f.get('FontInfo', {}); s.priv = f['Private']; s.matriz = f['FontMatrix']
        s.cod = f['Encoding']; s.cod_estandar = list(s.cod) == list(StandardEncoding)
        s.glifos = {n: interpretar(c, s.priv['Subrs']) for n, c in f['CharStrings'].items()}
        s.kern = {}; s.fuentes_kern = {}; s.familia = s.info.get('FamilyName', s.ps); s.estilo_mac = None; s.pantalla = []

    @classmethod
    def tipo3(cls, b):
        s = cls.__new__(cls); d = tipo3(b); s.__dict__.update(d); s.priv = {'Subrs': []}; s.cod_estandar = False
        s.kern = {}; s.fuentes_kern = {}; s.familia = s.ps; s.estilo_mac = None; s.pantalla = []; return s

    def nombre_mac(s, c, fond=None):
        if fond and c in fond['codificacion']: return fond['codificacion'][c]
        return (MacRoman if s.cod_estandar else s.cod)[c]

    def nombre_win(s, c, simbolos):
        if simbolos: return s.cod[c]
        try: u = ord(bytes([c]).decode('cp1252'))
        except UnicodeDecodeError: return None
        return next((n for n in agl.UV2AGL and [agl.UV2AGL.get(u)] if n in s.glifos), None)

    def sumar_kern(s, origen, pares):
        buenos = {(a, b): v for (a, b), v in pares.items() if a in s.glifos and b in s.glifos and v}
        s.fuentes_kern[origen] = buenos
        for p, v in buenos.items(): s.kern.setdefault(p, v)


# ================================================== 5. Type 3 de Fontographer 2 y 3
CAPAS = 'letra pintada por capas o con línea y no se ha podido pasar entera: solo va el contorno'
GRIS = 'letra con gris; una fuente solo tiene negro y blanco: el gris claro ha pasado a blanco y el oscuro a negro'
FINA = 'letra de línea sin grosor (la más fina que diera la impresora): se le ha puesto una centésima del tamaño'


def tipo3(b):
    """Fontographer 2 y 3 podían guardar la fuente como PostScript Type 3: cada letra es una cadena de bytes y la
    propia fuente trae escrito cómo leerla (/UCS y /UVec). Menos de 200: número. De 200 a 232: número grande.
    De 233 en adelante: una orden de la lista /UVec. Aquí se sigue esa lista, sin ejecutar PostScript."""
    m = re.search(rb'/UVec\s*\[(.*?)\]\s*def\s*/UCS', b, re.S)
    if not m: raise Problema('es PostScript Type 3 y no la hizo Fontographer: sin probar')
    if not re.search(rb'/UCS\s*\{dup 200 lt\{100 sub\}\{dup 233 lt\{216 sub\s+100 mul add\}', b): raise Problema('es una Type 3 de Fontographer con otra manera de guardar los números')
    ordenes = [' '.join(x.decode('latin-1').split()) for x in re.findall(rb'\{([^{}]*)\}', m[1])]
    vv = re.search(rb'/VVec\s*\[(.*?)\]\s*def', b, re.S); vv = [x.decode() for x in re.findall(rb'\{([^{}]*)\}', vv[1])] if vv else []
    z = b[max(0, b.rfind(b'/$', 0, b.find(b'/FontType 3'))):]
    m = re.search(rb'/FontName\s*[(/]([^)\s]+)', z); inv = re.search(rb'/InvMtx\s*\[([^\]]*)', z)
    if not m or not inv: raise Problema('a la Type 3 le falta el nombre o la escala')
    em = float(inv[1].split()[0]); grosor = re.search(rb'/StrokeWidth\s+([\d.]+)', z); pinta = re.search(rb'/PaintType\s+(\d)', z)
    crudas = {n.decode('latin-1'): bytes.fromhex(re.sub(rb'\s', b'', h).decode()) for n, h in re.findall(rb'/([^\s<>/{}()]+)\s*\{?\s*<([0-9A-Fa-f\s]*)>\s*(?:def|\{UCS\})', z)}
    if not crudas: raise Problema('la Type 3 no trae letras que se puedan leer')
    v = re.search(rb'MacVec 0 /Helvetica.*?(/NUL.*?) MacVec 0 32', b, re.S); w = re.search(rb'(/Adieresis.*?)\s*MacVec 128 128', b, re.S)
    cod = ['.notdef'] * 256; cod[32:127] = StandardEncoding[32:127]; cod[0x27] = 'quotesingle'; cod[0x60] = 'grave'
    if w:
        alto = [x.decode() for x in re.findall(rb'/([^\s/]+)', w[1])]; cod[128:128 + len(alto)] = alto
    for n, g in re.findall(rb'(?:dup|Encoding)\s+(\d+)\s*/(\S+)\s+put', z): cod[int(n) & 255] = g.decode('latin-1')
    pluma = float(grosor[1]) if grosor else 0
    glifos = {n: _letra3(n, crudas, cod, ordenes, vv, pluma, em) for n in crudas}
    if '.notdef' not in glifos: glifos['.notdef'] = Glifo(); glifos['.notdef'].ancho = 500
    if pinta and pinta[1] != b'0':
        for g in glifos.values(): g.avisos.add('la fuente es de línea (contorno sin rellenar): hay que darle grosor')
    return dict(ps=m[1].decode('latin-1'), info={}, cod=cod, glifos=glifos, matriz=[1 / em, 0, 0, 1 / em, 0, 0], clase='Type 3')


def _letra3(nombre, crudas, cod, ordenes, vv, pluma, em):
    g = Glifo(); par = False; capas = []; tapado = False                    # capas: (qué, camino, gris, grosor, punta, esquina, matriz)

    def dibujar(n, mat, nivel, gris=0, punta=0, esquina=0):
        nonlocal par, tapado
        ancho = pluma; borde = None; cam = []
        def pintar(que):
            nonlocal cam
            if que != 'línea': capas.append((que, cam, gris))
            tono = gris if que == 'línea' else borde
            if que == 'línea' or borde is not None and (ancho or gris != borde): capas.append(('línea', cam, tono, ancho, punta, esquina, mat))
            cam = []
        if nivel > 5: raise Problema('letra que se llama a sí misma')
        st = []; x = y = 0; xW = []; yW = []; abierto = False; matrices = []; pend = []
        P = lambda u, v: (mat[0] * u + mat[2] * v + mat[4], mat[1] * u + mat[3] * v + mat[5])
        def cerrar():
            nonlocal abierto
            if abierto:
                ini = max(i for i, o in enumerate(g.ops) if o[0] == 'M')
                if g.ops[-1][0] == 'L' and g.ops[-1][1:] == g.ops[ini][1:]: g.ops.pop()
                g.ops.append(('Z',)); abierto = False
        def suma():
            nonlocal st
            i = len(st) - 1 - st[::-1].index('['); l = st[i + 1:]; del st[i:]; r = []; t = 0
            for e in l: t += e; r.append(t)
            return r
        for c in crudas[n]:
            if c < 200: st.append(c - 100); continue
            if c < 233: st[-1] += (c - 216) * 100; continue
            if c - 233 >= len(ordenes): raise Problema('orden desconocida en la Type 3')
            o = ordenes[c - 233]
            if o == 'VVec exch get exec':
                o = vv[int(st.pop())]
                if o == '/xW sRV': xW = suma(); continue
                if o == '/yW sRV': yW = suma(); continue
                if o.endswith('sAV'): del st[len(st) - 1 - st[::-1].index('['):]; continue
            if o in ('moveto', 'lineto', 'curveto'): x = y = 0; o = 'r' + o      # sin «r» delante son posiciones absolutas
            if o == '100 mul add': b_ = st.pop(); st[-1] += b_ * 100
            elif o == '100 mul': st[-1] *= 100
            elif o == '100 div': st[-1] /= 100
            elif o in ('rmoveto', 'LXY moveto', 'rlineto', 'LXY lineto', 'rcurveto', 'LXY3 curveto'):
                b_, a_ = st.pop(), st.pop()
                X, Y = (xW[int(a_)], yW[int(b_)]) if 'LXY' in o else (x + a_, y + b_)
                if 'move' not in o and (not cam or cam[-1][0] == 'Z'): cam.append(('M', *P(x, y)))
                if 'move' in o: cerrar(); g.ops.append(('M', *P(X, Y))); abierto = True; cam.append(g.ops[-1])
                elif 'line' in o: g.ops.append(('L', *P(X, Y))); cam.append(g.ops[-1])
                else:
                    y2, x2, y1, x1 = st.pop(), st.pop(), st.pop(), st.pop(); g.ops.append(('C', *P(x + x1, y + y1), *P(x + x2, y + y2), *P(X, Y))); cam.append(g.ops[-1])
                x, y = X, Y
            elif 'closepath' in o or o == 'Cp':
                cerrar(); cam.append(('Z',))
                if o == 'Cp': x = y = 0
            elif o == 'Cache':
                caja = st[-4:]; avance = st[-6]; del st[-6:]; x = y = 0
                if nivel == 0: g.ancho = avance; g.caja = caja; tapado = True
            elif o == 'SetWid':
                if nivel == 0: g.ancho = st[-1]
                if not tapado: gris = st[-2] if len(st) > 1 and st[-2] != '[' else 0
                del st[-2:]; x = y = 0
            elif o == '[': st.append('[')
            elif o == ']concat':
                i = len(st) - 1 - st[::-1].index('['); a, b_, c_, d, e, f = st[i + 1:]; del st[i:]; m = mat
                mat = (m[0]*a + m[2]*b_, m[1]*a + m[3]*b_, m[0]*c_ + m[2]*d, m[1]*c_ + m[3]*d, m[0]*e + m[2]*f + m[4], m[1]*e + m[3]*f + m[5])
            elif o == 'gsave': matrices.append((mat, gris, ancho, punta, esquina))
            elif o == 'ShowInt':
                k = int(st.pop()); h = str(k) if k > 255 else cod[k]
                if h in crudas: dibujar(h, mat, nivel + 1, gris, punta, esquina)
                else: g.avisos.add('le falta una pieza de otra letra')
                if matrices: mat, gris, ancho, punta, esquina = matrices.pop()
            elif o == 'ShowExt':
                del st[-2:]; g.avisos.add('usa una pieza de otra fuente que no está dentro')
                if matrices: mat, gris, ancho, punta, esquina = matrices.pop()
            elif o == 'stroke': cerrar(); pintar('línea')
            elif o == 'Eofill': cerrar(); par = True; pintar('par')
            elif o == 'Fill': cerrar(); pintar('lleno')
            elif o in ('setgray', 'Sg'):
                v = st.pop(); gris = gris if tapado else v
            elif o == 'setlinewidth': ancho = st.pop()
            elif o == 'setlinecap': punta = int(st.pop())
            elif o == 'setlinejoin': esquina = int(st.pop())
            elif o == 'Sstrk':                                              # el relleno llevará además un borde; las versiones nuevas dicen de qué gris
                borde = st.pop() if st and st[-1] != '[' else 0; borde = None if borde < 0 else 0 if tapado else borde
            else: raise Problema(f'orden de Type 3 sin prever: {o}')
        cerrar()
    dibujar(nombre, (1, 0, 0, 1, 0, 0), 0)
    g.ops = [(o, *[round(v, 2) for v in a]) for o, *a in g.ops]
    quitar_sueltos(g)
    capas = [c for c in capas if any(o[0] in 'LC' for o in c[1])]
    if any(c[0] == 'línea' or c[2] for c in capas): por_capas(g, capas, em)
    elif par: orientar(g)
    return g


def por_capas(g, capas, em):
    """La letra se pintaba en varias manos (sombra, blanco encima, borde…): se calcula la mancha negra que queda al final."""
    tonos = {c[2] for c in capas}; uno = len(tonos) == 1                    # de un solo tono: es la letra, sea cual sea su gris
    if tonos - {0, 1}: g.avisos.add(GRIS)
    manos = []
    for que, cam, gris, *l in capas:
        negra = uno or gris < 0.75
        if que != 'línea': manos.append(([(fundir.contornos(cam), que == 'par')], negra)); continue
        ancho, punta, esquina, m = l
        if ancho <= 0: g.avisos.add(FINA); ancho = em / 100
        d = m[0] * m[3] - m[1] * m[2]
        if not d: continue
        def ida(z): return complex(m[0] * z.real + m[2] * z.imag + m[4], m[1] * z.real + m[3] * z.imag + m[5])
        def vuelta(z): x, y = z.real - m[4], z.imag - m[5]; return complex((m[3] * x - m[2] * y) / d, (m[0] * y - m[1] * x) / d)
        caminos = []; sub = []
        for o in cam + [('M', 0, 0)]:
            if o[0] == 'M' and sub: caminos.append((sub, False)); sub = []
            if o[0] == 'Z':
                if sub: caminos.append((sub, True))
                sub = []; continue
            sub.append(o)
        caminos = [([(tuple(vuelta(z) for z in p), i) for c in fundir.contornos(s, z) for p, i in c], z) for s, z in caminos if len(s) > 1]
        manos.append(([([[(tuple(ida(z) for z in p), 0) for p in c] for c in con], par) for con, par in fundir.engordar(caminos, ancho, punta, esquina)], negra))
    try: r = fundir.pintar(manos); g.ops = [o for o, _ in r]
    except fundir.NoSale: g.avisos.add(CAPAS)


def orientar(g):
    """Estas letras se rellenaban «par-impar». Las fuentes de hoy miran el sentido de cada contorno:
    se cuenta dentro de cuántos está cada uno, y se da la vuelta a los que haga falta."""
    cs = []
    for o in g.ops:
        if o[0] == 'M': cs.append([])
        cs[-1].append(o)
    pol = []
    for c in cs:
        p = []
        for o, *a in c:
            if o in 'ML': p.append((a[0], a[1]))
            elif o == 'C':
                q = [p[-1], *zip(a[::2], a[1::2])]
                p += [tuple(sum(w * z[k] for w, z in zip(((1-t)**3, 3*t*(1-t)**2, 3*t*t*(1-t), t**3), q)) for k in (0, 1)) for t in (.25, .5, .75, 1)]
        pol.append(p)

    def dentro(q, p):
        r = False
        for (x1, y1), (x2, y2) in zip(p, p[1:] + p[:1]):
            if (y1 > q[1]) != (y2 > q[1]) and q[0] < (x2 - x1) * (q[1] - y1) / (y2 - y1) + x1: r = not r
        return r
    tam = [abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(p, p[1:] + p[:1]))) for p in pol]; out = []
    for i, (c, p) in enumerate(zip(cs, pol)):
        prueba = [p[len(p) * k // 7] for k in range(7)]                    # varios puntos: tienen que caer dentro casi todos (a un hueco grande se le deja asomar)
        prof = sum(sum(dentro(q, r) for q in prueba) > (3 if tam[i] > tam[j] / 2 else 5) for j, r in enumerate(pol) if j != i)
        area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(p, p[1:] + p[:1]))
        if area and (area > 0) == (prof % 2 == 1):                         # fuera: contra reloj; hueco: al revés
            pts = [c[0][1:]]; tr = []
            for o, *a in c[1:]:
                if o == 'Z': continue
                tr.append((o, pts[-1], a)); pts.append(tuple(a[-2:]))
            n = [('M', *pts[-1])]
            for o, ini, a in reversed(tr): n.append(('L', *ini) if o == 'L' else ('C', a[2], a[3], a[0], a[1], *ini))
            c = n + [('Z',)]
        out += c
    g.ops = out


# ================================================== 6. recorrer una carpeta y juntar piezas
def abrir_contornos(ruta):
    b = open(ruta, 'rb').read()
    if b[:1] == b'\x80':
        out = b''; p = 0
        while p < len(b) and b[p] == 0x80 and b[p + 1] in (1, 2):
            n = struct.unpack('<I', b[p + 2:p + 6])[0]
            if p + 6 + n > len(b): raise Problema('el .pfb está cortado')
            out += b[p + 6:p + 6 + n]; p += 6 + n
        return out, 'PFB (PC)'
    if b[:2] == b'%!' and re.search(rb'/FontType\s+3', b):
        if re.match(rb'%!PS-Adobe-\S+ EPSF', b) and b'definefont' not in b: raise Problema('es un dibujo EPS, no una fuente')
        return b, 'Type 3'
    if b[:2] == b'%!':
        if b'eexec' not in b: raise Problema('es un dibujo PostScript, no una fuente')
        from fontTools.t1Lib import readOther
        try: return readOther(ruta), 'PFA (texto)'
        except Exception as e: raise Problema(f'PostScript que no es Type 1 ({e})')
    return None, None


def leer_carpeta(carpeta):
    """Devuelve (fuentes, incidencias). Primero lee todo y luego empareja por el nombre PostScript,
    que es más fiable que el nombre del fichero."""
    fuentes = {}; fonds = []; afms = []; pfms = []; inc = []
    for d, sub, fs in os.walk(carpeta):
        sub.sort()
        for n in sorted(fs):
            r = os.path.join(d, n)
            if n == '.DS_Store' or n.startswith('Icon\r'): continue
            if n.startswith('._') and os.path.exists(os.path.join(d, n[2:])): continue
            if any(x in d.split(os.sep) for x in ('.AppleDouble', 'resource.frk')): continue
            try:
                e = n.lower().rsplit('.', 1)[-1]
                if e == 'afm': afms.append((r, leer_afm(open(r, 'rb').read()))); continue
                if e == 'pfm': pfms.append((r, leer_pfm(open(r, 'rb').read()))); continue
                cab = open(r, 'rb').read(16)
                if cab[:4] == b'SIT!' or cab[:8] == b'StuffIt ': raise Problema('es un archivo StuffIt: hay que descomprimirlo antes')
                if cab[:3] == b'Cff' and cab[3:4] in b'12': raise Problema('es un .fog de Fontographer: no es una fuente Type 1')
                datos, q = abrir_contornos(r)
                if datos is None:
                    b, q = bifurcacion(r)
                    if b is None:
                        if q.startswith('vacío'): raise Problema('0 bytes: se copió sin su bifurcación de recursos. Aquí no queda nada; busca otra copia')
                        continue
                    rec = recursos(b)
                    for (t, i), (nom, x) in rec.items():
                        if t == 'FOND': fonds.append((r, leer_fond(nom, x)))
                    if not any(t == 'POST' for t, _ in rec):
                        if any(t == 'sfnt' for t, _ in rec): inc.append((r, 'lleva una fuente TrueType dentro de la maleta (no es Type 1)'))
                        continue
                    datos = contornos_de_post(rec)
                f = Fuente.tipo3(datos) if q == 'Type 3' else Fuente(datos); f.ruta = r; f.envase = q
                if f.ps in fuentes: inc.append((r, f'repetida: ya hay una {f.ps} en {fuentes[f.ps].ruta}'))
                else: fuentes[f.ps] = f
            except Problema as e: inc.append((r, str(e)))
            except Exception as e: inc.append((r, f'fichero dañado o raro ({type(e).__name__}: {e})'))
    for r, (ps, k) in afms:                                      # AFM y PFM van en milésimas; la fuente puede ir en otra escala
        if f := fuentes.get(ps): f.sumar_kern('AFM', {p: v / 1000 / f.matriz[0] for p, v in k.items()})
        else: inc.append((r, f'métricas sin contornos: falta la fuente {ps}'))
    for r, fo in fonds:
        for e, ps in fo['ps'].items():
            f = fuentes.get(ps)
            if not f: inc.append((r, f'la maleta «{fo["familia"]}» pide los contornos de {ps} y no están')); continue
            f.familia = fo['familia']; f.estilo_mac = e; f.pantalla = sorted(t for t, x, _ in fo['pantalla'] if x == e and t)
            upm = round(1 / f.matriz[0])
            f.sumar_kern('maleta', {(f.nombre_mac(a, fo), f.nombre_mac(b, fo)): round(v * upm) for (a, b), v in fo['kern'].get(e, {}).items()})
    for r, p in pfms:
        f = fuentes.get(p['ps'])
        if not f: inc.append((r, f'métricas sin contornos: falta la fuente {p["ps"]}')); continue
        f.sumar_kern('PFM', {(f.nombre_win(a, p['simbolos']), f.nombre_win(b, p['simbolos'])): v / 1000 / f.matriz[0] for (a, b), v in p['kern'].items()})
    for f in fuentes.values():
        if not f.fuentes_kern: inc.append((f.ruta, 'contornos sin métricas (ni maleta, ni AFM, ni PFM): se convierte, pero SIN kerning'))
    return list(fuentes.values()), inc
