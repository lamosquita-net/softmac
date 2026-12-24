import AppKit

/// Lo que ha pasado con una fuente al convertirla.
struct Resultado {
    enum Clase { case bien, ojo, mal }
    let nombre: String, fichero: String, origen: String, letras: String, kerning: String, texto: String, clase: Clase, ruta: String, hechos: [String]

    init(_ d: [String: Any], bien: Bool) {
        func t(_ k: String) -> String { d[k] as? String ?? "" }
        fichero = t("fichero"); ruta = t("ruta"); hechos = d["hechos"] as? [String] ?? []; origen = t("origen")
        letras = (d["letras"] as? Int).map(String.init) ?? "—"; kerning = (d["kerning"] as? Int).map { $0 == 0 ? "ninguno" : "\($0) pares" } ?? "—"
        if bien {
            let av = d["avisos"] as? [String] ?? []
            nombre = "\(t("familia")) \(t("estilo"))"; texto = av.isEmpty ? "Convertida" : "Convertida, con avisos: " + av.joined(separator: "; "); clase = av.isEmpty ? .bien : .ojo
        } else { nombre = t("fichero"); texto = "Sin convertir: " + t("motivo"); clase = .mal }
    }
}

struct Pedido {
    var rutas: [String], formatos: [String], salida: String
    static let opciones: [(String, [String])] = [("OTF", ["otf"]), ("TTF", ["ttf"]), ("WOFF2 (web)", ["woff2"]), ("OTF, TTF y WOFF2", ["otf", "ttf", "woff2"]), ("UFO (para editar)", ["ufo"])]

    /// Junto a lo que se ha elegido; si ahí no se puede escribir (un CD, un disco protegido), en Documentos.
    static func salidaNormal(_ rutas: [String]) -> String {
        let d = URL(fileURLWithPath: rutas[0]).deletingLastPathComponent().path
        let base = FileManager.default.isWritableFile(atPath: d) ? d : NSHomeDirectory() + "/Documents"
        return (base as NSString).appendingPathComponent("Convertidas")
    }
}

/// Panel para elegir: fuentes o carpetas, formato y dónde guardar.
final class PanelConvertir: NSObject {
    let formato = NSPopUpButton(), donde = NSPopUpButton()
    private var otra: String?

    func pedir(_ hecho: @escaping (Pedido) -> Void) {
        let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = true; p.allowsMultipleSelection = true; p.prompt = "Convertir"; p.title = "Convertir fuente"
        p.message = "Elige una fuente, varias o una carpeta entera. Los originales no se tocan."
        p.accessoryView = opciones(); p.isAccessoryViewDisclosed = true
        p.begin { [self] r in
            guard r == .OK, !p.urls.isEmpty else { return }
            let i = formato.indexOfSelectedItem, rutas = p.urls.map(\.path)
            UserDefaults.standard.set(i, forKey: "formato")
            hecho(Pedido(rutas: rutas, formatos: Pedido.opciones[i].1, salida: otra.map { ($0 as NSString).appendingPathComponent("Convertidas") } ?? Pedido.salidaNormal(rutas)))
        }
    }

    func opciones() -> NSView {
        formato.removeAllItems(); formato.addItems(withTitles: Pedido.opciones.map(\.0))
        formato.selectItem(at: min(max(0, UserDefaults.standard.integer(forKey: "formato")), Pedido.opciones.count - 1))
        donde.removeAllItems(); donde.addItems(withTitles: ["Junto a los originales", "Otra carpeta…"]); donde.target = self; donde.action = #selector(cambiarDonde)
        func fila(_ t: String, _ v: NSView) -> [NSView] { let l = NSTextField(labelWithString: t); l.alignment = .right; return [l, v] }
        let g = NSGridView(views: [fila("Convertir a:", formato), fila("Guardar en:", donde)]); g.rowSpacing = 8; g.columnSpacing = 8; g.column(at: 0).xPlacement = .trailing; g.rowAlignment = .firstBaseline
        let c = NSView(frame: NSRect(x: 0, y: 0, width: 420, height: 80)); g.translatesAutoresizingMaskIntoConstraints = false; c.addSubview(g)
        NSLayoutConstraint.activate([g.centerXAnchor.constraint(equalTo: c.centerXAnchor), g.centerYAnchor.constraint(equalTo: c.centerYAnchor)])
        return c
    }
    func soloFormato() -> NSView {
        let c = opciones(); guard let g = c.subviews.first as? NSGridView else { return c }
        g.row(at: 1).isHidden = true; c.setFrameSize(NSSize(width: 420, height: 50)); return c
    }
    @objc private func cambiarDonde() {
        guard donde.indexOfSelectedItem == 1 else { otra = nil; return }
        let p = NSOpenPanel(); p.canChooseFiles = false; p.canChooseDirectories = true; p.canCreateDirectories = true; p.prompt = "Guardar aquí"
        if p.runModal() == .OK, let u = p.url { otra = u.path; donde.item(at: 1)?.title = "Otra: \(u.lastPathComponent)" } else if otra == nil { donde.selectItem(at: 0) }
    }
}

final class VentanaConvertir: NSWindowController, NSTableViewDataSource, NSTableViewDelegate, NSWindowDelegate {
    private(set) var filas: [Resultado] = []
    private(set) var acabado = false
    private var motor: Motor?
    private let pedido: Pedido
    private var salida: String?, total = 0, pasos = 0, error: String?, cancelada = false
    private let tabla = NSTableView(), estado = NSTextField(labelWithString: "Buscando fuentes…"), barra = NSProgressIndicator()
    private let abrir = NSButton(title: "Abrir", target: nil, action: nil), finder = NSButton(title: "Mostrar en el Finder", target: nil, action: nil), parar = NSButton(title: "Parar", target: nil, action: nil)
    var alAbrir: (String) -> Void = { _ in }
    var alAcabar: (VentanaConvertir) -> Void = { _ in }
    var alCerrar: (VentanaConvertir) -> Void = { _ in }

    init(_ p: Pedido) {
        pedido = p
        let v = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 520), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
        super.init(window: v); v.title = "Convertir fuente"; v.minSize = NSSize(width: 640, height: 300); v.isReleasedWhenClosed = false; v.delegate = self
        montar(v.contentView!); actualizar()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func montar(_ c: NSView) {
        for (id, t, w) in [("nombre", "Fuente", 190), ("fichero", "Fichero", 130), ("origen", "Origen", 150), ("letras", "Letras", 52), ("kerning", "Kerning", 84), ("texto", "Resultado", 330)] {
            let k = NSTableColumn(identifier: .init(id)); k.title = t; k.width = CGFloat(w); k.minWidth = 44; tabla.addTableColumn(k)
        }
        tabla.dataSource = self; tabla.delegate = self; tabla.usesAlternatingRowBackgroundColors = true; tabla.rowHeight = 21; tabla.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
        tabla.target = self; tabla.doubleAction = #selector(abrirElegida)
        let s = NSScrollView(); s.documentView = tabla; s.hasVerticalScroller = true; s.hasHorizontalScroller = true
        abrir.target = self; abrir.action = #selector(abrirElegida); finder.target = self; finder.action = #selector(verFinder); parar.target = self; parar.action = #selector(pararTodo)
        barra.isIndeterminate = true; barra.style = .bar; barra.controlSize = .small; estado.lineBreakMode = .byTruncatingTail
        estado.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        for x in [s, estado, barra, abrir, finder, parar] as [NSView] { x.translatesAutoresizingMaskIntoConstraints = false; c.addSubview(x) }
        for b in [abrir, finder, parar] { b.bezelStyle = .rounded }
        NSLayoutConstraint.activate([
            estado.topAnchor.constraint(equalTo: c.topAnchor, constant: 14), estado.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 16), estado.trailingAnchor.constraint(lessThanOrEqualTo: barra.leadingAnchor, constant: -12),
            barra.centerYAnchor.constraint(equalTo: estado.centerYAnchor), barra.trailingAnchor.constraint(equalTo: parar.leadingAnchor, constant: -8), barra.widthAnchor.constraint(equalToConstant: 180),
            parar.centerYAnchor.constraint(equalTo: estado.centerYAnchor), parar.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -14),
            s.topAnchor.constraint(equalTo: estado.bottomAnchor, constant: 14), s.leadingAnchor.constraint(equalTo: c.leadingAnchor), s.trailingAnchor.constraint(equalTo: c.trailingAnchor), s.bottomAnchor.constraint(equalTo: abrir.topAnchor, constant: -12),
            abrir.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -16), abrir.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -14),
            finder.trailingAnchor.constraint(equalTo: abrir.leadingAnchor, constant: -10), finder.centerYAnchor.constraint(equalTo: abrir.centerYAnchor)])
    }

    func empezar() {
        barra.startAnimation(nil)
        motor = Motor(["convertir", "--formatos", pedido.formatos.joined(separator: ","), "--salida", pedido.salida] + pedido.rutas, mensaje: { [weak self] in self?.recibir($0) }, fin: { [weak self] bien, e in self?.terminar(bien, e) })
    }

    private func recibir(_ d: [String: Any]) {
        switch d["t"] as? String {
        case "inicio": total = d["total"] as? Int ?? 0; salida = d["salida"] as? String; barra.isIndeterminate = false; barra.maxValue = Double(max(total, 1))
        case "fuente", "problema":
            let r = Resultado(d, bien: d["t"] as? String == "fuente"); filas.append(r)
            tabla.insertRows(at: IndexSet(integer: filas.count - 1))
        case "paso": pasos += 1; barra.doubleValue = Double(pasos)
        case "fin": if let m = d["motivo"] as? String { error = m }
        case "error": error = d["motivo"] as? String
        default: break
        }
        actualizar()
    }

    private func terminar(_ bien: Bool, _ e: String) {
        acabado = true; motor = nil; barra.stopAnimation(nil); barra.isHidden = true; parar.isHidden = true
        if !bien && error == nil && !cancelada { error = "El motor se ha parado antes de acabar. " + (e.split(separator: "\n").last.map(String.init) ?? "") }
        filas.sort { ($0.clase == .mal ? 0 : 1, $0.nombre.lowercased()) < ($1.clase == .mal ? 0 : 1, $1.nombre.lowercased()) }
        tabla.reloadData()
        if let i = filas.firstIndex(where: { $0.clase != .mal }) { tabla.selectRowIndexes([i], byExtendingSelection: false) }
        actualizar(); alAcabar(self)
    }

    private func actualizar() {
        let mal = filas.filter { $0.clase == .mal }.count, b = filas.count - mal
        func n(_ k: Int, _ u: String, _ v: String) -> String { "\(k) \(k == 1 ? u : v)" }
        let cuenta = [n(b, "fuente convertida", "fuentes convertidas"), mal > 0 ? n(mal, "fichero sin convertir", "ficheros sin convertir") : nil].compactMap { $0 }.joined(separator: " y ")
        if let e = error { estado.stringValue = filas.isEmpty ? e : "\(cuenta). \(e)" }
        else if cancelada { estado.stringValue = "Parado. \(cuenta)" }
        else if acabado { estado.stringValue = cuenta }
        else if total > 0 { estado.stringValue = "Convirtiendo: \(pasos) de \(total)" }
        else { estado.stringValue = "Buscando fuentes…" }
        finder.isEnabled = salida != nil; abrir.isEnabled = elegida != nil
    }
    private var elegida: Resultado? { filas.indices.contains(tabla.selectedRow) && filas[tabla.selectedRow].clase != .mal ? filas[tabla.selectedRow] : nil }

    @objc private func abrirElegida() { if let r = elegida { alAbrir(r.ruta) } }
    @objc private func verFinder() {
        let hechos = tabla.selectedRowIndexes.flatMap { filas[$0].hechos }.map { URL(fileURLWithPath: $0) }
        if !hechos.isEmpty { NSWorkspace.shared.activateFileViewerSelecting(hechos) } else if let s = salida { NSWorkspace.shared.open(URL(fileURLWithPath: s)) }
    }
    @objc private func pararTodo() { cancelada = true; motor?.parar() }
    func windowWillClose(_ n: Notification) { if !acabado { pararTodo() }; alCerrar(self) }

    func numberOfRows(in t: NSTableView) -> Int { filas.count }
    func tableViewSelectionDidChange(_ n: Notification) { actualizar() }
    func tableView(_ t: NSTableView, viewFor k: NSTableColumn?, row: Int) -> NSView? {
        guard let k = k else { return nil }
        let r = filas[row], v: NSTableCellView
        if let x = t.makeView(withIdentifier: k.identifier, owner: nil) as? NSTableCellView { v = x } else {
            v = NSTableCellView(); v.identifier = k.identifier
            let c = NSTextField(labelWithString: ""); c.lineBreakMode = .byTruncatingTail; c.translatesAutoresizingMaskIntoConstraints = false; v.addSubview(c); v.textField = c
            NSLayoutConstraint.activate([c.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 2), c.trailingAnchor.constraint(equalTo: v.trailingAnchor, constant: -2), c.centerYAnchor.constraint(equalTo: v.centerYAnchor)])
        }
        let s: String
        switch k.identifier.rawValue { case "nombre": s = r.nombre; case "fichero": s = r.fichero; case "origen": s = r.origen; case "letras": s = r.letras; case "kerning": s = r.kerning; default: s = r.texto }
        v.textField?.stringValue = s; v.toolTip = s
        v.textField?.textColor = k.identifier.rawValue == "texto" && r.clase == .mal ? .systemRed : .labelColor
        return v
    }
}
