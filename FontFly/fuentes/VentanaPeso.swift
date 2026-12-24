import AppKit

/// Dos líneas de muestra: la fuente como está y el peso nuevo.
final class MuestraPeso: NSView {
    let fuente: Fuente
    var peso = Peso() { didSet { needsDisplay = true } }
    var texto = "" { didSet { needsDisplay = true } }
    init(_ f: Fuente) { fuente = f; super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    override func draw(_ r: NSRect) {
        NSColor.textBackgroundColor.setFill(); bounds.fill(); guard let c = NSGraphicsContext.current?.cgContext, let t = fuente.trazos else { return }
        let l = fuente.componer(texto).filter { !fuente.letras[$0].dibujo.isEmpty || fuente.letras[$0].codigos.contains(32) }, x0 = fuente.equisReal, n = l.map { fuente.enPeso($0, peso, t, equis: x0) }
        let total = max(n.reduce(0) { $0 + $1.ancho }, l.reduce(0) { $0 + fuente.letras[$1].ancho }, 1), alto = max(fuente.alto, fuente.mayuscula * 1.25) - fuente.bajo, e = min((bounds.width - 40) / total, bounds.height / 2.3 / alto)
        func linea(_ v: [(CGPath, CGFloat)], _ y: CGFloat, _ k: NSColor, _ rot: String) {
            (rot as NSString).draw(at: NSPoint(x: 12, y: y + 6), withAttributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor]); c.setFillColor(k.cgColor); var x: CGFloat = 20
            for (p, a) in v { c.saveGState(); c.translateBy(x: x, y: y + 14 + (alto + fuente.bajo) * e); c.scaleBy(x: e, y: -e); c.addPath(p); c.fillPath(); c.restoreGState(); x += a * e }
        }
        linea(l.map { (fuente.letras[$0].dibujo, fuente.letras[$0].ancho) }, 0, .secondaryLabelColor, "Ahora"); linea(n.map { ($0.ruta, $0.ancho) }, bounds.height / 2, .textColor, "Peso nuevo")
    }
    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .image }
    override func accessibilityLabel() -> String? { "Muestra del peso nuevo debajo de la fuente actual" }
}

/// Sacar otro peso (Light, Bold…) de la fuente abierta. Crea una fuente aparte: la de partida no cambia.
final class VentanaPeso: NSWindowController, NSTextFieldDelegate, NSComboBoxDelegate {
    unowned let madre: VentanaFuente
    let muestra: MuestraPeso, nombre = NSComboBox(), texto = NSTextField(), crear = NSButton(title: "Crear la fuente", target: nil, action: nil), aviso = NSTextField(wrappingLabelWithString: "")
    private(set) var barras: [NSSlider] = []; private var cifras: [NSTextField] = []
    static let pesos: [(String, Int, Double)] = [("Thin", 100, 35), ("ExtraLight", 200, 50), ("Light", 300, 70), ("Regular", 400, 100), ("Medium", 500, 118), ("SemiBold", 600, 135), ("Bold", 700, 155), ("ExtraBold", 800, 175), ("Black", 900, 200)]
    static let muestraNormal = "Hamburgefonstiv RSQ 2385 áñ?!,."

    init(_ m: VentanaFuente) {
        madre = m; muestra = MuestraPeso(m.fuente)
        let v = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 560), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
        super.init(window: v); v.isReleasedWhenClosed = false; v.minSize = NSSize(width: 700, height: 480); v.title = "Otro peso de «\(m.fuente.nombre)»"; v.center(); montar(v.contentView!)
        nombre.stringValue = "Bold"; elegir("Bold")
    }
    required init?(coder: NSCoder) { fatalError() }

    private func montar(_ c: NSView) {
        func rot(_ t: String) -> NSTextField { NSTextField(labelWithString: t) }
        nombre.addItems(withObjectValues: VentanaPeso.pesos.map(\.0)); nombre.delegate = self; nombre.widthAnchor.constraint(equalToConstant: 170).isActive = true; nombre.setAccessibilityLabel("Nombre del peso")
        var filas: [[NSView]] = [[rot("Nombre"), nombre, NSView()]]
        for (k, (t, a, b, ayuda)) in [("Grosor", 25.0, 230.0, "Lo gruesos que son los trazos respecto a los de ahora"), ("Anchura", 85.0, 125.0, "Lo anchas que son las letras. Las gruesas piden algo más"), ("Trazos horizontales", 0.0, 100.0, "Cuánto cambian los trazos horizontales respecto a los verticales")].enumerated() {
            let s = NSSlider(value: 100, minValue: a, maxValue: b, target: self, action: #selector(mover)); s.isContinuous = true; s.tag = k; s.toolTip = ayuda; s.setAccessibilityLabel(t); s.widthAnchor.constraint(greaterThanOrEqualToConstant: 320).isActive = true
            let n = rot(""); n.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular); n.widthAnchor.constraint(equalToConstant: 52).isActive = true; barras.append(s); cifras.append(n); filas.append([rot(t), s, n])
        }
        let l = VentanaPeso.muestraNormal; texto.stringValue = l; texto.delegate = self; texto.setAccessibilityLabel("Texto de muestra"); filas.append([rot("Texto de muestra"), texto, NSView()])
        let g = NSGridView(views: filas); g.rowSpacing = 9; g.columnSpacing = 10; g.column(at: 0).xPlacement = .trailing; g.rowAlignment = .firstBaseline; for k in 1...4 { g.cell(atColumnIndex: 1, rowIndex: k).xPlacement = .fill }
        crear.target = self; crear.action = #selector(hacer(_:)); crear.bezelStyle = .rounded; crear.keyEquivalent = "\r"; aviso.font = .systemFont(ofSize: 11); aviso.textColor = .secondaryLabelColor; aviso.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        for v in [muestra, g, aviso, crear] as [NSView] { v.translatesAutoresizingMaskIntoConstraints = false; c.addSubview(v) }
        NSLayoutConstraint.activate([muestra.topAnchor.constraint(equalTo: c.topAnchor), muestra.leadingAnchor.constraint(equalTo: c.leadingAnchor), muestra.trailingAnchor.constraint(equalTo: c.trailingAnchor), muestra.bottomAnchor.constraint(equalTo: g.topAnchor, constant: -14),
            g.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 20), g.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -20), g.bottomAnchor.constraint(equalTo: crear.topAnchor, constant: -14),
            crear.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -20), crear.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -16), aviso.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 20), aviso.trailingAnchor.constraint(lessThanOrEqualTo: crear.leadingAnchor, constant: -16), aviso.centerYAnchor.constraint(equalTo: crear.centerYAnchor)])
    }
    var peso: Peso { Peso(grosor: CGFloat(barras[0].doubleValue / 100), ancho: CGFloat(barras[1].doubleValue / 100), horizontal: CGFloat(barras[2].doubleValue / 100)) }
    /// Los valores de partida de un nombre conocido.
    func elegir(_ n: String) {
        guard let p = VentanaPeso.pesos.first(where: { $0.0.lowercased() == n.lowercased() }) else { return }
        barras[0].doubleValue = p.2; barras[1].doubleValue = 100 + (p.2 - 100) * 0.13; barras[2].doubleValue = 60; mover()
    }
    func comboBoxSelectionDidChange(_ n: Notification) { if let v = nombre.objectValueOfSelectedItem as? String { elegir(v) } }
    func controlTextDidChange(_ n: Notification) { refrescar() }
    func refrescar() {
        muestra.texto = texto.stringValue; muestra.needsDisplay = true
        guard let t = madre.fuente.trazos else { aviso.stringValue = "Dibuja antes alguna letra con un trazo vertical, como la n o la H."; crear.isEnabled = false; return }
        crear.isEnabled = true; aviso.stringValue = "Los trazos miden \(VentanaLetra.t(t.v)) y pasarán a \(VentanaLetra.t(t.v * peso.grosor)). Se crea una fuente aparte: esta no cambia."
    }
    @objc func mover() { for (s, n) in zip(barras, cifras) { n.stringValue = "\(Int(s.doubleValue.rounded())) %" }; muestra.peso = peso; refrescar() }

    @objc func hacer(_ s: Any?) { crearla { _ in } }
    func crearla(_ hecho: @escaping (VentanaFuente?) -> Void) {
        let f = madre.fuente; var n = nombre.stringValue.trimmingCharacters(in: .whitespaces); if n.isEmpty { n = "Bold" }
        let num = VentanaPeso.pesos.first { $0.0.lowercased() == n.lowercased() }?.1 ?? max(100, min(900, Int((400 + (barras[0].doubleValue - 100) * 5.5) / 50) * 50))
        if let c = ["Italic", "Oblique", "Cursiva"].first(where: { f.estilo.contains($0) }), !n.contains(c) { n += " " + c }
        guard n.lowercased() != f.estilo.lowercased() else { decir("Ya se llama así", "Esta fuente ya es «\(f.estilo)». Pon otro nombre al peso nuevo."); hecho(nil); return }
        guard let r = f.otroPeso(peso) else { hecho(nil); return }
        crear.isEnabled = false
        madre.volcar { [self] base, mal in
            guard let base = base else { crear.isEnabled = true; decir("No se puede crear", mal ?? ""); hecho(nil); return }
            programa.crearPeso(base, ["letras": r.letras, "estilo": n, "peso": num]) { [self] v, mal in
                crear.isEnabled = true; guard let v = v else { decir("No se puede crear", mal ?? ""); hecho(nil); return }
                let l = r.repasar.map { Tabla.rotulo(f.letras[$0]) }.joined(separator: " ")
                if !Prueba.activa { close() }
                decir("«\(v.fuente.nombre)» está lista", "Es una fuente aparte y está sin guardar. Guárdala con ⌘S." + (l.isEmpty ? "" : "\n\nRepasa estas letras, que han podido quedar con un hueco cerrado o un trazo demasiado fino:\n\(l)")); hecho(v)
            }
        }
    }
    private func decir(_ t: String, _ m: String) { if Prueba.activa { print("mensaje:", t, "·", m); return }; let a = NSAlert(); a.messageText = t; a.informativeText = m; a.runModal() }
}
