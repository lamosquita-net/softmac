import AppKit

/// Letras que no salen del teclado por sí solas: otras versiones de una letra («A.alt1») y ligaduras («L_L»).
enum Clase { case version(Int, Int), ligadura([Int]) }       // de qué letra y cuál es (la primera añadida es la 2) · qué letras une

struct DatosFuente: Equatable { var familia: String, estilo: String, autor: String, copyright: String }

extension Fuente {
    /// Las versiones de una letra, en orden, sin contar la normal.
    func versiones(_ i: Int) -> [Int] {
        letras.indices.compactMap { k -> (Int, Int)? in if !letras[k].fuera, case let .version(b, n)? = letras[k].clase, b == i { return (n, k) }; return nil }.sorted { $0.0 < $1.0 }.map(\.1)
    }
    /// La letra del teclado de la que sale: la normal, o la primera que une la ligadura.
    func raiz(_ i: Int) -> Int { switch letras[i].clase { case let .version(b, _)?: return raiz(b); case let .ligadura(l)?: return l.first ?? i; default: return i } }

    /// Lo que sale al escribir un texto, con sus ligaduras y con las versiones turnándose. Igual que en la fuente exportada.
    func componer(_ s: String) -> [Int] {
        var t = s.precomposedStringWithCanonicalMapping.unicodeScalars.compactMap(indice)
        var ligas: [([Int], Int)] = [], ciclos: [Int: [Int]] = [:]
        for (k, l) in letras.enumerated() where !l.fuera && !l.dibujo.isEmpty {
            switch l.clase { case let .ligadura(q)?: ligas.append((q, k)); case let .version(b, _)?: if ciclos[b] == nil { ciclos[b] = [b] + versiones(b).filter { !letras[$0].dibujo.isEmpty } }; default: break }
        }
        ligas.sort { $0.0.count > $1.0.count }; var i = 0
        while i < t.count { if let l = ligas.first(where: { i + $0.0.count <= t.count && Array(t[i..<i + $0.0.count]) == $0.0 }) { t.replaceSubrange(i..<i + l.0.count, with: [l.1]) }; i += 1 }
        if turnos { for i in t.indices { if let c = ciclos[t[i]], let j = (1...Fuente.lejos).lazy.compactMap({ i - $0 >= 0 ? c.firstIndex(of: t[i - $0]) : nil }).first { t[i] = c[(j + 1) % c.count] } } }
        return t
    }
    /// Hasta qué distancia se mira si la letra ya ha salido. El mismo número está en el motor.
    static let lejos = 6

    private func copiarKern(_ n: Int, izq: Int, der: Int) -> [Par: CGFloat] {       // `izq`: a quién se parece por delante; `der`, por detrás
        var r: [Par: CGFloat] = [:]
        for (p, v) in kern { if p.b == izq { r[Par(a: p.a, b: n)] = v }; if p.a == der { r[Par(a: n, b: p.b)] = v }; if p.a == der, p.b == izq { r[Par(a: n, b: n)] = v } }
        return reponerKern(r)
    }
    typealias Vuelta = (letra: Int, letras: [Int: Letra], kern: [Par: CGFloat])
    /// Otra versión de una letra: empieza siendo igual que la normal.
    func añadirVersion(_ de: Int) -> Vuelta {
        var b = de; if case let .version(x, _)? = letras[de].clase { b = x }
        let k = (letras.indices.compactMap { k -> Int? in if case let .version(x, n)? = letras[k].clase, x == b, !letras[k].fuera { return n }; return nil }.max() ?? 1) + 1
        let o = letras[de]; let i = añadir("\(letras[b].nombre).alt\(k - 1)", .version(b, k), o); return (i, [i: apagada(i)], copiarKern(i, izq: de, der: de))
    }
    /// Una ligadura: empieza con las letras puestas una detrás de otra. nil si ya está.
    func añadirLigadura(_ l: [Int]) -> Vuelta? {
        let n = l.map { letras[$0].nombre }.joined(separator: "_"); if letras.contains(where: { $0.nombre == n && !$0.fuera }) { return nil }
        let p = CGMutablePath(); var x: CGFloat = 0
        for (k, i) in l.enumerated() { p.addPath(letras[i].dibujo, transform: CGAffineTransform(translationX: x, y: 0)); x += letras[i].ancho + (k + 1 < l.count ? kern[Par(a: i, b: l[k + 1])] ?? 0 : 0) }
        let i = añadir(n, .ligadura(l), Letra(nombre: n, codigos: [], ancho: x, hints: false, dibujo: p, puntos: Dibujo(p, ancho: 0).puntos)); return (i, [i: apagada(i)], copiarKern(i, izq: l[0], der: l.last!))
    }
    /// Solo se quitan las añadidas. Las versiones de una ligadura se van con ella.
    func quitar(_ i: Int) -> Vuelta {
        let v = [i] + versiones(i); var a: [Int: Letra] = [:], k: [Par: CGFloat] = [:]
        for p in kern.keys where v.contains(p.a) || v.contains(p.b) { k[p] = 0 }
        for j in v { a[j] = letras[j]; var x = letras[j]; x.fuera = true; _ = reponer([j: x]) }
        return (raiz(i), a, reponerKern(k))
    }
    private func apagada(_ i: Int) -> Letra { var x = letras[i]; x.fuera = true; return x }
}
