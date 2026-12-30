// asm.js y JavaScript comparten memoria: lo que escribe uno lo lee el otro, en little-endian. Uso: d8 --allow-natives-syntax asmjs-memoria.js
function Modulo(stdlib, foreign, heap) {
  'use asm';
  var I8 = new stdlib.Int8Array(heap), U8 = new stdlib.Uint8Array(heap), I16 = new stdlib.Int16Array(heap), U16 = new stdlib.Uint16Array(heap);
  var I32 = new stdlib.Int32Array(heap), U32 = new stdlib.Uint32Array(heap), F32 = new stdlib.Float32Array(heap), F64 = new stdlib.Float64Array(heap);
  var fround = stdlib.Math.fround;
  function gi8(p) { p = p | 0; return I8[p >> 0] | 0; }
  function gu8(p) { p = p | 0; return U8[p >> 0] | 0; }
  function gi16(p) { p = p | 0; return I16[p >> 1] | 0; }
  function gu16(p) { p = p | 0; return U16[p >> 1] | 0; }
  function gi32(p) { p = p | 0; return I32[p >> 2] | 0; }
  function gu32(p) { p = p | 0; return +(U32[p >> 2] >>> 0); }
  function gf32(p) { p = p | 0; return +F32[p >> 2]; }
  function gf64(p) { p = p | 0; return +F64[p >> 3]; }
  function si8(p, v) { p = p | 0; v = v | 0; I8[p >> 0] = v; }
  function si16(p, v) { p = p | 0; v = v | 0; I16[p >> 1] = v; }
  function si32(p, v) { p = p | 0; v = v | 0; I32[p >> 2] = v; }
  function sf32(p, v) { p = p | 0; v = +v; F32[p >> 2] = fround(v); }
  function sf32d(p, v) { p = p | 0; v = +v; F32[p >> 2] = v; }
  function sf64(p, v) { p = p | 0; v = +v; F64[p >> 3] = v; }
  function sf64f(p, v) { p = p | 0; v = +v; F64[p >> 3] = fround(v); }
  return { gi8: gi8, gu8: gu8, gi16: gi16, gu16: gu16, gi32: gi32, gu32: gu32, gf32: gf32, gf64: gf64, si8: si8, si16: si16, si32: si32, sf32: sf32, sf32d: sf32d, sf64: sf64, sf64f: sf64f };
}
const B = new ArrayBuffer(65536), D = new DataView(B), escribe = globalThis.print || console.log;
const m = Modulo(globalThis, {}, B);
let n = 0, malas = 0;
function ig(que, sale, toca) { n++; if (!Object.is(sale, toca)) { malas++; if (malas < 40) escribe('MAL ' + que + ': sale ' + sale + ', tocaba ' + toca); } }
let asm = 'sin comprobar'; try { asm = new Function('f', 'return %IsAsmWasmCode(f)')(Modulo); } catch (e) {}
const E = [0, 1, -1, 7, 127, 128, 255, 256, 0x1234, 0x7fff, 0x8000, 0x12345678, -2147483648, 2147483647, -559038737], F = [0, -0, 1.5, -2.25, 23.42, 1e-40, 3.4e38, 1e300, -1e-310, Infinity, -Infinity, NaN, Math.PI];
for (let vuelta = 0; vuelta < 60; vuelta++) for (const p of [0, 8, 24, 65528]) {
  for (const v of E) {
    D.setInt32(p, v, true); const q = v + ' en ' + p;
    ig('leer i8 ' + q, m.gi8(p), D.getInt8(p)); ig('leer u8 ' + q, m.gu8(p), D.getUint8(p)); ig('leer i16 ' + q, m.gi16(p), D.getInt16(p, true)); ig('leer u16 ' + q, m.gu16(p), D.getUint16(p, true));
    ig('leer i32 ' + q, m.gi32(p), v); ig('leer u32 ' + q, m.gu32(p), v >>> 0);
    D.setInt32(p, 0); m.si8(p, v); ig('escribir i8 ' + q, D.getUint32(p, true), v & 255);
    D.setInt32(p, 0); m.si16(p, v); ig('escribir i16 ' + q, D.getUint32(p, true), v & 65535);
    m.si32(p, v); ig('escribir i32 ' + q, D.getInt32(p, true), v); ig('ta i32 ' + q, new Int32Array(B)[p >> 2], v);
  }
  for (const v of F) {
    const q = v + ' en ' + p, f = Math.fround(v);
    D.setFloat32(p, v, true); ig('leer f32 ' + q, m.gf32(p), f); D.setFloat64(p, v, true); ig('leer f64 ' + q, m.gf64(p), v);
    m.sf32(p, v); ig('escribir f32 ' + q, D.getFloat32(p, true), f); m.sf32d(p, v); ig('escribir f32 de double ' + q, D.getFloat32(p, true), f);
    m.sf64(p, v); ig('escribir f64 ' + q, D.getFloat64(p, true), v); m.sf64f(p, v); ig('escribir f64 de float ' + q, D.getFloat64(p, true), f);
  }
}
for (const p of [65536, 70000, -8]) { ig('fuera i32', m.gi32(p), 0); ig('fuera u8', m.gu8(p), 0); ig('fuera f32', m.gf32(p), NaN); ig('fuera f64', m.gf64(p), NaN); m.si32(p, 1); m.sf64(p, 1); }
escribe('asm.js y memoria: ' + (n - malas) + ' de ' + n + ' bien; compilado como asm.js: ' + asm);
if (malas) throw new Error('asmjs-memoria: ' + malas + ' fallos');
