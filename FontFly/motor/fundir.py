"""Funde los contornos que se cruzan, para que la letra quede con un solo borde y se vea igual en todas partes.

Cómo: se parte cada trazo donde toca a otro, se mira qué hay a cada lado de cada trozo (tinta o blanco), se tiran los
trozos con lo mismo a los dos lados y se cosen los demás. Los trazos que nadie toca salen idénticos.
Los puntos son números complejos (x + y·j): en Python es lo más rápido.

    fundir(ops) -> None si no hay nada que fundir, o lista de (op, origen): origen = número de la op de partida
    Lanza NoSale si el resultado no supera la comprobación; entonces hay que dejar la letra como estaba."""
from math import atan2, cos, pi, sin, tan

CERCA = 0.001           # dos puntos a menos de esto son el mismo
LADO = 0.004            # a qué distancia se mira a cada lado de un trozo
PELO = (0, 0.05, 0.12, 0.3)    # si algo coincide justo y no sale, se repite moviendo un pelo cada punto, y al final se devuelve a su sitio


class NoSale(Exception): pass


class Trazo:
    __slots__ = ('p', 'org', 'con', 'num', 'x0', 'x1', 'y0', 'y1', 'cortes')

    def __init__(s, p, org, con):
        s.p = p; s.org = org; s.con = con; s.cortes = []
        X = [z.real for z in p]; Y = [z.imag for z in p]; s.x0 = min(X); s.x1 = max(X); s.y0 = min(Y); s.y1 = max(Y)


def punto(p, t):
    if len(p) == 2: return p[0] + (p[1] - p[0]) * t
    u = 1 - t; return u * u * u * p[0] + 3 * u * u * t * p[1] + 3 * u * t * t * p[2] + t * t * t * p[3]


def pendiente(p, t):
    if len(p) == 2: return p[1] - p[0]
    u = 1 - t; return 3 * (u * u * (p[1] - p[0]) + 2 * u * t * (p[2] - p[1]) + t * t * (p[3] - p[2]))


def partir(p, t):
    a, b, c, d = p; ab = a + (b - a) * t; bc = b + (c - b) * t; cd = c + (d - c) * t
    abc = ab + (bc - ab) * t; bcd = bc + (cd - bc) * t; m = abc + (bcd - abc) * t
    return (a, ab, abc, m), (m, bcd, cd, d)


def tramo(p, t0, t1):
    if len(p) == 2: return (punto(p, t0), punto(p, t1))
    if t0 > t1: return tramo(p, t1, t0)[::-1]
    if t1 < 1: p = partir(p, t1)[0]
    if t0 > 0: p = partir(p, t0 / t1)[1]
    return p


def cruz(a, b): return a.real * b.imag - a.imag * b.real


def rectas(a, b, c, d, margen=0.0):
    """Cruce de dos rectas -> (t, s) o None."""
    u = b - a; v = d - c; k = cruz(u, v)
    if abs(k) < 1e-9 * (abs(u) * abs(v) + 1e-30): return None
    w = c - a; t = cruz(w, v) / k; s = cruz(w, u) / k
    return (t, s) if -margen <= t <= 1 + margen and -margen <= s <= 1 + margen else None


def caja(p):
    X = [z.real for z in p]; Y = [z.imag for z in p]; return min(X), max(X), min(Y), max(Y)


def plano(p):
    if len(p) == 2: return True
    k = min(0.05, 1e-6 + 0.03 * abs(p[3] - p[0])) if CERCA < 1e-4 else 0.05
    return abs(p[0] - 2 * p[1] + p[2]) < k and abs(p[1] - 2 * p[2] + p[3]) < k


def cruces(p, q):
    """Todos los cruces de dos trazos -> [(t, s)]"""
    if len(p) == 2 and len(q) == 2:
        r = rectas(p[0], p[1], q[0], q[1], 1e-6); return [r] if r else []
    out = []; pila = [(p, 0.0, 1.0, caja(p), q, 0.0, 1.0, caja(q))]; n = 0
    while pila:
        a, a0, a1, A, b, b0, b1, B = pila.pop(); n += 1
        if n > (600 if CERCA > 1e-4 else 5000): return out[:0]                         # van uno encima del otro: bastan los extremos
        if A[0] > B[1] + 1e-7 or B[0] > A[1] + 1e-7 or A[2] > B[3] + 1e-7 or B[2] > A[3] + 1e-7: continue
        pa, pb = plano(a), plano(b)
        if pa and pb:
            r = rectas(a[0], a[-1], b[0], b[-1], 0.02)
            if not r: continue
            t = a0 + (a1 - a0) * r[0]; s = b0 + (b1 - b0) * r[1]
            for _ in range(12):                             # afinar sobre la curva de verdad
                f = punto(p, t) - punto(q, s)
                if abs(f) < 1e-9: break
                u = pendiente(p, t); v = pendiente(q, s); k = cruz(u, v)
                if abs(k) < 1e-9: break
                t -= cruz(f, v) / k; s -= cruz(f, u) / k
                if not (-0.1 < t < 1.1 and -0.1 < s < 1.1): break
            t = min(max(t, 0.0), 1.0); s = min(max(s, 0.0), 1.0)
            if abs(punto(p, t) - punto(q, s)) < CERCA and not any(abs(t - x) < 1e-7 and abs(s - y) < 1e-7 for x, y in out): out.append((t, s))
        elif pb or (not pa and a1 - a0 >= b1 - b0):
            m = (a0 + a1) / 2; x, y = partir(a, 0.5); pila.append((x, a0, m, caja(x), b, b0, b1, B)); pila.append((y, m, a1, caja(y), b, b0, b1, B))
        else:
            m = (b0 + b1) / 2; x, y = partir(b, 0.5); pila.append((a, a0, a1, A, x, b0, m, caja(x))); pila.append((a, a0, a1, A, y, m, b1, caja(y)))
    return out


def posado(z, p):
    """¿Pasa el trazo p por el punto z? -> t o None"""
    if len(p) == 2:
        u = p[1] - p[0]; L = abs(u)
        if L < CERCA or abs(cruz(z - p[0], u)) / L > CERCA: return None
        w = z - p[0]; t = (w.real * u.real + w.imag * u.imag) / (L * L); return t if 0 <= t <= 1 else None
    pila = [(p, 0.0, 1.0)]
    while pila:
        a, t0, t1 = pila.pop(); A = caja(a)
        if not (A[0] - CERCA <= z.real <= A[1] + CERCA and A[2] - CERCA <= z.imag <= A[3] + CERCA): continue
        if t1 - t0 < 1e-3 or plano(a) and abs(a[3] - a[0]) < 1:
            t = (t0 + t1) / 2
            for _ in range(6):
                d = pendiente(p, t); e = z - punto(p, t); k = d.real ** 2 + d.imag ** 2
                if k < 1e-12: break
                t = min(max(t + (e.real * d.real + e.imag * d.imag) / k, 0.0), 1.0)
            if abs(punto(p, t) - z) <= CERCA: return t
            continue
        m = (t0 + t1) / 2; x, y = partir(a, 0.5); pila += [(x, t0, m), (y, m, t1)]
    return None


def lazo(p):
    """Una sola curva que se cruza a sí misma -> sus dos t, o nada."""
    if len(p) == 2: return []
    a = p[3] - 3 * p[2] + 3 * p[1] - p[0]; b = 3 * (p[2] - 2 * p[1] + p[0]); c = 3 * (p[1] - p[0]); k = cruz(b, a)
    if abs(k) < 1e-9: return []
    s = -cruz(c, a) / k; q = s * s + ((b * s + c) / a).real; D = s * s - 4 * q
    if D <= 1e-9: return []
    r = D ** 0.5; t = [(s - r) / 2, (s + r) / 2]
    return t if t[0] > 1e-6 and t[1] < 1 - 1e-6 else []


# ------------------------------------------------- dentro o fuera
def monotonos(trazos):
    """Trazos cortados para que solo suban o solo bajen: así contar cruces con una raya horizontal es exacto."""
    out = []
    for s in trazos:
        p = s.p
        if len(p) == 2: P = [p]
        else:
            a, b, c, d = (z.imag for z in p); A = -a + 3 * b - 3 * c + d; B = 2 * (a - 2 * b + c); C = b - a; ts = []
            if (b < a) == (d < a) and (b < d) == (a < d) and min(a, d) <= min(b, c) and max(a, d) >= max(b, c) and (b <= c) == (a <= d): ts = []
            elif abs(A) < 1e-9: ts = [-C / B] if abs(B) > 1e-9 else []
            else:
                D = B * B - 4 * A * C
                if D > 0: r = D ** 0.5; ts = sorted([(-B - r) / (2 * A), (-B + r) / (2 * A)])
            ts = [0.0] + [t for t in ts if 1e-6 < t < 1 - 1e-6] + [1.0]; P = [tramo(p, u, v) for u, v in zip(ts, ts[1:])]
            for i in range(len(P) - 1): P[i + 1] = (P[i][3],) + P[i + 1][1:]        # sin rendijas entre trozos
        for q in P:
            y0, y1 = q[0].imag, q[-1].imag
            if y0 != y1: X = [z.real for z in q]; out.append((min(y0, y1), max(y0, y1), min(X), max(X), 1 if y1 > y0 else -1, q))
    return out


def vueltas(z, mono):
    """Cuántas vueltas dan los contornos alrededor del punto. 0 = blanco."""
    x, y = z.real, z.imag; n = 0
    for y0, y1, x0, x1, sg, q in mono:
        if not y0 <= y < y1 or x1 <= x: continue
        if x0 > x: n += sg; continue
        if len(q) == 2: xx = q[0].real + (q[1].real - q[0].real) * (y - q[0].imag) / (q[1].imag - q[0].imag)
        else:
            a, b, c, d = (w.imag for w in q); lo, hi = 0.0, 1.0
            for _ in range(34):
                m = (lo + hi) / 2; u = 1 - m
                if (u * u * u * a + 3 * u * u * m * b + 3 * u * m * m * c + m * m * m * d < y) == (sg > 0): lo = m
                else: hi = m
            xx = punto(q, (lo + hi) / 2).real
        if xx > x: n += sg
    return n


# ------------------------------------------------- las letras
def contornos(ops, cerrados=True):
    """Dibujo -> lista de contornos, cada uno una lista de (puntos, número de op)."""
    cs = []; ini = act = None; ult = 0
    def cerrar():
        if cerrados and ini is not None and act != ini: cs[-1].append(((act, ini), ult))
    for i, (o, *a) in enumerate(ops):
        if o == 'M': cerrar(); ini = act = complex(*a); cs.append([]); ult = i
        elif o == 'L':
            z = complex(*a)
            if z != act: cs[-1].append(((act, z), i))
            act = z; ult = i
        elif o == 'C':
            b, c, z = complex(a[0], a[1]), complex(a[2], a[3]), complex(a[4], a[5])
            if not b == c == z == act:
                recta = abs(z - act) > 0 and all(abs(cruz(w - act, z - act)) < 1e-9 and 0 <= ((w - act) * (z - act).conjugate()).real <= abs(z - act) ** 2 for w in (b, c))
                cs[-1].append(((act, z) if recta else (act, b, c, z), i))
            act = z; ult = i
        elif o == 'Z': cerrar(); act = ini; ini = None if ini is None else ini
    cerrar(); return [c for c in cs if c]


def buscar_cortes(cs):
    """Apunta en cada trazo dónde lo toca otro. -> ¿hay algún cruce o roce?"""
    T = []; hay = False
    for k, c in enumerate(cs):
        for j, (p, i) in enumerate(c):
            s = Trazo(p, i, k); s.num = (j, len(c)); T.append(s); s.cortes = lazo(p)
            if s.cortes: hay = True
    orden = sorted(T, key=lambda s: s.y0); vivos = []
    for s in orden:
        vivos = [r for r in vivos if r.y1 >= s.y0 - CERCA]
        for r in vivos:
            if r.x0 > s.x1 + CERCA or s.x0 > r.x1 + CERCA: continue
            vec = 0
            if r.con == s.con:
                (a, n), (b, _) = r.num, s.num
                if (a + 1) % n == b: vec = 1
                if (b + 1) % n == a: vec += 2
            P, Q = r.p, s.p
            if vec:                                          # vecinos: el punto que comparten no cuenta
                if min(r.x1, s.x1) - max(r.x0, s.x0) < CERCA or min(r.y1, s.y1) - max(r.y0, s.y0) < CERCA:
                    if not (len(P) == 2 == len(Q)) or vec == 3: continue
                if len(P) == 2 == len(Q):
                    u, v = P[1] - P[0], Q[1] - Q[0]
                    if abs(cruz(u, v)) > 1e-9 * abs(u) * abs(v) or (u * v.conjugate()).real > 0: continue
            pares = []; a0, a1, b0, b1 = r.x0 - CERCA, r.x1 + CERCA, r.y0 - CERCA, r.y1 + CERCA
            for z, u in ((Q[0], 0.0), (Q[-1], 1.0)):
                if a0 <= z.real <= a1 and b0 <= z.imag <= b1 and (t := posado(z, P)) is not None: pares.append((t, u))
            a0, a1, b0, b1 = s.x0 - CERCA, s.x1 + CERCA, s.y0 - CERCA, s.y1 + CERCA
            for z, u in ((P[0], 0.0), (P[-1], 1.0)):
                if a0 <= z.real <= a1 and b0 <= z.imag <= b1 and (t := posado(z, Q)) is not None: pares.append((u, t))
            pares += cruces(P, Q)
            for t, u in pares:
                z = punto(P, t); a = min(abs(z - P[0]), abs(z - P[-1])) > CERCA; w = punto(Q, u); b = min(abs(w - Q[0]), abs(w - Q[-1])) > CERCA
                if a: r.cortes.append(t)
                if b: s.cortes.append(u)
                if a or b or not vec: hay = True
        vivos.append(s)
    return T, hay


def signo(c): return sum(cruz(p[i], p[i + 1]) for p, _ in c for i in range(len(p) - 1))


def fundir(ops):
    cs = contornos(ops)
    if not cs: return None
    T, hay = buscar_cortes(cs)
    if not hay:
        if len(cs) == 1: return None
        return sin_cruces(ops, cs, T)
    cs2 = del_derecho(cs, T)
    if cs2: cs = cs2; T, _ = buscar_cortes(cs)
    fallo = None
    for m in PELO:
        try:
            r = coser(menear(cs, m) if m else T); comprobar(monotonos(T), r); r = redondear(r, bool(m), cs); comprobar(monotonos(T), r, 1.6)
            sal = a_ops(r); return None if [o for o, _ in sal] == [tuple(o) for o in ops] else sal
        except (NoSale, ZeroDivisionError) as e: fallo = e
        finally: tolerancia(0.001, 0.004)
    raise NoSale(str(fallo))


def tolerancia(cerca, lado):
    global CERCA, LADO
    CERCA = cerca; LADO = lado


def menear(cs, m):
    """Ningún punto coincide ya con otro: el caso difícil se vuelve fácil. Siempre se mueve igual, para que salga siempre lo mismo."""
    tolerancia(1e-6, 2e-5); n = 0; out = []
    def g(z):
        nonlocal n; n += 1; return z + m * complex(n * 0.7548776662 % 1 - 0.5, n * 0.5698402910 % 1 - 0.5)
    for c in cs:
        P = [g(p[0]) for p, _ in c]; out.append([((P[k], *[g(z) for z in p[1:-1]], P[(k + 1) % len(c)]), i) for k, (p, i) in enumerate(c)])
    return buscar_cortes(out)[0]


def del_derecho(cs, T):
    """Dos piezas de una letra que se pisan y giran en sentidos contrarios dejarían un hueco donde se cruzan. No es un
    hueco querido: uno de verdad va dentro de su pieza. Se da la vuelta a la pieza que va al revés, con lo que lleve dentro."""
    if len(cs) < 2: return None
    areas = [signo(c) for c in cs]
    if min(areas) >= 0 or max(areas) <= 0: return None
    M = [monotonos([s for s in T if s.con == k]) for k in range(len(cs))]
    def muestra(k):                                                         # puntos del interior de la pieza
        m = M[k]
        if not m: return []
        x0, x1 = min(q[2] for q in m), max(q[3] for q in m); y0, y1 = min(q[0] for q in m), max(q[1] for q in m)
        z = (complex(x0 + (x1 - x0) * (n * 0.7548776662 % 1), y0 + (y1 - y0) * (n * 0.5698402910 % 1)) for n in range(1, 400))
        return [w for w in z if vueltas(w, m)][:120] or [punto(c[0], 0.4) for c in cs[k]]
    P = [muestra(k) for k in range(len(cs))]                                # es un hueco si casi toda su superficie cae dentro de otra mayor. A uno grande se le deja asomar un poco más
    dentro = [[a != b and abs(areas[b]) > abs(areas[a]) and sum(vueltas(z, M[b]) != 0 for z in P[a]) > (0.85 if abs(areas[a]) > abs(areas[b]) / 2 else 0.95) * len(P[a]) for b in range(len(cs))] for a in range(len(cs))]
    sueltas = [k for k in range(len(cs)) if not any(dentro[k])]; bueno = areas[max(sueltas, key=lambda k: abs(areas[k]))] > 0
    mal = {k for k in sueltas if areas[k] and (areas[k] > 0) != bueno}
    if not mal: return None
    for k in range(len(cs)):
        padres = [b for b in range(len(cs)) if dentro[k][b]]
        if padres:
            raiz = [b for b in padres if b in sueltas]
            if all(b in mal for b in raiz): mal.add(k)
    return [[(p[::-1], i) for p, i in reversed(c)] if k in mal else c for k, c in enumerate(cs)]


def sin_cruces(ops, cs, T):
    """Nadie toca a nadie: solo sobran los contornos que tienen tinta (o blanco) a los dos lados."""
    cajas = [(min(s.x0 for s in g), max(s.x1 for s in g), min(s.y0 for s in g), max(s.y1 for s in g)) for g in ([s for s in T if s.con == k] for k in range(len(cs)))]
    if not any(a is not b and a[0] >= b[0] and a[1] <= b[1] and a[2] >= b[2] and a[3] <= b[3] for a in cajas for b in cajas): return None
    mono = monotonos(T); fuera = set()
    for k, c in enumerate(cs):
        p = max((q for q, _ in c), key=lambda q: abs(q[-1] - q[0])); z = punto(p, 0.47); d = pendiente(p, 0.47)
        if not d: continue
        d = d / abs(d) * LADO * 1j
        if (vueltas(z + d, mono) != 0) == (vueltas(z - d, mono) != 0): fuera.add(k)
    if not fuera: return None
    r = [[(p, i, 0, 1, p) for p, i in c] for k, c in enumerate(cs) if k not in fuera]
    return a_ops(r)


def coser(T, tinta=None):
    """-> contornos: listas de (puntos, op de origen, t0, t1, trazo entero). tinta(z) dice si un punto va pintado"""
    nudos = {}

    def nudo(z):
        a, b = int(z.real // 0.05), int(z.imag // 0.05)
        for i in (a, a - 1, a + 1):
            for j in (b, b - 1, b + 1):
                for w in nudos.get((i, j), ()):
                    if abs(w - z) <= 2 * CERCA: return w
        nudos.setdefault((a, b), []).append(z); return z
    for s in T: nudo(s.p[0])
    mono = None if tinta else monotonos(T); tinta = tinta or (lambda z: vueltas(z, mono) != 0); vistos = {}; sale = {}; total = 0
    for s in T:
        ts = [0.0]
        for t in sorted(s.cortes) + [1.0]:
            if abs(punto(s.p, t) - punto(s.p, ts[-1])) > CERCA or (t == 1.0 and len(ts) == 1) or (t - ts[-1] > 0.05): ts.append(t)
        if ts[-1] != 1.0: ts[-1] = 1.0
        for t0, t1 in zip(ts, ts[1:]):
            q = tramo(s.p, t0, t1); a, b = nudo(q[0]), nudo(q[-1]); m = punto(q, 0.5)
            if a == b and abs(m - a) < 3 * CERCA: continue
            ig = vistos.setdefault(frozenset((a, b)), [])
            if any(abs(m - w) < 2 * CERCA for w in ig): continue           # otro trazo ya pasa por aquí
            ig.append(m); d = pendiente(q, 0.5)
            if not d: d = b - a
            d = d / abs(d) * LADO * 1j; iz, de = tinta(m + d), tinta(m - d)
            if iz == de: continue
            if not iz: a, b, q, t0, t1 = b, a, q[::-1], t1, t0             # la tinta, siempre a la izquierda
            q = (a,) + tuple(q[1:-1]) + (b,); sale.setdefault(a, []).append((q, s.org, t0, t1, s.p)); total += 1
    out = []
    while sale:
        ini = min(sale, key=lambda z: min(x[1] for x in sale[z])); act = ini; ant = None; c = []
        while True:
            l = sale.get(act)
            if not l: raise NoSale('un borde no cierra')
            if ant is None or len(l) == 1: x = l[0]
            else:
                atras = punto(ant[0], 0.96) - act; g = lambda x: (atan2(atras.imag, atras.real) - atan2((w := punto(x[0], 0.04) - act).imag, w.real)) % (2 * pi)
                x = min(l, key=g)
            l.remove(x)
            if not l: del sale[act]
            c.append(x); ant = x; act = x[0][-1]
            if act == ini: break
        out.append(unir(c))
    return [c for c in out if c and abs(signo([(x[0], 0) for x in c])) > 2]


def unir(c):
    """Vuelve a juntar los trozos seguidos de un mismo trazo."""
    r = []
    for x in c:
        if r and r[-1][4] is x[4] and r[-1][1] == x[1] and r[-1][3] == x[2]: r[-1] = junta(r[-1], x)
        else: r.append(x)
    if len(r) > 2 and r[-1][4] is r[0][4] and r[-1][1] == r[0][1] and r[-1][3] == r[0][2]: r[0] = junta(r.pop(), r[0])
    return r


def junta(a, b):
    q = tramo(a[4], a[2], b[3]); return ((a[0][0],) + tuple(q[1:-1]) + (b[0][-1],), a[1], a[2], b[3], a[4])


def redondear(cs, movido, orig):
    """Los puntos de siempre se quedan como estaban; los nuevos, a número entero."""
    fijos = {z for c in orig for p, _ in c for z in (p[0], p[-1])}; ent = lambda z: complex(round(z.real), round(z.imag))
    if movido: cerca = {}; [cerca.setdefault((round(z.real), round(z.imag)), z) for z in fijos]
    def pto(z):
        if z in fijos: return z
        if movido:
            w = cerca.get((round(z.real), round(z.imag)))
            if w is not None and abs(w - z) < 0.45: return w
        return ent(z)
    out = []
    for c in cs:
        d = []
        for q, i, t0, t1, p in c:
            a, b = pto(q[0]), pto(q[-1])
            if len(q) == 2: q = (a, b)
            elif not movido and {t0, t1} == {0, 1} and a == q[0] and b == q[-1]: pass
            else: q = (a, ent(q[1]), ent(q[2]), b)
            if a == b and (len(q) == 2 or max(abs(q[1] - a), abs(q[2] - a)) < 2): continue
            if len(q) == 2 and d and len(d[-1][0]) == 2 and abs(cruz(d[-1][0][1] - d[-1][0][0], b - a)) < 1e-9 and ((b - a) * (d[-1][0][1] - d[-1][0][0]).conjugate()).real > 0:
                q = (d[-1][0][0], b); d.pop()                               # dos rectas seguidas en la misma línea
            d.append((q, i, t0, t1, p))
        if len(d) > 1 and abs(signo([(x[0], 0) for x in d])) > 2: out.append(d)
    return out


def comprobar(mono, cs, margen=0.1, tinta=None):
    """Muestreo: donde había tinta sigue habiéndola, y donde no, tampoco. Lo pegado al borde no cuenta."""
    T = [Trazo(x[0], 0, 0) for c in cs for x in c]; m2 = monotonos(T)
    if not mono: return
    tinta = tinta or (lambda z: vueltas(z, mono) != 0)
    x0, x1 = min(q[2] for q in mono), max(q[3] for q in mono); y0, y1 = min(q[0] for q in mono), max(q[1] for q in mono)
    for k in range(1, 61):
        z = complex(x0 + (x1 - x0) * (k * 0.7548776662 % 1), y0 + (y1 - y0) * (k * 0.5698402910 % 1))
        n = vueltas(z, m2)
        if tinta(z) != (n != 0) or n not in (0, 1):
            v = {tinta(z + d) for d in (margen, -margen, margen * 1j, -margen * 1j)}
            if len(v) == 1: raise NoSale('el resultado no pinta lo mismo')


def a_ops(cs):
    out = []; f = lambda z: (int(z.real) if z.real == int(z.real) else round(z.real, 2), int(z.imag) if z.imag == int(z.imag) else round(z.imag, 2))
    for c in sorted(cs, key=lambda c: min(x[1] for x in c)):
        k = min(range(len(c)), key=lambda k: (c[k][1], c[k][2])); c = c[k:] + c[:k]
        out.append((('M', *f(c[0][0][0])), c[0][1]))
        for j, x in enumerate(c):
            q = x[0]
            if len(q) == 2:
                if j < len(c) - 1: out.append((('L', *f(q[1])), x[1]))
            else: out.append((('C', *f(q[1]), *f(q[2]), *f(q[3])), x[1]))
        out.append((('Z',), c[-1][1]))
    return out


# ------------------------------------------------- letras pintadas por capas y con trazo
def pintar(capas):
    """capas, de abajo arriba: (piezas, tinta); pieza = (contornos, par). La de encima tapa: negra pone tinta, blanca la quita.
    -> lista de (op, origen) con un solo borde por mancha. Lanza NoSale."""
    cs = []; plan = []
    for piezas, negra in capas:
        l = []
        for c, par in piezas: l.append((len(cs), len(cs) + len(c), par)); cs += c
        plan.append((negra, l))
    fijos = [c for piezas, _ in capas for con, _ in piezas for c in con if all(z.imag == round(z.imag, 2) and z.real == round(z.real, 2) for p, _ in c for z in p)]

    def mirar(T):
        de = [[] for _ in cs]
        for q in T: de[q.con].append(q)
        arriba = []
        for negra, l in reversed(plan):
            z = [(monotonos([q for k in range(a, b) for q in de[k]]), par) for a, b, par in l]
            arriba.append((negra, [(min(q[0] for q in m), max(q[1] for q in m), max(q[3] for q in m), m, par) for m, par in z if m]))

        def tinta(z):
            x, y = z.real, z.imag
            for negra, l in arriba:
                for y0, y1, x1, m, par in l:
                    if y0 <= y < y1 and x < x1:
                        n = vueltas(z, m)
                        if (n % 2 if par else n): return negra
            return False
        return tinta
    fallo = 'no queda nada'; T0 = buscar_cortes(cs)[0]; ver = mirar(T0); mono = monotonos(T0)
    for m in PELO + (0.2, 0.45, 0.6, 0.8):
        try:
            T = menear(cs, m) if m else T0
            r = coser(T, mirar(T) if m else ver); comprobar(mono, r, max(0.1, 2 * m), ver); r = redondear(r, bool(m), fijos); comprobar(mono, r, 1.6, ver)
            return a_ops(r)
        except (NoSale, ZeroDivisionError) as e: fallo = e
        finally: tolerancia(0.001, 0.004)
    raise NoSale(str(fallo))


def _unidad(z): return z / abs(z)


def _puntas(p):
    """Hacia dónde sale y hacia dónde llega un trazo."""
    q = [p[0]] + [z for z in p[1:] if abs(z - p[0]) > 1e-6]; r = [z for z in p[:-1] if abs(z - p[-1]) > 1e-6] + [p[-1]]
    return _unidad(q[1] - p[0]), _unidad(p[-1] - r[-2])


def _arco(c, a, giro):
    """Trozos de circunferencia de centro c desde el punto a; giro en radianes."""
    n = max(1, int(abs(giro) / (pi / 2) - 1e-9) + 1); g = giro / n; k = 4 / 3 * tan(g / 4) * 1j; r = a - c; out = []
    for _ in range(n):
        s = r * complex(cos(g), sin(g)); out.append((c + r, c + r + r * k, c + s - s * k, c + s)); r = s
    return out


def engordar(caminos, ancho, punta, esquina):
    """Un trazo de pluma con grosor -> piezas para pintar(). caminos = [(trazos, cerrado)].
    punta: 0 a ras, 1 redonda, 2 cuadrada. esquina: 0 en pico, 1 redonda, 2 cortada. Como en PostScript."""
    h = ancho / 2; out = []
    def abanico(z, a, giro): q = _arco(z, a, giro); out.append(([[(z, a)] + q + [(q[-1][-1], z)]], False))
    pieza = lambda *z: out.append(([[(z[i], z[(i + 1) % len(z)]) for i in range(len(z)) if z[i] != z[(i + 1) % len(z)]]], False))

    def lado(p, s, n0, n1):
        """El borde de un trozo de curva, a la distancia h, o None si no basta una sola curva."""
        def o(t):
            d = pendiente(p, t); return punto(p, t) + s * h * 1j * _unidad(d)
        e = 1e-3; a, b = p[0] + s * h * 1j * n0, p[-1] + s * h * 1j * n1
        try:
            a0, f, f2 = o(1e-6), o(e), o(2 * e); b0, g, g2 = o(1 - 1e-6), o(1 - e), o(1 - 2 * e)
            q = (a, a + (4 * f - 3 * a0 - f2) / (6 * e), b - (3 * b0 - 4 * g + g2) / (6 * e), b)
            return q, max(abs(((punto(q, t) - o(t)) * _unidad(pendiente(p, t)).conjugate()).imag) for t in (0.2, 0.4, 0.6, 0.8))
        except ZeroDivisionError: return None, 9e9

    def cuerpos(p, n0, n1, nivel):
        if len(p) == 2: return [((p[0] + h * 1j * n0, p[1] + h * 1j * n1), (p[0] - h * 1j * n0, p[1] - h * 1j * n1), False)]
        (a, ea), (b, eb) = lado(p, 1, n0, n1), lado(p, -1, n0, n1)
        if max(ea, eb) < 0.2: return [(a, b, (pendiente(a, 0.5) * pendiente(p, 0.5).conjugate()).real < 0 or (pendiente(b, 0.5) * pendiente(p, 0.5).conjugate()).real < 0)]
        if nivel == 6:
            giro = atan2(cruz(n0, n1), (n0 * n1.conjugate()).real); fuera = -1 if giro > 0 else 1
            if abs(giro) > 0.1: abanico(p[3], p[3] + fuera * h * 1j * _unidad(n0), giro)          # la pluma gira casi en el sitio
            return [((p[0] + h * 1j * n0, p[3] + h * 1j * n1), (p[0] - h * 1j * n0, p[3] - h * 1j * n1), True)]
        x, y = partir(p, 0.5); m = pendiente(p, 0.5); m = _unidad(m) if abs(m) > 1e-9 else _unidad(p[3] - p[0] or 1)
        return cuerpos(x, n0, m, nivel + 1) + cuerpos(y, m, n1, nivel + 1)

    for tr, cerrado in caminos:
        P = [p for p, _ in tr if max(abs(z - p[0]) for z in p) > 1e-6]
        if not P: continue
        if cerrado and abs(P[-1][-1] - P[0][0]) > 1e-6: P.append((P[-1][-1], P[0][0]))
        N = [list(_puntas(p)) for p in P]; juntas = []; rotas = [False] * len(P)
        for k in range(len(P) if cerrado else len(P) - 1):
            j = (k + 1) % len(P); u, v = N[k][1], N[j][0]
            if abs(cruz(u, v)) < 0.15 and (u * v.conjugate()).real > 0: N[k][1] = N[j][0] = 2 * _unidad(u + v) / abs(u + v)     # casi recto: una sola punta para los dos
            else: juntas.append((P[k][-1], u, v)); rotas[k] = True
        grupos = [[]]                                       # tiras seguidas, de esquina a esquina
        for p, (n0, n1), corte in zip(P, N, rotas):
            for b in cuerpos(p, n0, n1, 0):
                if b[2]: grupos += [[b], []]                # curva más cerrada que la pluma: ese trozo, suelto
                else: grupos[-1].append(b)
            if corte: grupos.append([])
        if len(grupos) == 1 and cerrado:                    # sin ninguna esquina: un anillo
            out.append(([[x[0] for x in grupos[0]], [x[1][::-1] for x in reversed(grupos[0])]], False)); grupos = []
        elif cerrado and not rotas[-1] and grupos[0] and grupos[-1]: grupos[0] = grupos.pop() + grupos[0]
        for g in grupos:
            if not g: continue
            a, b = [x[0] for x in g], [x[1][::-1] for x in reversed(g)]
            c = a + [(a[-1][-1], b[0][0])] + b + [(b[-1][-1], a[0][0])]; out.append(([[x for x in c if x[0] != x[-1] or len(x) > 2]], False))
        for z, u, v in juntas:
            c = cruz(u, v); giro = atan2(c, (u * v.conjugate()).real); s = -1 if giro > 0 else 1; w = cos(giro / 2); a, b = z + s * h * 1j * u, z + s * h * 1j * v
            if esquina == 1: abanico(z, a, giro)
            elif abs(c) < 1e-6: continue
            elif esquina == 0 and w > 0.1: pieza(z, a, z + s * h / w * 1j * _unidad(u + v), b)
            else: pieza(z, a, b)
        if not cerrado and punta:
            for z, u in ((P[0][0], -N[0][0]), (P[-1][-1], N[-1][1])):
                a, b = z - h * 1j * u, z + h * 1j * u
                if punta == 1: q = _arco(z, a, pi); out.append(([q + [(q[-1][-1], a)]], False))
                else: pieza(a, a + h * u, b + h * u, b)
    return out
