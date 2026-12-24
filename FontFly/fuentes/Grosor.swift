import AppKit

/// Medir y cambiar el grosor de los trazos, moviendo los puntos que ya hay: no añade ni quita ninguno.
extension Dibujo {
    /// Los contornos, en trocitos rectos.
    private var lineas: [[CGPoint]] { c.filter { $0.n.count > 1 }.map { x in (0..<x.tramos).flatMap { i in x.tramo(i).recto ? [x.n[i].p] : (0..<16).map { x.punto(i, CGFloat($0) / 16) } } + (x.cerrado ? [] : [x.n.last!.p]) } }
    /// Lo que mide cada trozo relleno a lo largo de una línea: horizontal a la altura `v`, o vertical en la posición `v`.
    func cortes(_ v: CGFloat, vertical: Bool = false) -> [CGFloat] {
        var x: [(CGFloat, Int)] = []
        for l in lineas { for i in l.indices {
            var a = l[i], b = l[(i + 1) % l.count]; if vertical { a = CGPoint(x: a.y, y: a.x); b = CGPoint(x: b.y, y: b.x) }
            if (a.y <= v) != (b.y <= v) { x.append((a.x + (b.x - a.x) * (v - a.y) / (b.y - a.y), a.y < b.y ? 1 : -1)) }
        } }
        x.sort { $0.0 < $1.0 }; var r: [CGFloat] = [], n = 0, ini: CGFloat = 0
        for (p, s) in x { if n == 0 { ini = p }; n += s; if n == 0, p - ini > 0.5 { r.append(p - ini) } }
        return r
    }
    /// El grosor de un signo: el círculo más grande que cabe dentro.
    var grosor: CGFloat {
        let r = ruta, b = r.boundingBoxOfPath, l = lineas; guard !b.isNull, b.width > 0, b.height > 0 else { return 0 }
        func dist(_ q: CGPoint) -> CGFloat {
            guard r.contains(q, using: .winding) else { return 0 }; var m = CGFloat.infinity
            for k in l { for i in k.indices { let a = k[i], d = k[(i + 1) % k.count] - a, t = max(0, min(1, ((q.x - a.x) * d.x + (q.y - a.y) * d.y) / max(d.x * d.x + d.y * d.y, 1e-9))); m = min(m, (a + d * t - q).largo) } }
            return m
        }
        var mejor = (CGPoint(x: b.midX, y: b.midY), dist(CGPoint(x: b.midX, y: b.midY))); let g = max(b.width, b.height) / 40
        for k in c { let z = k.ruta.boundingBoxOfPath, px = min(g, max(z.width / 12, 0.5)), py = min(g, max(z.height / 12, 0.5)); var y = z.minY + py / 2; while y < z.maxY { var x = z.minX + px / 2; while x < z.maxX { let q = CGPoint(x: x, y: y), d = dist(q); if d > mejor.1 { mejor = (q, d) }; x += px }; y += py } }
        var paso = g; while paso > 0.05 { var va = false; for d in [CGPoint(x: paso, y: 0), CGPoint(x: -paso, y: 0), CGPoint(x: 0, y: paso), CGPoint(x: 0, y: -paso)] { let q = mejor.0 + d, e = dist(q); if e > mejor.1 { mejor = (q, e); va = true } }; if !va { paso /= 2 } }
        return mejor.1 * 2
    }

    /// Mueve los bordes hacia fuera (o hacia dentro, en negativo). `x` es lo que ganan los trazos verticales, y los horizontales.
    /// Cada contorno tiene que girar en su sentido (ver `orientar`).
    mutating func engordar(x dx: CGFloat, y dy: CGFloat) {
        let a = dx / 2, b = dy / 2, tope = max(abs(a), abs(b)) * 3
        for k in c.indices where c[k].n.count > 1 {
            let v = c[k], n = v.n, m = n.count; var nue = n
            func dir(_ p: CGPoint, _ q: CGPoint) -> CGPoint? { let d = q - p; return d.largo > 0.01 ? d * (1 / d.largo) : nil }
            func normal(_ t: CGPoint) -> CGPoint { CGPoint(x: t.y, y: -t.x) }          // lo relleno queda a la izquierda
            func corre(_ q: CGPoint) -> CGPoint { CGPoint(x: a * q.x, y: b * q.y) }
            for i in 0..<m {
                let p = n[i], ant = n[(i + m - 1) % m], sig = n[(i + 1) % m]; let hayA = v.cerrado || i > 0, hayB = v.cerrado || i < m - 1
                let t1 = hayA ? (p.antes.flatMap { dir($0, p.p) } ?? ant.luego.flatMap { dir($0, p.p) } ?? dir(ant.p, p.p)) : nil, t2 = hayB ? (p.luego.flatMap { dir(p.p, $0) } ?? sig.antes.flatMap { dir(p.p, $0) } ?? dir(p.p, sig.p)) : nil
                guard let u = t1 ?? t2, let w = t2 ?? t1 else { continue }
                let n1 = normal(u), n2 = normal(w), d1 = corre(n1), d2 = corre(n2), det = n1.x * n2.y - n1.y * n2.x; var d = (d1 + d2) * 0.5
                if abs(det) > 0.12 {                                                     // esquina: donde se cruzan los dos bordes ya movidos
                    let h1 = d1.x * n1.x + d1.y * n1.y, h2 = d2.x * n2.x + d2.y * n2.y; d = CGPoint(x: (h1 * n2.y - h2 * n1.y) / det, y: (n1.x * h2 - n2.x * h1) / det)
                    if d.largo > tope { d = d * (tope / d.largo) }
                }
                nue[i].p = p.p + d; nue[i].antes = p.antes.map { $0 + d }; nue[i].luego = p.luego.map { $0 + d }
            }
            for i in 0..<v.tramos where !v.tramo(i).recto {                             // los manejadores crecen o menguan con su curva
                let j = (i + 1) % m, c0 = n[j].p - n[i].p, c1 = nue[j].p - nue[i].p
                func k(_ h: CGPoint) -> CGFloat { let e = c0.x * h.x + c0.y * h.y, f = c1.x * h.x + c1.y * h.y, l = h.largo * c0.largo; return max(0.2, min(4, e > 0.25 * l ? f / e : c0.largo > 0.1 ? c1.largo / c0.largo : 1)) }
                if let h = n[i].luego { nue[i].luego = nue[i].p + (h - n[i].p) * k(h - n[i].p) }
                if let h = n[j].antes { nue[j].antes = nue[j].p + (h - n[j].p) * k(h - n[j].p) }
            }
            c[k].n = nue
        }
    }
    /// Cambia cada punto con sus manejadores.
    mutating func pasar(_ f: (CGPoint) -> CGPoint) { for i in c.indices { c[i].n = c[i].n.map { Nodo(f($0.p), antes: $0.antes.map(f), luego: $0.luego.map(f), suave: $0.suave) } } }

    /// Otro peso de la misma letra. Conserva el `suelo` (la línea base) y el `techo` (la altura de x, o la de mayúsculas), y ensancha el dibujo `k` veces antes de repartir el grosor.
    mutating func peso(x dx: CGFloat, y dy: CGFloat, trazo: CGFloat, ancho k: CGFloat, suelo s: CGFloat, techo t: CGFloat) {
        guard !c.isEmpty else { return }; let b = caja, lado = (izq: b.minX, der: ancho - b.maxX), gana = dx - trazo * (k - 1), m = max(1, t - s)
        pasar { q in CGPoint(x: q.x * k, y: q.y <= s ? q.y + dy / 2 : q.y >= s + m ? q.y - dy / 2 : s + dy / 2 + (q.y - s) * (m - dy) / m) }
        engordar(x: gana, y: dy); let z = caja
        mover(CGAffineTransform(translationX: lado.izq - z.minX, y: 0)); ancho = lado.izq + z.width + lado.der
    }

    // MARK: signos
    static let menudos = ".,:;…·•'\"‘’‚“”„-–—_*´`¨ˆ˜˚ˇ¯¸°"
    /// ¿Es un signo de puntuación o un acento suelto? A estos se les cuida el grosor aparte.
    static func esSigno(_ c: Character) -> Bool { menudos.contains(c) || "!¡?¿()[]{}/\\|¦«»‹›".contains(c) }
    /// Los signos pequeños cambian enteros, cada parte sobre su sitio. Las rayas, solo de alto.
    mutating func menudo(_ k: CGFloat, em: CGFloat) {
        guard !c.isEmpty else { return }; let todo = caja; var hechos: Set<Int> = []
        for i in c.indices where !hechos.contains(i) {
            let g = pieza(i).subtracting(hechos).union([i]); hechos.formUnion(g); var d = Dibujo(); d.c = g.map { c[$0] }; let b = d.caja, raya = b.width > b.height * 2.2
            let y = b.minY <= em * 0.02 && b.maxY > 0 ? 0 : raya ? b.midY : todo.minY > em * 0.35 ? (b.height < em * 0.2 && todo.width > 0 ? b.minY : b.maxY) : b.midY
            let t = CGAffineTransform(translationX: b.midX, y: y).scaledBy(x: raya ? 1 : k, y: k).translatedBy(x: -b.midX, y: -y)
            for j in g { c[j].n = c[j].n.map { $0.en(t) } }
        }
    }
    /// Deja el signo con ese grosor.
    mutating func afinar(_ ch: Character, a t: CGFloat, em: CGFloat) {
        let g = grosor; guard g > 0, t > 0 else { return }
        if Dibujo.menudos.contains(ch) { menudo(t / g, em: em); return }
        let b = caja, pin = !"«»‹›".contains(ch), a = ancho
        for _ in 0..<2 { let d = t - grosor; if abs(d) > 0.5 { if pin { let z = caja; peso(x: d, y: d, trazo: 1, ancho: 1, suelo: z.minY, techo: z.maxY) } else { engordar(x: d, y: d) } } }
        mover(CGAffineTransform(translationX: b.midX - caja.midX, y: 0)); ancho = a
    }
}

/// Lo que se elige para sacar otro peso.
struct Peso { var grosor: CGFloat = 1.55, ancho: CGFloat = 1.07, horizontal: CGFloat = 0.6 }

extension Fuente {
    func signo(_ i: Int) -> Character? { letras[raiz(i)].codigos.lazy.compactMap { Unicode.Scalar($0) }.map(Character.init).first(where: Dibujo.esSigno) }
    /// Lo que miden los trazos verticales y los horizontales de las letras ya dibujadas: el valor de en medio.
    var trazos: (v: CGFloat, h: CGFloat)? {
        func medir(_ l: String, _ f: (Dibujo, Bool) -> CGFloat?) -> CGFloat? {
            let r = l.unicodeScalars.compactMap { u -> CGFloat? in guard let i = indice(u), !letras[i].dibujo.isEmpty else { return nil }; var d = Dibujo(letras[i].dibujo, ancho: 0); d.orientar(); return f(d, u.properties.isUppercase) }.sorted(); return r.isEmpty ? nil : r[r.count / 2]
        }
        guard let v = medir("nhmuilrkbpHIENLTFDBPRK", { $0.cortes($1 ? self.mayuscula * 0.35 : self.equis * 0.45).first }) ?? medir("oecadgqOCGQUJ", { d, _ in d.cortes(d.caja.midY).first }) else { return nil }
        return (v, min(v * 1.2, medir("oeczOCEFLTZDH", { d, _ in d.cortes(d.caja.midX, vertical: true).min() }) ?? v * 0.85))
    }
    /// El grosor que toca a los signos.
    var trazoSigno: CGFloat? { signos > 0 ? trazos.map { $0.v * signos } : nil }

    /// La altura de x que tienen de verdad las letras dibujadas, por si la línea está en otro sitio.
    var equisReal: CGFloat { let v = "xzvwunmr".unicodeScalars.compactMap(altura).filter { $0 > 0 }.sorted(); return v.isEmpty ? equis : v[v.count / 2] }
    /// Una letra en otro peso.
    func enPeso(_ i: Int, _ p: Peso, _ t: (v: CGFloat, h: CGFloat), equis x: CGFloat) -> Dibujo {
        let l = letras[i]; var d = Dibujo(l.dibujo, ancho: l.ancho); guard !d.c.isEmpty else { return d }; d.orientar()
        let u = letras[raiz(i)].codigos.first.flatMap { Unicode.Scalar($0) }, c = u.map(Character.init) ?? "?", b = d.caja, dx = t.v * (p.grosor - 1), dy = t.h * (p.grosor - 1) * p.horizontal
        if Dibujo.menudos.contains(c) { let m = d.ancho - b.maxX; d.menudo(1 + (p.grosor - 1) * 0.8, em: em); let z = d.caja; d.mover(CGAffineTransform(translationX: b.minX - z.minX, y: 0)); d.ancho = b.minX + z.width + m }
        else if u?.properties.isAlphabetic ?? false || c.isNumber, b.minY < em * 0.2, b.maxY > equis * 0.6 { d.peso(x: dx, y: dy, trazo: t.v, ancho: p.ancho, suelo: abs(b.minY) < em * 0.03 ? b.minY : 0, techo: { q in abs(b.maxY - q) < em * 0.1 ? b.maxY : q }((u!.properties.isUppercase || c.isNumber) ? mayuscula : x)) }
        else { let g = d.grosor, k = min(1, g / t.v); if b.height > g * 3 { d.peso(x: dx * k, y: dy * k, trazo: g, ancho: p.ancho, suelo: b.minY, techo: b.maxY) } else { d.engordar(x: dx * k, y: dy * k); let z = d.caja; d.mover(CGAffineTransform(translationX: b.minX - z.minX, y: 0)); d.ancho += z.width - b.width } }
        if em >= 1000 { d.redondear(); d.ancho = d.ancho.rounded() }; return d
    }
    /// ¿Se ha estropeado al cambiar? Un hueco que se cierra, o un trazo que se queda en nada.
    func dudosa(_ i: Int, _ p: Peso, _ t: (v: CGFloat, h: CGFloat), _ d: Dibujo) -> Bool {
        var a = Dibujo(letras[i].dibujo, ancho: 0); a.orientar(); guard a.c.count == d.c.count else { return false }
        if zip(a.c, d.c).contains(where: { $0.area * $1.area <= 0 || abs($1.area) < abs($0.area) * 0.12 }) { return true }
        let b = a.caja; guard p.grosor < 1, !Dibujo.menudos.contains(letras[i].codigos.first.flatMap { Unicode.Scalar($0) }.map(Character.init) ?? "?") else { return false }
        let fino = [0.3, 0.5, 0.7].compactMap { a.cortes(b.minY + b.height * $0).filter { $0 > 3 }.min() }.min() ?? .infinity; return fino < t.v * (1 - p.grosor) * 1.25
    }
    /// Todas las letras en otro peso, como las espera el motor, y las que conviene repasar.
    func otroPeso(_ p: Peso) -> (letras: [String: Any], repasar: [Int])? {
        guard let t = trazos else { return nil }; var r: [String: Any] = [:], ojo: [Int] = [], num: [String: Int] = [:]
        for (i, l) in letras.enumerated() { num[l.nombre] = i }
        let x0 = equisReal, nue = letras.indices.map { enPeso($0, p, t, equis: x0) }
        for (i, l) in letras.enumerated() where !l.dibujo.isEmpty && !l.fuera {
            var x: [String: Any] = [:]
            if l.piezas.count > 1, l.propio.isEmpty, l.piezas[0].1 == .identity, let b = num[l.piezas[0].0], letras[b].piezas.isEmpty, l.piezas.dropFirst().allSatisfy({ num[$0.0].map { letras[$0].piezas.isEmpty && !letras[$0].dibujo.isEmpty } ?? false }) {
                let vb = letras[b].dibujo.boundingBoxOfPath, nb = nue[b].caja; var c: [[Any]] = [[l.piezas[0].0, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0]]
                for (n, m) in l.piezas.dropFirst() {                                     // el acento, en el mismo sitio respecto a su letra
                    let k = num[n]!, va = letras[k].dibujo.boundingBoxOfPath.applying(m); var s = m; s.tx = 0; let na = nue[k].caja.applying(s); var tx = nb.midX + (va.midX - vb.midX) * (nb.width / max(vb.width, 1)) - na.midX; if em >= 1000 { tx = tx.rounded() }
                    c.append([n, Double(m.a), Double(m.b), Double(m.c), Double(m.d), Double(tx), Double(m.ty)])
                }
                x = ["a": Double(nue[b].ancho + l.ancho - letras[b].ancho), "c": c, "d": [[Double]]()]
            } else { x = ["a": Double(nue[i].ancho), "d": nue[i].ordenes]; if dudosa(i, p, t, nue[i]) { ojo.append(i) } }
            r[l.nombre] = x
        }
        return (r, ojo)
    }
}
