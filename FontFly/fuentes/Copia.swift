import AppKit

/// Copia automática de lo que aún no se ha guardado, por si el programa o el Mac se paran de golpe.
/// Cada fuente tiene su carpeta: el proyecto de partida, una vez, y los cambios en `datos.json`. Al guardar o cerrar bien, se quita.
final class Copia {
    static var raiz = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("FontFly/Sin guardar")
    static var espera = 10.0

    private weak var fuente: Fuente?
    private let cola = DispatchQueue(label: "local.fontfly.copia", qos: .utility)
    private var pendiente = false, hecha = -1                          // solo en el hilo principal
    private var dir: URL?, candado: Int32 = -1, base = "", de = "", n = 0      // solo en la cola
    var alFallar: (String?) -> Void = { _ in }
    init(_ f: Fuente) { fuente = f }

    /// Algo ha cambiado: habrá copia dentro de unos segundos, aunque sigan llegando cambios.
    func avisar() {
        guard let f = fuente, f.sucia, f.editable, !pendiente else { return }
        pendiente = true; DispatchQueue.main.asyncAfter(deadline: .now() + Copia.espera) { [weak self] in self?.pendiente = false; self?.hacer() }
    }
    func hacer(_ fin: ((Bool) -> Void)? = nil) {
        guard let f = fuente, f.sucia, let p = f.proyecto, f.version != hecha else { fin?(true); return }
        let v = f.version; var d = f.cambios()
        cola.async { [self] in
            var mal: String?
            do {
                let fm = FileManager.default
                if dir == nil {
                    let c = Copia.raiz.appendingPathComponent(UUID().uuidString); try fm.createDirectory(at: c, withIntermediateDirectories: true)
                    guard let k = Copia.cerrar(c) else { throw CocoaError(.fileWriteUnknown) }; candado = k; dir = c
                }
                let c = dir!, vieja = base
                if de != p {                                          // el proyecto de partida es otro
                    n += 1; let b = "base-\(n).ufo"; try fm.copyItem(at: URL(fileURLWithPath: p), to: c.appendingPathComponent(b)); base = b; de = p
                }
                d["meta"] = ["nombre": f.nombre, "ps": f.ps, "fichero": f.fichero, "base": base, "fecha": Date().timeIntervalSince1970] as [String: Any]
                try JSONSerialization.data(withJSONObject: d).write(to: c.appendingPathComponent("datos.json"), options: .atomic)
                if vieja != base, !vieja.isEmpty { try? fm.removeItem(at: c.appendingPathComponent(vieja)) }
            } catch { mal = error.localizedDescription }
            DispatchQueue.main.async { if mal == nil { self.hecha = v }; self.alFallar(mal); fin?(mal == nil) }
        }
    }
    /// Ya está guardado, o no se quiere guardar.
    func quitar() {
        cola.sync { if let c = dir { try? FileManager.default.removeItem(at: c); close(candado) }; dir = nil; candado = -1; base = ""; de = "" }
        hecha = -1
    }
    /// El candado lo suelta el sistema si el programa se para: así se sabe qué copias están en uso.
    private static func cerrar(_ c: URL) -> Int32? {
        let k = open(c.appendingPathComponent("en uso").path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600); guard k >= 0 else { return nil }
        if flock(k, LOCK_EX | LOCK_NB) == 0 { return k }; close(k); return nil
    }

    // MARK: lo que quedó de otra vez
    struct Resto {
        let dir: URL, nombre: String, ps: String, fichero: String, base: URL, fecha: Date
        var datos: URL { dir.appendingPathComponent("datos.json") }
        /// El fichero del usuario, si no ha cambiado después de esta copia. Si ha cambiado, no se guardará encima.
        var destino: String {
            guard !fichero.isEmpty, let t = (try? FileManager.default.attributesOfItem(atPath: fichero))?[.modificationDate] as? Date else { return "" }
            return t <= fecha ? fichero : ""
        }
        func descartar() { try? FileManager.default.trashItem(at: dir, resultingItemURL: nil) }
    }
    static func restos() -> [Resto] {
        ((try? FileManager.default.contentsOfDirectory(at: raiz, includingPropertiesForKeys: nil)) ?? []).compactMap { c in
            guard let d = try? Data(contentsOf: c.appendingPathComponent("datos.json")), let j = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any], let m = j["meta"] as? [String: Any],
                  let b = m["base"] as? String, let t = m["fecha"] as? Double, let k = cerrar(c) else { return nil }
            close(k); let u = c.appendingPathComponent(b); guard FileManager.default.fileExists(atPath: u.path) else { return nil }
            return Resto(dir: c, nombre: m["nombre"] as? String ?? "Sin nombre", ps: m["ps"] as? String ?? "Fuente", fichero: m["fichero"] as? String ?? "", base: u, fecha: Date(timeIntervalSince1970: t))
        }.sorted { $0.fecha > $1.fecha }
    }
}
