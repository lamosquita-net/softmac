import Foundation

/// Cómo se llama cada signo en castellano, para buscarlo y para saber cuál es. Lo primero es el nombre; lo demás, otras formas de llamarlo.
enum Nombres {
    private static let signos: [UInt32: String] = [
        0x20: "espacio", 0x21: "cierra exclamación|admiración", 0x22: "comillas rectas", 0x23: "almohadilla|numeral", 0x24: "dólar", 0x25: "tanto por ciento|porcentaje", 0x26: "et|ampersand y comercial", 0x27: "apóstrofo recto|comilla simple recta",
        0x28: "abre paréntesis", 0x29: "cierra paréntesis", 0x2A: "asterisco", 0x2B: "más|suma", 0x2C: "coma", 0x2D: "guion", 0x2E: "punto", 0x2F: "barra", 0x3A: "dos puntos", 0x3B: "punto y coma", 0x3C: "menor que", 0x3D: "igual", 0x3E: "mayor que",
        0x3F: "cierra interrogación", 0x40: "arroba", 0x5B: "abre corchete", 0x5C: "barra invertida|contrabarra", 0x5D: "cierra corchete", 0x5E: "circunflejo de teclado|ángulo", 0x5F: "subrayado|guion bajo", 0x60: "acento abierto|grave", 0x7B: "abre llave",
        0x7C: "barra vertical|pleca", 0x7D: "cierra llave", 0x7E: "tilde de teclado|virgulilla aproximado", 0xA0: "espacio fijo", 0xA1: "abre exclamación|admiración", 0xA2: "centavo", 0xA3: "libra", 0xA4: "moneda", 0xA5: "yen", 0xA6: "barra partida",
        0xA7: "párrafo|sección", 0xA8: "diéresis|crema", 0xA9: "copyright|derechos", 0xAA: "a volada|ordinal femenino", 0xAB: "abre comillas latinas|angulares españolas", 0xAC: "negación", 0xAE: "marca registrada", 0xAF: "macrón|raya superior", 0xB0: "grado",
        0xB1: "más menos", 0xB2: "dos volado|cuadrado superíndice", 0xB3: "tres volado|cubo superíndice", 0xB4: "acento cerrado|agudo tilde", 0xB5: "micro|mu", 0xB6: "calderón|párrafo", 0xB7: "punto medio|volado", 0xB8: "cedilla|virgulilla", 0xB9: "uno volado|superíndice",
        0xBA: "o volada|ordinal masculino", 0xBB: "cierra comillas latinas|angulares españolas", 0xBC: "un cuarto|fracción", 0xBD: "un medio|medio fracción", 0xBE: "tres cuartos|fracción", 0xBF: "abre interrogación", 0xC6: "AE mayúscula|ligadura", 0xE6: "ae minúscula|ligadura",
        0xD0: "eth mayúscula", 0xF0: "eth minúscula", 0xD7: "por|multiplicación aspa", 0xF7: "entre|división", 0xD8: "O con barra mayúscula", 0xF8: "o con barra minúscula", 0xDE: "thorn mayúscula", 0xFE: "thorn minúscula", 0xDF: "eszett|ese alemana doble", 0x131: "i sin punto", 0x141: "L con barra mayúscula", 0x142: "l con barra minúscula",
        0x152: "OE mayúscula|ligadura", 0x153: "oe minúscula|ligadura", 0x192: "florín", 0x2C6: "circunflejo|acento", 0x2C7: "carón|anticircunflejo acento", 0x2D8: "breve|acento", 0x2D9: "punto superior|acento", 0x2DA: "anillo|acento", 0x2DB: "ogonek|acento", 0x2DC: "tilde de la eñe|virgulilla acento", 0x2DD: "doble acento agudo",
        0x2013: "raya corta|semirraya guion", 0x2014: "raya|guion largo", 0x2018: "abre comilla simple", 0x2019: "cierra comilla simple|apóstrofo", 0x201A: "comilla simple baja", 0x201C: "abre comillas inglesas|dobles", 0x201D: "cierra comillas inglesas|dobles", 0x201E: "comillas bajas|alemanas dobles",
        0x2020: "cruz|daga obelisco", 0x2021: "cruz doble|daga", 0x2022: "topo|bolo viñeta punto gordo", 0x2026: "puntos suspensivos", 0x2030: "por mil", 0x2039: "abre comilla angular simple", 0x203A: "cierra comilla angular simple", 0x2044: "barra de fracción", 0x20AC: "euro", 0x2122: "marca comercial|tm", 0x2212: "menos|resta",
        0x2248: "aproximado", 0x2260: "distinto", 0x2264: "menor o igual", 0x2265: "mayor o igual", 0x221E: "infinito", 0x221A: "raíz cuadrada", 0x2211: "sumatorio", 0x3C0: "pi", 0x3A9: "omega", 0xFB01: "ligadura fi", 0xFB02: "ligadura fl"]
    private static let marcas: [UInt32: String] = [0x300: "acento abierto|grave", 0x301: "acento cerrado|agudo tilde", 0x302: "circunflejo|acento", 0x303: "tilde de la eñe|virgulilla", 0x308: "diéresis|crema", 0x30A: "anillo", 0x30C: "carón|anticircunflejo", 0x327: "cedilla", 0x304: "macrón", 0x306: "breve", 0x307: "punto", 0x328: "ogonek", 0x30B: "doble acento agudo"]
    private static let cifras = ["cero", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve"]

    private static func todo(_ u: Int) -> String? {
        guard let v = UInt32(exactly: u) else { return nil }; if let s = signos[v] { return s }
        guard let e = Unicode.Scalar(v) else { return nil }
        if (48...57).contains(v) { return cifras[Int(v) - 48] }
        let d = Array(String(e).decomposedStringWithCanonicalMapping.unicodeScalars), k = d[0].properties.isUppercase ? " mayúscula" : d[0].properties.isLowercase ? " minúscula" : ""
        if v == 0xF1 || v == 0xD1 { return "eñe\(k)|\(d[0]) con tilde virgulilla" }
        if v == 0xE7 || v == 0xC7 { return "ce cedilla\(k)|c con cedilla" }
        if d.count == 2, d[0].isASCII, let m = marcas[d[1].value] { let p = m.components(separatedBy: "|"); return "\(d[0]) con \(p[0])\(k)" + (p.count > 1 ? "|" + p[1] : "") }
        return d.count == 1 && e.isASCII && !k.isEmpty ? "\(e)\(k)" : nil
    }
    /// El nombre, para enseñarlo.
    static func de(_ l: Letra) -> String? {
        switch l.clase { case let .version(_, n)?: return "versión \(n) de «\((l.etiqueta ?? "").components(separatedBy: " ").first ?? "")»"; case .ligadura?: return "ligadura «\(l.etiqueta ?? "")»"; default: return porCodigo(l) }
    }
    private static func porCodigo(_ l: Letra) -> String? { l.codigos.lazy.compactMap(todo).first?.components(separatedBy: "|").first }
    static func de(signo s: String) -> String? { s.unicodeScalars.count == 1 ? todo(Int(s.unicodeScalars.first!.value))?.components(separatedBy: "|").first : nil }

    private static func llano(_ s: String) -> String { s.replacingOccurrences(of: "ñ", with: "n~").folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil) }
    /// Las letras que responden a lo escrito: el propio signo, su nombre, el nombre interno o el código.
    static func buscar(_ q: String, en f: Fuente) -> [Int] {
        let t = q.count == 1 ? q : q.trimmingCharacters(in: .whitespaces); guard !t.isEmpty else { return [] }
        let u = t.precomposedStringWithCanonicalMapping.unicodeScalars
        if u.count == 1 { if let i = f.indice(u.first!) { return [i] } }
        var h = t.uppercased(); for p in ["U+", "UNI", "0X"] where h.hasPrefix(p) { h.removeFirst(p.count); if let c = Int(h, radix: 16) { return f.letras.indices.filter { f.letras[$0].codigos.contains(c) } } }
        let w = llano(t).split(separator: " ").filter { !["de", "la", "el", "con", "y"].contains($0) || t.count < 4 }; guard !w.isEmpty else { return [] }
        var r: [(Int, Int)] = []
        for (i, l) in f.letras.enumerated() where !l.fuera {
            if let e = l.etiqueta { let p = llano(de(l) ?? "").split { " «»".contains($0) } + [Substring(llano(e))]; if e == t { r.append((i, 0)) } else if w.allSatisfy({ x in p.contains { $0.hasPrefix(x) } }) { r.append((i, 4)) }; continue }
            if l.nombre == t { r.append((i, 0)); continue }
            let n = l.codigos.lazy.compactMap(todo).first.map(llano) ?? "", p = n.split { " |".contains($0) }, corto = n.components(separatedBy: "|")[0]
            if w.allSatisfy({ x in p.contains { $0.hasPrefix(x) } }) { r.append((i, corto == llano(t) ? 1 : corto.hasPrefix(llano(t)) ? 2 : 3)) } else if t.count > 1, llano(l.nombre).hasPrefix(llano(t)) { r.append((i, 5)) }
        }
        return r.sorted { ($0.1, $0.0) < ($1.1, $1.0) }.map(\.0)
    }
}
