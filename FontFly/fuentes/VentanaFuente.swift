import AppKit

/// Tabla de caracteres. Dibuja solo lo que se ve, así va ligera también con miles de letras.
final class Tabla: NSView {
    let fuente: Fuente
    var alElegir: (Int) -> Void = { _ in }, alAbrir: (Int) -> Void = { _ in }, alPegar: () -> Void = {}
    var celda: CGFloat = 84 { didSet { recolocar(); mostrarElegida() } }
    private(set) var elegida = 0
    private let cab: CGFloat = 18
    private var columnas = 1
    private var ancho: CGFloat = 84
    private(set) var orden: [Int] = []                           // lo que se ve, con las versiones detrás de su letra
    private var puesto: [Int: Int] = [:]

    init(_ f: Fuente) { fuente = f; super.init(frame: NSRect(x: 0, y: 0, width: 600, height: 400)) }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }

    func ordenar() {
        var v: [Int: [Int]] = [:]; for (k, l) in fuente.letras.enumerated() where !l.fuera { if case let .version(b, _)? = l.clase { v[b, default: []].append(k) } }
        orden = []; for (k, l) in fuente.letras.enumerated() where !l.fuera { if case .version? = l.clase { continue }; orden.append(k); if v[k] != nil { orden += fuente.versiones(k) } }
        puesto = [:]; for (p, k) in orden.enumerated() { puesto[k] = p }
    }
    func recolocar() {
        ordenar()
        let w = superview?.bounds.width ?? bounds.width
        columnas = max(1, Int(w / celda)); ancho = w / CGFloat(columnas)
        let filas = (orden.count + columnas - 1) / columnas
        setFrameSize(NSSize(width: w, height: max(CGFloat(filas) * (celda + cab), superview?.bounds.height ?? 0))); needsDisplay = true
    }
    override func resize(withOldSuperviewSize s: NSSize) { recolocar() }

    func caja(_ i: Int) -> NSRect { let p = puesto[i] ?? 0; return NSRect(x: CGFloat(p % columnas) * ancho, y: CGFloat(p / columnas) * (celda + cab), width: ancho, height: celda + cab) }

    static func rotulo(_ l: Letra) -> String {
        if let e = l.etiqueta { return e }
        guard let u = l.codigos.first, let e = Unicode.Scalar(u), !(0xE000...0xF8FF).contains(u), u > 32, u != 0xA0 else { return l.nombre }
        return String(Character(e))
    }

    override func draw(_ sucio: NSRect) {
        NSColor.textBackgroundColor.setFill(); sucio.fill()
        guard let c = NSGraphicsContext.current?.cgContext, !fuente.letras.isEmpty else { return }
        let alto = celda + cab, i0 = max(0, Int(sucio.minY / alto)) * columnas, i1 = min(orden.count, (Int(sucio.maxY / alto) + 1) * columnas)
        let activa = window?.firstResponder === self, par = NSMutableParagraphStyle(); par.alignment = .center; par.lineBreakMode = .byTruncatingTail
        let alt = max(fuente.alto - fuente.bajo, fuente.em * 0.9), esc = celda * 0.78 / alt
        for i in orden[min(i0, i1)..<i1] {
            let l = fuente.letras[i], r = caja(i), sel = i == elegida
            let franja = NSRect(x: r.minX, y: r.minY, width: r.width, height: cab)
            (sel ? (activa ? NSColor.selectedContentBackgroundColor : NSColor.unemphasizedSelectedContentBackgroundColor) : NSColor.windowBackgroundColor).setFill(); franja.fill()
            Tabla.rotulo(l).draw(in: franja.insetBy(dx: 3, dy: 1), withAttributes: [.font: NSFont.systemFont(ofSize: 11), .paragraphStyle: par,
                .foregroundColor: sel && activa ? NSColor.alternateSelectedControlTextColor : NSColor.secondaryLabelColor])
            c.saveGState(); c.clip(to: NSRect(x: r.minX, y: r.minY + cab, width: r.width, height: celda))
            var e = esc, y = r.minY + cab + celda * 0.11 + max(fuente.alto, fuente.em * 0.7) * esc; let z = l.dibujo.isEmpty ? .zero : l.dibujo.boundingBoxOfPath
            let arr = y - z.maxY * e, aba = y - z.minY * e, t0 = r.minY + cab + 2, t1 = r.maxY - 3
            if aba - arr > t1 - t0 { e *= (t1 - t0) / (aba - arr); y = t0 + z.maxY * e } else if arr < t0 { y += t0 - arr } else if aba > t1 { y -= aba - t1 }      // «Á» o «Ç»: entera, aunque se corra un poco
            c.translateBy(x: r.midX - l.ancho * e / 2, y: y); c.scaleBy(x: e, y: -e)
            c.addPath(l.dibujo); c.setFillColor(NSColor.textColor.cgColor); c.fillPath(); c.restoreGState()
            NSColor.gridColor.setStroke()
            let b = NSBezierPath(); b.move(to: NSPoint(x: r.maxX - 0.5, y: r.minY)); b.line(to: NSPoint(x: r.maxX - 0.5, y: r.maxY - 0.5)); b.line(to: NSPoint(x: r.minX, y: r.maxY - 0.5)); b.stroke()
            if sel { NSColor.selectedContentBackgroundColor.setStroke(); let m = NSBezierPath(rect: r.insetBy(dx: 1, dy: 1)); m.lineWidth = 2; m.stroke() }
        }
    }

    func elegir(_ i: Int) {
        guard puesto[i] != nil else { return }
        setNeedsDisplay(caja(elegida)); elegida = i; setNeedsDisplay(caja(i)); mostrarElegida(); alElegir(i)
        NSAccessibility.post(element: self, notification: .valueChanged)
    }
    private func saltar(_ n: Int) { let p = (puesto[elegida] ?? 0) + n; if orden.indices.contains(p) { elegir(orden[p]) } }
    private func mostrarElegida() { scrollToVisible(caja(elegida)) }
    override func becomeFirstResponder() -> Bool { needsDisplay = true; return true }
    override func resignFirstResponder() -> Bool { needsDisplay = true; return true }
    override func mouseDown(with e: NSEvent) {
        window?.makeFirstResponder(self); let p = convert(e.locationInWindow, from: nil)
        let col = Int(p.x / ancho), q = Int(p.y / (celda + cab)) * columnas + col
        if col < columnas, orden.indices.contains(q) { let i = orden[q];  elegir(i); if e.clickCount == 2, elegida == i { alAbrir(i) } }
    }
    override func keyDown(with e: NSEvent) { interpretKeyEvents([e]) }
    override func insertNewline(_ s: Any?) { alAbrir(elegida) }
    @objc func paste(_ s: Any?) { alPegar() }
    @objc func copy(_ s: Any?) { let d = Dibujo(fuente.letras[elegida].dibujo, ancho: 0); if !d.c.isEmpty { Traer.copiar(d, a: .general) } }
    override func moveLeft(_ s: Any?) { saltar(-1) }
    override func moveRight(_ s: Any?) { saltar(1) }
    override func moveUp(_ s: Any?) { saltar(-columnas) }
    override func moveDown(_ s: Any?) { saltar(columnas) }
    override func scrollToBeginningOfDocument(_ s: Any?) { if let i = orden.first { elegir(i) } }
    override func scrollToEndOfDocument(_ s: Any?) { if let i = orden.last { elegir(i) } }
    override func insertText(_ s: Any) {                                   // escribir una letra lleva hasta ella
        guard let u = (s as? String)?.unicodeScalars.first else { return }
        if let i = fuente.letras.firstIndex(where: { $0.codigos.contains(Int(u.value)) }) { elegir(i) } else { Aviso.sonar() }
    }
    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .list }
    override func accessibilityLabel() -> String? { "Tabla de caracteres" }
    override func accessibilityValue() -> Any? { fuente.letras.isEmpty ? "" : fuente.letras[elegida].nombre }
}

/// La letra elegida, en grande, con sus líneas de referencia.
final class Grande: NSView {
    let fuente: Fuente
    var letra: Letra { didSet { needsDisplay = true } }
    init(_ f: Fuente) { fuente = f; letra = f.letras[0]; super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }

    override func draw(_ r: NSRect) {
        NSColor.textBackgroundColor.setFill(); bounds.fill()
        guard let c = NSGraphicsContext.current?.cgContext else { return }
        let b = letra.dibujo.isEmpty ? .zero : letra.dibujo.boundingBoxOfPath
        let arr = max(fuente.alto, b.maxY), aba = min(fuente.bajo, b.minY), izq = min(0, b.minX), der = max(letra.ancho, b.maxX, 1)
        let e = min((bounds.width - 32) / (der - izq), (bounds.height - 32) / max(arr - aba, 1))
        c.translateBy(x: bounds.midX - (izq + der) / 2 * e, y: bounds.midY - (arr + aba) / 2 * e); c.scaleBy(x: e, y: e)
        c.setStrokeColor(NSColor.systemBlue.withAlphaComponent(0.45).cgColor); c.setLineWidth(1 / e)
        for x in [0, letra.ancho] { c.move(to: CGPoint(x: x, y: aba - 40)); c.addLine(to: CGPoint(x: x, y: arr + 40)) }
        c.move(to: CGPoint(x: izq - 60, y: 0)); c.addLine(to: CGPoint(x: der + 60, y: 0)); c.strokePath()
        c.addPath(letra.dibujo); c.setFillColor(NSColor.textColor.cgColor); c.fillPath()
    }
}

final class VentanaFuente: NSWindowController, NSWindowDelegate, NSSearchFieldDelegate {
    let fuente: Fuente
    let tabla: Tabla
    private let grande: Grande
    let deshacer = UndoManager()
    private(set) var editor: VentanaLetra?
    private(set) var kern: VentanaKern?
    var pesos: VentanaPeso?
    let copia: Copia
    private var sinCopia: String?
    private var guardando = false
    private let editar = NSButton(title: "Editar letra", target: nil, action: nil)
    private let kerning = NSButton(title: "Kerning…", target: nil, action: nil), resumen = NSTextField(labelWithString: "")
    let buscar = NSSearchField()
    private var halladas: [Int] = [], cual = 0
    private let datos = NSTextField(wrappingLabelWithString: "")
    private let tam = NSSlider(value: 84, minValue: 52, maxValue: 180, target: nil, action: nil)

    init(_ f: Fuente) {
        fuente = f; copia = Copia(f); tabla = Tabla(f); tabla.ordenar(); grande = Grande(f)
        let v = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1040, height: 680), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
        super.init(window: v)
        v.title = f.nombre; v.minSize = NSSize(width: 640, height: 420); v.isReleasedWhenClosed = false; v.representedURL = f.fichero.isEmpty ? nil : URL(fileURLWithPath: f.fichero)
        montar(v.contentView!); v.initialFirstResponder = tabla; v.delegate = self
        tabla.alAbrir = { [weak self] in self?.editar($0) }; tabla.alPegar = { [weak self] in guard let s = self, s.fuente.editable else { Aviso.sonar(); return }; s.editar(s.tabla.elegida); s.editor?.pegar(desde: .general) }
        tabla.alElegir = { [weak self] in self?.enseñar($0) }
        enseñar(0); copia.alFallar = { [weak self] in self?.sinCopia = $0; self?.resumir() }
        if let i = f.letras.firstIndex(where: { $0.codigos.contains(97) || $0.codigos.contains(65) }) { tabla.elegir(i) }
    }
    required init?(coder: NSCoder) { fatalError() }

    private func montar(_ c: NSView) {
        let s = NSScrollView(); s.documentView = tabla; s.hasVerticalScroller = true; s.drawsBackground = true; s.backgroundColor = .textBackgroundColor
        tabla.autoresizingMask = [.width]
        resumen.textColor = .secondaryLabelColor; resumen.lineBreakMode = .byTruncatingTail
        resumen.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        resumir()
        let t = NSTextField(labelWithString: "Tamaño"); t.textColor = .secondaryLabelColor
        tam.target = self; tam.action = #selector(cambiarTamaño); tam.setAccessibilityLabel("Tamaño de las letras")
        editar.bezelStyle = .rounded; editar.target = self; editar.action = #selector(editarElegida(_:)); editar.isEnabled = fuente.editable; editar.toolTip = fuente.editable ? "También con doble clic en la letra" : "Esta fuente solo se puede ver y convertir"
        kerning.bezelStyle = .rounded; kerning.target = self; kerning.action = #selector(abrirKern(_:)); kerning.isEnabled = fuente.editable; kerning.toolTip = "El espacio entre parejas de letras, como «AV» o «To»"
        buscar.placeholderString = "Buscar: ñ, acento abierto, euro…"; buscar.delegate = self; buscar.setAccessibilityLabel("Buscar una letra o un signo"); buscar.toolTip = "Escribe el signo o su nombre. Intro pasa al siguiente"
        let titulo = NSTextField(labelWithString: "Avisos"); titulo.font = .boldSystemFont(ofSize: 12)
        let avisos = NSTextField(wrappingLabelWithString: fuente.avisos.map { "• " + $0 }.joined(separator: "\n")); avisos.font = .systemFont(ofSize: 11); avisos.textColor = .secondaryLabelColor
        avisos.isSelectable = true; datos.isSelectable = true
        let sa = NSScrollView(), marco = Volteada(); sa.documentView = marco; sa.hasVerticalScroller = true; sa.drawsBackground = false
        marco.addSubview(avisos)
        let ray = NSBox(), ray2 = NSBox(); ray.boxType = .separator; ray2.boxType = .separator
        let todo: [NSView] = [s, resumen, buscar, t, tam, grande, datos, editar, kerning, titulo, sa, ray, ray2]
        for x in todo + [marco, avisos] { x.translatesAutoresizingMaskIntoConstraints = false }
        todo.forEach(c.addSubview)
        titulo.isHidden = fuente.avisos.isEmpty; sa.isHidden = fuente.avisos.isEmpty
        NSLayoutConstraint.activate([
            s.topAnchor.constraint(equalTo: c.topAnchor), s.leadingAnchor.constraint(equalTo: c.leadingAnchor), s.bottomAnchor.constraint(equalTo: ray.topAnchor), s.trailingAnchor.constraint(equalTo: ray2.leadingAnchor),
            ray.leadingAnchor.constraint(equalTo: c.leadingAnchor), ray.trailingAnchor.constraint(equalTo: ray2.leadingAnchor), ray.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -34),
            ray2.topAnchor.constraint(equalTo: c.topAnchor), ray2.bottomAnchor.constraint(equalTo: c.bottomAnchor), ray2.widthAnchor.constraint(equalToConstant: 1), ray2.trailingAnchor.constraint(equalTo: grande.leadingAnchor),
            resumen.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 12), resumen.centerYAnchor.constraint(equalTo: tam.centerYAnchor), resumen.trailingAnchor.constraint(lessThanOrEqualTo: buscar.leadingAnchor, constant: -12),
            buscar.trailingAnchor.constraint(equalTo: t.leadingAnchor, constant: -16), buscar.centerYAnchor.constraint(equalTo: tam.centerYAnchor), buscar.widthAnchor.constraint(equalToConstant: 230),
            tam.trailingAnchor.constraint(equalTo: ray2.leadingAnchor, constant: -12), tam.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -7), tam.widthAnchor.constraint(equalToConstant: 130),
            t.trailingAnchor.constraint(equalTo: tam.leadingAnchor, constant: -8), t.centerYAnchor.constraint(equalTo: tam.centerYAnchor),
            grande.topAnchor.constraint(equalTo: c.topAnchor), grande.trailingAnchor.constraint(equalTo: c.trailingAnchor), grande.widthAnchor.constraint(equalToConstant: 280), grande.heightAnchor.constraint(equalToConstant: 280),
            datos.topAnchor.constraint(equalTo: grande.bottomAnchor, constant: 12), datos.leadingAnchor.constraint(equalTo: grande.leadingAnchor, constant: 14), datos.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -14),
            editar.topAnchor.constraint(equalTo: datos.bottomAnchor, constant: 10), editar.leadingAnchor.constraint(equalTo: datos.leadingAnchor, constant: -4), kerning.leadingAnchor.constraint(equalTo: editar.trailingAnchor, constant: 4), kerning.centerYAnchor.constraint(equalTo: editar.centerYAnchor),
            titulo.topAnchor.constraint(equalTo: editar.bottomAnchor, constant: 16), titulo.leadingAnchor.constraint(equalTo: datos.leadingAnchor),
            sa.topAnchor.constraint(equalTo: titulo.bottomAnchor, constant: 4), sa.leadingAnchor.constraint(equalTo: datos.leadingAnchor), sa.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -6), sa.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -10),
            marco.topAnchor.constraint(equalTo: sa.contentView.topAnchor), marco.leadingAnchor.constraint(equalTo: sa.contentView.leadingAnchor), marco.widthAnchor.constraint(equalTo: sa.contentView.widthAnchor),
            avisos.topAnchor.constraint(equalTo: marco.topAnchor), avisos.leadingAnchor.constraint(equalTo: marco.leadingAnchor), avisos.trailingAnchor.constraint(equalTo: marco.trailingAnchor, constant: -10), avisos.bottomAnchor.constraint(equalTo: marco.bottomAnchor)])
    }

    private func resumir() { resumen.toolTip = sinCopia; resumen.stringValue = [sinCopia.map { _ in "⚠︎ Sin copia automática: guarda con ⌘S" }, fuente.origen, "\(tabla.orden.count) letras", fuente.kerning.map { "\($0) pares de kerning" }].compactMap { $0 }.joined(separator: " · ") }
    private func enseñar(_ i: Int) {
        let l = fuente.letras[i]; grande.letra = l
        let u = l.codigos.isEmpty ? "sin código Unicode" : l.codigos.map { String(format: "U+%04X", $0) }.joined(separator: ", ")
        let a = NSMutableAttributedString(string: l.nombre + "\n", attributes: [.font: NSFont.boldSystemFont(ofSize: 15), .foregroundColor: NSColor.labelColor])
        if let n = Nombres.de(l) { a.append(NSAttributedString(string: n + "\n", attributes: [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: NSColor.labelColor])) }
        a.append(NSAttributedString(string: "\(u)\nAncho \(Int(l.ancho.rounded())) · \(l.puntos) puntos · \(l.hints ? "con hints" : "sin hints")", attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.secondaryLabelColor]))
        datos.attributedStringValue = a
    }
    @objc private func cambiarTamaño() { tabla.celda = CGFloat(tam.doubleValue) }
    @objc func letrasMayores(_ s: Any?) { tam.doubleValue += 16; cambiarTamaño() }
    @objc func letrasMenores(_ s: Any?) { tam.doubleValue -= 16; cambiarTamaño() }

    // MARK: buscar
    @objc func buscarLetra(_ s: Any?) { if !Prueba.activa { window?.makeKeyAndOrderFront(nil) }; window?.makeFirstResponder(buscar) }
    func controlTextDidChange(_ n: Notification) {
        guard n.object as? NSSearchField === buscar else { return }
        halladas = Nombres.buscar(buscar.stringValue, en: fuente); cual = 0; if let i = halladas.first { tabla.elegir(i) }; contar()
    }
    private func contar() {
        buscar.textColor = halladas.isEmpty && !buscar.stringValue.isEmpty ? .systemRed : .labelColor
        if buscar.stringValue.isEmpty { resumir() } else { resumen.stringValue = halladas.isEmpty ? "No está en esta fuente" : halladas.count == 1 ? "Encontrada" : "\(cual + 1) de \(halladas.count) · Intro: la siguiente" }
    }
    func control(_ c: NSControl, textView: NSTextView, doCommandBy s: Selector) -> Bool {
        guard c === buscar else { return false }
        switch s {
        case #selector(NSResponder.insertNewline(_:)):
            if halladas.count > 1 { cual = (cual + 1) % halladas.count; tabla.elegir(halladas[cual]); contar() } else if halladas.count == 1 { cerrarBusqueda() } else { Aviso.sonar() }      // con una sola, Intro otra vez la edita
            return true
        case #selector(NSResponder.cancelOperation(_:)), #selector(NSResponder.moveDown(_:)): cerrarBusqueda(); return true
        default: return false
        }
    }
    private func cerrarBusqueda() { buscar.stringValue = ""; halladas = []; contar(); window?.makeFirstResponder(tabla) }

    // MARK: editar
    @objc func editarElegida(_ s: Any?) { editar(tabla.elegida) }
    func editar(_ i: Int) {
        guard fuente.editable else { Aviso.sonar(); return }
        if editor == nil { editor = VentanaLetra(self) }
        editor!.ir(i)
        if !Prueba.activa { editor!.showWindow(nil) }
    }
    @objc func abrirKern(_ s: Any?) {
        guard fuente.editable else { Aviso.sonar(); return }
        if kern == nil { kern = VentanaKern(self) }
        if !Prueba.activa { kern!.showWindow(nil) }
    }
    @objc func otroPeso(_ s: Any?) {
        guard fuente.editable else { Aviso.sonar(); return }
        if pesos == nil { pesos = VentanaPeso(self) }; pesos!.refrescar()
        if !Prueba.activa { pesos!.showWindow(nil) }
    }
    /// Lo llama el editor cuando cambia algo.
    func haCambiado() {
        if window?.title != fuente.nombre { window?.title = fuente.nombre; kern?.window?.title = "Kerning — \(fuente.nombre)"; pesos?.window?.title = "Otro peso de «\(fuente.nombre)»"; editor?.recargar() }
        tabla.needsDisplay = true; enseñar(tabla.elegida); window?.isDocumentEdited = fuente.sucia; editor?.window?.isDocumentEdited = fuente.sucia; editor?.tira.needsDisplay = true; kern?.refrescar(); if pesos?.window?.isVisible == true { pesos?.refrescar() }; resumir(); copia.avisar() }
    func recuperada(_ f: String) { fuente.recuperada(f); window?.representedURL = f.isEmpty ? nil : URL(fileURLWithPath: f); haCambiado() }

    // MARK: nombre y autor
    @objc func datosDeLaFuente(_ s: Any?) {
        guard fuente.editable else { Aviso.sonar(); return }
        let a = NSAlert(), d = fuente.datos; a.messageText = "Datos de la fuente"; a.informativeText = "El nombre es el que verás en Illustrator y en los demás programas. El fichero del proyecto conserva el suyo."; a.addButton(withTitle: "Aceptar"); a.addButton(withTitle: "Cancelar")
        let f = NSTextField(string: d.familia), e = NSComboBox(), au = NSTextField(string: d.autor), c = NSTextField(string: d.copyright); e.addItems(withObjectValues: VentanaPeso.pesos.map(\.0) + ["Italic", "Bold Italic"]); e.stringValue = d.estilo
        au.placeholderString = "Opcional"; c.placeholderString = "Opcional"
        let g = NSGridView(views: zip(["Nombre:", "Estilo:", "Autor:", "Copyright:"], [f, e, au, c]).map { [NSTextField(labelWithString: $0), $1] }); g.rowSpacing = 8; g.column(at: 0).xPlacement = .trailing; g.rowAlignment = .firstBaseline
        for v in [f, e, au, c] as [NSView] { v.widthAnchor.constraint(equalToConstant: 250).isActive = true }; g.frame = NSRect(x: 0, y: 0, width: 340, height: 124); a.accessoryView = g; a.window.initialFirstResponder = f
        guard a.runModal() == .alertFirstButtonReturn else { return }
        func t(_ v: NSControl) -> String { v.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) }
        ponerDatos(DatosFuente(familia: t(f).isEmpty ? d.familia : t(f), estilo: t(e).isEmpty ? "Regular" : t(e), autor: t(au), copyright: t(c)))
    }
    func ponerDatos(_ d: DatosFuente) {
        guard d != fuente.datos else { return }
        let ps = fuente.ps, a = fuente.ponerDatos(d), u = deshacer; u.beginUndoGrouping(); u.registerUndo(withTarget: self) { $0.ponerDatos(a) }; u.setActionName("Cambiar los datos de la fuente"); u.endUndoGrouping()
        if !Prueba.activa, let t = UserDefaults.standard.string(forKey: "texto-" + ps) { UserDefaults.standard.set(t, forKey: "texto-" + fuente.ps) }
        haCambiado()
    }

    // MARK: versiones y ligaduras
    private var aMano: Int { editor?.window?.isKeyWindow == true ? editor!.indice : tabla.elegida }
    private func anotarTodo(_ l: [Int: Letra], _ k: [Par: CGFloat], _ n: String) {
        let u = deshacer; u.beginUndoGrouping(); u.registerUndo(withTarget: self) { s in s.anotarTodo(s.fuente.reponer(l), s.fuente.reponerKern(k), n); s.asentar() }; u.setActionName(n); u.endUndoGrouping()
    }
    /// Después de poner o quitar letras: la tabla y el editor no se quedan en una que ya no está.
    private func asentar(_ i: Int? = nil) {
        tabla.recolocar(); func vale(_ k: Int) -> Int { fuente.letras[k].fuera ? fuente.raiz(k) : k }
        tabla.elegir(vale(i ?? tabla.elegida)); if let e = editor { if fuente.letras[e.indice].fuera { e.ir(vale(e.indice)) } else { e.recargar() } }; haCambiado()
    }
    @objc func nuevaVersion(_ s: Any?) {
        let i = aMano; guard fuente.editable, fuente.letras[i].nombre != ".notdef", !fuente.letras[i].codigos.contains(32) else { Aviso.sonar(); return }
        let r = fuente.añadirVersion(i); anotarTodo(r.letras, r.kern, "Añadir otra versión"); asentar(r.letra); editar(r.letra)
    }
    @objc func nuevaLigadura(_ s: Any?) {
        guard fuente.editable else { Aviso.sonar(); return }
        let a = NSAlert(); a.messageText = "Nueva ligadura"; a.informativeText = "Escribe las letras que se unen, por ejemplo LL, fi o OO. Al escribirlas seguidas saldrá el dibujo que hagas."; a.addButton(withTitle: "Crear"); a.addButton(withTitle: "Cancelar")
        let f = NSTextField(frame: NSRect(x: 0, y: 0, width: 160, height: 24)); a.accessoryView = f; a.window.initialFirstResponder = f
        if a.runModal() == .alertFirstButtonReturn, let m = crearLigadura(f.stringValue) { let b = NSAlert(); b.messageText = "No se puede crear"; b.informativeText = m; b.runModal() }
    }
    /// Devuelve qué falla, o nil si va bien.
    func crearLigadura(_ t: String) -> String? {
        let u = t.precomposedStringWithCanonicalMapping.unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) }, l = u.compactMap(fuente.indice)
        guard l.count == u.count else { return "Alguna de esas letras no está en la fuente." }; guard (2...6).contains(l.count) else { return "Tienen que ser entre dos y seis letras." }
        guard let r = fuente.añadirLigadura(l) else { return "La ligadura «\(t)» ya está en la fuente." }
        anotarTodo(r.letras, r.kern, "Añadir la ligadura"); asentar(r.letra); editar(r.letra); return nil
    }
    @objc func quitarAñadida(_ s: Any?) {
        let i = aMano; guard fuente.letras[i].clase != nil else { Aviso.sonar(); return }
        let r = fuente.quitar(i); anotarTodo(r.letras, r.kern, "Quitar «\(Tabla.rotulo(fuente.letras[i]))»"); asentar(r.letra)
    }
    @objc func cambiarTurnos(_ s: Any?) { fuente.ponerTurnos(!fuente.turnos); editor?.recargar(); haCambiado() }

    // MARK: acentos
    @objc func montarAcentos(_ s: Any?) {
        guard fuente.editable else { Aviso.sonar(); return }
        let m = fuente.montar(), r = { (l: [Int]) in l.map { Tabla.rotulo(self.fuente.letras[$0]) }.joined(separator: " ") }
        if !m.hechas.isEmpty { anotar(m.antes, "Montar las letras con acento"); editor?.recargar(); haCambiado() }
        if Prueba.activa { print("montadas:", r(m.hechas), "· falta:", m.falta.map { "\($0.0) (\(r($0.1)))" }.joined(separator: ", ")); return }
        let a = NSAlert(); a.messageText = m.hechas.isEmpty ? "No hay nada que montar" : m.hechas.count == 1 ? "Una letra montada" : "\(m.hechas.count) letras montadas"
        a.informativeText = (m.hechas.isEmpty ? "" : r(m.hechas) + "\n\nCambiarán solas cuando cambies la letra o el acento. Las que ya tenían dibujo no se han tocado.\n\n")
            + (m.falta.isEmpty ? "" : "Falta dibujar:\n" + m.falta.map { "\($0.0)\(Nombres.de(signo: $0.0).flatMap { $0.contains(" m") ? nil : "  (\($0))" } ?? "")   para \(r($0.1))" }.joined(separator: "\n"))
        a.runModal()
    }
    private func anotar(_ l: [Int: Letra], _ n: String) {
        let u = deshacer; u.beginUndoGrouping(); u.registerUndo(withTarget: self) { s in s.anotar(s.fuente.reponer(l), n); s.editor?.recargar(); s.haCambiado() }; u.setActionName(n); u.endUndoGrouping()
    }

    // MARK: líneas de altura
    @objc func lineasDeAltura(_ s: Any?) {
        guard fuente.editable else { Aviso.sonar(); return }
        let f = fuente, a = NSAlert(); a.messageText = "Líneas de altura"; a.addButton(withTitle: "Aceptar"); a.addButton(withTitle: "Cancelar")
        let i = editor?.window?.isKeyWindow == true ? editor!.indice : tabla.elegida, b = f.letras[i].dibujo.isEmpty ? nil : f.letras[i].dibujo.boundingBoxOfPath
        a.informativeText = "Son iguales para toda la fuente y no cambian al editar una letra." + (b.map { "\n«\(Tabla.rotulo(f.letras[i]))» va de \(VentanaLetra.t($0.minY)) a \(VentanaLetra.t($0.maxY))." } ?? "")
        let c = [f.alto, f.mayuscula, f.equis, f.bajo].map { NSTextField(string: VentanaLetra.t($0)) }; c.forEach { $0.alignment = .right; $0.widthAnchor.constraint(equalToConstant: 80).isActive = true }
        let g = NSGridView(views: zip(["Ascendente:", "Mayúsculas:", "Altura de x:", "Descendente:"], c).map { [NSTextField(labelWithString: $0), $1] }); g.rowSpacing = 8; g.column(at: 0).xPlacement = .trailing; g.rowAlignment = .firstBaseline
        g.frame = NSRect(x: 0, y: 0, width: 200, height: 118); a.accessoryView = g; a.window.initialFirstResponder = c[1]
        guard a.runModal() == .alertFirstButtonReturn else { return }
        let v = c.compactMap { Double($0.stringValue.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)) }.map { CGFloat($0) }
        guard v.count == 4, v.allSatisfy({ $0.isFinite && abs($0) < f.em * 5 }), v[0] > 0, v[1] > 0, v[2] > 0, v[3] <= 0 else { let e = NSAlert(); e.messageText = "Hay algún número que no vale"; e.informativeText = "Las tres primeras van por encima de 0 y la descendente por debajo, por ejemplo -200."; e.runModal(); return }
        ponerLineas((v[0], v[1], v[2], v[3]))
    }
    func ponerLineas(_ n: Fuente.Lineas) {
        if n == (fuente.alto, fuente.mayuscula, fuente.equis, fuente.bajo) { return }
        let a = fuente.ponerLineas(n), u = deshacer; u.beginUndoGrouping(); u.registerUndo(withTarget: self) { $0.ponerLineas(a) }; u.setActionName("Cambiar las líneas de altura"); u.endUndoGrouping()
        editor?.lienzo.needsDisplay = true; haCambiado()
    }
    func windowWillReturnUndoManager(_ w: NSWindow) -> UndoManager? { deshacer }

    // MARK: guardar
    /// Pasa los cambios a un proyecto nuevo en la carpeta temporal. El fichero del usuario no se toca aquí.
    func volcar(_ fin: @escaping (_ proyecto: String?, _ error: String?) -> Void) {
        guard let p = fuente.proyecto else { fin(nil, "Esta fuente solo se puede ver y convertir."); return }
        guard fuente.hayCambios else { fin(p, nil); return }
        let fm = FileManager.default, dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("tipografia-" + UUID().uuidString), v = fuente.version
        let j = dir.appendingPathComponent("cambios.json"), u = dir.appendingPathComponent(fuente.ps + ".ufo")
        do { try fm.createDirectory(at: dir, withIntermediateDirectories: true); try JSONSerialization.data(withJSONObject: fuente.cambios()).write(to: j) } catch { fin(nil, error.localizedDescription); return }
        var mal: String?
        Motor(["guardar", p, j.path, u.path], mensaje: { if $0["t"] as? String == "error" { mal = $0["motivo"] as? String } }, fin: { [self] bien, e in
            guard bien, mal == nil else { fin(nil, mal ?? "El motor no ha contestado. \(e.suffix(300))"); return }
            fuente.proyecto = u.path; fuente.yaGuardada(v); fin(u.path, nil)
        })
    }
    /// Guarda en un fichero. `propio`: es el proyecto que ya estaba abierto y se sustituye; si es otro, el que hubiera va a la papelera.
    func guardar(en d: URL, propio: Bool, _ hecho: @escaping (Bool) -> Void = { _ in }) {
        if guardando { hecho(false); return }
        guardando = true; let v = fuente.version
        func acabar(_ e: String?) {
            guardando = false
            if let e = e { let a = NSAlert(); a.messageText = "No se ha podido guardar"; a.informativeText = e; if Prueba.activa { print("FALLO al guardar:", e) } else { a.runModal() }; hecho(false); return }
            fuente.fichero = d.path; fuente.versionGuardada = v; if !fuente.sucia { copia.quitar() }; window?.representedURL = d; haCambiado(); hecho(true)
        }
        volcar { p, e in
            guard let p = p else { acabar(e); return }
            DispatchQueue.global(qos: .userInitiated).async {
                var mal: String?
                do {
                    let fm = FileManager.default, nuevo = d.deletingLastPathComponent().appendingPathComponent(".fontfly-" + UUID().uuidString + ".ufo")
                    try fm.copyItem(at: URL(fileURLWithPath: p), to: nuevo)             // primero entero al lado, y solo entonces se cambia
                    if !fm.fileExists(atPath: d.path) { try fm.moveItem(at: nuevo, to: d) }
                    else if propio, (try? fm.replaceItemAt(d, withItemAt: nuevo)) != nil {}
                    else {
                        let aparte = d.deletingLastPathComponent().appendingPathComponent(d.deletingPathExtension().lastPathComponent + " (anterior \(Int(Date().timeIntervalSince1970))).ufo")
                        try fm.moveItem(at: d, to: aparte); try fm.moveItem(at: nuevo, to: d); try? fm.trashItem(at: aparte, resultingItemURL: nil)
                    }
                } catch { mal = error.localizedDescription }
                DispatchQueue.main.async { acabar(mal) }
            }
        }
    }
    private var propio: URL? { fuente.fichero.lowercased().hasSuffix(".ufo") ? URL(fileURLWithPath: fuente.fichero) : nil }
    @objc func guardarProyecto(_ s: Any?) { guardarOPreguntar { _ in } }
    func guardarOPreguntar(_ hecho: @escaping (Bool) -> Void) {
        editor?.window?.makeFirstResponder(nil); kern?.window?.makeFirstResponder(nil)                       // por si queda una casilla a medio escribir
        if let u = propio { guardar(en: u, propio: true, hecho) } else { preguntar(hecho) }
    }
    @objc func guardarComo(_ s: Any?) { preguntar { _ in } }
    private func preguntar(_ hecho: @escaping (Bool) -> Void) {
        guard let w = [editor?.window, kern?.window, window].compactMap({ $0 }).first(where: { $0.isKeyWindow }) ?? window else { hecho(false); return }
        let d = NSSavePanel(); d.nameFieldStringValue = fuente.ps + ".ufo"; d.canCreateDirectories = true
        d.message = "Se guarda como proyecto UFO, para seguir editando. Para usar la fuente en otros programas: Archivo → Exportar…"
        d.beginSheetModal(for: w) { [self] r in
            guard r == .OK, var u = d.url else { hecho(false); return }
            if u.pathExtension.lowercased() != "ufo" { u.appendPathExtension("ufo") }
            guardar(en: u, propio: u.path == propio?.path, hecho)
        }
    }

    // MARK: cerrar
    /// Pregunta si hay cambios sin guardar. Contesta si se puede cerrar.
    func puedeCerrar(_ fin: @escaping (Bool) -> Void) {
        editor?.window?.makeFirstResponder(nil); kern?.window?.makeFirstResponder(nil)
        guard fuente.sucia, let w = window else { fin(true); return }
        let a = NSAlert(); a.messageText = "¿Guardar los cambios de «\(fuente.nombre)»?"; a.informativeText = "Si no los guardas, se pierden."
        a.addButton(withTitle: "Guardar"); a.addButton(withTitle: "Cancelar"); a.addButton(withTitle: "No guardar"); w.makeKeyAndOrderFront(nil)
        a.beginSheetModal(for: w) { [self] r in
            switch r { case .alertFirstButtonReturn: DispatchQueue.main.async { self.guardarOPreguntar(fin) }; case .alertThirdButtonReturn: fuente.versionGuardada = fuente.version; copia.quitar(); fin(true); default: fin(false) }
        }
    }
    func windowShouldClose(_ w: NSWindow) -> Bool {
        if !fuente.sucia { return true }
        puedeCerrar { if $0 { w.close() } }; return false
    }
    func windowWillClose(_ n: Notification) { editor?.close(); kern?.close(); pesos?.close(); copia.quitar() }

    @objc func validateMenuItem(_ m: NSMenuItem) -> Bool {
        switch m.action {
        case #selector(guardarProyecto(_:)), #selector(guardarComo(_:)), #selector(editarElegida(_:)), #selector(abrirKern(_:)), #selector(lineasDeAltura(_:)), #selector(montarAcentos(_:)), #selector(otroPeso(_:)), #selector(datosDeLaFuente(_:)), #selector(nuevaVersion(_:)), #selector(nuevaLigadura(_:)): return fuente.editable
        case #selector(quitarAñadida(_:)): return fuente.letras[aMano].clase != nil
        case #selector(cambiarTurnos(_:)): m.state = fuente.turnos ? .on : .off; return fuente.letras.contains { if case .version? = $0.clase { return !$0.fuera }; return false }
        default: return true
        }
    }
}
extension VentanaFuente: NSMenuItemValidation {}

final class Volteada: NSView { override var isFlipped: Bool { true } }
