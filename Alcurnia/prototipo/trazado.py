"""Decide qué personas se ven y dónde. No sabe nada de Qt ni de Gramps."""

MODOS = [("completo", "Árbol completo"), ("antepasados", "Solo antepasados"), ("descendientes", "Solo descendientes"), ("bloques", "Bloques horizontales"), ("abanico", "Abanico")]


class Medidas:
    """Tamaños del dibujo según el tamaño de letra elegido."""

    def __init__(self, t=1.0, bloques=False):
        self.nombre, self.apellido, self.fecha = 16 * t, 14.5 * t, 13.5 * t
        self.l1, self.l2, self.l3 = 20 * t, 18 * t, 17 * t
        self.bloques, self.hueco = bloques, 14
        if bloques:
            self.cara = 52
            self.ancho = 76 + 165 * t
            self.alto = max(self.cara, self.l1 + self.l2 + self.l3) + 14
        else:
            self.cara = 68
            self.ancho = 146 * t
            self.alto = self.cara + 5 + self.l1 + 2 * self.l2 + self.l3
        self.fila = self.alto + 66
        self.med = -self.alto / 2 + self.cara / 2  # altura del centro del retrato
        self.t = t

    def anillo(self, nivel):
        """(radio de dentro, radio de fuera) en el abanico. Tres anillos con la letra a lo ancho; desde el cuarto, hacia fuera."""
        cerca, lejos = 62 + self.l1 + 2 * self.l2 + self.l3, 190 * self.t; f = lambda n: 66 + min(n, 3) * cerca + max(0, n - 3) * lejos
        return f(nivel - 1), f(nivel)


class Estado:
    """Qué ramas están abiertas. Lo que no se ha tocado sigue la regla general."""

    def __init__(self, arriba=3, abajo=2, modo="completo"):
        self.arriba, self.abajo, self.modo, self.tocado = arriba, abajo, modo, {}

    def abierta(self, que, h, nivel):
        if (que, h) in self.tocado:
            return self.tocado[que, h]
        if que == "padres":
            return nivel < self.arriba
        if que == "hijos":
            return nivel < self.abajo
        return nivel == 0 and self.modo == "completo"  # hermanos: solo los de la persona del centro

    def cambia(self, que, h, nivel):
        self.tocado[que, h] = not self.abierta(que, h, nivel)


class Bloque:
    """Trozo de árbol medido desde su persona (0, 0): cuánto ocupa a cada lado."""
    __slots__ = ("izq", "der", "nodos", "lineas", "puntos", "botones")

    def __init__(self, medio):
        self.izq = self.der = medio
        self.nodos, self.lineas, self.puntos, self.botones = [], [], [], []

    def mete(self, otro, dx, dy):
        self.nodos += [(h, x + dx, y + dy, r) for h, x, y, r in otro.nodos]
        self.lineas += [[(x + dx, y + dy) for x, y in l] for l in otro.lineas]
        self.puntos += [[(x + dx, y + dy) for x, y in l] for l in otro.puntos]
        self.botones += [(q, h, n, x + dx, y + dy, t, a, lado) for q, h, n, x, y, t, a, lado in otro.botones]


def cuenta_de(n, uno, varios):
    return f"1 {uno}" if n == 1 else f"{n} {varios}"


def parte(ramas):
    m = len(ramas) // 2
    return [ramas[:m], ramas[m:]] if len(ramas) > 1 else [ramas, ramas]


def trazar(arbol, foco, est, M, tope=6000):
    return (_bloques if est.modo == "bloques" else _vertical)(arbol, foco, est, M, tope)


def _vertical(arbol, foco, est, M, tope):
    cuenta = [0]
    paso = M.ancho + M.hueco

    def arriba(h, nivel, lado, ramas):
        b = Bloque(paso / 2); b.nodos.append((h, 0, 0, ramas)); cuenta[0] += 1
        # Padres y hermanos van juntos: un solo mando por persona.
        ps = [(x, s) for x, s in zip(arbol.padres(h), (-1, 1)) if x]; propios = arbol.hermanos(h); hs = propios + arbol.medios(h)
        if not ps and not hs:
            return b
        cabe = cuenta[0] < tope
        ab = bool(ps) and cabe and est.abierta("padres", h, nivel); ah = bool(hs) and cabe and est.abierta("hermanos", h, nivel)
        y = -M.alto / 2 - 16
        if ah:
            for i, x in enumerate(hs):
                px = lado * (i + 1) * paso
                b.nodos.append((x, px, 0, ramas)); cuenta[0] += 1
                (b.lineas if i < len(propios) else b.puntos).append([(lado * len(propios) * paso if i >= len(propios) else 0, y), (px, y), (px, -M.alto / 2)])  # medios hermanos: a trazos
            if lado < 0:
                b.izq += len(hs) * paso
            else:
                b.der += len(hs) * paso
            if not ab:
                b.lineas.append([(0, y), (0, -M.alto / 2)])
        nh = cuenta_de(len(hs), "hermano", "hermanos") if propios else cuenta_de(len(hs), "medio hermano", "medios hermanos"); faltan = [t for t, x in (("padres", ps and not ab), (nh, hs and not ah)) if x]
        texto = faltan[0] if len(faltan) == 1 else f"{len(ps) + len(hs)} familiares"
        b.botones.append(("origen", h, nivel, 0, y if ab or ah else y - 24, texto + "|" + " y ".join(faltan or [t for t, x in (("padres", ps), (nh, hs)) if x]), not faltan, 0))
        if not ab:
            return b
        partes = parte(ramas)
        bl = [arriba(x, nivel + 1, s, partes[0 if s < 0 else 1]) for x, s in ps]
        d = (bl[0].der + bl[-1].izq) / 2
        xs = [-d, d] if len(bl) == 2 else [0]
        for c, x in zip(bl, xs):
            b.mete(c, x, -M.fila)
            b.izq, b.der = max(b.izq, c.izq - x), max(b.der, c.der + x)
        if len(bl) == 2:
            b.lineas += [[(xs[0], -M.fila + M.med), (xs[1], -M.fila + M.med)], [(0, -M.fila + M.med), (0, -M.alto / 2)]]
        else:
            b.lineas.append([(0, -M.fila + M.alto / 2), (0, -M.alto / 2)])
        return b

    def abajo(h, nivel, con_persona=True):
        b = Bloque(paso / 2)
        if con_persona:
            b.nodos.append((h, 0, 0, ())); cuenta[0] += 1
        un = arbol.uniones(h)
        for i, (par, _) in enumerate(un):
            x = (i + 1) * paso
            if par:
                b.nodos.append((par, x, 0, ())); cuenta[0] += 1
            b.lineas.append([(i * paso, M.med), (x if par else x - paso / 2, M.med)])
        b.der += len(un) * paso
        hijos = [(i, x) for i, (_, hs) in enumerate(un) for x in hs]
        if not hijos:
            return b
        ab = est.abierta("hijos", h, nivel) and cuenta[0] < tope
        b.botones.append(("hijos", h, nivel, paso / 2, M.alto / 2 + 14, cuenta_de(len(hijos), "hijo", "hijos"), ab, 0))
        if not ab:
            return b
        bl = [abajo(x, nivel + 1) for _, x in hijos]
        x = (len(un) * paso) / 2 - sum(c.izq + c.der for c in bl) / 2
        for (i, _), c in zip(hijos, bl):
            px = x + c.izq; x += c.izq + c.der
            b.mete(c, px, M.fila)
            sale = i * paso + paso / 2
            y = M.fila - M.alto / 2 - 14 - 7 * (len(un) - 1 - i)
            b.lineas.append([(sale, M.med), (sale, y), (px, y), (px, M.fila - M.alto / 2)])
            b.izq, b.der = max(b.izq, c.izq - px), max(b.der, c.der + px)
        return b

    if est.modo == "descendientes":
        return abajo(foco, 0)
    a = arriba(foco, 0, -1, (0, 1, 2, 3))
    if est.modo == "completo":
        a.mete(abajo(foco, 0, con_persona=False), 0, 0)
    return a


def _bloques(arbol, foco, est, M, tope):
    """Descendientes a la izquierda, antepasados a la derecha. Aquí izq/der miden hacia arriba y hacia abajo."""
    cuenta = [0]
    dx = M.ancho + 70

    def lado(h, nivel, ramas, s, con_persona=True):
        b = Bloque(M.alto / 2 + 6)
        if con_persona:
            b.nodos.append((h, 0, 0, ramas)); cuenta[0] += 1
        if s > 0:
            ps = [(x, r) for x, r in zip(arbol.padres(h), parte(ramas)) if x]
        else:
            ps = [(x, ()) for _, hs in arbol.uniones(h) for x in hs]
        if not ps:
            return b
        que = "padres" if s > 0 else "hijos"
        ab = est.abierta(que, h, nivel) and cuenta[0] < tope
        b.botones.append((que, h, nivel, s * (M.ancho / 2 + (17 if ab else 8)), 0, "padres" if s > 0 else cuenta_de(len(ps), "hijo", "hijos"), ab, 0 if ab else s))
        if not ab:
            return b
        bl = [lado(x, nivel + 1, r, s) for x, r in ps]
        y = -sum(c.izq + c.der for c in bl) / 2
        for c in bl:
            py = y + c.izq; y += c.izq + c.der
            b.mete(c, s * dx, py)
            b.lineas.append([(s * M.ancho / 2, 0), (s * dx / 2, 0), (s * dx / 2, py), (s * (dx - M.ancho / 2), py)])
            b.izq, b.der = max(b.izq, c.izq - py), max(b.der, c.der + py)
        return b

    a = lado(foco, 0, (0, 1, 2, 3), 1)
    a.mete(lado(foco, 0, (), -1, con_persona=False), 0, 0)
    # Parejas y hermanos de la persona del centro, debajo de ella, sin tapar a nadie más: es su propia columna.
    y = M.alto / 2 + 34
    for par, _ in arbol.uniones(foco):
        if par:
            a.nodos.append((par, 0, y + M.alto / 2, ())); a.lineas.append([(0, y + M.alto / 2), (0, 0)]); y += M.alto + 12
    return a


def abanico(arbol, foco, est, tope=6000):
    """[(persona o None, de quién es padre o madre, 0 padre o 1 madre, nivel, ángulo donde empieza, cuánto abre, ¿tiene más padres sin enseñar?)]
    Los ángulos, en grados: 180 a la izquierda y 0 a la derecha. None es un hueco: falta esa persona."""
    r, cola = [], [(foco, 0, 180.0, 180.0)]
    for h, nivel, desde, abre in cola:  # la lista crece mientras se recorre: sale por generaciones
        for i, p in enumerate(arbol.padres(h)):
            a = desde - i * abre / 2
            if p:
                sigue = any(arbol.padres(p)); mas = sigue and est.abierta("padres", p, nivel + 1) and len(cola) < tope; r.append((p, h, i, nivel + 1, a, abre / 2, sigue and not mas))
                if mas or not sigue and nivel + 1 < est.arriba:
                    cola.append((p, nivel + 1, a, abre / 2))
            else:
                r.append((None, h, i, nivel + 1, a, abre / 2, False))
    return r


class Colores:
    """Cuatro colores, uno por cada abuelo de la persona principal. De ahí salen todos los demás."""

    def __init__(self, arbol, principal):
        self.arbol, self.base, self.hechos = arbol, {}, {}
        cola = [(principal, (0, 1, 2, 3))] if principal else []
        while cola:
            h, r = cola.pop()
            if h in self.base:  # antepasado por dos ramas (primos casados): lleva las dos
                r = tuple(sorted(set(r) | set(self.base[h])))
                if r == self.base[h]:
                    continue
            self.base[h] = r
            for p, q in zip(arbol.padres(h), parte(r) if len(r) in (2, 4) and h not in self.hechos else [r, r]):
                if p:
                    cola.append((p, q))
            self.hechos[h] = None
        self.hechos = {}
        for h, r in list(self.base.items()):
            suyos = arbol.padres(h)
            for x in arbol.hermanos(h):
                if x not in self.base and arbol.padres(x) == suyos:
                    self.hechos[x] = (r, False)

    def de(self, h):
        """(ramas, ¿mitad gris?): los que descienden de la familia llevan media corona gris por quien se unió a ella."""
        pila = [h]
        while pila:
            x = pila[-1]
            if x in self.base:
                self.hechos[x] = (self.base[x], False)
            if x in self.hechos:
                pila.pop(); continue
            ps = [p for p in self.arbol.padres(x) if p]
            faltan = [p for p in ps if p not in self.hechos and p not in pila]
            if faltan:
                pila += faltan; continue
            r = tuple(sorted({i for p in ps for i in self.hechos.get(p, ((), False))[0]}))
            self.hechos[x] = (r, bool(r)); pila.pop()
        return self.hechos[h]
