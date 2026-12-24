import AppKit

let NOMBRE = "FontFly"

final class Programa: NSObject, NSApplicationDelegate {
    private var fuentes: [VentanaFuente] = [], conversiones: [VentanaConvertir] = [], panel: PanelConvertir?, abriendo = 0

    func applicationWillFinishLaunching(_ n: Notification) { menus() }
    func applicationDidFinishLaunching(_ n: Notification) {
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [self] in ofrecerRestos(); if fuentes.isEmpty && conversiones.isEmpty && abriendo == 0 { abrirFuente(nil) } }
    }
    func applicationShouldOpenUntitledFile(_ s: NSApplication) -> Bool { false }
    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows v: Bool) -> Bool { if !v { abrirFuente(nil) }; return true }
    func application(_ a: NSApplication, openFiles f: [String]) {                 // soltar en el icono: un fichero se abre; varios o una carpeta se convierten
        var dir: ObjCBool = false
        if f.count == 1, FileManager.default.fileExists(atPath: f[0], isDirectory: &dir), !dir.boolValue || f[0].lowercased().hasSuffix(".ufo") { abrir(f[0]) }
        else { convertir(Pedido(rutas: f, formatos: Pedido.opciones[max(0, min(4, UserDefaults.standard.integer(forKey: "formato")))].1, salida: Pedido.salidaNormal(f))) }
        a.reply(toOpenOrPrint: .success)
    }
    func applicationShouldTerminate(_ s: NSApplication) -> NSApplication.TerminateReply {
        guard fuentes.contains(where: { $0.fuente.sucia }) else { return .terminateNow }
        func otra() {                                                 // una por una, hasta que no quede nada sin guardar
            guard let v = fuentes.first(where: { $0.fuente.sucia }) else { s.reply(toApplicationShouldTerminate: true); return }
            v.puedeCerrar { if $0 { otra() } else { s.reply(toApplicationShouldTerminate: false) } }
        }
        DispatchQueue.main.async { otra() }; return .terminateLater
    }
    func applicationWillTerminate(_ n: Notification) { conversiones.forEach { $0.close() } }

    // MARK: menús
    private func menus() {
        let m = NSMenu()
        func menu(_ t: String, _ l: [NSMenuItem]) -> NSMenu { let s = NSMenu(title: t); l.forEach(s.addItem); let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""); i.submenu = s; m.addItem(i); return s }
        func op(_ t: String, _ a: Selector?, _ k: String = "", _ mod: NSEvent.ModifierFlags = .command, _ obj: AnyObject? = nil) -> NSMenuItem { let i = NSMenuItem(title: t, action: a, keyEquivalent: k); i.keyEquivalentModifierMask = mod; i.target = obj; return i }
        _ = menu(NOMBRE, [op("Acerca de \(NOMBRE)", #selector(NSApplication.orderFrontStandardAboutPanel(_:))), .separator(), op("Ocultar \(NOMBRE)", #selector(NSApplication.hide(_:)), "h"),
                          op("Ocultar otros", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]), .separator(), op("Salir de \(NOMBRE)", #selector(NSApplication.terminate(_:)), "q")])
        _ = menu("Archivo", [op("Fuente nueva…", #selector(fuenteNueva(_:)), "n", .command, self), op("Abrir…", #selector(abrirFuente(_:)), "o", .command, self), op("Convertir fuente…", #selector(convertirFuente(_:)), "c", [.command, .shift], self), .separator(),
                             op("Cerrar", #selector(NSWindow.performClose(_:)), "w"), op("Guardar", #selector(VentanaFuente.guardarProyecto(_:)), "s"), op("Guardar como…", #selector(VentanaFuente.guardarComo(_:)), "s", [.command, .shift]), op("Datos de la fuente…", #selector(VentanaFuente.datosDeLaFuente(_:)), "d"), op("Exportar…", #selector(exportar(_:)), "e", .command, self)])
        _ = menu("Edición", [op("Deshacer", Selector(("undo:")), "z"), op("Rehacer", Selector(("redo:")), "z", [.command, .shift]), .separator(), op("Cortar", #selector(NSText.cut(_:)), "x"), op("Copiar", #selector(NSText.copy(_:)), "c"), op("Pegar", #selector(NSText.paste(_:)), "v"), op("Eliminar", #selector(Lienzo.delete(_:))), op("Seleccionar todo", #selector(NSText.selectAll(_:)), "a"), .separator(), op("Buscar letra o signo…", #selector(VentanaFuente.buscarLetra(_:)), "f")])
        func tecla(_ k: Int) -> String { String(Character(Unicode.Scalar(k)!)) }
        _ = menu("Letra", [op("Editar letra", #selector(VentanaFuente.editarElegida(_:)), "l"), op("Kerning entre parejas…", #selector(VentanaFuente.abrirKern(_:)), "k"), op("Letra anterior", #selector(VentanaLetra.letraAnterior(_:)), tecla(NSLeftArrowFunctionKey), [.command, .option]),
                           op("Letra siguiente", #selector(VentanaLetra.letraSiguiente(_:)), tecla(NSRightArrowFunctionKey), [.command, .option]), .separator(),
                           op("Montar las letras con acento", #selector(VentanaFuente.montarAcentos(_:)), "m", [.command, .shift]), op("Añadir otra versión de la letra", #selector(VentanaFuente.nuevaVersion(_:)), "a", [.command, .shift]), op("Nueva ligadura…", #selector(VentanaFuente.nuevaLigadura(_:)), "l", [.command, .shift]), op("Quitar la versión o la ligadura", #selector(VentanaFuente.quitarAñadida(_:))), op("Turnar las versiones al escribir", #selector(VentanaFuente.cambiarTurnos(_:))), .separator(), op("Crear otro peso…", #selector(VentanaFuente.otroPeso(_:)), "b", [.command, .shift]), op("Ajustar el grosor del signo", #selector(VentanaLetra.ajustarSigno(_:))), op("Líneas de altura…", #selector(VentanaFuente.lineasDeAltura(_:))), op("Traer dibujo de un fichero…", #selector(VentanaLetra.traerFichero(_:)), "i"), op("Editar suelta", #selector(VentanaLetra.editarSuelta(_:))), .separator(),
                           op("Punto de curva", #selector(VentanaLetra.puntoCurva(_:))), op("Punto de esquina", #selector(VentanaLetra.puntoEsquina(_:))), op("Quitar manejadores", #selector(VentanaLetra.sinManejadores(_:))), .separator(),
                           op("Voltear en horizontal", #selector(VentanaLetra.voltearH(_:))), op("Voltear en vertical", #selector(VentanaLetra.voltearV(_:))), op("Corregir los huecos rellenos", #selector(VentanaLetra.corregirSentido(_:)))])
        _ = menu("Visualización", [op("Encajar en la ventana", #selector(VentanaLetra.encajar(_:)), "0"), op("Ver rellena", #selector(VentanaLetra.verNegro(_:)), "r"), .separator(), op("Acercar", #selector(VentanaFuente.letrasMayores(_:)), "+"), op("Alejar", #selector(VentanaFuente.letrasMenores(_:)), "-")])
        NSApp.windowsMenu = menu("Ventana", [op("Minimizar", #selector(NSWindow.performMiniaturize(_:)), "m"), op("Zoom", #selector(NSWindow.performZoom(_:)))])
        NSApp.mainMenu = m
    }

    // MARK: abrir
    @objc func abrirFuente(_ s: Any?) {
        let p = NSOpenPanel(); p.canChooseDirectories = false; p.allowsMultipleSelection = true; p.treatsFilePackagesAsDirectories = false
        p.message = "Abre una fuente: Type 1 de Mac o de PC, OTF, TTF, WOFF2 o UFO."
        p.canChooseDirectories = true                                  // un UFO es una carpeta
        p.begin { [self] r in
            guard r == .OK else { return }
            for u in p.urls {
                if u.hasDirectoryPath && u.pathExtension.lowercased() != "ufo" { avisar("«\(u.lastPathComponent)» es una carpeta", "Para carpetas enteras usa Archivo → Convertir fuente…") } else { abrir(u.path) }
            }
        }
    }
    func abrir(_ ruta: String, hecho: ((VentanaFuente?) -> Void)? = nil) {
        pedir(["abrir", ruta], "No se puede abrir «\((ruta as NSString).lastPathComponent)»", ruta, hecho)
    }
    private func pedir(_ orden: [String], _ fallo: String, _ ruta: String?, _ hecho: ((VentanaFuente?) -> Void)?) {
        var v: VentanaFuente?, motivo: String?; abriendo += 1
        Motor(orden + ["--carpeta-temporal", NSTemporaryDirectory()], mensaje: { d in
            if d["t"] as? String == "error" { motivo = d["motivo"] as? String } else if let f = Fuente(d), !f.letras.isEmpty { v = VentanaFuente(f) }
        }, fin: { [self] _, e in
            abriendo -= 1
            if let hecho = hecho { hecho(v); return }
            guard let v = v else { avisar(fallo, motivo ?? "El motor no ha contestado. \(e.suffix(300))"); return }
            enseñar(v); if let r = ruta { NSDocumentController.shared.noteNewRecentDocumentURL(URL(fileURLWithPath: r)) }
        })
    }
    @objc func fuenteNueva(_ s: Any?) {
        let a = NSAlert(); a.messageText = "Fuente nueva"; a.informativeText = "Se crea vacía, con el alfabeto latino preparado para dibujar."; a.addButton(withTitle: "Crear"); a.addButton(withTitle: "Cancelar")
        let f = NSTextField(string: "Mi tipografía"), e = NSComboBox(); e.addItems(withObjectValues: ["Regular", "Italic", "Bold", "Bold Italic", "Light", "Medium", "Black"]); e.stringValue = "Regular"
        let g = NSGridView(views: [[NSTextField(labelWithString: "Nombre:"), f], [NSTextField(labelWithString: "Estilo:"), e]]); g.rowSpacing = 8; g.column(at: 0).xPlacement = .trailing; g.rowAlignment = .firstBaseline
        for v in [f, e] { v.widthAnchor.constraint(equalToConstant: 200).isActive = true }; g.frame = NSRect(x: 0, y: 0, width: 280, height: 60); a.accessoryView = g; a.window.initialFirstResponder = f
        guard a.runModal() == .alertFirstButtonReturn else { return }
        let n = f.stringValue.trimmingCharacters(in: .whitespaces), k = e.stringValue.trimmingCharacters(in: .whitespaces)
        crear(n.isEmpty ? "Sin nombre" : n, k.isEmpty ? "Regular" : k)
    }
    // MARK: recuperar
    private func ofrecerRestos() {
        for r in Copia.restos() {
            let f = DateFormatter(); f.locale = Locale(identifier: "es_ES"); f.dateStyle = .long; f.timeStyle = .short
            let a = NSAlert(); a.messageText = "«\(r.nombre)» se quedó sin guardar"; a.informativeText = "FontFly se cerró de golpe. Hay una copia automática del \(f.string(from: r.fecha)). ¿La recupero?"
            a.addButton(withTitle: "Recuperar"); a.addButton(withTitle: "Más tarde"); a.addButton(withTitle: "Descartar"); a.buttons[2].toolTip = "Va a la papelera"
            switch a.runModal() { case .alertFirstButtonReturn: recuperar(r); case .alertThirdButtonReturn: r.descartar(); default: break }
        }
    }
    /// Monta la copia aparte y la abre como trabajo sin guardar. La copia vieja se quita cuando la ventana nueva ya tiene la suya.
    func recuperar(_ r: Copia.Resto, hecho: ((VentanaFuente?) -> Void)? = nil) {
        let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("tipografia-" + UUID().uuidString), u = dir.appendingPathComponent(r.ps + ".ufo"); var mal: String?
        func fallo(_ m: String) { abriendo -= 1; if let hecho = hecho { print("FALLO:", m); hecho(nil) } else { avisar("No se puede recuperar «\(r.nombre)»", m + "\n\nLa copia sigue en su sitio: \(r.dir.path)") } }
        abriendo += 1
        do { try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true) } catch { fallo(error.localizedDescription); return }
        Motor(["guardar", r.base.path, r.datos.path, u.path], mensaje: { if $0["t"] as? String == "error" { mal = $0["motivo"] as? String } }, fin: { [self] bien, e in
            guard bien, mal == nil else { fallo(mal ?? "El motor no ha contestado. \(e.suffix(300))"); return }
            pedir(["abrir", u.path], "", nil) { [self] v in
                guard let v = v else { fallo("No se ha podido abrir."); return }
                abriendo -= 1; v.recuperada(r.destino); if !Prueba.activa { enseñar(v) }
                v.copia.hacer { if $0 { try? FileManager.default.removeItem(at: r.dir) }; hecho?(v) }
            }
        })
    }
    /// Otro peso: parte del proyecto que se le da y abre el resultado como fuente aparte, sin guardar.
    func crearPeso(_ base: String, _ cambios: [String: Any], hecho: @escaping (VentanaFuente?, String?) -> Void) {
        let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("tipografia-" + UUID().uuidString), j = dir.appendingPathComponent("cambios.json"), u = dir.appendingPathComponent("Peso.ufo"); var mal: String?
        do { try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true); try JSONSerialization.data(withJSONObject: cambios).write(to: j) } catch { hecho(nil, error.localizedDescription); return }
        Motor(["guardar", base, j.path, u.path], mensaje: { if $0["t"] as? String == "error" { mal = $0["motivo"] as? String } }, fin: { [self] bien, e in
            guard bien, mal == nil else { hecho(nil, mal ?? "El motor no ha contestado. \(e.suffix(300))"); return }
            pedir(["abrir", u.path], "", nil) { [self] v in guard let v = v else { hecho(nil, "No se ha podido abrir."); return }; v.recuperada(""); if !Prueba.activa { enseñar(v) }; hecho(v, nil) }
        })
    }
    func crear(_ familia: String, _ estilo: String, hecho: ((VentanaFuente?) -> Void)? = nil) { pedir(["nueva", "--familia=" + familia, "--estilo=" + estilo], "No se puede crear la fuente", nil, hecho) }
    private func enseñar(_ v: VentanaFuente) {
        fuentes.append(v); NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: v.window, queue: .main) { [weak self, weak v] _ in self?.fuentes.removeAll { $0 === v } }
        colocar(v.window!); v.showWindow(nil)
    }
    private var punto = NSPoint.zero
    private func colocar(_ w: NSWindow) { if punto == .zero { w.center() }; punto = w.cascadeTopLeft(from: punto) }

    // MARK: convertir y exportar
    @objc func convertirFuente(_ s: Any?) { let p = PanelConvertir(); panel = p; p.pedir { [self] in convertir($0); panel = nil } }
    func convertir(_ p: Pedido) {
        let v = VentanaConvertir(p); conversiones.append(v)
        v.alAbrir = { [weak self] in self?.abrir($0) }; v.alCerrar = { [weak self] x in self?.conversiones.removeAll { $0 === x } }
        colocar(v.window!); v.showWindow(nil); v.empezar()
    }
    private var delante: VentanaFuente? { let c = NSApp.mainWindow?.windowController; return c as? VentanaFuente ?? (c as? VentanaLetra)?.madre ?? (c as? VentanaKern)?.madre }
    @objc func exportar(_ s: Any?) {
        guard let v = delante, let w = NSApp.mainWindow else { return }
        let original = v.fuente.fichero, x = PanelConvertir(); panel = x
        let p = NSOpenPanel(); p.canChooseFiles = false; p.canChooseDirectories = true; p.canCreateDirectories = true; p.prompt = "Exportar aquí"; p.message = "Elige dónde guardar «\(v.fuente.nombre)». Se crea una carpeta nueva."
        p.accessoryView = x.soloFormato(); p.isAccessoryViewDisclosed = true
        p.beginSheetModal(for: w) { [self] r in
            panel = nil; guard r == .OK, let u = p.url else { return }
            // sin cambios, un OTF o TTF se exporta tal cual, con todo lo suyo; con cambios, desde el proyecto
            let como = { (ruta: String) in self.convertir(Pedido(rutas: [ruta], formatos: Pedido.opciones[x.formato.indexOfSelectedItem].1, salida: u.appendingPathComponent(v.fuente.nombre.replacingOccurrences(of: "/", with: "-")).path)) }
            if v.fuente.version == 0, let e = ["otf", "ttf", "woff", "woff2"].first(where: { original.lowercased().hasSuffix("." + $0) }), !e.isEmpty { como(original); return }
            if v.fuente.proyecto == nil { como(original); return }
            v.volcar { p, e in if let p = p { como(p) } else { self.avisar("No se puede exportar", e ?? "") } }
        }
    }
    private func avisar(_ t: String, _ m: String) { let a = NSAlert(); a.messageText = t; a.informativeText = m; a.runModal() }
}
extension Programa: NSMenuItemValidation {
    func validateMenuItem(_ m: NSMenuItem) -> Bool { m.action != #selector(exportar(_:)) || delante != nil }
}

setvbuf(stdout, nil, _IOLBF, 0)
let app = NSApplication.shared, programa = Programa()
if CommandLine.arguments.count > 2, CommandLine.arguments[1] == "--prueba" { Prueba.empezar(Array(CommandLine.arguments[2...]), programa) }
else if CommandLine.arguments.count > 2, CommandLine.arguments[1] == "--prueba-letra" { Prueba.letra(Array(CommandLine.arguments[2...]), programa) }
else if CommandLine.arguments.count > 3, CommandLine.arguments[1] == "--prueba-copia" { Prueba.copia(Array(CommandLine.arguments[2...]), programa) }
else { app.setActivationPolicy(.regular); app.delegate = programa }
app.run()
