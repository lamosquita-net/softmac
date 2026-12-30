// Las 63 instrucciones atómicas de WebAssembly, de 8, 16, 32 y 64 bits, comparadas
// con la misma cuenta hecha con BigInt y con los bytes que ve DataView.
// Uso: d8 atomicos-wasm.js   (también en Node, que sirve de control)
'use strict';
const di = typeof print === 'function' ? print : console.log;
let hechas = 0, malas = 0;
function igual(a, b, que) { hechas++; if (a === b) return; if (malas++ < 40) di(`MAL ${que}: sale ${a}, tocaba ${b}`); }
const I = 0x7f, L = 0x7e;
// En cada grupo: i32, i64, i32.8, i32.16, i64.8, i64.16, i64.32
const FORMAS = [[I, 32, 2], [L, 64, 3], [I, 8, 0], [I, 16, 1], [L, 8, 0], [L, 16, 1], [L, 32, 2]];
const OPS = [['load', 0x10], ['store', 0x17], ['add', 0x1e], ['sub', 0x25], ['and', 0x2c], ['or', 0x33], ['xor', 0x3a], ['xchg', 0x41], ['cas', 0x48]];
const CUENTA = {add: (a, b) => a + b, sub: (a, b) => a - b, and: (a, b) => a & b, or: (a, b) => a | b, xor: (a, b) => a ^ b, xchg: (a, b) => b};
const leb = n => { const r = []; do { let b = n & 127; n >>= 7; r.push(n ? b | 128 : b); } while (n); return r; };
const sec = (id, c) => [id, ...leb(c.length), ...c], vec = v => [...leb(v.length), ...v.flat()];
const cad = s => [s.length, ...Array.from(s, c => c.charCodeAt(0))];
const D = 16; // desplazamiento fijo dentro de la instrucción
function modulo(compartida) {
  const tipos = [], fun = [], exp = [], cod = [];
  for (const [op, base] of OPS) FORMAS.forEach(([t, bits, al], f) => {
    const n = tipos.length, arg = op === 'load' ? 0 : op === 'cas' ? 2 : 1;
    tipos.push([0x60, 1 + arg, I, ...Array(arg).fill(t), ...(op === 'store' ? [0] : [1, t])]); fun.push(n);
    exp.push([...cad(op + f), 0, ...leb(n)]);
    const c = [0, 0x20, 0]; for (let i = 1; i <= arg; i++) c.push(0x20, i);
    c.push(0xfe, base + f, al, D, 0x0b); cod.push([c.length, ...c]);
  });
  exp.push([...cad('m'), 2, 0]);
  return new WebAssembly.Instance(new WebAssembly.Module(new Uint8Array([0, 0x61, 0x73, 0x6d, 1, 0, 0, 0, ...sec(1, vec(tipos)), ...sec(3, vec(fun)),
    ...sec(5, compartida ? [1, 3, 1, 1] : [1, 0, 1]), ...sec(7, vec(exp)), ...sec(10, vec(cod))]))).exports;
}
const V = [0n, 1n, 2n, 0x7fn, 0x80n, 0xffn, 0x100n, 0x7fffn, 0x8000n, 0xffffn, 0x10000n, 0x12345678n, 0x7fffffffn, 0x80000000n, 0xffffffffn,
  0x100000000n, 0x0102030405060708n, 0xfedcba9876543210n, 0x8000000000000000n, 0xffffffffffffffffn];
for (const compartida of [false, true]) {
  const x = modulo(compartida), dv = new DataView(x.m.buffer), FONDO = 0xa5a5a5a5a5a5a5a5n;
  FORMAS.forEach(([t, bits, al], f) => {
    const nb = bits / 8, ancho = t === I ? 32 : 64, q = `i${ancho}.${bits} ` + (compartida ? 'compartida ' : '');
    const a = v => t === I ? Number(BigInt.asIntN(32, v)) : BigInt.asIntN(64, v), corta = v => BigInt.asUintN(bits, v);
    const de = v => BigInt.asUintN(ancho, BigInt(v));
    for (const hueco of nb === 8 ? [0] : [0, nb, 8 - nb]) {
      const p = 64 + hueco, dir = p + D;
      const pon = v => { dv.setBigUint64(56 + D, FONDO); dv.setBigUint64(64 + D, FONDO); dv.setBigUint64(72 + D, FONDO); escribe(v); };
      const escribe = v => { for (let i = 0; i < nb; i++) dv.setUint8(dir + i, Number(corta(v) >> BigInt(8 * i) & 255n)); };
      const hay = () => { let r = 0n; for (let i = nb; i--;) r = r << 8n | BigInt(dv.getUint8(dir + i)); return r; };
      const vecinos = () => { for (let i = 56 + D; i < 80 + D; i++) if ((i < dir || i >= dir + nb) && dv.getUint8(i) !== 0xa5) return 'pisa ' + (i - dir); return 'bien'; };
      for (const v of V) {
        pon(v); igual(de(x['load' + f](p)), corta(v), q + 'load');
        pon(~v); x['store' + f](p, a(v)); igual(hay(), corta(v), q + 'store'); igual(vecinos(), 'bien', q + 'store vecinos');
        for (const w of V) {
          for (const op in CUENTA) {
            pon(v); igual(de(x[op + f](p, a(w))), corta(v), q + op + ' devuelve'); igual(hay(), corta(CUENTA[op](v, w)), q + op + ' deja'); igual(vecinos(), 'bien', q + op + ' vecinos');
          }
          // El esperado se recorta al tamaño antes de comparar.
          pon(v); const igualan = corta(w) === corta(v);
          igual(de(x['cas' + f](p, a(w), a(0x5an))), corta(v), q + 'cas devuelve'); igual(hay(), igualan ? 0x5an : corta(v), q + 'cas deja');
          pon(v); igual(de(x['cas' + f](p, a(corta(v)), a(w))), corta(v), q + 'cas acierta'); igual(hay(), corta(w), q + 'cas acierta y deja');
        }
      }
    }
    let salta = 0; try { x['add' + f](1, a(1n)); } catch (e) { salta = e instanceof WebAssembly.RuntimeError; }
    if (nb > 1) igual(salta, true, q + 'sin alinear');
    salta = 0; try { x['add' + f](65536, a(1n)); } catch (e) { salta = e instanceof WebAssembly.RuntimeError; } igual(salta, true, q + 'fuera de la memoria');
  });
}
di(`atómicos de WebAssembly: ${hechas - malas} de ${hechas} bien` + (malas ? `, ${malas} MAL` : ''));
if (malas) throw new Error('atomicos-wasm: ' + malas + ' fallos');
