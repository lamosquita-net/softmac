// FlyFUSE - aplicación mínima: solo lleva dentro el módulo y explica cómo activarlo (licencia GPL 2 o posterior).
import SwiftUI

@main
struct FlyFUSEApp: App {
	var body: some Scene {
		Window("FlyFUSE", id: "principal") {
			VStack(alignment: .leading, spacing: 12) {
				Text("FlyFUSE \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")").font(.title2).bold()
				Text("Abre discos NTFS y ext2, ext3 y ext4 desde el Finder. Esta aplicación no monta nada por su cuenta: lleva dentro los módulos para macOS 15.4 y posteriores.")
				Text("Actívalos en Ajustes del Sistema → General → Ítems de inicio y extensiones → Extensiones del sistema de archivos: «FlyFUSE NTFS» y «FlyFUSE ext».")
			}.fixedSize(horizontal: false, vertical: true).frame(width: 420).padding(24)
		}.windowResizability(.contentSize)
	}
}
