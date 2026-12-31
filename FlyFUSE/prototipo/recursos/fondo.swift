// Fondo del instalador: la columna de la izquierda, con el icono centrado y su base a la altura de la caja de textos.   swift fondo.swift FlyFUSE-512.png fondo.png
import AppKit
let a=CommandLine.arguments, ic=NSImage(contentsOfFile:a[1])!, w=181.0, h=156.0, lado=112.0, base=39.0, izq=32.0      // en puntos: la base, a la altura de la caja
let r=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:Int(w*2),pixelsHigh:Int(h*2),bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
r.size=NSSize(width:w,height:h); NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:r); NSGraphicsContext.current!.imageInterpolation = .high
ic.draw(in:NSRect(x:izq,y:base,width:lado,height:lado)); NSGraphicsContext.current!.flushGraphics()
try! r.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:a[2]))
