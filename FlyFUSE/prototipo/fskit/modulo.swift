// FlyFUSE - arranque del módulo FSKit para NTFS (licencia GPL 2 o posterior).
import ExtensionFoundation
import Foundation
import FSKit

@main
struct FlyFUSENTFSModulo: UnaryFileSystemExtension {
	var fileSystem: FSUnaryFileSystem & FSUnaryFileSystemOperations { FlyNTFS() }
}
