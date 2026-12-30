// Conversiones entre double y entero comparadas con cuentas en BigInt. Uso: d8 conversiones-exactas.js
const M = 1n << 32n, u32 = b => Number(((b % M) + M) % M), i32 = b => { const u = u32(b); return u >= 2147483648 ? u - 4294967296 : u; };
const espera = x => Number.isFinite(x) ? BigInt(Math.trunc(x)) : 0n;
let n = 0, malas = 0; const ig = (que, x, sale, toca) => { n++; if (!Object.is(sale, toca)) { if (malas++ < 30) print('MAL ' + que + ' de ' + x + ': sale ' + sale + ', toca ' + toca); } };
const casos = [0, -0, 0.5, -0.5, 0.999999, 1, -1, NaN, Infinity, -Infinity, 5e-324, 1.7e308, -1.7e308, 1e20, -1e20];
for (let e = 0; e <= 90; e++) for (const s of [1, -1]) for (const d of [-1.5, -1, -0.5, 0, 0.5, 1, 1.5]) casos.push(s * (2 ** e + d));
for (const b of [2147483646, 2147483647, 2147483648, 2147483649, 4294967295, 4294967296]) for (const d of [-0.75, -0.25, 0.25, 0.75, 0.9999997]) casos.push(b + d, -b - d);
for (const b of [2 ** 63, 2 ** 64]) for (const k of [-3072, -2048, -1024, 1024, 2048, 4096]) casos.push(b + k, -b - k);
let k = 99991; const az = () => (k = (Math.imul(k, 1664525) + 1013904223) >>> 0);
for (let i = 0; i < 3000; i++) { const x = (az() / 4294967296 + 1) * 2 ** (az() % 80 - 6); casos.push(i & 1 ? x : -x); }
const enteros = [0, 1, -1, 2147483647, -2147483648, 65535, 65536, -65536, 16777217, -16777217, 1073741823, 1073741824, -1073741825]; for (let i = 0; i < 500; i++) enteros.push(az() | 0);
const f64 = new Float64Array(casos), fi = new Int32Array(enteros), fu = new Uint32Array(enteros), sal = new Int32Array(1), sau = new Uint32Array(1), s8 = new Uint8ClampedArray(1), sf = new Float32Array(1);
function aInt(i) { return f64[i] | 0; } function aUint(i) { return f64[i] >>> 0; } function aGuarda(i) { sal[0] = f64[i]; return sal[0]; } function aGuardaU(i) { sau[0] = f64[i]; return sau[0]; }
function aSuma(i) { return (f64[i] + 0.0) & 0xffff; } function deInt(i) { return fi[i] + 0.5; } function deUint(i) { return fu[i] + 0.5; } function deIntF(i) { sf[0] = fi[i]; return sf[0]; } function deUintF(i) { sf[0] = fu[i]; return sf[0]; }
function indice(x) { return tabla[x]; } const tabla = []; for (let i = 0; i < 100; i++) tabla.push(i * 3); // un double que hace de índice se convierte y se comprueba
const wasm = new Uint8Array([0,97,115,109,1,0,0,0,1,16,3,96,1,124,1,127,96,1,127,1,124,96,1,125,1,127,3,9,8,0,0,0,0,1,1,2,2,7,33,8,1,97,0,0,1,98,0,1,1,99,0,2,1,100,0,3,1,101,0,4,1,102,0,5,1,103,0,6,1,104,0,7,10,53,8,5,0,32,0,170,11,5,0,32,0,171,11,6,0,32,0,252,2,11,6,0,32,0,252,3,11,5,0,32,0,183,11,5,0,32,0,184,11,6,0,32,0,252,0,11,6,0,32,0,252,1,11]);
const W = typeof WebAssembly === 'undefined' ? null : new WebAssembly.Instance(new WebAssembly.Module(wasm)).exports;
const trampa = f => { try { return f(); } catch (e) { return 'trampa'; } }, satura = (x, a, b) => x !== x ? 0 : x <= a ? a : x >= b ? b : Math.trunc(x) + 0;
for (let v = 0; v < 60; v++) {
  for (let i = 0; i < casos.length; i++) { const x = casos[i];
    if (v > 1 && v < 58) { aInt(i); aUint(i); aGuarda(i); aGuardaU(i); aSuma(i); continue; }
    const b = espera(x), a = i32(b), u = u32(b); ig('|0', x, aInt(i), a); ig('>>>0', x, aUint(i), u); ig('Int32Array', x, aGuarda(i), a); ig('Uint32Array', x, aGuardaU(i), u); ig('&', x, aSuma(i), u & 0xffff);
    ig('índice', x, indice(x), x >= 0 && x < 100 && Math.trunc(x) === x ? x * 3 + 0 : undefined);
    if (W) { const t = Math.trunc(x) + 0; ig('i32.trunc_f64_s', x, trampa(() => W.a(x)), x > -2147483649 && x < 2147483648 ? t : 'trampa'); ig('i32.trunc_f64_u', x, trampa(() => W.b(x) >>> 0), x > -1 && x < 4294967296 ? t : 'trampa');
      ig('sat s', x, W.c(x), satura(x, -2147483648, 2147483647)); ig('sat u', x, W.d(x) >>> 0, satura(x, 0, 4294967295)); const f = Math.fround(x); ig('sat f32 s', x, W.g(x), satura(f, -2147483648, 2147483647)); ig('sat f32 u', x, W.h(x) >>> 0, satura(f, 0, 4294967295)); } }
  for (let i = 0; i < enteros.length; i++) { const e = enteros[i] | 0, u = e < 0 ? e + 4294967296 : e;
    ig('int a double', e, deInt(i), Number(String(e)) + 0.5); ig('uint a double', u, deUint(i), Number(String(u)) + 0.5); ig('int a float', e, deIntF(i), Math.fround(Number(String(e)))); ig('uint a float', u, deUintF(i), Math.fround(Number(String(u))));
    if (W) { ig('f64.convert_s', e, W.e(e), Number(String(e))); ig('f64.convert_u', u, W.f(e), Number(String(u))); } }
}
print('conversiones: ' + (n - malas) + ' de ' + n + ' bien'); if (malas) throw new Error('conversiones-exactas: ' + malas + ' fallos');
