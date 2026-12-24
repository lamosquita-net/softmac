import AppKit

/// El aviso sonoro del Mac. En las pruebas no suena: se cuenta, para poder comprobarlo.
enum Aviso {
    static private(set) var veces = 0
    static func sonar() { if Prueba.activa { veces += 1 } else { NSSound.beep() } }
}
