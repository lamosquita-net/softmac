// Lee un PDF con macOS para las pruebas: hojas, medidas en mm, texto y datos del fichero.
ObjC.import("PDFKit");
function run(a) {
  const d = $.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(a[0])), h = [];
  for (let i = 0; i < d.pageCount; i++) { const b = d.pageAtIndex(i).boundsForBox(0).size; h.push([Math.round(b.width / 72 * 25.4), Math.round(b.height / 72 * 25.4)]); }
  return JSON.stringify({hojas: h, texto: ObjC.unwrap(d.string) || "", datos: Object.keys(ObjC.deepUnwrap(d.documentAttributes)), titulo: ObjC.deepUnwrap(d.documentAttributes).Title});
}
