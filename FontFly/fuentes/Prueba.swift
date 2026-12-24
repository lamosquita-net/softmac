import AppKit

/// Prueba sin ventanas a la vista: carga las ventanas de verdad, las dibuja en una imagen y sale.
///   programa --prueba CARPETA_DE_IMAGENES FUENTE_PARA_ABRIR [COSAS_PARA_CONVERTIR ...]
enum Prueba {
    static var vivas: [AnyObject] = [], activa = false

    static func foto(_ w: NSWindow, _ r: String) {
        w.appearance = NSAppearance(named: .aqua); let v = w.contentView!; v.wantsLayer = false; v.layoutSubtreeIfNeeded(); v.display()
        guard let b = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { return print("sin imagen") }
        v.cacheDisplay(in: v.bounds, to: b)
        let f = NSImage(size: v.bounds.size); f.lockFocus(); NSColor(white: 0.925, alpha: 1).setFill(); v.bounds.fill(); b.draw(in: v.bounds, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: false, hints: nil); f.unlockFocus()
        guard let t = f.tiffRepresentation, let b = NSBitmapImageRep(data: t) else { return print("sin imagen") }
        try! b.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: r)); print("imagen", r)
    }

    static func empezar(_ a: [String], _ p: Programa) {
        activa = true; Copia.raiz = URL(fileURLWithPath: a[0] + "/Sin guardar"); NSApp.setActivationPolicy(.prohibited); p.applicationWillFinishLaunching(Notification(name: .init("prueba")))
        print("menú Archivo:", NSApp.mainMenu!.item(at: 1)!.submenu!.items.map(\.title).joined(separator: " | "))
        DispatchQueue.main.asyncAfter(deadline: .now() + 120) { print("FALLO: tarda demasiado"); exit(2) }
        p.abrir(a[1]) { v in
            guard let v = v else { print("FALLO: no se abre", a[1]); exit(1) }
            vivas.append(v); let f = v.fuente
            print("abierta:", f.nombre, "·", f.origen, "·", f.letras.count, "letras · con dibujo:", f.letras.filter { !$0.dibujo.isEmpty }.count)
            v.tabla.recolocar(); v.tabla.insertText("a"); let x = v.tabla.elegida; v.tabla.moveRight(nil); v.tabla.moveLeft(nil)
            print("escribir «a» lleva a:", f.letras[x].nombre, "· ida y vuelta:", v.tabla.elegida == x)
            foto(v.window!, a[0] + "/fuente.png"); v.letrasMayores(nil); v.letrasMayores(nil); foto(v.window!, a[0] + "/fuente-mayor.png")
            guard a.count > 2 else { exit(0) }
            let c = VentanaConvertir(Pedido(rutas: Array(a[2...]), formatos: ["otf"], salida: a[0] + "/Convertidas")); vivas.append(c)
            c.alAcabar = { c in
                print("convertidas:", c.filas.filter { $0.clase != .mal }.count, "· sin convertir:", c.filas.filter { $0.clase == .mal }.count, "· ficheros hechos:", c.filas.flatMap(\.hechos).filter(FileManager.default.fileExists(atPath:)).count)
                foto(c.window!, a[0] + "/convertir.png")
                let o = PanelConvertir().opciones(); print("opciones del panel:", o.subviews.count > 0); exit(0)
            }
            c.empezar()
        }
    }

    // MARK: editor de letras
    ///   programa --prueba-letra CARPETA [FUENTE]
    static func letra(_ a: [String], _ p: Programa) {
        activa = true; Copia.raiz = URL(fileURLWithPath: a[0] + "/Sin guardar"); NSApp.setActivationPolicy(.prohibited); p.applicationWillFinishLaunching(Notification(name: .init("prueba")))
        for m in NSApp.mainMenu!.items { print("menú", m.title + ":", m.submenu!.items.map(\.title).filter { !$0.isEmpty }.joined(separator: " | ")) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 100) { print("FALLO: tarda demasiado"); exit(2) }
        if a.count > 1 { p.abrir(a[1]) { v in guard let v = v else { print("FALLO: no se abre"); exit(1) }; vivas.append(v); abierta(a[0], v, p) } }
        else { p.crear("Prueba", "Regular") { v in guard let v = v else { print("FALLO: no se crea"); exit(1) }; vivas.append(v); nueva(a[0], v, p) } }
    }
    static var malas = 0
    static func ver(_ t: String, _ si: Bool, _ dato: Any = "") { if !si { malas += 1 }; print(si ? "bien " : "FALLO", t, dato) }
    static func vuelta() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.03)) }
    static func raton(_ l: Lienzo, _ t: NSEvent.EventType, _ q: CGPoint, _ m: NSEvent.ModifierFlags = [], _ n: Int = 1) {
        let e = NSEvent.mouseEvent(with: t, location: l.convert(l.enPantalla(q), to: nil), modifierFlags: m, timestamp: 0, windowNumber: l.window!.windowNumber, context: nil, eventNumber: 0, clickCount: n, pressure: 1)!
        switch t { case .leftMouseDown: l.mouseDown(with: e); case .leftMouseDragged: l.mouseDragged(with: e); default: l.mouseUp(with: e) }
    }
    static func arrastrar(_ l: Lienzo, _ a: CGPoint, _ b: CGPoint, _ m: NSEvent.ModifierFlags = []) {
        raton(l, .leftMouseDown, a, m); raton(l, .leftMouseDragged, a + (b - a) * 0.5, m); raton(l, .leftMouseDragged, b, m); raton(l, .leftMouseUp, b, m); vuelta()
    }
    static func clic(_ l: Lienzo, _ a: CGPoint, _ n: Int = 1, _ m: NSEvent.ModifierFlags = []) { raton(l, .leftMouseDown, a, m, n); raton(l, .leftMouseUp, a, m, n); vuelta() }
    static func escribir(_ e: VentanaLetra, _ k: String, _ v: String) { let f = e.casillas[k]!; f.stringValue = v; e.escrita(f); vuelta() }

    /// Un PDF como los de Illustrator: movido, con recorte y con relleno y trazo.
    static func pdf(_ r: CGPath, linea: Bool = false) -> Data {
        let m = NSMutableData(); var caja = CGRect(x: 0, y: 0, width: 600, height: 600); let c = CGContext(consumer: CGDataConsumer(data: m)!, mediaBox: &caja, nil)!
        c.beginPDFPage(nil); c.addRect(CGRect(x: 0, y: 0, width: 590, height: 590)); c.clip(); c.translateBy(x: 60, y: 80); c.scaleBy(x: 0.5, y: 0.5); c.addPath(r); c.drawPath(using: linea ? .stroke : .fill); c.endPDFPage(); c.closePDF(); return m as Data
    }
    static func rosco() -> CGPath { let r = CGMutablePath(); r.addEllipse(in: CGRect(x: 0, y: 0, width: 200, height: 240)); r.addEllipse(in: CGRect(x: 50, y: 40, width: 100, height: 160)); return r }       // los dos giran igual, a propósito

    static func nueva(_ dir: String, _ v: VentanaFuente, _ p: Programa) {
        let f = v.fuente, pb = NSPasteboard(name: .init("local.fontfly.prueba")), un = v.deshacer; un.groupsByEvent = false; vuelta()
        v.editar(f.indice("o")!); let e = v.editor!, l = e.lienzo; e.window!.contentView!.layoutSubtreeIfNeeded(); l.ajustar()
        pb.clearContents(); pb.setData(pdf(rosco()), forType: .pdf); e.pegar(desde: pb); vuelta()
        let b = l.dibujo.caja; ver("pegar de PDF", l.dibujo.c.count == 2 && abs(b.height - 500) < 1 && b.minY == 0 && b.minX == 50, b); ver("ancho con espacios", abs(l.dibujo.ancho - (b.width + 100)) <= 1, l.dibujo.ancho)
        ver("el hueco gira al revés", l.dibujo.c[0].area * l.dibujo.c[1].area < 0); ver("puntos de curva", l.dibujo.c.allSatisfy { $0.cerrado && $0.n.count == 4 && $0.n.allSatisfy(\.suave) }, l.dibujo.puntos); ver("elegido lo pegado", l.sel.count == 8 && l.util == .mover)
        foto(e.window!, dir + "/pegada.png")
        // mover y escalar
        arrastrar(l, CGPoint(x: b.minX + 20, y: 250), CGPoint(x: b.minX + 57, y: 281)); ver("mover", abs(l.dibujo.caja.minX - 87) < 1 && abs(l.dibujo.caja.minY - 31) < 1, l.dibujo.caja)
        un.undo(); vuelta(); ver("deshacer", l.dibujo.caja == b && f.letras[e.indice].dibujo.boundingBoxOfPath == b, un.redoMenuItemTitle); un.redo(); vuelta(); ver("rehacer", abs(l.dibujo.caja.minX - 87) < 1); un.undo(); vuelta()
        let esc = f.escala!; arrastrar(l, CGPoint(x: b.maxX, y: b.maxY), CGPoint(x: b.maxX * 1.2, y: 600), [.shift, .control])
        let g = l.dibujo.caja; ver("escalar con proporción", abs(g.width / g.height - b.width / b.height) < 0.01 && g.height > 590, g); ver("recuerda el tamaño para lo siguiente", abs(f.escala! / esc - g.height / b.height) < 0.01, f.escala!)
        for (n, de, a, k) in [("arriba", CGPoint(x: g.midX, y: g.maxY), CGPoint(x: g.midX, y: g.maxY + 60), 1), ("derecha", CGPoint(x: g.maxX, y: g.midY), CGPoint(x: g.maxX + 60, y: g.midY), 2), ("abajo", CGPoint(x: g.midX, y: g.minY), CGPoint(x: g.midX, y: g.minY - 60), 3)] {
            arrastrar(l, de, a, [.shift, .control]); let z = l.dibujo.caja, prop = abs(z.width / z.height - g.width / g.height) < 0.02
            ver("con proporción desde el lado de \(n)", prop && (k == 2 ? abs(z.midY - g.midY) < 1.1 && abs(z.minX - g.minX) < 1.1 : abs(z.midX - g.midX) < 1.1 && abs(k == 1 ? z.minY - g.minY : z.maxY - g.maxY) < 1.1), z); un.undo(); vuelta()
        }
        arrastrar(l, CGPoint(x: g.midX, y: g.maxY), CGPoint(x: g.midX, y: g.maxY + 40), [.shift, .control, .option]); ver("y con Opción, desde el centro", abs(l.dibujo.caja.midX - g.midX) < 1.1 && abs(l.dibujo.caja.midY - g.midY) < 1.1, l.dibujo.caja); un.undo(); vuelta()
        arrastrar(l, CGPoint(x: g.maxX, y: g.midY), CGPoint(x: g.maxX + 80, y: g.midY)); ver("estirar solo el ancho", abs(l.dibujo.caja.width - g.width - 80) < 2 && l.dibujo.caja.height == g.height); un.undo(); vuelta()
        escribir(e, "h", "520"); ver("escribir el alto", abs(l.dibujo.caja.height - 520) < 1, l.dibujo.caja); escribir(e, "y", "-10"); ver("escribir la Y", l.dibujo.caja.minY == -10)
        // puntos y manejadores
        l.util = .puntos; let c0 = l.dibujo.c[0], n0 = c0.n[0]; clic(l, n0.p); ver("elegir un punto", l.sel == [.init(c: 0, i: 0)], n0.p)
        let h = n0.luego!, d = CGPoint(x: h.x == n0.p.x ? 30 : 0, y: h.x == n0.p.x ? 0 : 30); arrastrar(l, h, h + d); let n1 = l.dibujo.c[0].n[0], u = n1.luego! - n1.p, w = n1.antes! - n1.p
        ver("mover un manejador, el otro lo sigue", (n1.luego! - (h + d)).largo < 1.5 && abs(u.x * w.y - u.y * w.x) < 0.02 * u.largo * w.largo && n1.p == n0.p, n1.antes!); foto(e.window!, dir + "/puntos.png")
        arrastrar(l, n1.luego!, h, .option); ver("con Opción, el otro se queda", l.dibujo.c[0].n[0].antes == n1.antes && !l.dibujo.c[0].n[0].suave)
        let pz = l.dibujo.c[0].n[2].p; arrastrar(l, pz, pz + CGPoint(x: 17, y: 33), .control); ver("mover un punto con sus manejadores", (l.dibujo.c[0].n[2].p - pz - CGPoint(x: 17, y: 33)).largo < 1.5, l.dibujo.c[0].n[2].p)
        let me = l.dibujo.c[0].punto(1, 0.5); arrastrar(l, me, me + CGPoint(x: 25, y: 25), .control); let dist = l.dibujo.c[0].cerca(me + CGPoint(x: 25, y: 25))!.dist; ver("tirar de la curva", dist < 3, dist)
        let ruta0 = l.dibujo.ruta; l.util = .pluma; clic(l, l.dibujo.c[0].punto(3, 0.4)); let v0 = Dibujo(ruta0, ancho: 0).c[0], desv = (0..<40).map { l.dibujo.c[0].cerca(v0.punto($0 / 10, CGFloat($0 % 10) / 10))!.dist }.max()!
        ver("añadir un punto sin cambiar la forma", l.dibujo.c[0].n.count == 5 && desv < 1.1, desv)
        l.util = .puntos; let np = l.dibujo.c[0].n.first { n in !Dibujo(ruta0, ancho: 0).c[0].n.contains { ($0.p - n.p).largo < 0.5 } }!; clic(l, np.p); l.deleteBackward(nil); vuelta(); ver("borrar un punto", l.dibujo.c[0].n.count == 4)
        clic(l, l.dibujo.c[1].n[1].p, 2); ver("doble clic: de curva a esquina", !l.dibujo.c[1].n[1].suave)
        // pluma
        e.ir(f.indice("l")!); l.util = .pluma
        for q in [CGPoint(x: 100, y: 0), CGPoint(x: 180, y: 0), CGPoint(x: 180, y: 700)] { clic(l, q) }; arrastrar(l, CGPoint(x: 140, y: 740), CGPoint(x: 100, y: 740)); clic(l, CGPoint(x: 100, y: 700)); clic(l, CGPoint(x: 100, y: 0))
        ver("dibujar con la pluma", l.dibujo.c.count == 1 && l.dibujo.c[0].cerrado && l.dibujo.c[0].n.count == 5 && l.dibujo.c[0].n[3].luego != nil, l.dibujo.c.map(\.n.count)); foto(e.window!, dir + "/pluma.png")
        // espacios
        escribir(e, "izq", "60"); escribir(e, "der", "70"); let k = l.dibujo.caja; ver("espacios escritos", k.minX == 60 && l.dibujo.ancho - k.maxX == 70, l.dibujo.ancho); let an = l.dibujo.ancho
        l.util = .mover; l.seleccionar([]); arrastrar(l, CGPoint(x: an, y: 780), CGPoint(x: an + 40, y: 780)); ver("tirar del margen derecho", abs(l.dibujo.ancho - an - 40) <= 1, l.dibujo.ancho)
        arrastrar(l, CGPoint(x: 0, y: 780), CGPoint(x: -20, y: 780)); ver("tirar del margen izquierdo", abs(l.dibujo.caja.minX - 80) <= 1 && abs(l.dibujo.ancho - an - 60) <= 1, l.dibujo.caja.minX)
        // otras formas de traer
        e.ir(f.indice("H")!); pb.clearContents(); pb.setString("%!PS-Adobe-3.0\r%%EndSetup\r0 0 m\r0 100 L\r20 100 L\r20 60 l\r60 60 L\r60 100 L\r80 100 L\r80 0 L\r60 0 L\r60 40 L\r20 40 L\r20 0 L\r0 0 L\rf\r%%EOF\r", forType: .init("com.adobe.illustrator.aicb"))
        e.pegar(desde: pb); vuelta(); ver("formato antiguo de Illustrator", l.dibujo.c.count == 1 && l.dibujo.c[0].n.count == 12 && l.dibujo.c[0].area > 0, "\(l.dibujo.c.first?.n.count ?? 0) puntos, escala \(f.escala!)")
        ver("entra a la misma escala", abs(l.dibujo.caja.height - 100 * f.escala!) <= 1, l.dibujo.caja.height)
        let cop = NSPasteboard(name: .init("local.fontfly.prueba2")); l.copiar(a: cop); ver("copiar lleva PDF para Illustrator", (cop.types ?? []).contains(.pdf) && LectorPDF.leer(cop.data(forType: .pdf)!).map { Dibujo($0.ruta, ancho: 0).puntos } == 12)
        e.ir(f.indice("I")!); e.pegar(desde: cop); vuelta(); ver("pegar lo nuestro, igual", l.dibujo.puntos == 12)
        pb.clearContents(); pb.setData(pdf(rosco(), linea: true), forType: .pdf); e.ir(f.indice("O")!); e.pegar(desde: pb); vuelta()
        // B con dos huecos: uno gira mal y además está sin cerrar
        let be = CGMutablePath(); be.addRect(CGRect(x: 0, y: 0, width: 400, height: 700)); be.addEllipse(in: CGRect(x: 100, y: 80, width: 200, height: 220))
        var ab = Dibujo(CGPath(ellipseIn: CGRect(x: 100, y: 400, width: 200, height: 220), transform: nil), ancho: 0); ab.c[0].cerrado = false; be.addPath(ab.ruta)
        pb.clearContents(); pb.setData(pdf(be), forType: .pdf); e.ir(f.indice("B")!); e.pegar(desde: pb); vuelta(); let bb = l.dibujo.caja
        func negra(_ y: CGFloat) -> Bool { l.dibujo.ruta.contains(CGPoint(x: bb.midX, y: bb.minY + bb.height * y), using: .winding) }
        ver("B con sus dos huecos", l.dibujo.c.count == 3 && l.dibujo.c.allSatisfy(\.cerrado) && !negra(0.27) && !negra(0.73) && negra(0.5) && negra(0.05)); foto(e.window!, dir + "/dos-huecos.png")
        ver("la línea de mayúsculas no se mueve", f.mayuscula == 700 && f.equis == 500, "\(f.mayuscula) \(f.equis)"); ver("vecinas ya dibujadas", !e.tira.letras.isEmpty && e.tira.letras.allSatisfy { !f.letras[$0].dibujo.isEmpty }, e.tira.letras.map { Tabla.rotulo(f.letras[$0]) }.joined())
        e.ir(f.indice("H")!); let hh = l.dibujo.caja; l.util = .mover; l.selectAll(nil); escribir(e, "h", "655"); ver("cambiar la H no mueve la línea", f.mayuscula == 700 && hh.height != 655 && l.dibujo.caja.height == 655); un.undo(); vuelta()
        v.ponerLineas((820, 710, 480, -210)); vuelta(); ver("cambiar las líneas", f.mayuscula == 710 && f.bajo == -210); un.undo(); vuelta(); ver("deshacer las líneas", f.mayuscula == 700 && f.alto == 800); un.redo(); vuelta(); e.ir(f.indice("B")!)
        l.hacer("Estropear") { $0.c[2].girar() }; vuelta(); let rota = negra(0.73); l.corregirSentido(); vuelta(); ver("corregir los huecos", rota && !negra(0.73) && !negra(0.27))
        pb.clearContents(); pb.setString("<svg xmlns='http://www.w3.org/2000/svg'><g transform='translate(5 5)'><path d='M0 0h50v70h-50z'/></g></svg>", forType: .string); e.ir(f.indice("x")!); e.pegar(desde: pb)
        pb.releaseGlobally(); cop.releaseGlobally()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ver("SVG", l.dibujo.puntos == 4, l.dibujo.caja); e.ir(f.indice("o")!); e.palabra.stringValue = "olo Hol"; NotificationCenter.default.post(name: NSControl.textDidChangeNotification, object: e.palabra); l.util = .puntos; e.controlTextDidChange(Notification(name: .init("x"), object: e.palabra)); foto(e.window!, dir + "/palabra.png")
            l.negro = true; foto(e.window!, dir + "/rellena.png"); foto(v.window!, dir + "/tabla.png")
            signos(dir, v); acentos(dir, v); buscar(dir, v); kern(dir, v, a: "H", b: "I", fuera: "l"); versiones(dir, v, "o", "l", "Prueba")
            // deshacer todo y rehacerlo
            let fin = f.letras.map { Dibujo($0.dibujo, ancho: $0.ancho).ordenes }; var pasos = 0; while un.canUndo { un.undo(); pasos += 1 }; let nada = f.letras.allSatisfy { $0.fuera || $0.dibujo.isEmpty } && f.familia == "Prueba", sinKern = f.kern.isEmpty; while un.canRedo { un.redo() }
            ver("deshacer todo y rehacerlo", nada && sinKern && !f.kern.isEmpty && fin == f.letras.map { Dibujo($0.dibujo, ancho: $0.ancho).ordenes }, "\(pasos) pasos")
            let u = URL(fileURLWithPath: dir + "/Prueba.ufo"); ver("hay cambios sin guardar", f.sucia)
            v.guardar(en: u, propio: false) { si in
                ver("guardar", si && !f.sucia && !f.hayCambios); e.ir(f.indice("l")!); escribir(e, "der", "99"); ver("otro cambio", f.sucia)
                v.guardar(en: u, propio: true) { si in
                    ver("guardar encima", si); let restos = (try? FileManager.default.contentsOfDirectory(atPath: dir))?.filter { $0.hasPrefix(".fontfly") || $0.contains("anterior") } ?? ["?"]; ver("sin restos al lado", restos.isEmpty, restos)
                    p.abrir(u.path) { w in
                        guard let w = w else { print("FALLO: no se vuelve a abrir"); exit(1) }; vivas.append(w); let z = w.fuente
                        let dif = f.letras.indices.filter { i in z.letras[i].ancho != f.letras[i].ancho || Dibujo(z.letras[i].dibujo, ancho: 0).ordenes != Dibujo(f.letras[i].dibujo, ancho: 0).ordenes }; ver("al abrirla está igual", dif.isEmpty, dif.map { f.letras[$0].nombre })
                        ver("el kerning está igual", mismoKern(f, z), z.kern.count); ver("recuerda las líneas", z.mayuscula == 710 && z.equis == 480 && z.alto == 820 && z.bajo == -210, "\(z.alto) \(z.mayuscula) \(z.equis) \(z.bajo)"); ver("recuerda la escala", z.escala == f.escala)
                        let c = VentanaConvertir(Pedido(rutas: [u.path], formatos: ["otf", "ttf", "woff2"], salida: dir + "/Exportada")); vivas.append(c)
                        c.alAcabar = { c in ver("exportar", c.filas.first?.hechos.count == 3, c.filas.first?.texto ?? ""); escritas(c.filas.first!.hechos, z, "o", "l"); pesos(dir, w) }; c.empezar()
                    }
                }
            }
        }
    }

    // MARK: signos
    static func signos(_ dir: String, _ v: VentanaFuente) {
        let f = v.fuente, un = v.deshacer, e = v.editor!, l = e.lienzo, pb = NSPasteboard(name: .init("local.fontfly.prueba3")), t = f.trazos!.v, esc = f.escala!
        func pega(_ c: Unicode.Scalar, _ r: CGPath) { pb.clearContents(); pb.setData(pdf(r), forType: .pdf); e.ir(f.indice(c)!); e.pegar(desde: pb); vuelta() }
        func gr() -> CGFloat { var d = l.dibujo; d.orientar(); return d.grosor }; let k = t / esc * 2      // en la prueba, lo copiado llega a la mitad
        pega(".", CGPath(ellipseIn: CGRect(x: 0, y: 0, width: k, height: k), transform: nil)); ver("el punto entra más fino que las letras", abs(gr() - t * 0.85) < 2 && l.dibujo.caja.minY == 0 && l.dibujo.caja.minX == 50, "\(gr()) de \(t)"); foto(e.window!, dir + "/signo.png")
        un.undo(); vuelta(); ver("deshacer lo deja como venía", abs(gr() - t) < 2, gr()); e.ajustarSigno(nil); vuelta(); ver("ajustar", abs(gr() - t * 0.85) < 2, gr())
        l.util = .mover; l.selectAll(nil); escribir(e, "h", VentanaLetra.t(l.dibujo.caja.height * 2)); ver("agrandar un signo no cambia el tamaño de las letras", f.escala == esc)
        pega("-", CGPath(rect: CGRect(x: 0, y: 0, width: k * 4, height: k), transform: nil)); ver("el guion, solo de alto", abs(l.dibujo.caja.height - t * 0.85) < 2 && abs(l.dibujo.caja.width - t * 4) < 3, l.dibujo.caja)
        let ex = CGMutablePath(); ex.addRect(CGRect(x: 0, y: k * 2, width: k, height: k * 6)); ex.addRect(CGRect(x: 0, y: 0, width: k, height: k)); pega("!", ex); ver("la exclamación, con su altura", abs(l.dibujo.caja.height - t * 8) < 3 && abs(l.dibujo.caja.width - t * 0.85) < 2, l.dibujo.caja)
        f.signos = 0; pega("·", CGPath(ellipseIn: CGRect(x: 0, y: 0, width: k, height: k), transform: nil)); ver("sin ajuste, como viene", abs(gr() - t) < 2, gr()); f.signos = 0.8; pb.releaseGlobally()
    }

    // MARK: pesos
    static func pesos(_ dir: String, _ v: VentanaFuente) {
        let f = v.fuente, t = f.trazos!, antes = resumen(f); v.otroPeso(nil); let w = v.pesos!; w.nombre.stringValue = "Light"; w.elegir("Light"); foto(w.window!, dir + "/peso-light.png"); w.nombre.stringValue = f.estilo.hasPrefix("Bold") ? "Black" : "Bold"; w.elegir("Bold"); foto(w.window!, dir + "/peso-bold.png")
        w.crearla { n in
            guard let n = n else { ver("crear el peso", false); print("fallos:", malas); exit(1) }; vivas.append(n); let z = n.fuente, u = z.trazos!
            ver("se llama como toca", z.estilo.hasPrefix(w.nombre.stringValue) && z.familia == f.familia, z.nombre + " · " + z.ps); ver("los trazos engordan", abs(u.v / t.v - 1.55) < 0.06, "\(t) → \(u)"); ver("la de partida no cambia", resumen(f) == antes); ver("está sin guardar", z.sucia && z.fichero.isEmpty)
            func cj(_ q: Fuente, _ c: Unicode.Scalar) -> CGRect? { q.indice(c).flatMap { q.letras[$0].dibujo.isEmpty ? nil : q.letras[$0].dibujo.boundingBoxOfPath } }
            let alt = "HEnxoOlp".unicodeScalars.compactMap { c in cj(f, c).flatMap { a in cj(z, c).map { (c, $0.minY - a.minY, $0.maxY - a.maxY) } } }; ver("las alturas se conservan", alt.allSatisfy { abs($0.1) < f.em * 0.015 && abs($0.2) < f.em * 0.015 }, alt)
            let otros = zip(f.letras, z.letras).filter { $0.puntos != $1.puntos }.map { "\($0.nombre) \($0.puntos)→\($1.puntos)" }; ver("mismos puntos, salvo alguno que acabe encima de otro", otros.count <= f.letras.count / 25, otros); ver("las compuestas siguen siéndolo", f.letras.filter { $0.piezas.count > 1 }.count == z.letras.filter { $0.piezas.count > 1 }.count, z.letras.filter { !$0.piezas.isEmpty }.count); ver("el kerning pasa", z.kern.count == f.kern.count, z.kern.count); foto(n.window!, dir + "/peso-tabla.png")
            let s = URL(fileURLWithPath: dir + "/Bold.ufo"); n.guardar(en: s, propio: false) { si in
                ver("guardar el peso", si); let c = VentanaConvertir(Pedido(rutas: [s.path], formatos: ["otf", "ttf"], salida: dir + "/Peso")); vivas.append(c)
                c.alAcabar = { c in ver("exportar el peso", c.filas.first?.hechos.count == 2, c.filas.first?.texto ?? ""); let q = f.indice("o").flatMap { f.versiones($0).isEmpty ? nil : 1 } != nil; escritas(c.filas.first!.hechos, z, q ? "o" : "A", q ? "l" : "L"); print("fallos:", malas); exit(malas == 0 ? 0 : 1) }; c.empezar()
            }
        }
    }

    // MARK: versiones, ligaduras y nombre
    static func versiones(_ dir: String, _ v: VentanaFuente, _ x: Unicode.Scalar, _ y: Unicode.Scalar, _ fam: String) {
        let f = v.fuente, un = v.deshacer, i = f.indice(x)!, j = f.indice(y)!, n0 = v.tabla.orden.count, k0 = f.kern, r0 = f.letras.filter { !$0.fuera }.count; un.groupsByEvent = false
        v.tabla.elegir(i); v.nuevaVersion(nil); vuelta(); let e = v.editor!, a = e.indice; ver("otra versión", f.letras[a].nombre == f.letras[i].nombre + ".alt1" && Tabla.rotulo(f.letras[a]) == "\(x) 2" && Dibujo(f.letras[a].dibujo, ancho: 0).ordenes == Dibujo(f.letras[i].dibujo, ancho: 0).ordenes && v.tabla.orden.count == n0 + 1, Nombres.de(f.letras[a]) ?? "")
        ver("va detrás de su letra", v.tabla.orden.firstIndex(of: a) == v.tabla.orden.firstIndex(of: i)! + 1); e.lienzo.hacer("Cambiar") { $0.mover(CGAffineTransform(translationX: 0, y: 12)) }; vuelta(); ver("se edita aparte", f.letras[a].dibujo.boundingBoxOfPath.minY == f.letras[i].dibujo.boundingBoxOfPath.minY + 12)
        v.tabla.elegir(a); v.nuevaVersion(nil); vuelta(); let b = e.indice; ver("y una tercera", f.versiones(i) == [a, b], f.letras[b].nombre); let s = String(x)
        func t(_ q: String) -> [Int] { f.componer(q) }; ver("se turnan", t(s + s + s + s) == [i, a, b, i] && t(s + String(y) + s) == [i, j, a], t(s + s + s + s).map { f.letras[$0].nombre }); v.cambiarTurnos(nil); ver("sin turno, siempre la normal", t(s + s) == [i, i]); v.cambiarTurnos(nil)
        ver("ligadura que ya está o no vale", v.crearLigadura("X") != nil && v.crearLigadura("") != nil); let m = v.crearLigadura(String([Character(y), Character(y)])); vuelta(); let g = e.indice; ver("ligadura", m == nil && Tabla.rotulo(f.letras[g]) == "\(y)\(y)" && t("\(y)\(y)") == [g] && t("\(y)\(y)\(y)") == [g, j], "\(f.letras[g].nombre), ancho \(f.letras[g].ancho)"); ver("no se repite", v.crearLigadura("\(y)\(y)") != nil)
        ver("hereda el kerning", k0.filter { $0.key.a == i && $0.key.b != i }.allSatisfy { f.kern[Par(a: a, b: $0.key.b)] == $0.value } && k0.filter { $0.key.b == j && $0.key.a != j }.allSatisfy { f.kern[Par(a: $0.key.a, b: g)] == $0.value }, f.kern.count)
        e.palabra.stringValue = s + s + s + String(y) + String(y); e.recargar(); foto(e.window!, dir + "/versiones.png"); e.palabra.stringValue = ""; v.tabla.elegir(a); foto(v.window!, dir + "/versiones-tabla.png"); ver("buscarla", Nombres.buscar("ligadura", en: f).contains(g) && Nombres.buscar("versión", en: f).contains(a))
        let k1 = f.kern, antes = v.tabla.orden; v.tabla.elegir(b); e.ir(b); v.quitarAñadida(nil); vuelta(); ver("quitar", f.versiones(i) == [a] && !v.tabla.orden.contains(b) && e.indice != b && t(s + s + s) == [i, a, i]); un.undo(); vuelta(); ver("deshacer la quita", v.tabla.orden == antes && f.kern == k1 && t(s + s + s) == [i, a, b])
        var c = 0; while v.tabla.orden.count > n0, c < 20 { un.undo(); c += 1 }; ver("deshacer lo añadido", v.tabla.orden.count == n0 && f.letras.filter { !$0.fuera }.count == r0 && !f.letras[e.indice].fuera && f.kern == k0, c); for _ in 0..<c { un.redo() }; vuelta(); ver("rehacerlo", v.tabla.orden == antes && f.kern == k1)
        let d0 = f.datos; v.ponerDatos(DatosFuente(familia: "Ñandú Prueba", estilo: d0.estilo, autor: "Quien Sea", copyright: "© Prueba")); ver("cambiar el nombre", v.window!.title.hasPrefix("Ñandú Prueba") && e.window!.title.contains("Ñandú") && f.ps.hasPrefix("NanduPrueba-"), f.ps); un.undo(); ver("deshacer el nombre", f.datos == d0 && v.window!.title.hasPrefix(fam)); un.redo(); vuelta()
    }
    /// Escribe con la fuente exportada, como cualquier programa del Mac, y mira qué letras salen.
    static func escritas(_ rutas: [String], _ f: Fuente, _ x: String, _ y: String) {
        for r in rutas where !r.hasSuffix("woff2") {
            guard let d = (CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: r) as CFURL) as? [CTFontDescriptor])?.first else { ver("se puede usar", false, r); continue }
            let c = CTFontCreateWithFontDescriptor(d, 100, nil), g = CTFontCopyGraphicsFont(c, nil), n = { (k: CFString) in CTFontCopyName(c, k) as String? ?? "" }
            func sale(_ t: String) -> [String] { (CTLineGetGlyphRuns(CTLineCreateWithAttributedString(NSAttributedString(string: t, attributes: [.font: c]))) as! [CTRun]).flatMap { q -> [String] in var v = [CGGlyph](repeating: 0, count: CTRunGetGlyphCount(q)); CTRunGetGlyphs(q, CFRange(), &v); return v.map { g.name(for: $0) as String? ?? "?" } } }
            let mal = [x + x + x + x + x, y + y, x + y + x, y + y + y + x, x + "nnnn" + x, x + "nnnnnnnn" + x].filter { sale($0) != f.componer($0).map { f.letras[$0].nombre } }
            ver("escribir con la exportada", mal.isEmpty, (r as NSString).pathExtension + " " + (mal.isEmpty ? sale(x + x + x + y + y).joined(separator: " ") : mal.map { "\($0): \(sale($0)) ≠ \(f.componer($0).map { f.letras[$0].nombre })" }.joined(separator: "; ")))
            ver("con su nombre", n(kCTFontFamilyNameKey).hasPrefix("Ñandú Prueba") && n(kCTFontDesignerNameKey) == "Quien Sea" && n(kCTFontCopyrightNameKey) == "© Prueba", n(kCTFontFullNameKey) + " · " + n(kCTFontPostScriptNameKey))
        }
    }

    // MARK: buscar
    static func buscar(_ dir: String, _ v: VentanaFuente) {
        let f = v.fuente; func q(_ s: String) -> String { Nombres.buscar(s, en: f).map { Tabla.rotulo(f.letras[$0]) }.joined() }
        for (s, r) in [("acento abierto", "`"), ("Acento Cerrado", "´"), ("grave", "`"), ("dieresis", "¨"), ("euro", "€"), ("eñe", "Ññ"), ("ñ", "ñ"), ("circunflejo", "ˆ"), ("tilde de la eñe", "˜"), ("U+20AC", "€"), ("Aacute", "Á"), ("interrogación", "?¿"), ("arroba", "@"), ("´", "´"), ("a con acento abierto", "Àà")] { let x = q(s); ver("buscar «\(s)»", x.hasPrefix(r), x) }
        ver("lo que no hay", q("zzzz").isEmpty && q("  ").isEmpty); let sin = f.letras.filter { Nombres.de($0) == nil && $0.nombre != ".notdef" }.map(\.nombre); ver("todas tienen nombre", sin.isEmpty, sin)
        v.buscar.stringValue = "acento abierto"; v.controlTextDidChange(Notification(name: .init("x"), object: v.buscar)); ver("lleva hasta él", Tabla.rotulo(f.letras[v.tabla.elegida]) == "`"); foto(v.window!, dir + "/buscar.png")
        let n = Aviso.veces; v.buscar.stringValue = "zzzz"; v.controlTextDidChange(Notification(name: .init("x"), object: v.buscar)); _ = v.control(v.buscar, textView: NSTextView(), doCommandBy: #selector(NSResponder.insertNewline(_:))); ver("si no lo hay, avisa una vez", Aviso.veces == n + 1, Aviso.veces)
        v.buscar.stringValue = "acento abierto"; v.controlTextDidChange(Notification(name: .init("x"), object: v.buscar))
        let t = NSTextView(); _ = v.control(v.buscar, textView: t, doCommandBy: #selector(NSResponder.insertNewline(_:))); ver("Intro, la siguiente", Tabla.rotulo(f.letras[v.tabla.elegida]) == "À"); _ = v.control(v.buscar, textView: t, doCommandBy: #selector(NSResponder.cancelOperation(_:))); ver("Escape la cierra", v.buscar.stringValue.isEmpty)
    }

    // MARK: acentos
    static func acentos(_ dir: String, _ v: VentanaFuente) {
        let f = v.fuente, un = v.deshacer; v.editar(f.indice("a")!); let e = v.editor!, l = e.lienzo
        func rec(_ r: CGRect...) -> [Contorno] { let p = CGMutablePath(); r.forEach { p.addRect($0) }; return Dibujo(p, ancho: 0).c }
        func pon(_ c: Unicode.Scalar, _ w: CGFloat, _ k: [Contorno]) { e.ir(f.indice(c)!); l.hacer("Dibujar") { $0.c = k; $0.ancho = w }; vuelta() }
        func caja(_ c: Unicode.Scalar) -> CGRect { f.letras[f.indice(c)!].dibujo.boundingBoxOfPath }
        e.ir(f.indice("á")!); foto(e.window!, dir + "/acento-falta.png"); pon("a", 500, rec(CGRect(x: 50, y: 0, width: 400, height: 480))); pon("A", 700, rec(CGRect(x: 20, y: 0, width: 660, height: 710))); pon("i", 200, rec(CGRect(x: 60, y: 0, width: 80, height: 480), CGRect(x: 60, y: 560, width: 80, height: 80)))
        pon("´", 300, rec(CGRect(x: 100, y: 550, width: 100, height: 150))); pon("ˆ", 300, rec(CGRect(x: 50, y: 560, width: 200, height: 120))); pon("s", 400, rec(CGRect(x: 40, y: 0, width: 300, height: 480))); pon("c", 400, rec(CGRect(x: 40, y: 0, width: 300, height: 480))); pon("¸", 300, rec(CGRect(x: 100, y: 0, width: 90, height: 160)))
        let n0 = f.letras.map { Dibujo($0.dibujo, ancho: $0.ancho).ordenes }; e.ir(f.indice("š")!); v.montarAcentos(nil); vuelta()
        ver("á: acento centrado y a su altura", caja("á") == CGRect(x: 50, y: 0, width: 400, height: 700) && f.acento(f.indice("á")!) == 1..<2 && f.letras[f.indice("á")!].ancho == 500, caja("á")); ver("Á: sube con la mayúscula", caja("Á").maxY == 700 + 710 - 480, caja("Á").maxY)
        ver("í: sin el punto", caja("í") == CGRect(x: 50, y: 0, width: 100, height: 700) && !caja("ı").isNull && caja("ı").height == 480, caja("í")); ver("š: circunflejo del revés", caja("š").maxY == 680 && f.letras[f.indice("š")!].piezas[1].1.a == -1, caja("š")); ver("ç: cuelga", caja("ç").minY == -160 && caja("ç").maxY == 480, caja("ç"))
        ver("ä: vacía hasta que haya diéresis", f.letras[f.indice("ä")!].dibujo.isEmpty); ver("las que ya estaban no cambian", f.letras.indices.allSatisfy { n0[$0].isEmpty || f.letras[$0].codigos.contains(0x131) || n0[$0] == Dibujo(f.letras[$0].dibujo, ancho: 0).ordenes })
        un.undo(); vuelta(); ver("deshacer el montaje entero", f.letras.map { Dibujo($0.dibujo, ancho: $0.ancho).ordenes } == n0 && f.letras.allSatisfy { $0.piezas.isEmpty }); un.redo(); vuelta(); ver("rehacer el montaje", caja("á").maxY == 700)
        e.ir(f.indice("á")!); foto(e.window!, dir + "/acento-montado.png"); l.moveUpAndModifySelection(nil); l.moveLeft(nil); vuelta(); let q = f.letras[f.indice("á")!].piezas[1].1; ver("flechas mueven el acento", caja("á").maxY == 710 && caja("Á").maxY == 930, q.tx)
        let y0 = q.ty; arrastrar(l, CGPoint(x: 249, y: 640), CGPoint(x: 279, y: 660)); let z = f.letras[f.indice("á")!].piezas[1].1; ver("arrastrar el acento", abs(z.tx - q.tx - 30) <= 1 && abs(z.ty - y0 - 20) <= 1, z.tx - q.tx); un.undo(); vuelta(); ver("deshacer el arrastre", f.letras[f.indice("á")!].piezas[1].1 == q)
        e.ir(f.indice("´")!); escribir(e, "izq", "130"); ver("el espacio del acento no lo corre en á", f.letras[f.indice("á")!].dibujo.boundingBoxOfPath == CGRect(x: 50, y: 0, width: 400, height: 710) && caja("Á").midX == 350 && f.letras[f.indice("Á")!].piezas[1].1.tx == 350 - 180, caja("Á")); un.undo(); vuelta()
        e.ir(f.indice("´")!); l.hacer("Más alto") { $0.mover(CGAffineTransform(translationX: 0, y: 15)) }; vuelta(); ver("si cambia el acento, cambian todas", caja("Á").maxY == 945 && caja("á").maxY == 725)
        e.ir(f.indice("a")!); l.hacer("Más ancha") { $0.c = rec(CGRect(x: 50, y: 0, width: 420, height: 480)) }; vuelta(); ver("si cambia la a, cambia á", caja("á").width == 420)
        pon("¨", 300, rec(CGRect(x: 60, y: 560, width: 60, height: 60), CGRect(x: 180, y: 560, width: 60, height: 60))); e.ir(f.indice("ä")!); e.editarSuelta(nil); vuelta(); ver("montar solo una", f.letras[f.indice("ä")!].piezas.count == 2 && f.letras[f.indice("Ä")!].dibujo.isEmpty, caja("ä"))
        v.montarAcentos(nil); vuelta(); e.ir(f.indice("Ä")!); e.editarSuelta(nil); vuelta(); ver("separar", f.letras[f.indice("Ä")!].piezas.isEmpty && !f.letras[f.indice("Ä")!].dibujo.isEmpty); foto(v.window!, dir + "/acentos-tabla.png")
    }

    // MARK: kerning
    static func mismoKern(_ a: Fuente, _ b: Fuente) -> Bool {
        func n(_ f: Fuente) -> [String: CGFloat] { var r: [String: CGFloat] = [:]; for (p, v) in f.kern { r[f.letras[p.a].nombre + "/" + f.letras[p.b].nombre] = v }; return r }
        return n(a) == n(b)
    }
    static func kern(_ dir: String, _ v: VentanaFuente, a: String, b: String, fuera: String) {
        let f = v.fuente, un = v.deshacer; v.abrirKern(nil); let k = v.kern!, l = k.linea; k.window!.contentView!.layoutSubtreeIfNeeded()
        let p = Par(a: f.indice(a.unicodeScalars.first!)!, b: f.indice(b.unicodeScalars.first!)!), al = Par(a: p.b, b: p.a), v0 = f.kern[p] ?? 0, todo = f.kern
        func raton(_ t: NSEvent.EventType, _ x: CGFloat) { let e = NSEvent.mouseEvent(with: t, location: l.convert(NSPoint(x: x, y: l.bounds.midY), to: nil), modifierFlags: [], timestamp: 0, windowNumber: l.window!.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!; switch t { case .leftMouseDown: l.mouseDown(with: e); case .leftMouseDragged: l.mouseDragged(with: e); default: l.mouseUp(with: e) } }
        k.texto.stringValue = fuera + a + b + fuera; k.escribir(); foto(k.window!, dir + "/kerning-antes.png")
        let x = l.sitios()[2] + 3; raton(.leftMouseDown, x); ver("elegir la pareja", l.elegido == p, f.rotulo(p)); raton(.leftMouseUp, x); ver("un clic no cambia nada", f.kern == todo)
        raton(.leftMouseDown, x); raton(.leftMouseDragged, x - 60 * l.escala); ver("al arrastrar aún no se apunta", f.kern == todo && l.valor(p) == v0 - 60, l.valor(p)); raton(.leftMouseUp, x - 60 * l.escala); vuelta(); ver("arrastrar junta las letras", f.kern[p] ?? 0 == v0 - 60, f.kern[p] ?? 0)
        let hermanas = f.kern.filter { todo[$0.key] != $0.value }; ver("los acentos siguen", hermanas.values.allSatisfy { $0 == v0 - 60 }, hermanas.keys.map(f.rotulo).sorted().joined(separator: " "))
        l.moveLeft(nil); l.moveRightAndModifySelection(nil); vuelta(); ver("flechas", f.kern[p] == v0 - 60 + 9 * f.paso, f.kern[p] ?? 0)
        k.numero.stringValue = "-83,5"; k.escrito(); vuelta(); ver("escribir el número", f.kern[p] == -83.5); k.numero.stringValue = "hola"; k.escrito(); ver("un texto no cambia nada", f.kern[p] == -83.5 && k.numero.stringValue == "-83,5", k.numero.stringValue)
        k.numero.stringValue = "-84"; k.escrito(); vuelta(); k.acentos.state = .off; k.mostrar(al); ver("enseñar otra pareja", l.elegido == al, k.texto.stringValue); let n0 = f.kern.count, tenia = f.kern[al] != nil; k.poner(al, 37, "Cambiar el kerning"); vuelta(); ver("sin acentos cambia solo una", f.kern[al] == 37 && f.kern.count == n0 + (tenia ? 0 : 1))
        k.buscar.stringValue = a + b; k.controlTextDidChange(Notification(name: .init("x"), object: k.buscar)); ver("buscar en la lista", k.pares == [p], k.pares.count); k.buscar.stringValue = ""; k.controlTextDidChange(Notification(name: .init("x"), object: k.buscar)); ver("la lista entera", k.pares.count == f.kern.count, f.kern.count)
        k.texto.stringValue = fuera + a + b + a + fuera; k.escribir(); l.elegir(1); foto(k.window!, dir + "/kerning.png"); foto(v.window!, dir + "/tabla-kerning.png")
        l.deleteBackward(nil); vuelta(); ver("quitar", f.kern[p] == nil); let fin = f.kern
        for _ in 0..<7 { if un.canUndo { un.undo(); if f.kern == todo { break } } }; vuelta(); ver("deshacer el kerning", f.kern == todo); while un.canRedo { un.redo() }; vuelta(); ver("rehacer el kerning", f.kern == fin); un.undo(); vuelta(); ver("vuelve la pareja", f.kern[p] == -84)
    }

    // MARK: copia automática
    ///   programa --prueba-copia CARPETA parar     trabaja, espera la copia y se para de golpe
    ///   programa --prueba-copia CARPETA volver    recupera, compara, guarda y mira que no quede nada
    static func resumen(_ f: Fuente) -> String { f.letras.map { "\($0.nombre) \($0.ancho) \(Dibujo($0.dibujo, ancho: 0).ordenes)" }.joined(separator: "\n") + "\n" + f.kern.map { "\(f.rotulo($0.key)) \($0.value)" }.sorted().joined(separator: "\n") + "\n\(f.mayuscula) \(f.equis)" }
    static func copia(_ a: [String], _ p: Programa) {
        activa = true; Copia.raiz = URL(fileURLWithPath: a[0] + "/Sin guardar"); Copia.espera = 0.5; NSApp.setActivationPolicy(.prohibited); p.applicationWillFinishLaunching(Notification(name: .init("prueba"))); let fm = FileManager.default, u = URL(fileURLWithPath: a[0] + "/Mia.ufo")
        DispatchQueue.main.asyncAfter(deadline: .now() + 60) { print("FALLO: tarda demasiado"); exit(2) }
        func cuadro(_ v: VentanaFuente, _ c: Character, _ w: CGFloat) { v.editar(v.fuente.indice(c.unicodeScalars.first!)!); v.editor!.lienzo.hacer("Dibujar") { $0.c = Dibujo(CGPath(rect: CGRect(x: 50, y: 0, width: w, height: 700), transform: nil), ancho: 0).c; $0.ancho = w + 100 } }
        if a[1] == "parar" {
            p.crear("Mía", "Regular") { v in
                let v = v!, f = v.fuente; vivas.append(v); v.deshacer.groupsByEvent = false; cuadro(v, "H", 300)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    ver("hay copia", (try? fm.contentsOfDirectory(atPath: Copia.raiz.path))?.count == 1); ver("en uso: no se ofrece", Copia.restos().isEmpty)
                    v.guardar(en: u, propio: false) { si in
                        ver("al guardar se quita la copia", si && (try? fm.contentsOfDirectory(atPath: Copia.raiz.path))?.isEmpty == true)
                        cuadro(v, "I", 120); v.abrirKern(nil); v.kern!.poner(Par(a: f.indice("H")!, b: f.indice("I")!), -45, "Kerning"); v.ponerLineas((800, 690, 510, -200))
                        v.volcar { _, _ in cuadro(v, "L", 210)                        // como al exportar: cambia el proyecto de partida
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { try! resumen(f).write(toFile: a[0] + "/esperado.txt", atomically: true, encoding: .utf8); print("fallos:", malas); kill(getpid(), SIGKILL) }
                        }
                    }
                }
            }
        } else {
            let r = Copia.restos(); ver("se ofrece la copia", r.count == 1 && r[0].nombre == "Mía Regular", r.map(\.nombre)); guard let x = r.first else { exit(1) }; ver("volverá a su fichero", x.destino == u.path)
            try! fm.setAttributes([.modificationDate: Date()], ofItemAtPath: u.path); ver("si el fichero es más nuevo, no se pisa", x.destino.isEmpty); try! fm.setAttributes([.modificationDate: x.fecha.addingTimeInterval(-5)], ofItemAtPath: u.path)
            p.recuperar(x) { v in
                guard let v = v else { exit(1) }; vivas.append(v); let f = v.fuente
                ver("recuperado igual", resumen(f) == (try? String(contentsOfFile: a[0] + "/esperado.txt", encoding: .utf8))); ver("está sin guardar, con su fichero", f.sucia && f.fichero == u.path)
                ver("la copia vieja se quita y hay otra nueva", !fm.fileExists(atPath: x.dir.path) && (try? fm.contentsOfDirectory(atPath: Copia.raiz.path))?.count == 1)
                v.guardar(en: u, propio: true) { si in
                    ver("guardar", si && !f.sucia && (try? fm.contentsOfDirectory(atPath: Copia.raiz.path))?.isEmpty == true)
                    p.abrir(u.path) { w in ver("el fichero lleva todo", w.map { resumen($0.fuente) } == resumen(f)); print("fallos:", malas); exit(malas == 0 ? 0 : 1) }
                }
            }
        }
    }

    /// Con una fuente que ya existe: letras con acento, espacios, guardar y comparar.
    static func abierta(_ dir: String, _ v: VentanaFuente, _ p: Programa) {
        let f = v.fuente, un = v.deshacer; un.groupsByEvent = false; vuelta(); print("abierta:", f.nombre, "·", f.origen, "·", f.letras.count, "letras · editable:", f.editable, "· con piezas:", f.letras.filter { !$0.piezas.isEmpty }.count, "·", f.avisos)
        guard f.editable, let a = f.indice("a") else { exit(1) }
        v.editar(a); let e = v.editor!, l = e.lienzo; e.window!.contentView!.layoutSubtreeIfNeeded(); l.ajustar(); foto(e.window!, dir + "/abierta.png")
        let ida = f.letras.filter { !$0.dibujo.isEmpty && Dibujo(Dibujo($0.dibujo, ancho: 0).ruta, ancho: 0).ordenes != Dibujo($0.dibujo, ancho: 0).ordenes }.map(\.nombre); ver("leer y escribir el dibujo no lo cambia", ida.isEmpty, ida)
        if let k = f.indice("á"), !f.letras[k].piezas.isEmpty {
            let antes = f.letras[k], a0 = f.letras[a]; escribir(e, "izq", String(Double(l.dibujo.caja.minX + 30))); let d = f.letras[k]
            ver("á sigue a la a", d.dibujo.boundingBoxOfPath == antes.dibujo.boundingBoxOfPath.offsetBy(dx: 30, dy: 0) && (antes.ancho != a0.ancho || d.ancho == antes.ancho + 30), d.ancho); un.undo(); vuelta()
            ver("y vuelve al deshacer", f.letras[k].dibujo == antes.dibujo && f.letras[k].ancho == antes.ancho); e.ir(k); foto(e.window!, dir + "/acento.png"); escribir(e, "izq", String(Double(l.dibujo.caja.minX))); un.redo(); vuelta()
        } else { escribir(e, "izq", String(Double(l.dibujo.caja.minX + 30))) }
        kern(dir, v, a: "A", b: "V", fuera: "n")
        if let k = f.indice("Ç") { v.tabla.elegir(k); foto(v.window!, dir + "/tabla-altas.png") }
        versiones(dir, v, "A", "L", f.familia)
        e.ir(a); l.selectAll(nil); escribir(e, "giro", "5"); let u = URL(fileURLWithPath: dir + "/abierta.ufo")
        v.guardar(en: u, propio: false) { si in
            ver("guardar", si)
            p.abrir(u.path) { w in
                guard let w = w else { print("FALLO: no se vuelve a abrir"); exit(1) }; vivas.append(w); ver("el kerning está igual", mismoKern(f, w.fuente), w.fuente.kern.count)
                let c = VentanaConvertir(Pedido(rutas: [u.path], formatos: ["otf", "ttf"], salida: dir + "/Exportada")); vivas.append(c)
                c.alAcabar = { c in ver("exportar", c.filas.first?.hechos.count == 2, c.filas.first?.texto ?? ""); escritas(c.filas.first!.hechos, w.fuente, "A", "L"); pesos(dir, v) }; c.empezar()
            }
        }
    }
}
