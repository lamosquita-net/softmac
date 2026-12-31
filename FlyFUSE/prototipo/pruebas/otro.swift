// ¿Puede otro usuario usar el disco entero? (GPL 2 o posterior)   otro <carpeta montada, con datos/ creada por el dueño>
// Los ficheros constan como de OTRO dueño (servidor compilado con un número de usuario ajeno), así que quien ejecuta esto es «el otro usuario».
import Foundation
let p = CommandLine.arguments[1], fm = FileManager.default; var mal = 0
func di(_ t: String, _ b: Bool) { if !b { mal += 1 }; print(b ? "BIEN" : "MAL ", t, b ? "" : String(cString: strerror(errno))) }
func ver(_ f: String) { var s = stat(); lstat(f, &s); print("     ", (f as NSString).lastPathComponent, "dueño", s.st_uid, "grupo", s.st_gid, "modo", String(s.st_mode & 0o7777, radix: 8)) }
let d = p + "/datos", f = d + "/ajeno.txt"
ver(p); ver(d); ver(f)
di("lee", (try? String(contentsOfFile: f, encoding: .utf8)) == "del primero")
di("access(): escribir fichero y carpeta", access(f, W_OK) == 0 && access(d, W_OK | X_OK) == 0 && access(p, W_OK) == 0)
di("Cocoa: se puede escribir y borrar", fm.isWritableFile(atPath: f) && fm.isWritableFile(atPath: d) && fm.isDeletableFile(atPath: f))
let v = try! URL(fileURLWithPath: f).resourceValues(forKeys: [.isWritableKey, .isReadableKey, .isExecutableKey]); di("Finder (URL): escribible", v.isWritable == true); print("      ejecutable para el Finder:", v.isExecutable!)
var h = open(f, O_RDWR); di("abre para modificar", h >= 0); if h >= 0 { di("escribe y corta", pwrite(h, "XX", 2, 0) == 2 && ftruncate(h, 5) == 0 && fsync(h) == 0); close(h) }
di("guarda como una aplicación (temporal y cambio)", (try? "nuevo".write(toFile: f, atomically: true, encoding: .utf8)) != nil && (try? String(contentsOfFile: f, encoding: .utf8)) == "nuevo")
di("crea fichero y carpeta dentro de la ajena", mkdir(d + "/mia", 0o755) == 0 && fm.createFile(atPath: d + "/mia/a", contents: Data("a".utf8)))
di("renombra y mueve", rename(d + "/ajeno2.txt", d + "/mia/b.txt") == 0)
di("cambia fecha y etiqueta", utimes(d + "/mia/b.txt", nil) == 0 && setxattr(d + "/mia/b.txt", "com.apple.metadata:x", "x", 1, 0, 0) == 0)
di("copia con permisos (cp -p)", { let q = Process(); q.launchPath = "/bin/cp"; q.arguments = ["-p", CommandLine.arguments[0], d + "/copia"]; q.launch(); q.waitUntilExit(); return q.terminationStatus == 0 }())
di("borra lo ajeno y la carpeta entera", unlink(f) == 0 && (try? fm.removeItem(atPath: d)) != nil && !fm.fileExists(atPath: d))
print(mal == 0 ? "TODO BIEN" : "FALLAN \(mal)"); exit(mal == 0 ? 0 : 1)
