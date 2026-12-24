import AppKit

enum Util: Int { case mover, puntos, pluma }

/// Donde se dibuja la letra: puntos, manejadores, mover, escalar y pluma.
final class Lienzo: NSView {
    struct Ref: Hashable { let c: Int, i: Int }
    private enum Gesto {
        case nada, mano(CGPoint), marco(CGPoint, CGPoint), mover(CGPoint, Ref?), acento(CGPoint), manejador(Ref, salida: Bool), tramo(Int, Int, CGFloat, CGPoint)
        case escalar(Int, CGRect), izquierda(CGPoint), derecha(CGPoint), pluma(Ref)
    }

    let fuente: Fuente
    private(set) var dibujo = Dibujo()
    private(set) var sel: Set<Ref> = []
    var bloqueada = false { didSet { needsDisplay = true } }          // hecha con piezas de otras letras
    var acento: Range<Int>? { didSet { needsDisplay = true } }       // en una hecha con piezas, los contornos del acento: solo eso se mueve
    var alAcento: (CGPoint) -> Void = { _ in }
    var util = Util.puntos { didSet { trazo = nil; if util == .mover { sel = enteros(sel) } else if oldValue == .mover { sel = [] }; alSeleccionar(); needsDisplay = true; window?.invalidateCursorRects(for: self) } }
    var negro = false { didSet { needsDisplay = true } }
    /// Se llama al acabar cada cambio: dibujo de antes, dibujo nuevo y nombre del cambio.
    var alCambiar: (Dibujo, Dibujo, String) -> Void = { _, _, _ in }
    var alMover: (Dibujo) -> Void = { _ in }                          // mientras se arrastra
    var alSeleccionar: () -> Void = {}
    var alUtil: (Util) -> Void = { _ in }

    private var esc: CGFloat = 0.5, ori = CGPoint.zero, ajustada = false
    private var gesto = Gesto.nada, inicio = Dibujo(), trazo: Int?, raton: CGPoint?, espacio = false

    init(_ f: Fuente) { fuente = f; super.init(frame: NSRect(x: 0, y: 0, width: 700, height: 560)) }
    required init?(coder: NSCoder) { fatalError() }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }

    // MARK: qué se enseña
    func poner(_ d: Dibujo, nueva: Bool) {
        dibujo = d; trazo = nil
        if nueva { sel = []; ajustada = false; if bounds.width > 10 { ajustar() } } else { sel = sel.filter { $0.c < d.c.count && $0.i < d.c[$0.c].n.count } }
        alSeleccionar(); needsDisplay = true
    }
    func seleccionar(_ s: Set<Ref>) { sel = s; alSeleccionar(); needsDisplay = true }
    func seleccionar(contornos: Range<Int>) { seleccionar(Set(contornos.flatMap { c in dibujo.c[c].n.indices.map { Ref(c: c, i: $0) } })) }
    private func enteros(_ s: Set<Ref>) -> Set<Ref> { Set(Set(s.map(\.c)).filter { $0 < dibujo.c.count }.flatMap { c in dibujo.c[c].n.indices.map { Ref(c: c, i: $0) } }) }
    private func piezas(_ s: Set<Ref>) -> Set<Ref> { enteros(Set(Set(s.map(\.c)).flatMap { dibujo.pieza($0) }.map { Ref(c: $0, i: 0) })) }

    /// La caja de lo seleccionado; con los contornos completos cuentan también las curvas.
    var caja: CGRect? {
        guard !sel.isEmpty else { return nil }
        var r = CGRect.null
        for (c, l) in Dictionary(grouping: sel, by: { $0.c }) where c < dibujo.c.count {
            if l.count == dibujo.c[c].n.count { r = r.union(dibujo.c[c].ruta.boundingBoxOfPath) } else { for x in l { r = r.union(CGRect(origin: dibujo.c[c].n[x.i].p, size: .zero)) } }
        }
        return r.isNull ? nil : r
    }

    // MARK: ver
    private func aPantalla(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * esc + ori.x, y: p.y * esc + ori.y) }
    func enPantalla(_ p: CGPoint) -> CGPoint { aPantalla(p) }
    private func aLetra(_ p: CGPoint) -> CGPoint { CGPoint(x: (p.x - ori.x) / esc, y: (p.y - ori.y) / esc) }
    private var matriz: CGAffineTransform { CGAffineTransform(a: esc, b: 0, c: 0, d: esc, tx: ori.x, ty: ori.y) }

    func ajustar() {
        let r = CGRect(x: 0, y: fuente.bajo, width: max(dibujo.ancho, fuente.em * 0.2), height: max(fuente.alto, fuente.mayuscula) - fuente.bajo).union(dibujo.c.isEmpty ? .null : dibujo.caja)
        esc = min((bounds.width - 120) / r.width, (bounds.height - 70) / r.height); esc = max(esc, 0.001)
        ori = CGPoint(x: bounds.midX - r.midX * esc, y: bounds.midY - r.midY * esc); ajustada = true; needsDisplay = true
    }
    func acercar(_ k: CGFloat, en q: CGPoint? = nil) {
        let c = q ?? CGPoint(x: bounds.midX, y: bounds.midY), a = aLetra(c); esc = min(max(esc * k, 20 / fuente.em), 60_000 / fuente.em)
        ori = CGPoint(x: c.x - a.x * esc, y: c.y - a.y * esc); needsDisplay = true
    }
    override func setFrameSize(_ s: NSSize) { let a = frame.size; super.setFrameSize(s); if a != s { if ajustada && a.width > 10 { ori.x += (s.width - a.width) / 2; ori.y += (s.height - a.height) / 2 } else { ajustar() }; needsDisplay = true } }
    override func scrollWheel(with e: NSEvent) {
        if e.modifierFlags.contains(.command) || e.modifierFlags.contains(.option) { acercar(exp(e.scrollingDeltaY * (e.hasPreciseScrollingDeltas ? 0.01 : 0.1)), en: convert(e.locationInWindow, from: nil)); return }
        let k: CGFloat = e.hasPreciseScrollingDeltas ? 1 : 10; ori.x += e.scrollingDeltaX * k; ori.y -= e.scrollingDeltaY * k; needsDisplay = true
    }
    override func magnify(with e: NSEvent) { acercar(1 + e.magnification, en: convert(e.locationInWindow, from: nil)) }
    override func resetCursorRects() { addCursorRect(bounds, cursor: espacio ? .openHand : util == .pluma ? .crosshair : .arrow) }

    private var guias: [(CGFloat, String)] { [(0, "línea base"), (fuente.equis, "altura de x"), (fuente.mayuscula, "mayúsculas"), (fuente.alto, "ascendente"), (fuente.bajo, "descendente")] }

    override func draw(_ r: NSRect) {
        guard let c = NSGraphicsContext.current?.cgContext else { return }
        NSBezierPath(rect: bounds).addClip(); NSColor.textBackgroundColor.setFill(); bounds.fill(); var t = matriz
        let azul = NSColor.systemBlue, lin = { (a: CGPoint, b: CGPoint) in c.move(to: a); c.addLine(to: b) }
        // guías y márgenes
        c.setLineWidth(1); c.setStrokeColor(NSColor.tertiaryLabelColor.cgColor); var ocupadas: [CGFloat] = []
        for (y, n) in guias {
            let q = (aPantalla(CGPoint(x: 0, y: y)).y).rounded() + 0.5
            if y != 0 { c.setLineDash(phase: 0, lengths: [2, 4]) }; lin(CGPoint(x: 0, y: q), CGPoint(x: bounds.width, y: q)); c.strokePath(); c.setLineDash(phase: 0, lengths: [])
            if !ocupadas.contains(where: { abs($0 - q) < 13 }) { ocupadas.append(q); n.draw(at: CGPoint(x: 6, y: q + 1), withAttributes: [.font: NSFont.systemFont(ofSize: 10), .foregroundColor: NSColor.secondaryLabelColor]) }
        }
        c.setStrokeColor(azul.withAlphaComponent(0.7).cgColor)
        for x in [0, dibujo.ancho] { let q = aPantalla(CGPoint(x: x, y: 0)).x.rounded() + 0.5; lin(CGPoint(x: q, y: 0), CGPoint(x: q, y: bounds.height)) }
        c.strokePath()
        // la letra
        let todo = dibujo.ruta
        if let p = todo.copy(using: &t) {
            c.addPath(p); c.setFillColor((negro || bloqueada ? NSColor.textColor : NSColor.textColor.withAlphaComponent(0.13)).cgColor); c.fillPath()
            if bloqueada, !negro, let r = acento, r.upperBound <= dibujo.c.count { for k in r { if let q = dibujo.c[k].ruta.copy(using: &t) { c.addPath(q) } }; c.setFillColor(azul.cgColor); c.fillPath() }
            if negro || bloqueada { return }
            for k in dibujo.c { if let q = k.ruta.copy(using: &t) { c.addPath(q); c.setStrokeColor((k.cerrado ? NSColor.textColor : NSColor.systemRed).cgColor); c.strokePath() } }
        }
        if util == .mover {
            for k in Set(sel.map(\.c)) { if let q = dibujo.c[k].ruta.copy(using: &t) { c.addPath(q) } }
            c.setStrokeColor(azul.cgColor); c.strokePath()
            if let b = caja { c.stroke(b.applying(t)); for q in tiradores(b) { let z = CGRect(x: q.x - 3.5, y: q.y - 3.5, width: 7, height: 7); c.setFillColor(NSColor.textBackgroundColor.cgColor); c.fill(z); c.stroke(z) } }
        } else {
            for (k, con) in dibujo.c.enumerated() {
                for (i, n) in con.n.enumerated() where seVen(Ref(c: k, i: i)) {
                    let a = aPantalla(n.p); c.setStrokeColor(azul.withAlphaComponent(0.8).cgColor)
                    for h in [n.antes, n.luego] { if let h = h { let q = aPantalla(h); lin(a, q); c.strokePath(); c.setFillColor(azul.cgColor); c.fillEllipse(in: CGRect(x: q.x - 3, y: q.y - 3, width: 6, height: 6)) } }
                }
                for (i, n) in con.n.enumerated() {
                    let a = aPantalla(n.p), z = CGRect(x: a.x - 3.5, y: a.y - 3.5, width: 7, height: 7), s = sel.contains(Ref(c: k, i: i))
                    c.setFillColor(s ? azul.cgColor : NSColor.textBackgroundColor.cgColor); c.setStrokeColor(azul.cgColor)
                    if n.suave { c.fillEllipse(in: z); c.strokeEllipse(in: z) } else { c.fill(z); c.stroke(z) }
                }
            }
            if util == .pluma, let k = trazo, k < dibujo.c.count, let u = dibujo.c[k].n.last, let m = raton {
                c.setStrokeColor(azul.withAlphaComponent(0.6).cgColor); c.move(to: aPantalla(u.p)); let q = aPantalla(m)
                if let h = u.luego { c.addCurve(to: q, control1: aPantalla(h), control2: q) } else { c.addLine(to: q) }; c.strokePath()
            }
        }
        if case let .marco(a, b) = gesto { let z = CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y)).applying(t); c.setFillColor(azul.withAlphaComponent(0.1).cgColor); c.fill(z); c.setStrokeColor(azul.cgColor); c.stroke(z) }
    }
    /// Los manejadores se enseñan en los puntos elegidos y en sus vecinos.
    private func seVen(_ r: Ref) -> Bool {
        let n = dibujo.c[r.c].n.count; return sel.contains(r) || sel.contains(Ref(c: r.c, i: (r.i + 1) % n)) || sel.contains(Ref(c: r.c, i: (r.i + n - 1) % n))
    }
    private func tiradores(_ b: CGRect) -> [CGPoint] {                  // 0 abajo izquierda, y sigue contra el reloj
        [(b.minX, b.minY), (b.midX, b.minY), (b.maxX, b.minY), (b.maxX, b.midY), (b.maxX, b.maxY), (b.midX, b.maxY), (b.minX, b.maxY), (b.minX, b.midY)].map { aPantalla(CGPoint(x: $0.0, y: $0.1)) }
    }

    // MARK: ratón
    override func mouseDown(with e: NSEvent) {
        window?.makeFirstResponder(self); let v = convert(e.locationInWindow, from: nil), p = aLetra(v), may = e.modifierFlags.contains(.shift); inicio = dibujo; gesto = .nada
        if espacio { gesto = .mano(v); return }
        if bloqueada { if let r = acento, r.upperBound <= dibujo.c.count, r.contains(where: { dibujo.c[$0].ruta.boundingBoxOfPath.insetBy(dx: -4 / esc, dy: -4 / esc).contains(p) }) { gesto = .acento(p) } else { lados(v, p) }; return }
        switch util { case .puntos: tocarPuntos(v, p, may, e.clickCount); case .mover: tocarMover(v, p, may); case .pluma: tocarPluma(v, p) }
        alSeleccionar(); needsDisplay = true
    }
    private func lados(_ v: CGPoint, _ p: CGPoint) {
        if abs(v.x - aPantalla(CGPoint(x: dibujo.ancho, y: 0)).x) < 5 { gesto = .derecha(p) } else if abs(v.x - aPantalla(.zero).x) < 5 { gesto = .izquierda(p) }
    }
    private func nodo(_ v: CGPoint) -> Ref? {
        var m: (Ref, CGFloat)?
        for (c, k) in dibujo.c.enumerated() { for (i, n) in k.n.enumerated() { let d = (aPantalla(n.p) - v).largo; if d < 7, d < (m?.1 ?? 99) || (d == m?.1 && sel.contains(Ref(c: c, i: i))) { m = (Ref(c: c, i: i), d) } } }
        return m?.0
    }
    private func borde(_ p: CGPoint) -> (Int, Int, CGFloat)? {
        var m: (Int, Int, CGFloat, CGFloat)?
        for (c, k) in dibujo.c.enumerated() { if let x = k.cerca(p), x.dist * esc < 5, x.dist < (m?.3 ?? .infinity) { m = (c, x.tramo, x.t, x.dist) } }
        return m.map { ($0.0, $0.1, $0.2) }
    }
    private func tocarPuntos(_ v: CGPoint, _ p: CGPoint, _ may: Bool, _ veces: Int) {
        let n = nodo(v)
        if n == nil || !sel.contains(n!) {                              // un manejador a la vista manda más que un punto sin elegir
            for (c, k) in dibujo.c.enumerated() { for (i, x) in k.n.enumerated() where seVen(Ref(c: c, i: i)) {
                for (h, s) in [(x.luego, true), (x.antes, false)] { if let h = h, (aPantalla(h) - v).largo < 6 { gesto = .manejador(Ref(c: c, i: i), salida: s); return } }
            } }
        }
        if let r = n {
            if veces == 2 { hacer(dibujo.c[r.c].n[r.i].suave ? "Punto de esquina" : "Punto de curva") { $0.c[r.c].n[r.i].suave.toggle(); Lienzo.alinear(&$0.c[r.c], r.i) }; sel = [r]; return }
            if may { if sel.contains(r) { sel.remove(r); return }; sel.insert(r) } else if !sel.contains(r) { sel = [r] }
            gesto = .mover(p, r); return
        }
        if let (c, i, t) = borde(p) {
            if veces == 2 { sel = enteros([Ref(c: c, i: 0)]); return }
            let a = Ref(c: c, i: i), b = Ref(c: c, i: (i + 1) % dibujo.c[c].n.count)
            if may { sel.formUnion([a, b]) } else if !(sel.contains(a) && sel.contains(b)) { sel = [a, b] }
            gesto = dibujo.c[c].tramo(i).recto || sel.count > 2 ? .mover(p, nil) : .tramo(c, i, t, p); return
        }
        lados(v, p); if case .nada = gesto { if !may { sel = [] }; gesto = .marco(p, p) }
    }
    private func tocarMover(_ v: CGPoint, _ p: CGPoint, _ may: Bool) {
        if let b = caja, let k = tiradores(b).firstIndex(where: { ($0 - v).largo < 7 }) { gesto = .escalar(k, b); return }
        var toca = borde(p)?.0
        if toca == nil, dibujo.ruta.contains(p) { toca = dibujo.c.indices.filter { dibujo.c[$0].ruta.contains(p) }.min { abs(dibujo.c[$0].area) < abs(dibujo.c[$1].area) } }
        if let c = toca {
            let z = piezas([Ref(c: c, i: 0)])
            if may { if z.isSubset(of: sel) { sel.subtract(z); return }; sel.formUnion(z) } else if !z.isSubset(of: sel) { sel = z }
            gesto = .mover(p, nil); return
        }
        if let b = caja, b.contains(p) { gesto = .mover(p, nil); return }
        lados(v, p); if case .nada = gesto { if !may { sel = [] }; gesto = .marco(p, p) }
    }
    private func tocarPluma(_ v: CGPoint, _ p: CGPoint) {
        let q = p.entero
        if let k = trazo, k < dibujo.c.count {
            if dibujo.c[k].n.count > 1, (aPantalla(dibujo.c[k].n[0].p) - v).largo < 8 {      // vuelve al primero: se cierra
                dibujo.c[k].cerrado = true; sel = [Ref(c: k, i: 0)]; gesto = .pluma(Ref(c: k, i: 0)); trazo = nil; return
            }
            dibujo.c[k].n.append(Nodo(q))
        } else if let r = nodo(v), !dibujo.c[r.c].cerrado, r.i == 0 || r.i == dibujo.c[r.c].n.count - 1 {     // sigue un trazo que estaba abierto
            if r.i == 0 { dibujo.c[r.c].girar() }
            trazo = r.c; sel = [Ref(c: r.c, i: dibujo.c[r.c].n.count - 1)]; return
        } else if let (c, i, t) = borde(p) {
            hacer("Añadir punto") { let j = $0.c[c].partir(i, t); self.sel = [Ref(c: c, i: j), Ref(c: c, i: j - 1), Ref(c: c, i: (j + 1) % $0.c[c].n.count)]; self.redondear(&$0); self.sel = [Ref(c: c, i: j)] }; return
        } else { dibujo.c.append(Contorno(n: [Nodo(q)], cerrado: false)); trazo = dibujo.c.count - 1 }
        let r = Ref(c: trazo!, i: dibujo.c[trazo!].n.count - 1); sel = [r]; gesto = .pluma(r)
    }

    /// Mayúsculas: solo en horizontal, en vertical o a 45 grados.
    private func recto(_ d: CGPoint, _ e: NSEvent, diagonal: Bool = false) -> CGPoint {
        guard e.modifierFlags.contains(.shift) else { return d }
        if diagonal, min(abs(d.x), abs(d.y)) > max(abs(d.x), abs(d.y)) * 0.41 { let k = (abs(d.x) + abs(d.y)) / 2; return CGPoint(x: d.x < 0 ? -k : k, y: d.y < 0 ? -k : k) }
        return abs(d.x) > abs(d.y) ? CGPoint(x: d.x, y: 0) : CGPoint(x: 0, y: d.y)
    }
    private func iman(_ y: [CGFloat], _ e: NSEvent) -> CGFloat {        // cuánto falta para la guía más cercana; con Control no se pega
        if e.modifierFlags.contains(.control) { return 0 }
        return y.flatMap { v in guias.map { $0.0 - v } }.filter { abs($0) * esc < 5 }.min { abs($0) < abs($1) } ?? 0
    }

    override func mouseDragged(with e: NSEvent) {
        let v = convert(e.locationInWindow, from: nil), p = aLetra(v)
        switch gesto {
        case .nada: return
        case let .mano(a): ori = ori + (v - a); gesto = .mano(v)
        case let .marco(a, _): gesto = .marco(a, p)
        case let .mover(a, r):
            var d = recto(p - a, e).entero
            if !(e.modifierFlags.contains(.shift) && d.y == 0) {
                if let r = r { d.y += iman([inicio.c[r.c].n[r.i].p.y + d.y], e) } else if util == .mover { let x = dibujo; dibujo = inicio; let b = caja; dibujo = x; if let b = b { d.y += iman([b.minY + d.y, b.maxY + d.y], e) } }
            }
            dibujo = inicio; Lienzo.desplazar(&dibujo, sel, d)
        case let .manejador(r, s):
            dibujo = inicio; let n = inicio.c[r.c].n[r.i]
            Lienzo.manejar(&dibujo.c[r.c], r.i, salida: s, a: (n.p + recto(p - n.p, e, diagonal: true)).entero, suelto: e.modifierFlags.contains(.option))
        case let .tramo(c, i, t, a):                                    // tirar de la curva: la siguen sus dos manejadores
            dibujo = inicio; let d = p - a, u = 1 - t, j = (i + 1) % dibujo.c[c].n.count, (_, b, z, _, _) = inicio.c[c].tramo(i), k1 = 3 * u * u * t, k2 = 3 * u * t * t, s = max(k1 * k1 + k2 * k2, 0.02)
            Lienzo.manejar(&dibujo.c[c], i, salida: true, a: (b + d * (k1 / s)).entero, suelto: false); Lienzo.manejar(&dibujo.c[c], j, salida: false, a: (z + d * (k2 / s)).entero, suelto: false)
        case let .escalar(k, b): escalar(k, b, p, e)
        case let .acento(a):
            dibujo = inicio; let d = recto(p - a, e).entero; if let r = acento, d.largo * esc > 2 { for k in r { dibujo.c[k].n = dibujo.c[k].n.map { $0.en(CGAffineTransform(translationX: d.x, y: d.y)) } } }
        case let .derecha(a): dibujo = inicio; dibujo.ancho = max(0, inicio.ancho + (p.x - a.x).rounded())
        case let .izquierda(a): if !bloqueada { let d = min((p.x - a.x).rounded(), inicio.ancho); dibujo = inicio; dibujo.mover(CGAffineTransform(translationX: -d, y: 0)); dibujo.ancho = inicio.ancho - d }
        case let .pluma(r):
            let n = dibujo.c[r.c].n[r.i].p, h = (n + recto(p - n, e, diagonal: true)).entero
            if (aPantalla(h) - aPantalla(n)).largo > 3 { dibujo.c[r.c].n[r.i] = Nodo(n, antes: n * 2 - h, luego: h, suave: true) }
        }
        needsDisplay = true; if dibujo != inicio { alMover(dibujo) }
    }
    private func escalar(_ k: Int, _ b: CGRect, _ p: CGPoint, _ e: NSEvent) {
        let centro = e.modifierFlags.contains(.option), izq = [0, 6, 7].contains(k), aba = [0, 1, 2].contains(k), enX = k != 1 && k != 5, enY = k != 3 && k != 7
        var q = p; q.y += iman([p.y], e)
        let f = centro ? CGPoint(x: b.midX, y: b.midY) : CGPoint(x: !enX ? b.midX : izq ? b.maxX : b.minX, y: !enY ? b.midY : aba ? b.maxY : b.minY), o = CGPoint(x: izq ? b.minX : b.maxX, y: aba ? b.minY : b.maxY)
        var sx = enX && b.width > 0 ? (q.x - f.x) / (o.x - f.x) : 1, sy = enY && b.height > 0 ? (q.y - f.y) / (o.y - f.y) : 1
        if e.modifierFlags.contains(.shift) { if enX && enY { let s = max(abs(sx), abs(sy)); sx = sx < 0 ? -s : s; sy = sy < 0 ? -s : s } else if enX { sy = abs(sx) } else { sx = abs(sy) } }
        if abs(sx) < 0.001 { sx = 0.001 }; if abs(sy) < 0.001 { sy = 0.001 }
        dibujo = inicio; Lienzo.transformar(&dibujo, sel, CGAffineTransform(translationX: f.x, y: f.y).scaledBy(x: sx, y: sy).translatedBy(x: -f.x, y: -f.y))
    }
    override func mouseUp(with e: NSEvent) {
        let g = gesto; gesto = .nada
        switch g {
        case let .marco(a, b):
            let z = CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y))
            var s: Set<Ref> = []
            for (c, k) in dibujo.c.enumerated() { for (i, n) in k.n.enumerated() where z.contains(n.p) { s.insert(Ref(c: c, i: i)) } }
            if util == .mover { s = piezas(s) }
            sel = e.modifierFlags.contains(.shift) ? sel.union(s) : s
        case .escalar: redondear(&dibujo); acabar("Cambiar el tamaño")
        case let .mover(_, r):
            if dibujo == inicio, let r = r, !e.modifierFlags.contains(.shift) { sel = [r] }      // un clic sin arrastrar deja solo ese punto
            acabar("Mover")
        case .acento: if let r = acento, dibujo != inicio { let d = dibujo.c[r.lowerBound].n[0].p - inicio.c[r.lowerBound].n[0].p; dibujo = inicio; alAcento(d) }
        case .manejador, .tramo: acabar("Cambiar la curva")
        case .derecha, .izquierda: acabar("Cambiar el espacio")
        case .pluma: acabar("Dibujar")
        default: break
        }
        alSeleccionar(); needsDisplay = true
    }
    override func updateTrackingAreas() { trackingAreas.forEach(removeTrackingArea); addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .activeInKeyWindow, .inVisibleRect], owner: self)); super.updateTrackingAreas() }
    override func mouseMoved(with e: NSEvent) { guard trazo != nil else { return }; raton = aLetra(convert(e.locationInWindow, from: nil)); needsDisplay = true }

    // MARK: cambios
    private func acabar(_ n: String) { if dibujo != inicio { let a = inicio; inicio = dibujo; alCambiar(a, dibujo, n) } }
    /// Un cambio completo, que se puede deshacer.
    func hacer(_ n: String, _ f: (inout Dibujo) -> Void) { inicio = dibujo; f(&dibujo); needsDisplay = true; acabar(n); alSeleccionar() }
    /// Los puntos van en números enteros, salvo en fuentes con muy pocas unidades.
    private func redondear(_ d: inout Dibujo) { if fuente.em >= 1000 { for r in sel { let x = d.c[r.c].n[r.i]; d.c[r.c].n[r.i] = Nodo(x.p.entero, antes: x.antes?.entero, luego: x.luego?.entero, suave: x.suave) } } }

    static func desplazar(_ d: inout Dibujo, _ s: Set<Ref>, _ v: CGPoint) { transformar(&d, s, CGAffineTransform(translationX: v.x, y: v.y)) }
    static func transformar(_ d: inout Dibujo, _ s: Set<Ref>, _ t: CGAffineTransform) { for r in s { d.c[r.c].n[r.i] = d.c[r.c].n[r.i].en(t) } }

    /// Lleva un manejador a otro sitio. En un punto de curva, el de enfrente gira con él; si enfrente hay una recta, no se sale de su línea.
    static func manejar(_ c: inout Contorno, _ i: Int, salida: Bool, a: CGPoint, suelto: Bool) {
        var n = c.n[i], q = a
        if suelto { n.suave = false }
        if n.suave {
            let otro = salida ? n.antes : n.luego
            if let o = otro { let d = q - n.p, l = (o - n.p).largo; if d.largo > 0 { let z = (n.p - d * (l / d.largo)).entero; if salida { n.antes = z } else { n.luego = z } } }
            else if c.cerrado || (i > 0 && i < c.n.count - 1) {
                let u = n.p - c.n[salida ? (i + c.n.count - 1) % c.n.count : (i + 1) % c.n.count].p
                if u.largo > 0 { let k = max(0, ((q - n.p).x * u.x + (q - n.p).y * u.y) / (u.largo * u.largo)); q = n.p + u * k }
            }
        }
        if salida { n.luego = q } else { n.antes = q }
        c.n[i] = n
    }
    /// Al pasar un punto a curva, pone sus manejadores en línea (o los crea).
    static func alinear(_ c: inout Contorno, _ i: Int) {
        guard c.n[i].suave, c.n.count > 1 else { return }
        var n = c.n[i]; let k = c.n.count, hayA = c.cerrado || i > 0, hayB = c.cerrado || i < k - 1, a = c.n[(i + k - 1) % k].p, b = c.n[(i + 1) % k].p
        var d = (n.luego ?? (hayB ? b : n.p)) - (n.antes ?? (hayA ? a : n.p)); if d.largo == 0 { return }; d = d * (1 / d.largo)
        if n.antes == nil && n.luego == nil { if hayA { n.antes = (n.p - d * ((a - n.p).largo / 3)).entero }; if hayB { n.luego = (n.p + d * ((b - n.p).largo / 3)).entero } }
        else { if let h = n.antes { n.antes = (n.p - d * (h - n.p).largo).entero }; if let h = n.luego { n.luego = (n.p + d * (h - n.p).largo).entero } }
        c.n[i] = n
    }

    func ponerSuave(_ s: Bool) {
        guard !sel.isEmpty else { return }
        hacer(s ? "Punto de curva" : "Punto de esquina") { d in for r in sel { d.c[r.c].n[r.i].suave = s; Lienzo.alinear(&d.c[r.c], r.i) } }
    }
    func transformarElegido(_ n: String, _ t: CGAffineTransform) {
        guard !sel.isEmpty else { return }
        hacer(n) { d in
            Lienzo.transformar(&d, sel, t); redondear(&d)
            if t.a * t.d - t.b * t.c < 0 { d.orientar() }                // al voltear cambia el sentido de giro
        }
        if t.a * t.d - t.b * t.c < 0 { sel = enteros(sel) }
    }
    func quitarManejadores() { hacer("Quitar manejadores") { d in for r in sel { d.c[r.c].n[r.i].antes = nil; d.c[r.c].n[r.i].luego = nil; d.c[r.c].n[r.i].suave = false } } }
    func corregirSentido() { hacer("Corregir los huecos") { $0.cerrar(); $0.orientar() } }

    /// Añade contornos ya colocados y los deja elegidos, listos para mover y escalar.
    func añadir(_ x: Dibujo, _ n: String) {
        let k = dibujo.c.count; hacer(n) { $0.c += x.c }
        util = .mover; alUtil(.mover); seleccionar(contornos: k..<dibujo.c.count)
    }

    // MARK: teclado y edición
    override func keyDown(with e: NSEvent) {
        if e.charactersIgnoringModifiers == " " { if !espacio { espacio = true; window?.invalidateCursorRects(for: self) }; return }
        if e.modifierFlags.intersection([.command, .control]).isEmpty, let k = e.charactersIgnoringModifiers?.lowercased(), let u = ["v": Util.mover, "a": .puntos, "p": .pluma][k] { util = u; alUtil(u); return }
        interpretKeyEvents([e])
    }
    override func keyUp(with e: NSEvent) { if e.charactersIgnoringModifiers == " " { espacio = false; window?.invalidateCursorRects(for: self) } }
    private func empujar(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) {
        let v = CGPoint(x: x * k * fuente.paso, y: y * k * fuente.paso)
        if bloqueada, acento != nil { alAcento(v) } else if !sel.isEmpty, !bloqueada { hacer("Mover") { Lienzo.desplazar(&$0, sel, v) } }
    }
    override func moveLeft(_ s: Any?) { empujar(-1, 0, 1) }
    override func moveRight(_ s: Any?) { empujar(1, 0, 1) }
    override func moveUp(_ s: Any?) { empujar(0, 1, 1) }
    override func moveDown(_ s: Any?) { empujar(0, -1, 1) }
    override func moveLeftAndModifySelection(_ s: Any?) { empujar(-1, 0, 10) }
    override func moveRightAndModifySelection(_ s: Any?) { empujar(1, 0, 10) }
    override func moveUpAndModifySelection(_ s: Any?) { empujar(0, 1, 10) }
    override func moveDownAndModifySelection(_ s: Any?) { empujar(0, -1, 10) }
    override func cancelOperation(_ s: Any?) { if trazo != nil { trazo = nil } else { sel = [] }; alSeleccionar(); needsDisplay = true }
    override func insertNewline(_ s: Any?) { trazo = nil; needsDisplay = true }
    override func insertText(_ s: Any) {}
    override func deleteBackward(_ s: Any?) { borrar("Borrar") }
    override func deleteForward(_ s: Any?) { borrar("Borrar") }
    @objc func delete(_ s: Any?) { borrar("Borrar") }
    private func borrar(_ n: String) {
        guard !sel.isEmpty, !bloqueada else { return }
        let q = sel; sel = []; trazo = nil
        hacer(n) { d in
            for c in Set(q.map(\.c)).sorted(by: >) {
                for i in q.filter({ $0.c == c }).map(\.i).sorted(by: >) { d.c[c].n.remove(at: i) }
                if d.c[c].n.count < 2 { d.c.remove(at: c) }
            }
        }
    }
    override func selectAll(_ s: Any?) { if !bloqueada { seleccionar(contornos: dibujo.c.indices) } }
    private var elegido: Dibujo { var x = Dibujo(); x.c = Set(sel.map(\.c)).sorted().map { dibujo.c[$0] }; return x }
    func copiar(a pb: NSPasteboard) { let x = sel.isEmpty ? dibujo : elegido; if !x.c.isEmpty { Traer.copiar(x, a: pb) } }
    @objc func copy(_ s: Any?) { copiar(a: .general) }
    @objc func cut(_ s: Any?) { if !sel.isEmpty { sel = enteros(sel); copiar(a: .general); borrar("Cortar") } }
    @objc func paste(_ s: Any?) { (window?.windowController as? VentanaLetra)?.pegar(desde: .general) }

    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .image }
    override func accessibilityLabel() -> String? { "Dibujo de la letra: \(dibujo.c.count) contornos, \(dibujo.puntos) puntos, \(sel.count) elegidos" }
}
extension Lienzo: NSMenuItemValidation {
    func validateMenuItem(_ m: NSMenuItem) -> Bool {
        switch m.action { case #selector(delete(_:)), #selector(cut(_:)): return !sel.isEmpty && !bloqueada; case #selector(copy(_:)): return !dibujo.c.isEmpty; default: return !bloqueada }
    }
}
