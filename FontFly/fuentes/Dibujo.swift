import AppKit

extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
    static func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
    static func * (a: CGPoint, k: CGFloat) -> CGPoint { CGPoint(x: a.x * k, y: a.y * k) }
    var largo: CGFloat { hypot(x, y) }
    var entero: CGPoint { CGPoint(x: x.rounded(), y: y.rounded()) }
}

/// Un punto del dibujo, con sus dos manejadores (el de llegada y el de salida). `suave`: los manejadores van en línea.
struct Nodo: Equatable {
    var p: CGPoint, antes: CGPoint?, luego: CGPoint?, suave = false
    init(_ p: CGPoint, antes: CGPoint? = nil, luego: CGPoint? = nil, suave: Bool = false) { self.p = p; self.antes = antes; self.luego = luego; self.suave = suave }
    func en(_ t: CGAffineTransform) -> Nodo { Nodo(p.applying(t), antes: antes?.applying(t), luego: luego?.applying(t), suave: suave) }
}

struct Contorno: Equatable {
    var n: [Nodo] = [], cerrado = false

    var tramos: Int { cerrado ? n.count : max(0, n.count - 1) }
    /// Los cuatro puntos del tramo i, y si es recto.
    func tramo(_ i: Int) -> (CGPoint, CGPoint, CGPoint, CGPoint, recto: Bool) {
        let a = n[i], b = n[(i + 1) % n.count]
        return (a.p, a.luego ?? a.p, b.antes ?? b.p, b.p, a.luego == nil && b.antes == nil)
    }
    func punto(_ i: Int, _ t: CGFloat) -> CGPoint {
        let (a, b, c, d, r) = tramo(i), u = 1 - t
        return r ? a * u + d * t : a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t)
    }
    /// El lugar del contorno más cercano a un punto.
    func cerca(_ q: CGPoint) -> (tramo: Int, t: CGFloat, dist: CGFloat)? {
        var m: (Int, CGFloat, CGFloat)?
        for i in 0..<tramos {
            var mejor: (CGFloat, CGFloat) = (0, .infinity)
            for k in 0...24 { let t = CGFloat(k) / 24, d = (punto(i, t) - q).largo; if d < mejor.1 { mejor = (t, d) } }
            var paso: CGFloat = 1 / 48
            while paso > 1e-4 {
                for t in [mejor.0 - paso, mejor.0 + paso] where t >= 0 && t <= 1 { let d = (punto(i, t) - q).largo; if d < mejor.1 { mejor = (t, d) } }
                paso /= 2
            }
            if m == nil || mejor.1 < m!.2 { m = (i, mejor.0, mejor.1) }
        }
        return m.map { ($0.0, $0.1, $0.2) }
    }
    /// Añade un punto sin cambiar la forma. Devuelve su número.
    mutating func partir(_ i: Int, _ t: CGFloat) -> Int {
        let (a, b, c, d, recto) = tramo(i), j = (i + 1) % n.count, x: Nodo
        if recto { x = Nodo(punto(i, t).entero) } else {
            func m(_ p: CGPoint, _ q: CGPoint) -> CGPoint { p + (q - p) * t }
            let ab = m(a, b), bc = m(b, c), cd = m(c, d), abc = m(ab, bc), bcd = m(bc, cd)
            n[i].luego = ab; n[j].antes = cd; x = Nodo(m(abc, bcd), antes: abc, luego: bcd, suave: true)
        }
        n.insert(x, at: i + 1); return i + 1
    }
    mutating func girar() { n = n.reversed().map { Nodo($0.p, antes: $0.luego, luego: $0.antes, suave: $0.suave) } }

    var ruta: CGPath {
        let p = CGMutablePath(); guard let f = n.first else { return p }
        p.move(to: f.p)
        for i in 0..<tramos {
            let (_, b, c, d, recto) = tramo(i)
            if !recto { p.addCurve(to: d, control1: b, control2: c) } else if !(cerrado && i == n.count - 1) { p.addLine(to: d) }
        }
        if cerrado { p.closeSubpath() }
        return p
    }
    var area: CGFloat {                                   // positiva: gira contra el reloj
        var s: CGFloat = 0, ant = n.last?.p ?? .zero
        for i in 0..<n.count { for k in 1...6 { let q = i < tramos ? punto(i, CGFloat(k) / 6) : n[i].p; s += ant.x * q.y - q.x * ant.y; ant = q } }
        return s / 2
    }
    /// Un punto es de curva si sus dos lados van en la misma dirección.
    mutating func verSuaves() {
        for i in n.indices where n[i].antes != nil || n[i].luego != nil {
            guard cerrado || (i > 0 && i < n.count - 1) else { continue }
            let a = n[i].antes ?? n[(i + n.count - 1) % n.count].p, b = n[i].luego ?? n[(i + 1) % n.count].p, u = n[i].p - a, v = b - n[i].p
            n[i].suave = u.largo > 0 && v.largo > 0 && abs(u.x * v.y - u.y * v.x) < 0.035 * u.largo * v.largo && u.x * v.x + u.y * v.y > 0
        }
    }
}

/// Lo que se edita de una letra.
struct Dibujo: Equatable {
    var c: [Contorno] = [], ancho: CGFloat = 0

    init() {}
    init(_ r: CGPath, ancho: CGFloat) {
        self.ancho = ancho; var x = Contorno()
        func guardar(_ cerrar: Bool) {
            if x.n.count > 1, cerrar || (x.n.first!.p - x.n.last!.p).largo < 0.01 {
                x.cerrado = true
                if (x.n.first!.p - x.n.last!.p).largo < 0.01 { x.n[0].antes = x.n.last!.antes; x.n.removeLast() }
            }
            if x.n.count > 1 || (x.cerrado && x.n.first?.luego != nil) { x.verSuaves(); c.append(x) }
            x = Contorno()
        }
        func curva(_ a: CGPoint, _ b: CGPoint, _ z: CGPoint) {
            guard !x.n.isEmpty else { return }
            let u = x.n.last!.p; if (u - z).largo < 0.001 && (a - u).largo < 0.001 && (b - u).largo < 0.001 { return }
            if a != u || b != z { x.n[x.n.count - 1].luego = a; x.n.append(Nodo(z, antes: b)) } else { x.n.append(Nodo(z)) }
        }
        var ini = CGPoint.zero
        r.applyWithBlock { e in
            let q = e.pointee.points
            switch e.pointee.type {
            case .moveToPoint: guardar(false); ini = q[0]; x.n = [Nodo(ini)]
            case .addLineToPoint: if x.n.isEmpty { x.n = [Nodo(ini)] }; if x.n.last!.p != q[0] { x.n.append(Nodo(q[0])) }
            case .addQuadCurveToPoint: if x.n.isEmpty { x.n = [Nodo(ini)] }; let u = x.n.last!.p; curva(u + (q[0] - u) * (2 / 3), q[1] + (q[0] - q[1]) * (2 / 3), q[1])
            case .addCurveToPoint: if x.n.isEmpty { x.n = [Nodo(ini)] }; curva(q[0], q[1], q[2])
            case .closeSubpath: guardar(true)
            @unknown default: break
            }
        }
        guardar(false)
    }

    var ruta: CGPath { let p = CGMutablePath(); c.forEach { p.addPath($0.ruta) }; return p }
    var caja: CGRect { c.isEmpty ? .null : ruta.boundingBoxOfPath }
    var puntos: Int { c.reduce(0) { $0 + $1.n.count } }

    /// Para el motor: 0 mover, 1 línea, 2 curva, 4 cerrar, 5 acaba sin cerrar.
    var ordenes: [[Double]] {
        var o: [[Double]] = []; func v(_ p: CGPoint...) -> [Double] { p.flatMap { [Double($0.x), Double($0.y)] } }
        for k in c where !k.n.isEmpty {
            o.append([0] + v(k.n[0].p))
            for i in 0..<k.tramos {
                let (_, b, z, d, recto) = k.tramo(i)
                if !recto { o.append([2] + v(b, z, d)) } else if !(k.cerrado && i == k.n.count - 1) { o.append([1] + v(d)) }
            }
            o.append([k.cerrado ? 4 : 5])
        }
        return o
    }

    mutating func mover(_ t: CGAffineTransform) { for i in c.indices { c[i].n = c[i].n.map { $0.en(t) } } }
    mutating func redondear() {
        for i in c.indices { for j in c[i].n.indices { let x = c[i].n[j]; c[i].n[j] = Nodo(x.p.entero, antes: x.antes?.entero, luego: x.luego?.entero, suave: x.suave) } }
    }
    /// Lo de fuera gira en un sentido y los huecos en el contrario: así cualquier programa pinta bien la letra.
    /// Mira a los dos lados de cada contorno. También vale si está sin cerrar: al rellenarlo se cierra igual.
    mutating func orientar() {
        let v = c.indices.filter { c[$0].n.count > 2 || (c[$0].cerrado && c[$0].n.count > 1) }, k = c.map { x -> Contorno in var y = x; y.cerrado = true; return y }
        let r = k.map(\.ruta), a = k.map { abs($0.area) }, todo = CGMutablePath(); v.forEach { todo.addPath(r[$0]) }
        let caja = todo.boundingBoxOfPath, lado = max(caja.width, caja.height) * 0.002; guard lado > 0, lado.isFinite else { return }
        for i in v {
            let x = k[i], giro: CGFloat = x.area > 0 ? 1 : -1; var lleno: CGFloat = 0, hueco: CGFloat = 0, dentro: [Int: Int] = [:], total = 0
            for t in 0..<x.tramos { for s in 0..<8 {
                let u = (CGFloat(s) + 0.5) / 8, p = x.punto(t, u), d = x.punto(t, u + 0.05) - x.punto(t, u - 0.05); guard d.largo > 0 else { continue }
                let n = CGPoint(x: -d.y, y: d.x) * (giro * lado / d.largo), de = todo.contains(p + n, using: .evenOdd), fu = todo.contains(p - n, using: .evenOdd)
                if de && !fu { lleno += d.largo } else if fu && !de { hueco += d.largo }
                total += 1; for j in v where j != i && a[j] > a[i] && r[j].contains(p, using: .evenOdd) { dentro[j, default: 0] += 1 }
            } }
            // un hueco lo es casi entero; una pieza que solo se monta sobre otra, no
            let esHueco = lleno + hueco > 0 ? hueco > lleno * 2 : dentro.values.filter { $0 * 3 > total * 2 }.count % 2 == 1
            if (giro < 0) != esHueco { c[i].girar() }
        }
    }
    /// Lo que está relleno se cierra, aunque en Illustrator le faltara el último tramo.
    mutating func cerrar() {
        for i in c.indices where !c[i].cerrado && c[i].n.count > 2 {
            c[i].cerrado = true; let b = c[i].ruta.boundingBoxOfPath
            if (c[i].n.first!.p - c[i].n.last!.p).largo <= max(b.width, b.height) * 0.003 { c[i].n[0].antes = c[i].n.last!.antes; c[i].n.removeLast() }
            c[i].verSuaves()
        }
    }
    /// El mismo contorno puesto dos veces, uno encima de otro, se queda en uno.
    mutating func sinRepetir() {
        var v: Set<[Int]> = []
        c = c.filter { x in v.insert(x.n.flatMap { n in [n.p, n.antes ?? n.p, n.luego ?? n.p].map { [Int($0.x.rounded()), Int($0.y.rounded())] } }.sorted { ($0[0], $0[1]) < ($1[0], $1[1]) }.flatMap { $0 }).inserted }
    }
    /// El contorno y los que forman pieza con él: el de fuera y sus huecos.
    func pieza(_ i: Int) -> Set<Int> {
        let b = c.map { $0.ruta.boundingBoxOfPath }; var raiz = i
        for j in c.indices where j != i && b[j].contains(b[i]) && b[j].width * b[j].height > b[raiz].width * b[raiz].height { raiz = j }
        return Set(c.indices.filter { $0 == raiz || b[raiz].contains(b[$0]) })
    }
}

// MARK: - Traer dibujos de fuera

private func lectorPDF(_ i: UnsafeMutableRawPointer?) -> LectorPDF { Unmanaged<LectorPDF>.fromOpaque(i!).takeUnretainedValue() }

/// Lee los contornos de un PDF: lo que Illustrator deja en el portapapeles, y también un .ai o un .pdf.
final class LectorPDF {
    private(set) var ruta = CGMutablePath()
    fileprivate(set) var texto = false, soloLinea = false
    fileprivate var act = CGMutablePath(), m = CGAffineTransform.identity, pila: [CGAffineTransform] = [], hondo = 0, vistos: Set<String> = []

    static func leer(_ d: Data) -> LectorPDF? {
        guard let p = CGDataProvider(data: d as CFData), let doc = CGPDFDocument(p), let pag = doc.page(at: 1) else { return nil }
        let l = LectorPDF(), cs = CGPDFContentStreamCreateWithPage(pag); l.pasar(cs); CGPDFContentStreamRelease(cs); return l
    }

    fileprivate func num(_ s: CGPDFScannerRef, _ k: Int) -> [CGFloat]? {
        var r: [CGFloat] = []; for _ in 0..<k { var v: CGPDFReal = 0; guard CGPDFScannerPopNumber(s, &v) else { return nil }; r.append(CGFloat(v)) }
        return r.reversed()
    }
    fileprivate func pt(_ v: [CGFloat], _ i: Int) -> CGPoint { CGPoint(x: v[i], y: v[i + 1]).applying(m) }
    fileprivate func pintar(_ linea: Bool) {
        if !act.isEmpty {
            let k = Dibujo(act, ancho: 0).ordenes.map { $0.map { String(format: "%.2f", $0) }.joined(separator: ",") }.joined(separator: ";")      // relleno y luego trazo: es la misma forma, una vez
            if vistos.insert(k).inserted { if linea { ruta.addPath(act) } else { var d = Dibujo(act, ancho: 0); d.cerrar(); ruta.addPath(d.ruta) }; if linea { soloLinea = true } }
        }
        act = CGMutablePath()
    }

    fileprivate func pasar(_ cs: CGPDFContentStreamRef) {
        guard hondo < 12, let t = CGPDFOperatorTableCreate() else { return }
        hondo += 1; defer { hondo -= 1; CGPDFOperatorTableRelease(t) }
        func op(_ n: String, _ f: @escaping CGPDFOperatorCallback) { CGPDFOperatorTableSetCallback(t, n, f) }
        op("q") { _, i in let l = lectorPDF(i); l.pila.append(l.m) }
        op("Q") { _, i in let l = lectorPDF(i); if let x = l.pila.popLast() { l.m = x } }
        op("cm") { s, i in let l = lectorPDF(i); if let v = l.num(s, 6) { l.m = CGAffineTransform(a: v[0], b: v[1], c: v[2], d: v[3], tx: v[4], ty: v[5]).concatenating(l.m) } }
        op("m") { s, i in let l = lectorPDF(i); if let v = l.num(s, 2) { l.act.move(to: l.pt(v, 0)) } }
        op("l") { s, i in let l = lectorPDF(i); if let v = l.num(s, 2), !l.act.isEmpty { l.act.addLine(to: l.pt(v, 0)) } }
        op("c") { s, i in let l = lectorPDF(i); if let v = l.num(s, 6), !l.act.isEmpty { l.act.addCurve(to: l.pt(v, 4), control1: l.pt(v, 0), control2: l.pt(v, 2)) } }
        op("v") { s, i in let l = lectorPDF(i); if let v = l.num(s, 4), !l.act.isEmpty { l.act.addCurve(to: l.pt(v, 2), control1: l.act.currentPoint, control2: l.pt(v, 0)) } }
        op("y") { s, i in let l = lectorPDF(i); if let v = l.num(s, 4), !l.act.isEmpty { l.act.addCurve(to: l.pt(v, 2), control1: l.pt(v, 0), control2: l.pt(v, 2)) } }
        op("h") { _, i in let l = lectorPDF(i); if !l.act.isEmpty { l.act.closeSubpath() } }
        op("re") { s, i in let l = lectorPDF(i); if let v = l.num(s, 4) { l.act.addRect(CGRect(x: v[0], y: v[1], width: v[2], height: v[3]), transform: l.m) } }
        for n in ["f", "F", "f*", "B", "B*", "b", "b*"] { op(n) { _, i in lectorPDF(i).pintar(false) } }
        op("S") { _, i in lectorPDF(i).pintar(true) }
        op("s") { _, i in let l = lectorPDF(i); if !l.act.isEmpty { l.act.closeSubpath() }; l.pintar(true) }
        op("n") { _, i in let l = lectorPDF(i); l.act = CGMutablePath() }
        op("Tj") { _, i in lectorPDF(i).texto = true }; op("TJ") { _, i in lectorPDF(i).texto = true }
        op("Do") { s, i in
            let l = lectorPDF(i); var n: UnsafePointer<Int8>?, st: CGPDFStreamRef?, sub: UnsafePointer<Int8>?; let cs = CGPDFScannerGetContentStream(s)
            guard CGPDFScannerPopName(s, &n), let n2 = n, let o = CGPDFContentStreamGetResource(cs, "XObject", n2), CGPDFObjectGetValue(o, .stream, &st), let x = st,
                  let d = CGPDFStreamGetDictionary(x), CGPDFDictionaryGetName(d, "Subtype", &sub), let q = sub, String(cString: q) == "Form" else { return }
            let antes = l.m; var a: CGPDFArrayRef?, r: CGPDFDictionaryRef?
            if CGPDFDictionaryGetArray(d, "Matrix", &a), let a = a, CGPDFArrayGetCount(a) == 6 {
                let v = (0..<6).map { k -> CGFloat in var z: CGPDFReal = 0; CGPDFArrayGetNumber(a, k, &z); return CGFloat(z) }
                l.m = CGAffineTransform(a: v[0], b: v[1], c: v[2], d: v[3], tx: v[4], ty: v[5]).concatenating(l.m)
            }
            if CGPDFDictionaryGetDictionary(d, "Resources", &r), let r = r { let h = CGPDFContentStreamCreateWithStream(x, r, cs); l.pasar(h); CGPDFContentStreamRelease(h) }
            l.m = antes
        }
        let s = CGPDFScannerCreate(cs, t, Unmanaged.passUnretained(self).toOpaque()); CGPDFScannerScan(s); CGPDFScannerRelease(s)
    }
}

enum Traer {
    static let propio = NSPasteboard.PasteboardType("local.fontfly.contornos")

    struct Hallazgo { var dibujo: Dibujo, nuestro = false, aviso: String? = nil }

    /// El formato antiguo de Illustrator (AICB): PostScript con órdenes de una letra.
    static func antiguo(_ s: String) -> CGPath {
        let r = CGMutablePath(); var a = CGMutablePath(), v: [CGFloat] = []
        for linea in s.split(whereSeparator: { $0 == "\r" || $0 == "\n" || $0 == "\r\n" }) where !linea.hasPrefix("%") {
            for t in linea.split(whereSeparator: { $0 == " " || $0 == "\t" }) {
                if let n = Double(t) { v.append(CGFloat(n)); continue }
                func p(_ k: Int) -> CGPoint { let i = v.count - k * 2; return CGPoint(x: v[i], y: v[i + 1]) }
                let c = v.count, hay = !a.isEmpty
                switch t {
                case "m" where c >= 2: a.move(to: p(1))
                case "l" where c >= 2 && hay, "L" where c >= 2 && hay: a.addLine(to: p(1))
                case "c" where c >= 6 && hay, "C" where c >= 6 && hay: a.addCurve(to: p(1), control1: p(3), control2: p(2))
                case "v" where c >= 4 && hay, "V" where c >= 4 && hay: a.addCurve(to: p(1), control1: a.currentPoint, control2: p(2))
                case "y" where c >= 4 && hay, "Y" where c >= 4 && hay: a.addCurve(to: p(1), control1: p(2), control2: p(1))
                case "f", "b", "s", "n": if hay { a.closeSubpath(); if t != "n" { r.addPath(a) } }; a = CGMutablePath()
                case "F", "B": var d = Dibujo(a, ancho: 0); d.cerrar(); r.addPath(d.ruta); a = CGMutablePath()
                case "S": r.addPath(a); a = CGMutablePath()
                case "N", "W", "h", "H": if t == "N" { a = CGMutablePath() }
                default: break
                }
                v.removeAll()
            }
        }
        return r
    }

    private static func dePDF(_ d: Data) -> Hallazgo? {
        guard let l = LectorPDF.leer(d) else { return nil }
        let x = Dibujo(l.ruta, ancho: 0)
        if x.c.isEmpty { return Hallazgo(dibujo: x, aviso: l.texto ? "Lo copiado es texto. En Illustrator usa antes Texto → Crear contornos." : "Lo copiado no lleva trazados.") }
        return Hallazgo(dibujo: x, aviso: l.soloLinea ? "Ojo: lleva trazo sin relleno. Entra solo la línea, sin su grosor. En Illustrator usa Objeto → Trazado → Contornear trazo." : nil)
    }

    static func portapapeles(_ pb: NSPasteboard) -> (Hallazgo?, svg: String?) {
        if let d = pb.data(forType: propio), let o = (try? JSONSerialization.jsonObject(with: d)) as? [[NSNumber]] { return (Hallazgo(dibujo: Dibujo(ruta(de: o), ancho: 0), nuestro: true), nil) }
        let tipos = pb.types ?? []; var pobre: Hallazgo?
        for t in tipos where t.rawValue.lowercased().contains("pdf") {
            if let d = pb.data(forType: t), let h = dePDF(d) { if !h.dibujo.c.isEmpty { return (h, nil) }; pobre = h }
        }
        for t in tipos where t.rawValue.lowercased().contains("illustrator") || t.rawValue.lowercased().contains("postscript") {
            guard let d = pb.data(forType: t) else { continue }
            if d.prefix(5) == Data("%PDF-".utf8), let h = dePDF(d), !h.dibujo.c.isEmpty { return (h, nil) }
            let x = Dibujo(antiguo(String(decoding: d, as: UTF8.self)), ancho: 0); if !x.c.isEmpty { return (Hallazgo(dibujo: x), nil) }
        }
        for t in tipos { if let s = pb.string(forType: t), s.contains("<svg") { return (nil, s) } }
        return (pobre, nil)
    }

    /// nil: es un SVG y lo lee el motor.
    static func fichero(_ u: URL) throws -> Hallazgo? {
        if u.pathExtension.lowercased() == "svg" { return nil }
        let d = try Data(contentsOf: u); if let h = dePDF(d) { return h }
        return Hallazgo(dibujo: Dibujo(antiguo(String(decoding: d, as: UTF8.self)), ancho: 0), aviso: nil)
    }

    static func ruta(de ops: [[NSNumber]]) -> CGPath {
        let p = CGMutablePath()
        for op in ops where !op.isEmpty {
            let v = op.map { CGFloat($0.doubleValue) }
            func pt(_ i: Int) -> CGPoint { CGPoint(x: v[i], y: v[i + 1]) }
            switch (Int(v[0]), v.count) {
            case (0, 3): p.move(to: pt(1))
            case (1, 3) where !p.isEmpty: p.addLine(to: pt(1))
            case (2, 7) where !p.isEmpty: p.addCurve(to: pt(5), control1: pt(1), control2: pt(3))
            case (3, 5) where !p.isEmpty: p.addQuadCurve(to: pt(3), control: pt(1))
            case (4, 1) where !p.isEmpty: p.closeSubpath()
            default: break
            }
        }
        return p
    }

    /// Al copiar: nuestro formato, y además un PDF para pegarlo en Illustrator.
    static func copiar(_ d: Dibujo, a pb: NSPasteboard) {
        pb.clearContents(); pb.declareTypes([propio, .pdf], owner: nil)
        if let j = try? JSONSerialization.data(withJSONObject: d.ordenes) { pb.setData(j, forType: propio) }
        let b = d.caja, m = NSMutableData(); var caja = CGRect(x: 0, y: 0, width: max(b.width, 1), height: max(b.height, 1))
        if let q = CGDataConsumer(data: m), let c = CGContext(consumer: q, mediaBox: &caja, nil) {
            c.beginPDFPage(nil); c.translateBy(x: -b.minX, y: -b.minY); c.addPath(d.ruta); c.setFillColor(gray: 0, alpha: 1); c.fillPath(); c.endPDFPage(); c.closePDF(); pb.setData(m as Data, forType: .pdf)
        }
    }
}
