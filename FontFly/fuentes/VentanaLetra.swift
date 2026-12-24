import AppKit

/// La letra que se edita, puesta entre otras. Un clic en cualquiera lleva a ella.
final class Tira: NSView {
    let fuente: Fuente
    var letras: [Int] = [] { didSet { needsDisplay = true } }
    var actual = 0
    var enMano: Dibujo? { didSet { needsDisplay = true } }     // lo que se está arrastrando ahora mismo
    var alElegir: (Int) -> Void = { _ in }
    private var cajas: [(CGFloat, CGFloat, Int)] = []
    init(_ f: Fuente) { fuente = f; super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }

    override func draw(_ r: NSRect) {
        NSBezierPath(rect: bounds).addClip(); NSColor.textBackgroundColor.setFill(); bounds.fill(); cajas = []          // sin el recorte, macOS 14 deja pintar encima de lo de al lado
        guard let c = NSGraphicsContext.current?.cgContext, !letras.isEmpty else { return }
        func ancho(_ i: Int) -> CGFloat { i == actual ? enMano?.ancho ?? fuente.letras[i].ancho : fuente.letras[i].ancho }
        func junto(_ k: Int) -> CGFloat { k + 1 < letras.count ? fuente.kern[Par(a: letras[k], b: letras[k + 1])] ?? 0 : 0 }
        let total = letras.indices.reduce(0) { $0 + ancho(letras[$1]) + junto($1) }, arr = max(fuente.alto, fuente.mayuscula), e = min((bounds.height - 16) / (arr - fuente.bajo), (bounds.width - 40) / max(total, 1))
        var x = bounds.midX - total * e / 2; let y = bounds.midY - (arr + fuente.bajo) / 2 * e
        for (k, i) in letras.enumerated() {
            let a = ancho(i) * e
            let q = fuente.letras[i]
            if q.dibujo.isEmpty, i != actual, let u = q.codigos.first, u > 32, u != 0xA0 {      // sin dibujar todavía: su sitio, en gris
                let f = NSFont.systemFont(ofSize: max(6, fuente.em * e * 0.9)), t = NSAttributedString(string: Tabla.rotulo(q), attributes: [.font: f, .foregroundColor: NSColor.quaternaryLabelColor]); t.draw(at: NSPoint(x: x + (a - t.size().width) / 2, y: y + f.descender))
            }
            if i == actual { c.setFillColor(NSColor.systemBlue.withAlphaComponent(0.10).cgColor); c.fill(CGRect(x: x, y: 0, width: a, height: bounds.height)) }
            c.saveGState(); c.translateBy(x: x, y: y); c.scaleBy(x: e, y: e); c.addPath(i == actual ? enMano?.ruta ?? fuente.letras[i].dibujo : fuente.letras[i].dibujo)
            c.setFillColor(NSColor.textColor.cgColor); c.fillPath(); c.restoreGState(); cajas.append((x, x + a, i)); x += a + junto(k) * e
        }
    }
    override func mouseDown(with e: NSEvent) { let x = convert(e.locationInWindow, from: nil).x; if let k = cajas.first(where: { x >= $0.0 && x < $0.1 }) { alElegir(k.2) } }
    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .image }
    override func accessibilityLabel() -> String? { "La letra entre otras" }
}

final class VentanaLetra: NSWindowController, NSWindowDelegate, NSTextFieldDelegate {
    unowned let madre: VentanaFuente
    var fuente: Fuente { madre.fuente }
    let lienzo: Lienzo, tira: Tira
    private(set) var indice = 0
    private let utiles = NSSegmentedControl(labels: ["Mover  V", "Puntos  A", "Pluma  P"], trackingMode: .selectOne, target: nil, action: nil)
    private let negro = NSButton(checkboxWithTitle: "Ver rellena", target: nil, action: nil)
    private let nombre = NSTextField(labelWithString: ""), detalle = NSTextField(wrappingLabelWithString: ""), aviso = NSTextField(wrappingLabelWithString: "")
    private let suelta = NSButton(title: "Editar suelta", target: nil, action: nil), prop = NSButton(checkboxWithTitle: "Mantener la proporción", target: nil, action: nil)
    let palabra = NSTextField(), medida = NSTextField(wrappingLabelWithString: ""), ajustar = NSButton(title: "Ajustar el grosor", target: nil, action: nil)
    private(set) var casillas: [String: NSTextField] = [:]
    private var pegado: (Range<Int>, CGSize)?

    init(_ m: VentanaFuente) {
        madre = m; lienzo = Lienzo(m.fuente); tira = Tira(m.fuente)
        let v = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1080, height: 760), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
        super.init(window: v); v.isReleasedWhenClosed = false; v.minSize = NSSize(width: 760, height: 680); v.delegate = self
        montar(v.contentView!); v.initialFirstResponder = lienzo; v.center()
        lienzo.alCambiar = { [weak self] in self?.cambiar($0, $1, $2) }
        lienzo.alAcento = { [weak self] in self?.moverAcento($0) }
        lienzo.alMover = { [weak self] in self?.tira.enMano = $0; self?.cifras() }
        lienzo.alSeleccionar = { [weak self] in self?.cifras() }
        lienzo.alUtil = { [weak self] in self?.utiles.selectedSegment = $0.rawValue }
        tira.alElegir = { [weak self] in self?.ir($0) }
    }
    required init?(coder: NSCoder) { fatalError() }
    func windowWillReturnUndoManager(_ w: NSWindow) -> UndoManager? { madre.deshacer }

    private func montar(_ c: NSView) {
        func rot(_ t: String) -> NSTextField { let l = NSTextField(labelWithString: t); l.font = .systemFont(ofSize: 12); l.setContentCompressionResistancePriority(.required, for: .horizontal); return l }
        func tit(_ t: String) -> NSTextField { let l = NSTextField(labelWithString: t); l.font = .boldSystemFont(ofSize: 12); return l }
        func casilla(_ id: String, _ ayuda: String) -> NSTextField {
            let f = NSTextField(); f.identifier = .init(id); f.target = self; f.action = #selector(escrita(_:)); f.alignment = .right; f.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
            f.cell?.sendsActionOnEndEditing = true; (f.cell as? NSTextFieldCell)?.allowsUndo = false; f.delegate = self; f.toolTip = ayuda; f.setAccessibilityLabel(ayuda); f.translatesAutoresizingMaskIntoConstraints = false
            f.widthAnchor.constraint(equalToConstant: 58).isActive = true; casillas[id] = f; return f
        }
        func boton(_ t: String, _ a: Selector) -> NSButton { let b = NSButton(title: t, target: self, action: a); b.bezelStyle = .rounded; b.controlSize = .small; b.font = .systemFont(ofSize: 11); return b }
        func rejilla(_ f: [[NSView]]) -> NSGridView { let g = NSGridView(views: f); g.rowSpacing = 6; g.columnSpacing = 6; g.rowAlignment = .firstBaseline; for k in stride(from: 0, to: f[0].count, by: 2) { g.column(at: k).xPlacement = .trailing }; return g }

        utiles.target = self; utiles.action = #selector(cambiarUtil); utiles.selectedSegment = 1
        utiles.setToolTip("Mover y cambiar de tamaño piezas enteras", forSegment: 0); utiles.setToolTip("Puntos y manejadores. Doble clic en un punto: curva o esquina", forSegment: 1); utiles.setToolTip("Dibujar punto a punto. Un clic sobre una línea añade un punto", forSegment: 2)
        negro.target = self; negro.action = #selector(verNegro(_:))
        let atras = boton("‹", #selector(letraAnterior(_:))), alante = boton("›", #selector(letraSiguiente(_:))), encajar = boton("Encajar", #selector(encajar(_:)))
        atras.setAccessibilityLabel("Letra anterior"); alante.setAccessibilityLabel("Letra siguiente")
        let barra = NSStackView(views: [utiles, negro, encajar, atras, alante]); barra.spacing = 12; barra.setCustomSpacing(4, after: atras)

        nombre.font = .boldSystemFont(ofSize: 17); nombre.lineBreakMode = .byTruncatingTail; detalle.font = .systemFont(ofSize: 11); detalle.textColor = .secondaryLabelColor
        aviso.font = .systemFont(ofSize: 11); aviso.textColor = .labelColor; suelta.bezelStyle = .rounded; suelta.target = self; suelta.action = #selector(editarSuelta(_:)); prop.state = .on; prop.font = .systemFont(ofSize: 11)
        let esp = rejilla([[rot("Izquierda"), casilla("izq", "Espacio a la izquierda de la letra"), rot("Derecha"), casilla("der", "Espacio a la derecha de la letra")], [rot("Ancho"), casilla("ancho", "Ancho total de la letra"), NSView(), NSView()]])
        let ele = rejilla([[rot("X"), casilla("x", "Posición horizontal de lo elegido"), rot("Y"), casilla("y", "Posición vertical de lo elegido")],
                           [rot("Ancho"), casilla("w", "Ancho de lo elegido"), rot("Alto"), casilla("h", "Alto de lo elegido")], [rot("Girar"), casilla("giro", "Grados, contra el reloj"), NSView(), NSView()]])
        let volt = NSStackView(views: [boton("Voltear ↔", #selector(voltearH(_:))), boton("Voltear ↕", #selector(voltearV(_:)))])
        let pun = NSStackView(views: [boton("Curva", #selector(puntoCurva(_:))), boton("Esquina", #selector(puntoEsquina(_:))), boton("Sin manejadores", #selector(sinManejadores(_:)))]); pun.spacing = 4
        let peg = rejilla([[rot("Tamaño (%)"), casilla("escala", "A qué tamaño entra lo que pegas de Illustrator, para que todas las letras salgan proporcionadas")], [rot("Signos (%)"), casilla("signos", "Grosor de los signos de puntuación y los acentos respecto al de las letras. Vacío: se quedan como vienen")]])
        medida.font = .systemFont(ofSize: 11); medida.textColor = .labelColor; ajustar.target = self; ajustar.action = #selector(ajustarSigno(_:)); ajustar.bezelStyle = .rounded; ajustar.controlSize = .small; ajustar.font = .systemFont(ofSize: 11)
        let panel = NSStackView(views: [nombre, detalle, aviso, suelta, tit("Espacios"), esp, tit("Lo elegido"), ele, prop, volt, tit("Puntos"), pun, tit("Al pegar de Illustrator"), peg, medida, ajustar])
        panel.orientation = .vertical; panel.alignment = .leading; panel.spacing = 8
        for v in [suelta, esp, volt, pun] as [NSView] { panel.setCustomSpacing(18, after: v) }; panel.setCustomSpacing(14, after: detalle)

        let rotulo = rot("Texto de prueba"); palabra.font = .systemFont(ofSize: 14); palabra.setAccessibilityLabel("Texto de prueba"); palabra.stringValue = Prueba.activa ? "" : UserDefaults.standard.string(forKey: "texto-" + fuente.ps) ?? ""
        palabra.placeholderString = "Escribe la palabra o la frase que quieras ver aquí encima"; palabra.delegate = self; palabra.target = self; palabra.action = #selector(cambiarPalabra); (palabra.cell as? NSTextFieldCell)?.allowsUndo = false
        let l1 = NSBox(), l2 = NSBox(), l3 = NSBox(); for l in [l1, l2, l3] { l.boxType = .separator }
        for v in [barra, l1, lienzo, l2, tira, rotulo, palabra, l3, panel] as [NSView] { v.translatesAutoresizingMaskIntoConstraints = false; c.addSubview(v) }
        for v in [detalle, aviso, medida] { v.widthAnchor.constraint(equalToConstant: 246).isActive = true }
        nombre.widthAnchor.constraint(lessThanOrEqualToConstant: 246).isActive = true
        NSLayoutConstraint.activate([
            barra.topAnchor.constraint(equalTo: c.topAnchor, constant: 8), barra.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 12),
            l1.topAnchor.constraint(equalTo: barra.bottomAnchor, constant: 8), l1.leadingAnchor.constraint(equalTo: c.leadingAnchor), l1.trailingAnchor.constraint(equalTo: l3.leadingAnchor),
            lienzo.topAnchor.constraint(equalTo: l1.bottomAnchor), lienzo.leadingAnchor.constraint(equalTo: c.leadingAnchor), lienzo.trailingAnchor.constraint(equalTo: l3.leadingAnchor), lienzo.bottomAnchor.constraint(equalTo: l2.topAnchor),
            l2.leadingAnchor.constraint(equalTo: c.leadingAnchor), l2.trailingAnchor.constraint(equalTo: l3.leadingAnchor), l2.bottomAnchor.constraint(equalTo: tira.topAnchor),
            tira.leadingAnchor.constraint(equalTo: c.leadingAnchor), tira.trailingAnchor.constraint(equalTo: l3.leadingAnchor), tira.heightAnchor.constraint(equalToConstant: 150), tira.bottomAnchor.constraint(equalTo: palabra.topAnchor, constant: -8),
            rotulo.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 12), rotulo.firstBaselineAnchor.constraint(equalTo: palabra.firstBaselineAnchor), palabra.leadingAnchor.constraint(equalTo: rotulo.trailingAnchor, constant: 8), palabra.trailingAnchor.constraint(equalTo: l3.leadingAnchor, constant: -12), palabra.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -10),
            l3.topAnchor.constraint(equalTo: c.topAnchor), l3.bottomAnchor.constraint(equalTo: c.bottomAnchor), l3.widthAnchor.constraint(equalToConstant: 1), l3.trailingAnchor.constraint(equalTo: panel.leadingAnchor, constant: -14),
            panel.topAnchor.constraint(equalTo: c.topAnchor, constant: 14), panel.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -14), panel.widthAnchor.constraint(equalToConstant: 252)])
    }

    // MARK: ir a una letra
    func ir(_ i: Int) {
        guard fuente.letras.indices.contains(i), !fuente.letras[i].fuera else { Aviso.sonar(); return }
        window?.makeFirstResponder(lienzo)                                // cierra la casilla que estuviera a medias, con la letra de antes
        indice = i; pegado = nil; tira.actual = i; tira.enMano = nil; cargar(nueva: true)
        if madre.tabla.elegida != i { madre.tabla.elegir(i) }
    }
    private func cargar(nueva: Bool, _ d: Dibujo? = nil) {
        let l = fuente.letras[indice]; lienzo.bloqueada = !l.piezas.isEmpty; lienzo.acento = fuente.acento(indice); lienzo.poner(d ?? Dibujo(l.dibujo, ancho: l.ancho), nueva: nueva); textos(); vecinas()
    }
    private func textos() {
        let l = fuente.letras[indice], r = Tabla.rotulo(l); window?.title = "\(r) — \(fuente.nombre)"; nombre.stringValue = r == l.nombre ? r : "\(r)   \(l.nombre)"
        detalle.stringValue = (Nombres.de(l).map { $0 + "\n" } ?? "") + (l.codigos.isEmpty ? "sin código Unicode" : l.codigos.map { String(format: "U+%04X", $0) }.joined(separator: ", ")) + " · \(l.puntos) puntos"
        let hecha = !l.piezas.isEmpty, rec = l.dibujo.isEmpty ? fuente.receta(indice) : nil; aviso.isHidden = !hecha && rec == nil; suelta.isHidden = !hecha && rec == nil
        if let r = rec {                                                // vacía y con acento: se puede montar
            let s = r.falta.filter { !($0.contains("ı") && fuente.indice("i").map { !fuente.letras[$0].dibujo.isEmpty } == true) }
            suelta.title = "Montarla"; suelta.isEnabled = s.isEmpty; aviso.stringValue = s.isEmpty ? "Se puede montar con la letra y el acento que ya tienes dibujados." : "Se monta sola si dibujas antes: \(s.joined(separator: " y "))."; cifras(); return
        }
        suelta.title = "Editar suelta"; suelta.isEnabled = true
        aviso.stringValue = hecha ? "Está hecha con \(l.piezas.map { p in "«\(fuente.letras.first { $0.nombre == p.0 }.map(Tabla.rotulo) ?? p.0)»" }.joined(separator: " y ")). Cambia sola cuando cambias esas letras. " + (lienzo.acento != nil ? "El acento, en azul, se mueve con el ratón o con las flechas. " : "") + "Para retocarla aparte, sepárala." : ""
        cifras()
    }
    private func vecinas() {
        var t: [Int] = []
        if !palabra.stringValue.isEmpty { t = fuente.componer(palabra.stringValue) } else {
            let u = fuente.letras[fuente.raiz(indice)].codigos.first.flatMap { Unicode.Scalar($0) }, p = u?.properties
            // una letra recta y una redonda a los lados; si faltan H y O, otras que ya estén dibujadas
            func una(_ l: String) -> Int? { let v = l.unicodeScalars.compactMap { fuente.indice($0) }.filter { !fuente.letras[$0].dibujo.isEmpty }; return v.first { $0 != indice } ?? v.first }
            let (r, o) = (p?.isUppercase ?? false) ? (una("HINEMFLDBPRTUKAVXYZWJ"), una("OQCGDSBPRU")) : (u.map { CharacterSet.decimalDigits.contains($0) } ?? false) ? (una("1475023689"), una("0869352")) : (una("nmhiulrtkdbpqvxzwfjy"), una("oecdbpqagsu"))
            t = [r, r, indice, r, o, indice, o, r].compactMap { $0 }
        }
        tira.letras = t
    }
    @objc private func cambiarPalabra() { vecinas() }
    func controlTextDidChange(_ n: Notification) { if n.object as? NSTextField === palabra { vecinas(); if !Prueba.activa { UserDefaults.standard.set(palabra.stringValue, forKey: "texto-" + fuente.ps) } } }

    // MARK: cambios y deshacer
    private func cambiar(_ antes: Dibujo, _ d: Dibujo, _ n: String) {
        if n == "Cambiar el tamaño", let (r, t) = pegado, r.upperBound <= d.c.count, t.width > 0, t.height > 0 {     // si agranda lo recién pegado, lo siguiente entrará igual
            var x = Dibujo(); x.c = Array(d.c[r]); let b = x.caja, kx = b.width / t.width, ky = b.height / t.height
            if abs(kx / ky - 1) < 0.02, fuente.signo(indice) == nil { fuente.escala = ky }
        }
        let i = indice, v = fuente.poner(i, d); anotar(i, antes, v, n); hecho()
    }
    private func anotar(_ i: Int, _ d: Dibujo, _ l: [Int: Letra], _ n: String) {
        let u = madre.deshacer; u.beginUndoGrouping(); u.registerUndo(withTarget: self) { $0.volver(i, d, l, n) }; u.setActionName(n); u.endUndoGrouping()
    }
    private func volver(_ i: Int, _ d: Dibujo, _ l: [Int: Letra], _ n: String) {
        if i != indice { ir(i) }
        let ahora = lienzo.dibujo, a = fuente.reponer(l); anotar(i, ahora, a, n); cargar(nueva: false, d); hecho()
        if !Prueba.activa, window?.isVisible == false { showWindow(nil) }
    }
    private func hecho() { tira.enMano = nil; textos(); vecinas(); madre.haCambiado() }
    @objc func editarSuelta(_ s: Any?) {
        let i = indice, d = lienzo.dibujo
        if fuente.letras[i].piezas.isEmpty { let m = fuente.montar(solo: i); if !m.hechas.isEmpty { anotar(i, d, m.antes, "Montar la letra"); cargar(nueva: true); hecho(); window?.makeFirstResponder(lienzo) }; return }
        anotar(i, d, fuente.separar(i), "Separar la letra"); cargar(nueva: false); hecho()
    }

    private func moverAcento(_ v: CGPoint) {
        let i = indice, d = lienzo.dibujo; anotar(i, d, fuente.moverPieza(i, 1, v), "Mover el acento"); cargar(nueva: false); hecho()
    }
    func recargar() { cargar(nueva: false) }
    @objc func datosDeLaFuente(_ s: Any?) { madre.datosDeLaFuente(s) }
    @objc func nuevaVersion(_ s: Any?) { madre.nuevaVersion(s) }
    @objc func nuevaLigadura(_ s: Any?) { madre.nuevaLigadura(s) }
    @objc func quitarAñadida(_ s: Any?) { madre.quitarAñadida(s) }
    @objc func cambiarTurnos(_ s: Any?) { madre.cambiarTurnos(s) }
    @objc func otroPeso(_ s: Any?) { madre.otroPeso(s) }
    @objc func buscarLetra(_ s: Any?) { madre.buscarLetra(s) }
    @objc func montarAcentos(_ s: Any?) { madre.montarAcentos(s) }

    // MARK: números
    static func t(_ v: CGFloat) -> String { let r = (v * 10).rounded() / 10; return r == r.rounded() ? "\(Int(r))" : String(format: "%.1f", Double(r)).replacingOccurrences(of: ".", with: ",") }
    private func cifras() {
        let d = lienzo.dibujo, b = d.caja, vacia = b.isNull, q = lienzo.caja, fija = lienzo.bloqueada
        func poner(_ k: String, _ v: CGFloat?, _ si: Bool = true) { guard let f = casillas[k] else { return }; if f.currentEditor() == nil { f.stringValue = v.map(VentanaLetra.t) ?? "" }; f.isEnabled = si && v != nil }
        poner("izq", vacia ? nil : b.minX, !fija); poner("der", vacia ? nil : d.ancho - b.maxX); poner("ancho", d.ancho)
        poner("x", q?.minX); poner("y", q?.minY); poner("w", q?.width, (q?.width ?? 0) > 0); poner("h", q?.height, (q?.height ?? 0) > 0); poner("giro", q == nil ? nil : 0)
        if let f = casillas["escala"], f.currentEditor() == nil { f.stringValue = fuente.escala.map { VentanaLetra.t($0 * 100) } ?? "" ; f.placeholderString = "auto" }
        if let f = casillas["signos"], f.currentEditor() == nil { f.stringValue = fuente.signos > 0 ? VentanaLetra.t(fuente.signos * 100) : ""; f.placeholderString = "igual" }
        medir()
    }
    @objc func escrita(_ f: NSTextField) {
        let id = f.identifier?.rawValue ?? "", s = f.stringValue.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        if id == "escala" { if s.isEmpty { fuente.escala = nil } else if let v = Double(s), v > 0 { fuente.escala = CGFloat(v / 100) }; cifras(); return }
        if id == "signos" { if s.isEmpty { fuente.signos = 0 } else if let v = Double(s), v >= 20, v <= 200 { fuente.signos = CGFloat(v / 100) }; cifras(); return }
        guard let n = Double(s), n.isFinite, abs(n) < 100_000 else { cifras(); return }
        let v = CGFloat(n), d = lienzo.dibujo, b = d.caja
        func igual(_ a: CGFloat) -> Bool { VentanaLetra.t(a) == VentanaLetra.t(v) }                   // salir de la casilla sin tocarla no cambia nada
        defer { cifras() }
        switch id {
        case "ancho": if !igual(d.ancho), v >= 0 { lienzo.hacer("Cambiar el espacio") { $0.ancho = v } }
        case "der": if !b.isNull, !igual(d.ancho - b.maxX) { lienzo.hacer("Cambiar el espacio") { $0.ancho = max(0, b.maxX + v) } }
        case "izq": if !b.isNull, !igual(b.minX) { lienzo.hacer("Cambiar el espacio") { $0.mover(CGAffineTransform(translationX: v - b.minX, y: 0)); $0.ancho = max(0, $0.ancho + v - b.minX) } }
        default:
            guard let q = lienzo.caja else { return }
            func en(_ t: CGAffineTransform) -> CGAffineTransform { CGAffineTransform(translationX: -q.minX, y: -q.minY).concatenating(t).concatenating(CGAffineTransform(translationX: q.minX, y: q.minY)) }
            switch id {
            case "x": if !igual(q.minX) { lienzo.transformarElegido("Mover", CGAffineTransform(translationX: v - q.minX, y: 0)) }
            case "y": if !igual(q.minY) { lienzo.transformarElegido("Mover", CGAffineTransform(translationX: 0, y: v - q.minY)) }
            case "w": if v > 0, !igual(q.width) { let k = v / q.width; lienzo.transformarElegido("Cambiar el tamaño", en(CGAffineTransform(scaleX: k, y: prop.state == .on ? k : 1))) }
            case "h": if v > 0, !igual(q.height) { let k = v / q.height; lienzo.transformarElegido("Cambiar el tamaño", en(CGAffineTransform(scaleX: prop.state == .on ? k : 1, y: k))) }
            case "giro": if v != 0 { lienzo.transformarElegido("Girar", CGAffineTransform(translationX: -q.midX, y: -q.midY).concatenating(CGAffineTransform(rotationAngle: v * .pi / 180)).concatenating(CGAffineTransform(translationX: q.midX, y: q.midY))) }
            default: break
            }
        }
    }

    // MARK: pegar y traer
    func pegar(desde pb: NSPasteboard) {
        guard fuente.letras[indice].piezas.isEmpty else { decir("«\(Tabla.rotulo(fuente.letras[indice]))» está hecha con otras letras", "Pulsa antes «Editar suelta»."); return }
        let (h, svg) = Traer.portapapeles(pb)
        if let s = svg {
            let u = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("tipografia-\(UUID().uuidString).svg")
            do { try s.write(to: u, atomically: true, encoding: .utf8); leerSVG(u) } catch { decir("No se puede leer lo copiado", error.localizedDescription) }
        } else if let h = h { colocar(h, "Pegar") } else { decir("No hay ningún dibujo copiado", "En Illustrator, elige la letra con la flecha negra y pulsa ⌘C. Después vuelve aquí y pulsa ⌘V.") }
    }
    private func leerSVG(_ u: URL, _ n: String = "Pegar") {
        let i = indice; var d: Dibujo?, mal: String?
        Motor(["svg", u.path], mensaje: { if let x = $0["d"] as? [[NSNumber]] { d = Dibujo(Traer.ruta(de: x), ancho: 0) } else { mal = $0["motivo"] as? String } }, fin: { [self] _, _ in
            guard i == indice else { return }
            if var d = d { d.cerrar(); colocar(Traer.Hallazgo(dibujo: d, aviso: d.c.isEmpty ? "No lleva trazados." : nil), n) } else { decir("No se puede leer ese dibujo", mal ?? "El motor no ha contestado.") }
        })
    }
    @objc func traerFichero(_ s: Any?) {
        guard let w = window else { return }
        let p = NSOpenPanel(); p.allowedFileTypes = ["svg", "pdf", "ai", "eps"]; p.prompt = "Traer"; p.message = "Elige un dibujo: SVG, PDF o Illustrator. Se coge la primera página."
        p.beginSheetModal(for: w) { [self] r in if r == .OK, let u = p.url { traer(u) } }
    }
    func traer(_ u: URL) {
        guard fuente.letras[indice].piezas.isEmpty else { decir("Esta letra está hecha con otras", "Pulsa antes «Editar suelta»."); return }
        do { if let h = try Traer.fichero(u) { colocar(h, "Traer dibujo") } else { leerSVG(u, "Traer dibujo") } } catch { decir("No se puede abrir ese dibujo", error.localizedDescription) }
    }

    /// Coloca lo que llega: a su tamaño, apoyado en la línea base y con el sentido de giro bueno.
    func colocar(_ h: Traer.Hallazgo, _ n: String) {
        guard !h.dibujo.c.isEmpty else { decir("Ahí no hay ningún trazado", h.aviso ?? "Elige el dibujo de la letra y cópialo otra vez."); return }
        if h.nuestro { lienzo.añadir(h.dibujo, n); return }
        var d = h.dibujo; let b = d.caja; guard b.height > 0 || b.width > 0 else { decir("Ahí no hay ningún trazado", "Lo copiado no tiene superficie."); return }
        let c = fuente.letras[fuente.raiz(indice)].codigos.first.flatMap { Unicode.Scalar($0) }.map(Character.init) ?? "?", x = fuente.equis, m = fuente.mayuscula, cuelga = "gpqyjçþ".contains(c)
        let alta: CGFloat? = cuelga ? x - fuente.bajo * 0.95 : "acemnorsuvwxzæœøı".contains(c) ? x : c.isLetter || c.isNumber ? m : nil
        let signo = Dibujo.esSigno(c), t = signo ? fuente.trazoSigno : nil, menudo = Dibujo.menudos.contains(c)
        func solo(_ d: Dibujo) -> CGFloat { var x = d; x.orientar(); return max(x.grosor, 0.001) }
        let e = fuente.escala ?? (menudo ? (t ?? fuente.em * 0.08) / solo(d) : (alta ?? m) / max(b.height, b.width * 0.2, 0.001)); if fuente.escala == nil, alta != nil { fuente.escala = e }
        d.mover(CGAffineTransform(translationX: -b.minX, y: -b.minY).concatenating(CGAffineTransform(scaleX: e, y: e)))
        let w = b.width * e, alto = b.height * e, vacia = lienzo.dibujo.c.isEmpty, lado = (fuente.em * 0.05).rounded()
        let y = cuelga ? x - alto : "'\"*^ªº°´`¨ˆ˜˚ˇ¯‘’“”".contains(c) ? m - alto : c == "¸" ? -alto : "-–—=+~<>•·«»‹›×÷−".contains(c) ? (x - alto) / 2 : 0
        d.mover(CGAffineTransform(translationX: vacia ? lado : (lienzo.dibujo.ancho - w) / 2, y: y)); if fuente.em >= 1000 { d.redondear() }; d.sinRepetir(); d.orientar(); let tal = d
        if signo, let t = t, d.grosor > t * 1.03 { d.afinar(c, a: t, em: fuente.em); if vacia { d.mover(CGAffineTransform(translationX: lado - d.caja.minX, y: 0)) }; if fuente.em >= 1000 { d.redondear() } }      // los signos, más finos que las letras
        let fino = d.c != tal.c
        let k = lienzo.dibujo.c.count; lienzo.hacer(n) { if vacia { $0.ancho = ((fino ? tal.caja.width : w) + lado * 2).rounded() }; $0.c += tal.c }
        if fino { lienzo.hacer("Afinar el signo") { $0.c.replaceSubrange(k..., with: d.c); if vacia { $0.ancho = (d.caja.width + lado * 2).rounded() } } }      // en dos pasos: deshacer una vez lo deja como venía
        lienzo.util = .mover; utiles.selectedSegment = 0; lienzo.seleccionar(contornos: k..<lienzo.dibujo.c.count); lienzo.ajustar(); pegado = (k..<lienzo.dibujo.c.count, b.size)
        if let a = h.aviso { decir("Pegado, con un aviso", a) }
    }
    private func decir(_ t: String, _ m: String) {
        if Prueba.activa { print("mensaje:", t, "·", m); return }
        let a = NSAlert(); a.messageText = t; a.informativeText = m; if let w = window { a.beginSheetModal(for: w) } else { a.runModal() }
    }

    // MARK: grosor de los signos
    private func medir() {
        let d = lienzo.dibujo, c = fuente.signo(indice), si = c != nil && !d.c.isEmpty && !lienzo.bloqueada, t = si ? fuente.trazos : nil; medida.isHidden = t == nil; ajustar.isHidden = t == nil || fuente.signos <= 0
        guard let t = t else { return }; var x = d; x.orientar(); let g = x.grosor
        medida.stringValue = "Este signo mide \(VentanaLetra.t(g)) de grueso: el \(Int((g / t.v * 100).rounded())) % de las letras, que miden \(VentanaLetra.t(t.v))."
        ajustar.isEnabled = fuente.trazoSigno.map { abs($0 - g) > max(1, g * 0.02) } ?? false; ajustar.title = "Ajustar al \(Int((fuente.signos * 100).rounded())) %"
    }
    @objc func ajustarSigno(_ s: Any?) {
        guard let c = fuente.signo(indice), !lienzo.bloqueada, !lienzo.dibujo.c.isEmpty, let t = fuente.trazoSigno else { Aviso.sonar(); return }
        lienzo.hacer("Ajustar el grosor del signo") { d in let b = d.caja, der = d.ancho - b.maxX; d.orientar(); d.afinar(c, a: t, em: self.fuente.em); d.mover(CGAffineTransform(translationX: b.minX - d.caja.minX, y: 0)); if self.fuente.em >= 1000 { d.redondear() }; d.ancho = (d.caja.maxX + der).rounded() }
    }

    // MARK: botones y menús
    @objc private func cambiarUtil() { lienzo.util = Util(rawValue: utiles.selectedSegment) ?? .puntos; window?.makeFirstResponder(lienzo) }
    @objc func verNegro(_ s: Any?) { if !(s is NSButton) { negro.state = negro.state == .on ? .off : .on }; lienzo.negro = negro.state == .on; window?.makeFirstResponder(lienzo) }
    @objc func letraAnterior(_ s: Any?) { ir(indice - 1) }
    @objc func letraSiguiente(_ s: Any?) { ir(indice + 1) }
    @objc func encajar(_ s: Any?) { lienzo.ajustar() }
    @objc func letrasMayores(_ s: Any?) { lienzo.acercar(1.25) }
    @objc func letrasMenores(_ s: Any?) { lienzo.acercar(0.8) }
    @objc func voltearH(_ s: Any?) { if let q = lienzo.caja { lienzo.transformarElegido("Voltear", CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: q.minX + q.maxX, ty: 0)) } }
    @objc func voltearV(_ s: Any?) { if let q = lienzo.caja { lienzo.transformarElegido("Voltear", CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: q.minY + q.maxY)) } }
    @objc func puntoCurva(_ s: Any?) { lienzo.ponerSuave(true) }
    @objc func puntoEsquina(_ s: Any?) { lienzo.ponerSuave(false) }
    @objc func sinManejadores(_ s: Any?) { lienzo.quitarManejadores() }
    @objc func corregirSentido(_ s: Any?) { lienzo.corregirSentido() }
    @objc func lineasDeAltura(_ s: Any?) { madre.lineasDeAltura(s) }
    @objc func abrirKern(_ s: Any?) { madre.abrirKern(s) }
    @objc func guardarProyecto(_ s: Any?) { madre.guardarProyecto(s) }
    @objc func guardarComo(_ s: Any?) { madre.guardarComo(s) }
}
extension VentanaLetra: NSMenuItemValidation {
    func validateMenuItem(_ m: NSMenuItem) -> Bool {
        switch m.action {
        case #selector(voltearH(_:)), #selector(voltearV(_:)), #selector(puntoCurva(_:)), #selector(puntoEsquina(_:)), #selector(sinManejadores(_:)): return !lienzo.sel.isEmpty && !lienzo.bloqueada
        case #selector(corregirSentido(_:)), #selector(traerFichero(_:)): return !lienzo.bloqueada
        case #selector(editarSuelta(_:)): return lienzo.bloqueada
        case #selector(verNegro(_:)): m.state = negro.state; return true
        default: return true
        }
    }
}
