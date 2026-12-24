import AppKit

/// Un texto con el espacio de cada pareja. Un clic entre dos letras las elige; arrastrando se juntan o se separan.
final class LineaKern: NSView {
    let fuente: Fuente
    var letras: [Int] = [] { didSet { sel = nil; enMano = nil; needsDisplay = true } }
    var sel: Int? { didSet { needsDisplay = true } }            // la pareja es la letra `sel` y la siguiente
    var alElegir: () -> Void = {}, alPoner: (Par, CGFloat, String) -> Void = { _, _, _ in }, alMover: () -> Void = {}
    private(set) var enMano: (Par, CGFloat)?
    private var agarre: (CGFloat, CGFloat)?
    init(_ f: Fuente) { fuente = f; super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }
    override var acceptsFirstResponder: Bool { true }
    override func becomeFirstResponder() -> Bool { needsDisplay = true; return true }
    override func resignFirstResponder() -> Bool { needsDisplay = true; return true }

    func par(_ k: Int) -> Par { Par(a: letras[k], b: letras[k + 1]) }
    var elegido: Par? { sel.map(par) }
    func valor(_ p: Par) -> CGFloat { if let m = enMano, m.0 == p { return m.1 }; return fuente.kern[p] ?? 0 }
    /// La escala y el arranque salen del texto sin kerning: así nada salta mientras se arrastra.
    private var medida: (x: CGFloat, y: CGFloat, e: CGFloat) {
        let total = letras.reduce(0) { $0 + fuente.letras[$1].ancho }, arr = max(fuente.alto, fuente.mayuscula)
        let e = max(0.001, min((bounds.height - 70) / max(arr - fuente.bajo, 1), (bounds.width - 60) / max(total, 1)))
        return (bounds.midX - total * e / 2, bounds.midY + 10 - (arr + fuente.bajo) / 2 * e, e)
    }
    /// Dónde empieza cada letra, en la pantalla.
    func sitios() -> [CGFloat] {
        let m = medida; var x = m.x, r: [CGFloat] = []
        for (k, i) in letras.enumerated() { r.append(x); x += (fuente.letras[i].ancho + (k + 1 < letras.count ? valor(par(k)) : 0)) * m.e }
        return r
    }
    var escala: CGFloat { medida.e }

    override func draw(_ r: NSRect) {
        NSBezierPath(rect: bounds).addClip(); NSColor.textBackgroundColor.setFill(); bounds.fill()
        guard let c = NSGraphicsContext.current?.cgContext, !letras.isEmpty else { return }
        let m = medida, s = sitios(), activa = window?.firstResponder === self
        if let k = sel {
            c.setFillColor(NSColor.systemBlue.withAlphaComponent(activa ? 0.14 : 0.07).cgColor)
            c.fill(CGRect(x: s[k], y: 0, width: s[k + 1] + fuente.letras[letras[k + 1]].ancho * m.e - s[k], height: bounds.height))
        }
        c.setStrokeColor(NSColor.gridColor.cgColor); c.move(to: CGPoint(x: 0, y: m.y)); c.addLine(to: CGPoint(x: bounds.width, y: m.y)); c.strokePath()
        for (k, i) in letras.enumerated() {
            c.saveGState(); c.translateBy(x: s[k], y: m.y); c.scaleBy(x: m.e, y: m.e); c.addPath(fuente.letras[i].dibujo)
            c.setFillColor(NSColor.textColor.cgColor); c.fillPath(); c.restoreGState()
        }
        for k in 0..<max(0, letras.count - 1) {                      // el número de cada pareja, debajo
            let v = valor(par(k)), yo = k == sel; if v == 0 && !yo { continue }
            let t = NSAttributedString(string: (v > 0 ? "+" : "") + VentanaLetra.t(v), attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: yo ? 13 : 10, weight: yo ? .bold : .regular), .foregroundColor: yo ? NSColor.systemBlue : NSColor.secondaryLabelColor])
            t.draw(at: NSPoint(x: s[k + 1] - t.size().width / 2, y: yo ? 5 : 22))
        }
    }

    func elegir(_ k: Int) { guard k >= 0, k + 1 < letras.count else { return }; sel = k; alElegir() }
    override func mouseDown(with e: NSEvent) {
        window?.makeFirstResponder(self); let x = convert(e.locationInWindow, from: nil).x, s = sitios()
        guard let k = (0..<max(0, letras.count - 1)).min(by: { abs(s[$0 + 1] - x) < abs(s[$1 + 1] - x) }) else { return }
        elegir(k); agarre = (x, valor(par(k)))
    }
    override func mouseDragged(with e: NSEvent) {
        guard let (x0, v0) = agarre, let p = elegido else { return }
        let d = (convert(e.locationInWindow, from: nil).x - x0) / medida.e; if enMano == nil, abs(d * medida.e) < 2 { return }
        enMano = (p, tope(v0 + (d / fuente.paso).rounded() * fuente.paso)); needsDisplay = true; alMover()
    }
    override func mouseUp(with e: NSEvent) { agarre = nil; if let m = enMano { enMano = nil; alPoner(m.0, m.1, "Cambiar el kerning") }; needsDisplay = true }
    private func tope(_ v: CGFloat) -> CGFloat { max(-fuente.em, min(fuente.em, v)) }

    private func sumar(_ v: CGFloat) { if let p = elegido { alPoner(p, tope(valor(p) + v * fuente.paso), "Cambiar el kerning") } else { elegir(0) } }
    override func keyDown(with e: NSEvent) { interpretKeyEvents([e]) }
    override func moveLeft(_ s: Any?) { sumar(-1) }
    override func moveRight(_ s: Any?) { sumar(1) }
    override func moveLeftAndModifySelection(_ s: Any?) { sumar(-10) }
    override func moveRightAndModifySelection(_ s: Any?) { sumar(10) }
    override func moveUp(_ s: Any?) { elegir((sel ?? 1) - 1) }
    override func moveDown(_ s: Any?) { elegir((sel ?? -1) + 1) }
    override func insertTab(_ s: Any?) { window?.selectNextKeyView(s) }
    override func insertBacktab(_ s: Any?) { window?.selectPreviousKeyView(s) }
    override func deleteBackward(_ s: Any?) { if let p = elegido { alPoner(p, 0, "Quitar el kerning") } }
    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .image }
    override func accessibilityLabel() -> String? { "Texto con el espacio de cada pareja de letras" }
    override func accessibilityValue() -> Any? { elegido.map { "\(fuente.rotulo($0)), \(VentanaLetra.t(valor($0)))" } ?? "" }
}

final class VentanaKern: NSWindowController, NSWindowDelegate, NSSearchFieldDelegate, NSTableViewDataSource, NSTableViewDelegate {
    unowned let madre: VentanaFuente
    var fuente: Fuente { madre.fuente }
    let linea: LineaKern, texto = NSTextField(), numero = NSTextField(), acentos = NSButton(checkboxWithTitle: "También en las letras con acento", target: nil, action: nil)
    let buscar = NSSearchField(), lista = NSTableView()
    private(set) var pares: [Par] = []
    private let nombre = NSTextField(labelWithString: ""), falta = NSTextField(labelWithString: ""), cuenta = NSTextField(labelWithString: ""), quitar = NSButton(title: "Quitar", target: nil, action: nil)
    private let ejemplos = NSPopUpButton(frame: .zero, pullsDown: true)
    private var callada = false
    static let muestras = [("Mayúsculas", "AVATAR LTYPA"), ("Mayúscula y minúscula", "To Ta Te Yo Va Wa"), ("Más mayúscula y minúscula", "Tr Tu Ty Yu Av Ay Fa Pa"), ("Minúsculas", "av ay ov ry ke ra wo"), ("Puntos y comas", "T. V, Y. P, r. y, f."), ("Comillas", "L’A d’a “A” ‘V’"), ("Cifras", "1171 74 47 10 2017")]

    init(_ m: VentanaFuente) {
        madre = m; linea = LineaKern(m.fuente)
        let v = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1080, height: 560), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
        super.init(window: v); v.isReleasedWhenClosed = false; v.minSize = NSSize(width: 760, height: 420); v.delegate = self; v.title = "Kerning — \(m.fuente.nombre)"
        montar(v.contentView!); v.initialFirstResponder = linea; v.center()
        linea.alElegir = { [weak self] in self?.elegida() }; linea.alMover = { [weak self] in self?.cifras() }; linea.alPoner = { [weak self] in self?.poner($0, $1, $2) }
        texto.stringValue = VentanaKern.muestras[0].1; escribir(); refrescar()
    }
    required init?(coder: NSCoder) { fatalError() }
    func windowWillReturnUndoManager(_ w: NSWindow) -> UndoManager? { madre.deshacer }

    private func montar(_ c: NSView) {
        texto.placeholderString = "Escribe aquí las letras que quieras ajustar"; texto.delegate = self; texto.font = .systemFont(ofSize: 14); (texto.cell as? NSTextFieldCell)?.allowsUndo = false; texto.setAccessibilityLabel("Texto de prueba")
        ejemplos.addItem(withTitle: "Ejemplos"); ejemplos.addItems(withTitles: VentanaKern.muestras.map(\.0)); ejemplos.target = self; ejemplos.action = #selector(ejemplo)
        falta.font = .systemFont(ofSize: 11); falta.textColor = .secondaryLabelColor; falta.lineBreakMode = .byTruncatingTail; falta.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        nombre.font = .boldSystemFont(ofSize: 17); nombre.lineBreakMode = .byTruncatingTail
        numero.alignment = .right; numero.font = .monospacedDigitSystemFont(ofSize: 13, weight: .regular); numero.target = self; numero.action = #selector(escrito); numero.cell?.sendsActionOnEndEditing = true; (numero.cell as? NSTextFieldCell)?.allowsUndo = false
        numero.toolTip = "Negativo junta las letras; positivo las separa"; numero.setAccessibilityLabel("Kerning de la pareja")
        quitar.bezelStyle = .rounded; quitar.target = self; quitar.action = #selector(quitarElegida(_:))
        acentos.state = .on; acentos.font = .systemFont(ofSize: 11); acentos.toolTip = "Si cambias «AV», cambia igual «ÁV», «ÀV»… salvo las que ya tuvieran un valor distinto"
        let ayuda = NSTextField(wrappingLabelWithString: "Arrastra entre dos letras, o usa las flechas ← →. Con Mayúsculas, de diez en diez. ↑ ↓ cambian de pareja."); ayuda.font = .systemFont(ofSize: 11); ayuda.textColor = .secondaryLabelColor
        cuenta.font = .systemFont(ofSize: 11); cuenta.textColor = .secondaryLabelColor
        buscar.placeholderString = "Buscar: A, AV…"; buscar.delegate = self
        for (id, t, w) in [("par", "Pareja", CGFloat(130)), ("valor", "Kerning", 70)] { let k = NSTableColumn(identifier: .init(id)); k.title = t; k.width = w; k.isEditable = false; lista.addTableColumn(k) }
        lista.dataSource = self; lista.delegate = self; lista.usesAlternatingRowBackgroundColors = true; lista.setAccessibilityLabel("Parejas con kerning")
        let sl = NSScrollView(); sl.documentView = lista; sl.hasVerticalScroller = true; sl.borderType = .bezelBorder
        let l1 = NSBox(), l3 = NSBox(); l1.boxType = .separator; l3.boxType = .separator
        let todo: [NSView] = [linea, l1, texto, ejemplos, falta, l3, nombre, numero, quitar, acentos, ayuda, cuenta, buscar, sl]
        for v in todo { v.translatesAutoresizingMaskIntoConstraints = false; c.addSubview(v) }
        NSLayoutConstraint.activate([
            linea.topAnchor.constraint(equalTo: c.topAnchor), linea.leadingAnchor.constraint(equalTo: c.leadingAnchor), linea.trailingAnchor.constraint(equalTo: l3.leadingAnchor), linea.bottomAnchor.constraint(equalTo: l1.topAnchor),
            l1.leadingAnchor.constraint(equalTo: c.leadingAnchor), l1.trailingAnchor.constraint(equalTo: l3.leadingAnchor), l1.bottomAnchor.constraint(equalTo: texto.topAnchor, constant: -10),
            texto.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 12), texto.trailingAnchor.constraint(equalTo: ejemplos.leadingAnchor, constant: -8), texto.bottomAnchor.constraint(equalTo: falta.topAnchor, constant: -4),
            ejemplos.trailingAnchor.constraint(equalTo: l3.leadingAnchor, constant: -12), ejemplos.centerYAnchor.constraint(equalTo: texto.centerYAnchor), ejemplos.widthAnchor.constraint(equalToConstant: 110),
            falta.leadingAnchor.constraint(equalTo: texto.leadingAnchor), falta.trailingAnchor.constraint(equalTo: ejemplos.trailingAnchor), falta.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -8), falta.heightAnchor.constraint(equalToConstant: 15),
            l3.topAnchor.constraint(equalTo: c.topAnchor), l3.bottomAnchor.constraint(equalTo: c.bottomAnchor), l3.widthAnchor.constraint(equalToConstant: 1), l3.trailingAnchor.constraint(equalTo: nombre.leadingAnchor, constant: -14),
            nombre.topAnchor.constraint(equalTo: c.topAnchor, constant: 14), nombre.widthAnchor.constraint(equalToConstant: 240), nombre.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -14),
            numero.topAnchor.constraint(equalTo: nombre.bottomAnchor, constant: 10), numero.leadingAnchor.constraint(equalTo: nombre.leadingAnchor), numero.widthAnchor.constraint(equalToConstant: 80),
            quitar.leadingAnchor.constraint(equalTo: numero.trailingAnchor, constant: 8), quitar.centerYAnchor.constraint(equalTo: numero.centerYAnchor),
            acentos.topAnchor.constraint(equalTo: numero.bottomAnchor, constant: 10), acentos.leadingAnchor.constraint(equalTo: nombre.leadingAnchor),
            ayuda.topAnchor.constraint(equalTo: acentos.bottomAnchor, constant: 8), ayuda.leadingAnchor.constraint(equalTo: nombre.leadingAnchor), ayuda.widthAnchor.constraint(equalToConstant: 240),
            buscar.topAnchor.constraint(equalTo: ayuda.bottomAnchor, constant: 16), buscar.leadingAnchor.constraint(equalTo: nombre.leadingAnchor), buscar.trailingAnchor.constraint(equalTo: nombre.trailingAnchor),
            sl.topAnchor.constraint(equalTo: buscar.bottomAnchor, constant: 8), sl.leadingAnchor.constraint(equalTo: nombre.leadingAnchor), sl.trailingAnchor.constraint(equalTo: nombre.trailingAnchor), sl.bottomAnchor.constraint(equalTo: cuenta.topAnchor, constant: -6),
            cuenta.leadingAnchor.constraint(equalTo: nombre.leadingAnchor), cuenta.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -8)])
    }

    // MARK: el texto
    func controlTextDidChange(_ n: Notification) { if n.object as? NSTextField === texto { escribir() } else if n.object as? NSSearchField === buscar { rehacerLista() } }
    func escribir() {
        var l: [Int] = [], no: [String] = []
        for u in texto.stringValue.precomposedStringWithCanonicalMapping.unicodeScalars { if fuente.indice(u) == nil, !no.contains(String(u)) { no.append(String(u)) } }; l = fuente.componer(texto.stringValue)
        linea.letras = l; let vacias = l.filter { fuente.letras[$0].dibujo.isEmpty && !fuente.letras[$0].codigos.contains(32) }
        falta.stringValue = !no.isEmpty ? "No están en la fuente: " + no.joined(separator: " ") : !vacias.isEmpty ? "Sin dibujar todavía: " + Set(vacias).sorted().map { Tabla.rotulo(fuente.letras[$0]) }.joined(separator: " ") : ""
        if l.count > 1 { linea.elegir(0) } else { elegida() }
    }
    @objc private func ejemplo() { let k = ejemplos.indexOfSelectedItem - 1; if VentanaKern.muestras.indices.contains(k) { texto.stringValue = VentanaKern.muestras[k].1; escribir(); window?.makeFirstResponder(linea) } }
    /// Enseña una pareja. Si no está en el texto, la pone entre letras rectas.
    func mostrar(_ p: Par) {
        if let k = (0..<max(0, linea.letras.count - 1)).first(where: { linea.par($0) == p }) { linea.elegir(k); return }
        func recta(_ i: Int) -> [Int] {
            let may = fuente.letras[i].codigos.first.flatMap { Unicode.Scalar($0) }?.properties.isLowercase != true
            return fuente.indice(may ? "H" : "n").flatMap { fuente.letras[$0].dibujo.isEmpty ? nil : [$0, $0] } ?? []
        }
        let a = recta(p.a), l = a + [p.a, p.b] + recta(p.b), t = l.compactMap { fuente.letras[$0].codigos.first.flatMap { Unicode.Scalar($0) } }
        texto.stringValue = t.count == l.count ? String(String.UnicodeScalarView(t)) : ""; falta.stringValue = ""; linea.letras = l; linea.elegir(a.count)
    }

    // MARK: la pareja elegida
    private func elegida() {
        cifras(); guard let p = linea.elegido, let k = pares.firstIndex(of: p) else { callada = true; lista.deselectAll(nil); callada = false; return }
        callada = true; lista.selectRowIndexes([k], byExtendingSelection: false); lista.scrollRowToVisible(k); callada = false
    }
    private func cifras() {
        let p = linea.elegido; nombre.stringValue = p.map(fuente.rotulo) ?? "Elige una pareja"; numero.isEnabled = p != nil; quitar.isEnabled = p.map { linea.valor($0) != 0 } ?? false
        if numero.currentEditor() == nil || linea.enMano != nil { numero.stringValue = p.map { VentanaLetra.t(linea.valor($0)) } ?? "" }
    }
    @objc func escrito() {
        guard let p = linea.elegido else { return }; let s = numero.stringValue.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        if let v = Double(s.isEmpty ? "0" : s), v.isFinite, abs(v) <= Double(fuente.em) { if VentanaLetra.t(CGFloat(v)) != VentanaLetra.t(linea.valor(p)) { poner(p, CGFloat(v), "Cambiar el kerning") } } else { Aviso.sonar() }
        numero.stringValue = VentanaLetra.t(linea.valor(p))
    }
    @objc func quitarElegida(_ s: Any?) { if let p = linea.elegido { poner(p, 0, "Quitar el kerning") } }

    // MARK: cambiar y deshacer
    func poner(_ p: Par, _ v: CGFloat, _ n: String) {
        let antes = fuente.ponerKern(p, v, acentos: acentos.state == .on); if antes.isEmpty { cifras(); return }
        anotar(p, antes, n); madre.haCambiado()
    }
    private func anotar(_ p: Par, _ l: [Par: CGFloat], _ n: String) {
        let u = madre.deshacer; u.beginUndoGrouping(); u.registerUndo(withTarget: self) { $0.volver(p, l, n) }; u.setActionName(n); u.endUndoGrouping()
    }
    private func volver(_ p: Par, _ l: [Par: CGFloat], _ n: String) {
        anotar(p, fuente.reponerKern(l), n); madre.haCambiado(); mostrar(p)
        if !Prueba.activa, window?.isVisible == false { showWindow(nil) }
    }
    /// Lo llama la ventana de la fuente cuando cambia algo, aquí o en el editor de letras.
    func refrescar() { linea.needsDisplay = true; rehacerLista(); window?.isDocumentEdited = fuente.sucia }

    // MARK: la lista
    private func rehacerLista() {
        let q = buscar.stringValue.unicodeScalars.filter { $0 != " " }.map { fuente.indice($0) }
        func vale(_ p: Par) -> Bool { q.isEmpty || (q.count == 1 ? q[0] == p.a || q[0] == p.b : q[0] == p.a && q[1] == p.b) }
        pares = fuente.kern.keys.filter(vale).sorted { ($0.a, $0.b) < ($1.a, $1.b) }
        let t = fuente.kern.count; cuenta.stringValue = q.isEmpty ? "\(t) \(t == 1 ? "pareja" : "parejas")" : "\(pares.count) de \(t)"
        callada = true; lista.reloadData(); callada = false; elegida()
    }
    func numberOfRows(in t: NSTableView) -> Int { pares.count }
    func tableView(_ t: NSTableView, viewFor c: NSTableColumn?, row: Int) -> NSView? {
        let id = c!.identifier, l = t.makeView(withIdentifier: id, owner: nil) as? NSTextField ?? { let l = NSTextField(labelWithString: ""); l.identifier = id; l.lineBreakMode = .byTruncatingTail; if id.rawValue == "valor" { l.alignment = .right }; return l }()
        guard pares.indices.contains(row) else { return l }
        l.stringValue = id.rawValue == "par" ? fuente.rotulo(pares[row]) : VentanaLetra.t(fuente.kern[pares[row]] ?? 0); return l
    }
    func tableViewSelectionDidChange(_ n: Notification) { if !callada, pares.indices.contains(lista.selectedRow) { mostrar(pares[lista.selectedRow]) } }

    @objc func datosDeLaFuente(_ s: Any?) { madre.datosDeLaFuente(s) }
    @objc func nuevaVersion(_ s: Any?) { madre.nuevaVersion(s) }
    @objc func nuevaLigadura(_ s: Any?) { madre.nuevaLigadura(s) }
    @objc func quitarAñadida(_ s: Any?) { madre.quitarAñadida(s) }
    @objc func cambiarTurnos(_ s: Any?) { madre.cambiarTurnos(s) }
    @objc func otroPeso(_ s: Any?) { madre.otroPeso(s) }
    @objc func buscarLetra(_ s: Any?) { madre.buscarLetra(s) }
    @objc func guardarProyecto(_ s: Any?) { madre.guardarProyecto(s) }
    @objc func guardarComo(_ s: Any?) { madre.guardarComo(s) }
}
