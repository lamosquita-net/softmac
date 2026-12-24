import AppKit

/// Letras con acento hechas con otras dos: á = a + ´. Siguen a las dos hasta que se separan.
extension Fuente {
    /// Cada acento, y los signos que lo dibujan por orden de preferencia. El segundo dato: hay que darle media vuelta.
    private static let signos: [UInt32: (nombre: String, [(UInt32, Bool)])] = [
        0x300: ("`", [(0x60, false)]), 0x301: ("´", [(0xB4, false)]), 0x302: ("ˆ", [(0x2C6, false), (0x2C7, true)]), 0x303: ("˜", [(0x2DC, false)]), 0x308: ("¨", [(0xA8, false)]),
        0x30A: ("˚", [(0x2DA, false), (0xB0, false)]), 0x30C: ("ˇ", [(0x2C7, false), (0x2C6, true)]), 0x327: ("¸", [(0xB8, false)]), 0x304: ("¯", [(0xAF, false)]), 0x306: ("˘", [(0x2D8, false)]),
        0x307: ("˙", [(0x2D9, false)]), 0x328: ("˛", [(0x2DB, false)]), 0x30B: ("˝", [(0x2DD, false)])]
    struct Receta { let letra: Int, base: Int?, acento: Int?, vuelta: Bool, marca: UInt32, falta: [String] }

    /// Con qué se hace una letra con acento. nil: no es de las que se montan.
    func receta(_ i: Int) -> Receta? {
        guard let c = letras[i].codigos.first.flatMap({ Unicode.Scalar($0) }) else { return nil }
        let d = Array(String(c).decomposedStringWithCanonicalMapping.unicodeScalars); guard d.count == 2, d[0].properties.isAlphabetic, let s = Fuente.signos[d[1].value] else { return nil }
        // en estas el signo no es el acento normal, o va en otro sitio
        if d[1].value == 0x30C && "dtlL".unicodeScalars.contains(d[0]) || d[1].value == 0x327 && !"cCsStT".unicodeScalars.contains(d[0]) { return nil }
        func hay(_ u: UInt32) -> Int? { Unicode.Scalar(u).flatMap(indice).flatMap { letras[$0].dibujo.isEmpty ? nil : $0 } }
        let sinPunto = d[0] == "i" && ![0x327, 0x328].contains(d[1].value), b = hay(sinPunto ? 0x131 : d[0].value), a = s.1.lazy.compactMap { q in hay(q.0).map { ($0, q.1) } }.first
        if "j".unicodeScalars.contains(d[0]) { return nil }
        return Receta(letra: i, base: b, acento: a?.0, vuelta: a?.1 ?? false, marca: d[1].value, falta: (b == nil ? [sinPunto ? "i sin punto (ı)" : String(d[0])] : []) + (a == nil ? [s.nombre] : []))
    }
    /// Dónde va el acento. Si está dibujado ya por encima de la altura de x, esa es su altura en las minúsculas; en las demás letras sube lo que haga falta.
    private func sitio(_ b: Int, _ k: Int, _ r: Receta) -> CGAffineTransform {
        let B = letras[b].dibujo.boundingBoxOfPath, A = letras[k].dibujo.boundingBoxOfPath; var y: CGFloat = 0, x = B.midX - A.midX
        if r.marca == 0x327 || r.marca == 0x328 {
            if A.midY > -em * 0.02 { y = B.minY - A.maxY }              // dibujado encima de la línea base: se cuelga
            if r.marca == 0x328 { x = B.maxX - A.maxX }
        } else {
            let may = letras[b].codigos.first.flatMap { Unicode.Scalar($0) }?.properties.isUppercase ?? false, tope = max(equis, 1)
            if A.minY < equis + em * 0.01 { y = equis + em * 0.08 - A.minY }
            if may { y += max(mayuscula, B.maxY > mayuscula + em * 0.06 ? B.maxY : 0) - tope } else if B.maxY > equis + em * 0.06 { y += B.maxY - tope }
            x -= tan(angulo * .pi / 180) * (A.midY + y - B.midY)        // en cursiva, el acento acompaña a la inclinación
        }
        if em >= 1000 { x = x.rounded(); y = y.rounded() }
        return r.vuelta ? CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: A.minX + A.maxX + x, ty: A.minY + A.maxY + y) : CGAffineTransform(translationX: x, y: y)
    }

    /// Monta las que estén vacías, o solo una. Devuelve cómo estaban, para deshacer, y lo que falta por dibujar.
    func montar(solo: Int? = nil) -> (antes: [Int: Letra], hechas: [Int], falta: [(String, [Int])]) {
        var antes: [Int: Letra] = [:], hechas: [Int] = [], falta: [(String, [Int])] = []
        func juntar(_ n: [Int: Letra]) { antes.merge(n) { a, _ in a } }
        if let s = indice("ı"), letras[s].dibujo.isEmpty, let i = indice("i"), solo == nil || receta(solo!)?.falta.contains(where: { $0.contains("ı") }) == true {      // la i sin punto sale de la i
            var d = Dibujo(letras[i].dibujo, ancho: letras[i].ancho); let c = d.c.map { $0.ruta.boundingBoxOfPath }
            if c.count > 1, let p = c.indices.max(by: { c[$0].minY < c[$1].minY }), c.indices.allSatisfy({ $0 == p || c[$0].maxY <= c[p].minY }) { d.c.remove(at: p); juntar(poner(s, d)); hechas.append(s) }
        }
        for i in solo.map({ [$0] }) ?? Array(letras.indices) where letras[i].dibujo.isEmpty {
            guard let r = receta(i) else { continue }
            guard let b = r.base, let k = r.acento else { for f in r.falta { if let q = falta.firstIndex(where: { $0.0 == f }) { falta[q].1.append(i) } else { falta.append((f, [i])) } }; continue }
            juntar(ponerPiezas(i, [(letras[b].nombre, .identity), (letras[k].nombre, sitio(b, k, r))], ancho: letras[b].ancho)); hechas.append(i)
        }
        return (antes, hechas, falta)
    }
}
