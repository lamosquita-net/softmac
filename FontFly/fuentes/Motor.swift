import AppKit

/// Una letra. Puede estar hecha con otras (á = a + acento): entonces lleva `piezas` y cambia cuando cambian ellas.
struct Letra {
    let nombre: String, codigos: [Int]
    var clase: Clase?, fuera = false                           // versión o ligadura añadida; `fuera`: quitada, pero se puede deshacer
    var ancho: CGFloat, hints: Bool, dibujo: CGPath
    var piezas: [(String, CGAffineTransform)] = [], propio: CGPath = CGMutablePath(), puntos: Int
    init(nombre: String, codigos: [Int], ancho: CGFloat, hints: Bool, dibujo: CGPath, puntos: Int) { self.nombre = nombre; self.codigos = codigos; self.ancho = ancho; self.hints = hints; self.dibujo = dibujo; self.puntos = puntos }
    var etiqueta: String?                                      // «A 2», «LL»
}

/// Dos letras seguidas, por su número en la fuente.
struct Par: Hashable { let a: Int, b: Int }

/// Una fuente tal como la entrega el motor, más lo que se va cambiando en ella.
final class Fuente {
    private(set) var ps: String, datos: DatosFuente
    var familia: String { datos.familia }
    var estilo: String { datos.estilo }
    let origen: String, avisos: [String]
    private var datosCambiados = false, ajustes = false
    /// Si las versiones de una letra se van turnando solas al escribir.
    private(set) var turnos = true
    let em: CGFloat
    /// Las líneas de altura. Son de la fuente, no de una letra: no se mueven al editar.
    private(set) var alto: CGFloat, bajo: CGFloat, mayuscula: CGFloat = 0, equis: CGFloat = 0
    private var lineas = false
    let angulo: CGFloat                                        // inclinación, negativa hacia la derecha
    var fichero: String, proyecto: String?, letras: [Letra]
    var escala: CGFloat?                                       // a qué tamaño se pega lo que viene de Illustrator
    var signos: CGFloat = 0.85                                 // grosor de los signos respecto al de las letras; 0, no tocarlos
    private(set) var cambiadas: [Int: Bool] = [:], version = 0  // letra → si ha cambiado el dibujo, o solo el ancho
    private(set) var kern: [Par: CGFloat] = [:]
    private var kernCambiado: Set<Par> = [], cuentaKern: Int?
    var kerning: Int? { editable ? kern.count : cuentaKern }
    var versionGuardada = 0
    var sucia: Bool { version != versionGuardada }
    private var numero: [String: Int] = [:]
    var nombre: String { estilo.isEmpty ? familia : "\(familia) \(estilo)" }
    var editable: Bool { proyecto != nil }
    var hayCambios: Bool { !cambiadas.isEmpty || !kernCambiado.isEmpty || lineas || datosCambiados || ajustes }
    var paso: CGFloat { max(1, (em / 1000).rounded()) }

    init?(_ d: [String: Any]) {
        guard let g = d["glifos"] as? [[String: Any]], let em = d["em"] as? NSNumber, em.doubleValue > 0 else { return nil }
        func t(_ k: String) -> String { d[k] as? String ?? "" }
        func n(_ v: Any?) -> CGFloat { CGFloat((v as? NSNumber)?.doubleValue ?? 0) }
        ps = t("ps"); datos = DatosFuente(familia: t("familia"), estilo: t("estilo"), autor: t("autor"), copyright: t("copyright")); origen = t("origen"); fichero = t("fichero"); proyecto = d["proyecto"] as? String
        self.em = n(em); alto = n(d["asc"]); bajo = n(d["desc"]); cuentaKern = d["kerning"] as? Int; angulo = n(d["angulo"]); avisos = d["avisos"] as? [String] ?? []
        escala = (d["escala"] as? NSNumber).map { CGFloat($0.doubleValue) }
        if let s = d["signos"] as? NSNumber { signos = CGFloat(s.doubleValue) }
        letras = g.map { l in
            var x = Letra(nombre: l["n"] as? String ?? "?", codigos: l["u"] as? [Int] ?? [], ancho: n(l["a"]), hints: l["h"] as? Bool ?? false, dibujo: Traer.ruta(de: l["d"] as? [[NSNumber]] ?? []), puntos: l["p"] as? Int ?? 0)
            x.piezas = (l["c"] as? [[Any]] ?? []).compactMap { q in
                guard q.count == 7, let b = q[0] as? String else { return nil }
                let v = q[1...].map { n($0) }; return (b, CGAffineTransform(a: v[0], b: v[1], c: v[2], d: v[3], tx: v[4], ty: v[5]))
            }
            if let o = l["o"] as? [[NSNumber]] { x.propio = Traer.ruta(de: o) }
            return x
        }
        for (i, l) in letras.enumerated() { numero[l.nombre] = i }
        if let s = d["turnos"] as? Bool { turnos = s }
        let nuevas = d["nuevas"] as? [String] ?? []               // primero las ligaduras: también pueden tener versiones
        for n in nuevas { if let i = numero[n], !n.contains(".alt") { let l = n.components(separatedBy: "_").compactMap { numero[$0] }; if l.count > 1 { letras[i].clase = .ligadura(l); etiquetar(i) } } }
        for n in nuevas { if let i = numero[n], let r = n.range(of: ".alt", options: .backwards), let b = numero[String(n[..<r.lowerBound])], let k = Int(n[r.upperBound...]) { letras[i].clase = .version(b, k + 1); etiquetar(i) } }
        mayuscula = n(d["may"]); equis = n(d["equis"]); if mayuscula <= 0 { mayuscula = medir("HEFILTZKNXMBDPR", 0.7) }; if equis <= 0 { equis = medir("xzvwyunmr", 0.5) }
        for q in d["pares"] as? [[Any]] ?? [] where q.count == 3 { if let a = (q[0] as? String).flatMap({ numero[$0] }), let b = (q[1] as? String).flatMap({ numero[$0] }), n(q[2]) != 0 { kern[Par(a: a, b: b)] = n(q[2]) } }
    }

    private func etiquetar(_ i: Int) {
        switch letras[i].clase { case let .version(b, n)?: letras[i].etiqueta = Tabla.rotulo(letras[b]) + " \(n)"; case let .ligadura(l)?: letras[i].etiqueta = l.map { Tabla.rotulo(letras[$0]) }.joined(); default: break }
    }
    /// Pone una letra nueva al final. Si ya hubo una con ese nombre y se quitó, ocupa su sitio.
    func añadir(_ n: String, _ c: Clase, _ o: Letra) -> Int {
        var x = Letra(nombre: n, codigos: [], ancho: o.ancho, hints: false, dibujo: o.dibujo, puntos: o.puntos); x.piezas = o.piezas; x.propio = o.propio; x.clase = c
        let i: Int; if let v = numero[n] { i = v; letras[i] = x } else { i = letras.count; letras.append(x); numero[n] = i }
        etiquetar(i); marcar(i, true); return i
    }
    /// Devuelven cómo estaba, para deshacer.
    func ponerDatos(_ d: DatosFuente) -> DatosFuente {
        let a = datos; if d.familia != a.familia || d.estilo != a.estilo { ps = String(String.UnicodeScalarView("\(d.familia)-\(d.estilo)".folding(options: .diacriticInsensitive, locale: nil).unicodeScalars.filter { $0.isASCII && ($0.properties.isAlphabetic || $0.properties.numericType != nil || $0 == "-") })) }
        datos = d; datosCambiados = true; version += 1; return a
    }
    func ponerTurnos(_ s: Bool) { turnos = s; ajustes = true; version += 1 }
    func indice(_ c: Unicode.Scalar) -> Int? { letras.firstIndex { $0.codigos.contains(Int(c.value)) } }
    func altura(_ c: Unicode.Scalar) -> CGFloat? { indice(c).flatMap { letras[$0].dibujo.isEmpty ? nil : letras[$0].dibujo.boundingBoxOfPath.maxY } }
    /// Si la fuente no dice sus alturas, la de en medio de las letras planas que haya; si no hay ninguna, las habituales.
    private func medir(_ l: String, _ k: CGFloat) -> CGFloat { let v = l.unicodeScalars.compactMap(altura).filter { $0 > 0 }.sorted(); return v.isEmpty ? (em * k).rounded() : v[v.count / 2] }
    typealias Lineas = (alto: CGFloat, mayuscula: CGFloat, equis: CGFloat, bajo: CGFloat)
    /// Devuelve cómo estaban, para deshacer.
    func ponerLineas(_ n: Lineas) -> Lineas { let a: Lineas = (alto, mayuscula, equis, bajo); (alto, mayuscula, equis, bajo) = n; lineas = true; version += 1; return a }
    /// Viene de una copia automática: está sin guardar.
    func recuperada(_ f: String) { fichero = f; version += 1 }

    /// Pone un dibujo nuevo y rehace las letras que lo usan como pieza. Devuelve cómo estaban las que cambian, para deshacer.
    func poner(_ i: Int, _ d: Dibujo) -> [Int: Letra] {
        var antes = [i: letras[i]]; let v = letras[i], viejo = Dibujo(v.dibujo, ancho: 0), mismo = viejo.ordenes == d.ordenes, dx = d.ancho - v.ancho
        if !mismo { letras[i].dibujo = d.ruta; letras[i].puntos = d.puntos; letras[i].piezas = []; letras[i].propio = CGMutablePath(); letras[i].hints = false }
        letras[i].ancho = d.ancho; marcar(i, !mismo)
        // si es el espacio de la izquierda, el dibujo se ha corrido lo mismo que el ancho
        var corrido = viejo; corrido.mover(CGAffineTransform(translationX: dx, y: 0)); let izq = !mismo && dx != 0 && corrido.ordenes == d.ordenes
        if dx != 0 {                                               // á lleva el mismo espacio que a, si antes era el mismo
            for (k, l) in letras.enumerated() where k != i && l.ancho == v.ancho && l.piezas.first?.0 == v.nombre && l.piezas[0].1 == .identity {
                antes[k] = l; letras[k].ancho = d.ancho; marcar(k, false)
                if izq { for q in 1..<max(1, l.piezas.count) { letras[k].piezas[q].1.tx += dx } }
            }
        }
        if izq {                                                   // al signo ´ le cambian el espacio: en á, el acento no se corre
            for (k, l) in letras.enumerated() where k != i { for q in l.piezas.indices.dropFirst() where l.piezas[q].0 == v.nombre && l.piezas[q].1.a == 1 { if antes[k] == nil { antes[k] = l }; letras[k].piezas[q].1.tx -= dx; marcar(k, false) } }
        }
        if !mismo { rehacer(i, &antes) }
        return antes
    }
    private func marcar(_ i: Int, _ dib: Bool) { cambiadas[i] = (cambiadas[i] ?? false) || dib; version += 1 }
    /// Hace la letra con otras.
    func ponerPiezas(_ i: Int, _ p: [(String, CGAffineTransform)], ancho: CGFloat) -> [Int: Letra] {
        var antes = [i: letras[i]]; letras[i].piezas = p; letras[i].propio = CGMutablePath(); letras[i].ancho = ancho; letras[i].hints = false; juntar(i); marcar(i, true); rehacer(i, &antes); return antes
    }
    /// Mueve una pieza de sitio, normalmente el acento.
    func moverPieza(_ i: Int, _ q: Int, _ v: CGPoint) -> [Int: Letra] {
        var antes = [i: letras[i]]; letras[i].piezas[q].1.tx += v.x; letras[i].piezas[q].1.ty += v.y; juntar(i); marcar(i, true); rehacer(i, &antes); return antes
    }
    private func juntar(_ k: Int) {
        let l = letras[k], p = CGMutablePath(); p.addPath(l.propio)
        for (b, m) in l.piezas { if let j = numero[b] { p.addPath(letras[j].dibujo, transform: m) } }
        letras[k].dibujo = p; letras[k].puntos = Dibujo(p, ancho: 0).puntos
    }
    /// Qué contornos del dibujo son la última pieza (el acento). nil si no está hecha de dos.
    func acento(_ i: Int) -> Range<Int>? {
        let l = letras[i]; guard l.piezas.count == 2, l.propio.isEmpty, let j = numero[l.piezas[1].0] else { return nil }
        let t = Dibujo(l.dibujo, ancho: 0).c.count, n = Dibujo(letras[j].dibujo, ancho: 0).c.count; return n > 0 && n < t ? t - n..<t : nil
    }
    private func rehacer(_ i: Int, _ antes: inout [Int: Letra]) {
        var listas: Set<Int> = [i]
        func pasar(_ i: Int) {
            for (k, l) in letras.enumerated() where !listas.contains(k) && l.piezas.contains(where: { $0.0 == letras[i].nombre }) {
                if antes[k] == nil { antes[k] = l }
                juntar(k); listas.insert(k); pasar(k)
            }
        }
        pasar(i)
    }
    /// La letra deja de depender de otras y se puede editar suelta.
    func separar(_ i: Int) -> [Int: Letra] { let a = [i: letras[i]]; letras[i].piezas = []; letras[i].propio = CGMutablePath(); marcar(i, true); return a }
    func reponer(_ l: [Int: Letra]) -> [Int: Letra] { var a: [Int: Letra] = [:]; for (i, x) in l { a[i] = letras[i]; letras[i] = x; marcar(i, true) }; return a }

    // MARK: kerning
    func rotulo(_ p: Par) -> String { let a = Tabla.rotulo(letras[p.a]), b = Tabla.rotulo(letras[p.b]); return a.count == 1 && b.count == 1 ? a + b : "\(a) \(b)" }
    /// La letra y sus versiones con acento que tienen el mismo borde por el lado que toca. Si `i` ya lleva acento, solo ella.
    private func parientes(_ i: Int, porLaDerecha der: Bool) -> [Int] {
        guard let u = letras[i].codigos.first(where: { $0 < 128 }).flatMap({ Unicode.Scalar($0) }), u.properties.isAlphabetic else { return [i] }
        func borde(_ l: Letra) -> CGFloat { let b = l.dibujo.boundingBoxOfPath; return der ? l.ancho - b.maxX : b.minX }
        return [i] + letras.indices.filter { k in
            guard k != i, let c = letras[k].codigos.first.flatMap({ Unicode.Scalar($0) }) else { return false }
            let d = String(c).decomposedStringWithCanonicalMapping.unicodeScalars; guard d.count > 1, d.first == u else { return false }
            if letras[k].dibujo.isEmpty || letras[i].dibujo.isEmpty { return !"ij".unicodeScalars.contains(u) }
            return abs(borde(letras[k]) - borde(letras[i])) <= em * 0.01
        } + versiones(i)
    }
    /// Devuelve cómo estaban las parejas que cambian, para deshacer.
    func ponerKern(_ p: Par, _ v: CGFloat, acentos: Bool) -> [Par: CGFloat] {
        let v0 = kern[p] ?? 0; if v == v0 { return [:] }
        var n = [p: v]
        if acentos { for a in parientes(p.a, porLaDerecha: true) { for b in parientes(p.b, porLaDerecha: false) where kern[Par(a: a, b: b)] == nil || kern[Par(a: a, b: b)] == v0 { n[Par(a: a, b: b)] = v } } }
        return reponerKern(n)
    }
    func reponerKern(_ l: [Par: CGFloat]) -> [Par: CGFloat] {
        var antes: [Par: CGFloat] = [:]
        for (p, v) in l { antes[p] = kern[p] ?? 0; kern[p] = v == 0 ? nil : v; kernCambiado.insert(p) }
        version += 1; return antes
    }

    func cambios() -> [String: Any] {
        var l: [String: Any] = [:]
        for (i, dib) in cambiadas where !letras[i].fuera {
            let x = letras[i]; var r: [String: Any] = ["a": Double(x.ancho)]
            if !x.piezas.isEmpty {
                r["c"] = x.piezas.map { [$0.0, Double($0.1.a), Double($0.1.b), Double($0.1.c), Double($0.1.d), Double($0.1.tx), Double($0.1.ty)] as [Any] }
                r["d"] = Dibujo(x.propio, ancho: 0).ordenes
            } else if dib { r["d"] = Dibujo(x.dibujo, ancho: 0).ordenes }
            l[x.nombre] = r
        }
        var r: [String: Any] = ["letras": l]; if let e = escala { r["escala"] = Double(e) }; r["signos"] = Double(signos)
        r["nuevas"] = letras.filter { !$0.fuera && $0.clase != nil }.map(\.nombre); r["quitadas"] = cambiadas.keys.filter { letras[$0].fuera }.map { letras[$0].nombre }; r["turnos"] = turnos
        if datosCambiados { r["datos"] = ["familia": datos.familia, "estilo": datos.estilo, "autor": datos.autor, "copyright": datos.copyright] }
        r["alturas"] = [Double(mayuscula), Double(equis)]; if lineas { r["lineas"] = [Double(alto), Double(bajo)] }
        r["kern"] = kernCambiado.map { [letras[$0.a].nombre, letras[$0.b].nombre, Double(kern[$0] ?? 0)] as [Any] }
        return r
    }
    /// Lo que se ha pasado al proyecto ya no hace falta repetirlo.
    func yaGuardada(_ v: Int) { if v == version { cambiadas = [:]; kernCambiado = []; lineas = false; datosCambiados = false; ajustes = false } }
}

/// Lanza el motor (Python con fontTools, dentro del programa) y va entregando sus mensajes en el hilo principal.
final class Motor {
    private let proceso = Process()
    private var resto = Data()
    private var errores = Data()
    private var terminado = false

    static var recursos: URL { Bundle.main.resourceURL! }

    @discardableResult
    init(_ ordenes: [String], mensaje: @escaping ([String: Any]) -> Void, fin: @escaping (_ bien: Bool, _ error: String) -> Void) {
        proceso.executableURL = Motor.recursos.appendingPathComponent("python/bin/python3")
        proceso.arguments = ["-E", "-s", "-B", Motor.recursos.appendingPathComponent("motor/motor.py").path] + ordenes
        proceso.environment = ["PATH": "/usr/bin:/bin", "LANG": "es_ES.UTF-8", "PYTHONIOENCODING": "utf-8", "TMPDIR": NSTemporaryDirectory(), "HOME": NSHomeDirectory()]
        let sal = Pipe(), err = Pipe(); proceso.standardOutput = sal; proceso.standardError = err; proceso.standardInput = FileHandle.nullDevice
        let grupo = DispatchGroup()
        func leer(_ p: Pipe, _ hacer: @escaping (Data) -> Void) {
            grupo.enter()
            p.fileHandleForReading.readabilityHandler = { h in
                let d = h.availableData
                if d.isEmpty { h.readabilityHandler = nil; DispatchQueue.main.async { grupo.leave() } } else { DispatchQueue.main.async { hacer(d) } }
            }
        }
        leer(sal) { [self] d in
            resto.append(d)
            while let i = resto.firstIndex(of: 10) {
                let linea = resto[resto.startIndex..<i]; resto = Data(resto[(i + 1)...])
                if let j = (try? JSONSerialization.jsonObject(with: linea)) as? [String: Any] { mensaje(j) }
            }
        }
        leer(err) { [self] d in errores.append(d) }
        grupo.enter(); proceso.terminationHandler = { _ in DispatchQueue.main.async { grupo.leave() } }
        do { try proceso.run() } catch {
            sal.fileHandleForReading.readabilityHandler = nil; err.fileHandleForReading.readabilityHandler = nil; terminado = true
            DispatchQueue.main.async { fin(false, "No se ha podido arrancar el motor: \(error.localizedDescription)") }
            return
        }
        grupo.notify(queue: .main) { [self] in terminado = true; fin(proceso.terminationStatus == 0, String(decoding: errores.suffix(2000), as: UTF8.self)) }
    }

    func parar() { if !terminado && proceso.isRunning { proceso.terminate() } }
}
