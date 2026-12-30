// Los typed arrays guardan siempre en little-endian, en todos los caminos.
// El árbitro es DataView con `true`: si un camino guarda o lee con otro orden,
// los bytes o el valor no coinciden. Pasa igual en un PC, que sirve de control.
// Uso: d8 [--allow-natives-syntax] typed-arrays-le.js     (también en Node)
//   --no-opt / --always-turbofan / --jit-fuzzing cambian el camino, no la prueba.
'use strict';
const di = typeof print === 'function' ? print : console.log;
let hechas = 0, malas = 0;
function igual(obtenido, esperado, que) {
  hechas++;
  if (Object.is(obtenido, esperado)) return;
  if (malas++ < 40) di(`MAL ${que}: sale ${obtenido}, tocaba ${esperado}`);
}
const lista = a => Array.prototype.map.call(a, x => Object.is(x, -0) ? '-0' : String(x)).join();
const N = [0, 1, -1, 127, 128, -128, 255, 256, 258, 0x1234, -0x1234, 32767, -32768, 65535,
  0x12345678, -0x12345678, 2147483647, -2147483648, 4294967295, 305419896];
const F = [0, -0, 1, -1, 0.5, -2.25, 1.5, 3.140625, 1024.5, 65504, 1e-3, 1e10, -1e30, 123456789.125,
  5e-324, 1.7976931348623157e308, Infinity, -Infinity, NaN, 4294967296.5];
const G = [0n, 1n, -1n, 255n, 256n, 0x0102030405060708n, -0x0102030405060708n, 1n << 31n, 1n << 32n,
  (1n << 63n) - 1n, -(1n << 63n), 0x80000000n, 0xffffffffn, 0xffffffff00000000n];
const T = [
  [Int8Array, 'Int8', N], [Uint8Array, 'Uint8', N], [Uint8ClampedArray, 'Uint8', null],
  [Int16Array, 'Int16', N], [Uint16Array, 'Uint16', N], [Int32Array, 'Int32', N], [Uint32Array, 'Uint32', N],
  [Float32Array, 'Float32', F], [Float64Array, 'Float64', F],
  [BigInt64Array, 'BigInt64', G], [BigUint64Array, 'BigUint64', G]];
if (typeof Float16Array === 'function' && DataView.prototype.setFloat16) T.push([Float16Array, 'Float16', F]);

// Bytes que tiene que haber para `v`, y valor que se tiene que leer.
function debe(tipo, C, vs) {
  const b = C.BYTES_PER_ELEMENT, d = new DataView(new ArrayBuffer(b * vs.length));
  vs.forEach((v, i) => d['set' + tipo](i * b, v, true));
  return {bytes: lista(new Uint8Array(d.buffer)), vals: vs.map((v, i) => d['get' + tipo](i * b, true)), buf: d.buffer};
}
const bytes = a => lista(new Uint8Array(a.buffer, a.byteOffset, a.byteLength));

// Una función por tipo (new Function) para que cada una tenga su propio caché y
// su propio código optimizado, y otra compartida, que se vuelve megamórfica.
const hazEscribe = () => new Function('a', 'i', 'v', 'a[i] = v; return a[i];');
const hazLee = () => new Function('a', 'i', 'return a[i];');
const hazSuma = () => new Function('a', 'let s = a[0]; for (let i = 1; i < a.length; i++) s += a[i]; return s;');
const megaEscribe = hazEscribe(), megaLee = hazLee();
const VUELTAS = 400;

for (const [C, tipo, vs0] of T) {
  const n = C.name, vs = vs0 || [0, 1, 127, 128, 255];
  const D = debe(tipo, C, vs), vals = D.vals, esp = lista(vals), b = C.BYTES_PER_ELEMENT;
  const grande = b > 4 && vs === G;
  for (const comparte of [false, true]) {
    const B = comparte ? SharedArrayBuffer : ArrayBuffer, q = n + (comparte ? ' compartido' : '');
    const nuevo = () => new C(new B(b * vs.length));
    // 1. Escribir y leer con [], en frío y en caliente.
    const e = hazEscribe(), l = hazLee(), a = nuevo();
    for (let k = 0; k < VUELTAS; k++) for (let i = 0; i < vs.length; i++) e(a, i, vs[i]);
    igual(bytes(a), D.bytes, q + ' escribir');
    const r = [];
    for (let k = 0; k < VUELTAS; k++) for (let i = 0; i < vs.length; i++) r[i] = l(a, i);
    igual(lista(r), esp, q + ' leer');
    for (let k = 0; k < 20; k++) for (let i = 0; i < vs.length; i++) { megaEscribe(a, i, vs[0]); megaEscribe(a, i, vs[i]); r[i] = megaLee(a, i); }
    igual(bytes(a), D.bytes, q + ' escribir megamórfico');
    igual(lista(r), esp, q + ' leer megamórfico');
    // 2. Leer lo que escribe DataView, y al revés.
    const c = new C(new B(D.buf.byteLength));
    new Uint8Array(c.buffer).set(new Uint8Array(D.buf));
    igual(lista(c), esp, q + ' leer lo de DataView');
    const dv = new DataView(a.buffer);
    igual(lista(vs.map((v, i) => dv['get' + tipo](i * b, true))), esp, q + ' DataView lee lo del array');
    // 3. Rellenos y copias desde un array normal, por elementos SMI, double, con huecos y objetos.
    const s = nuevo(); s.set(vs); igual(bytes(s), D.bytes, q + ' set(array)');
    const objs = vs.map(v => ({valueOf: () => v})); s.fill(vs[0]); s.set(objs); igual(bytes(s), D.bytes, q + ' set(objetos)');
    igual(bytes(C.from(vs)), D.bytes, q + ' from'); igual(bytes(C.of(...vs)), D.bytes, q + ' of'); igual(bytes(new C(vs)), D.bytes, q + ' new(array)');
    if (!grande) {
      const h = [1, , 3], x = nuevo().subarray(0, 3); x.set(h);
      igual(bytes(x), debe(tipo, C, [1, NaN, 3]).bytes, q + ' set(con huecos)');
      const hd = [1.5, , 3.5]; x.set(hd); igual(bytes(x), debe(tipo, C, vs0 ? [1.5, NaN, 3.5] : [2, 0, 4]).bytes, q + ' set(double con huecos)');
      const smi = [1, 2, 300 % 256]; x.set(smi); igual(bytes(x), debe(tipo, C, smi).bytes, q + ' set(smi)');
    }
    for (const v of vs) {
      const f = nuevo().fill(v), dd = debe(tipo, C, vs.map(() => v));
      igual(bytes(f), dd.bytes, q + ' fill ' + String(v));
      const g = nuevo().fill(v, 1, 3); igual(bytes(g.subarray(1, 3)), debe(tipo, C, [v, v]).bytes, q + ' fill parcial');
    }
    // 4. Buscar.
    a.set(vs);
    vals.forEach((v, i) => {
      igual(a.includes(v), true, q + ' includes ' + String(v));
      const nan = v !== v; const ref = vals;
      igual(a.indexOf(v), nan ? -1 : ref.indexOf(v), q + ' indexOf ' + String(v));
      igual(a.lastIndexOf(v), nan ? -1 : ref.lastIndexOf(v), q + ' lastIndexOf ' + String(v));
      igual(Array.prototype.includes.call(a, v), true, q + ' Array.includes');
      igual(Array.prototype.indexOf.call(a, v), nan ? -1 : ref.indexOf(v), q + ' Array.indexOf');
    });
    igual(a.includes(grande ? 77n : 77), false, q + ' includes lo que no está');
    // 5. Ordenar, invertir, recorrer.
    const cmp = (x, y) => x !== x ? (y !== y ? 0 : 1) : y !== y ? -1 : x < y ? -1 : x > y ? 1 : Object.is(x, -0) && Object.is(y, 0) ? -1 : Object.is(x, 0) && Object.is(y, -0) ? 1 : 0;
    const ord = vals.slice().sort(cmp);
    const o = nuevo(); o.set(vs); o.sort(); igual(lista(o), lista(ord), q + ' sort'); igual(bytes(o), debe(tipo, C, ord).bytes, q + ' sort bytes');
    o.set(vs); o.sort((x, y) => cmp(y, x)); igual(lista(o), lista(ord.slice().reverse()), q + ' sort(cmp)');
    igual(lista(a.toSorted ? a.toSorted() : ord), lista(ord), q + ' toSorted');
    o.set(vs); o.reverse(); igual(lista(o), lista(vals.slice().reverse()), q + ' reverse');
    igual(lista([...a]), esp, q + ' iterador'); igual(lista(Array.from(a)), esp, q + ' Array.from');
    igual(a.join('|'), vals.join('|'), q + ' join'); igual(lista(a.map(x => x)), esp, q + ' map'); igual(lista(a.filter(() => true)), esp, q + ' filter');
    igual(lista(a.slice(1)), lista(vals.slice(1)), q + ' slice'); igual(lista(a.subarray(2)), lista(vals.slice(2)), q + ' subarray');
    if (a.at) igual(a.at(-1), vals[vals.length - 1], q + ' at');
    if (a.with) igual(bytes(a.with(0, vs[3])), debe(tipo, C, [vs[3], ...vs.slice(1)]).bytes, q + ' with');
    igual(lista(((...z) => z)(...a)), esp, q + ' spread'); igual(lista((function() { return Array.from(arguments); }).apply(null, a)), esp, q + ' apply');
    igual(lista(a.copyWithin(1, 0, 3)), lista(vals.slice().copyWithin(1, 0, 3)), q + ' copyWithin'); a.set(vs);
    igual(lista(Object.values(a)), esp, q + ' Object.values'); a.set(vs);
    if (!grande) igual(hazSuma()(a.slice(1, 4)), vals.slice(2, 4).reduce((x, y) => x + y, vals[1]), q + ' suma');
    if (typeof structuredClone === 'function' && !comparte) igual(lista(structuredClone(a)), esp, q + ' structuredClone');
  }
  // 6. Copiar entre todos los tipos, sin solape y con solape sobre el mismo buffer.
  for (const [C2, tipo2] of T) {
    const g2 = C2 === BigInt64Array || C2 === BigUint64Array; if (g2 !== grande) continue;
    const src = new C(vs), deb = new C2(vals.length);
    for (let i = 0; i < vals.length; i++) deb[i] = vals[i];
    const ref = debe(tipo2, C2, C2 === Uint8ClampedArray ? Array.from(deb) : vals);
    igual(bytes(new C2(src)), ref.bytes, `new ${C2.name}(${n})`);
    const t = new C2(vals.length); t.set(src); igual(bytes(t), ref.bytes, `${C2.name}.set(${n})`);
    const buf = new ArrayBuffer(8 * vals.length * 2), s1 = new C(buf, 0, vals.length); s1.set(vs);
    const t1 = new C2(buf, 0, vals.length); t1.set(s1); igual(bytes(t1), ref.bytes, `${C2.name}.set(${n}) solapado`);
  }
}

// 7. Mirar un número por dentro, como hace la web.
{
  const f = new Float64Array(1), u = new Uint32Array(f.buffer), by = new Uint8Array(f.buffer);
  const w = new Function('f', 'u', 'x', 'f[0] = x; return [u[0], u[1]];');
  let r; for (let i = 0; i < 3000; i++) r = w(f, u, Math.PI);
  igual(r.join(), '1413754136,1074340347', 'pi en dos palabras'); igual(lista(by), '24,45,68,84,251,33,9,64', 'pi en bytes');
  const inv = new Function('f', 'u', 'a', 'b', 'u[0] = a; u[1] = b; return f[0];');
  for (let i = 0; i < 3000; i++) r = inv(f, u, 1413754136, 1074340347);
  igual(r, Math.PI, 'pi desde dos palabras');
  // NaN con carga: los bits invertidos no pueden pasar por un registro de coma flotante.
  const f3 = new Float32Array(1), u3 = new Uint32Array(f3.buffer), g3 = new Float32Array(1);
  u3[0] = 0x0000807f; g3.set(f3); igual(new Uint32Array(g3.buffer)[0], 0x0000807f, 'Float32 que invertido parece un NaN');
  const pix = new Uint32Array(1); pix[0] = 0xff112233; igual(lista(new Uint8ClampedArray(pix.buffer)), '51,34,17,255', 'píxel RGBA');
}

// 8. Atomics.
for (const [C, tipo, vs] of T) {
  if (/Float|Clamped/.test(C.name)) continue;
  const g = vs === G, z = g ? 0n : 0, u = g ? 1n : 1;
  for (const B of [ArrayBuffer, SharedArrayBuffer]) {
    const a = new C(new B(C.BYTES_PER_ELEMENT * 4)), m = new C(1), q = 'Atomics ' + C.name + ' ';
    const B1 = v => debe(tipo, C, [v]).bytes, celda = () => bytes(a.subarray(1, 2));
    const val = v => (m[0] = v, m[0]);
    for (const v of vs) for (const w of [vs[1], vs[6], vs[9]]) {
      igual((Atomics.store(a, 1, v), celda()), B1(v), q + 'store'); igual(a[1], val(v), q + 'store y leer');
      a[1] = v; igual(Atomics.load(a, 1), val(v), q + 'load');
      const op = (nombre, res) => { a[1] = v; igual(Atomics[nombre](a, 1, w), val(v), q + nombre + ' devuelve'); igual(celda(), B1(res), q + nombre + ' deja'); };
      op('exchange', w);
      if (g) { op('add', v + w); op('sub', v - w); op('and', v & w); op('or', v | w); op('xor', v ^ w); }
      else { op('add', v + w); op('sub', v - w); op('and', Number(BigInt(v) & BigInt(w))); op('or', Number(BigInt(v) | BigInt(w))); op('xor', Number(BigInt(v) ^ BigInt(w))); }
      a[1] = v; igual(Atomics.compareExchange(a, 1, v, w), val(v), q + 'cas'); igual(celda(), B1(w), q + 'cas deja');
      a[1] = v; igual(Atomics.compareExchange(a, 1, v + u, w), val(v), q + 'cas fallido'); igual(celda(), B1(v), q + 'cas fallido no toca');
    }
    igual(a[0] === z && a[2] === z && a[3] === z, true, q + 'no toca los vecinos');
  }
}
for (const C of [Int32Array, BigInt64Array]) {
  const a = new C(new SharedArrayBuffer(16)), g = C === BigInt64Array, v = g ? 0x0102030405060708n : 0x01020304;
  a[1] = v; const puede = f => { try { return f(); } catch (e) { return e instanceof TypeError ? null : String(e); } };
  const t = puede(() => Atomics.wait(a, 1, v, 1)); if (t !== null) { igual(t, 'timed-out', 'Atomics.wait ' + C.name); igual(Atomics.wait(a, 1, g ? 5n : 5, 1), 'not-equal', 'Atomics.wait distinto'); }
}

// 9. La misma memoria vista por WebAssembly, que es little-endian por norma.
if (typeof WebAssembly === 'object') {
  const cadena = s => [s.length, ...Array.from(s, c => c.charCodeAt(0))], sec = (id, c) => [id, c.length + 0 < 128 ? c.length : (c.length & 127) | 128, ...(c.length < 128 ? [] : [c.length >> 7]), ...c];
  const I = 0x7f, L = 0x7e, F4 = 0x7d, F8 = 0x7c;
  const casos = [['Int8', I, 0x2c, 0x3a], ['Uint8', I, 0x2d, 0x3a], ['Int16', I, 0x2e, 0x3b], ['Uint16', I, 0x2f, 0x3b], ['Int32', I, 0x28, 0x36],
    ['Float32', F4, 0x2a, 0x38], ['Float64', F8, 0x2b, 0x39], ['BigInt64', L, 0x29, 0x37]];
  const tipos = [], fun = [], exp = [], cod = [];
  casos.forEach(([n, t, ld, st], i) => {
    tipos.push([0x60, 1, I, 1, t], [0x60, 2, I, t, 0]); fun.push(2 * i, 2 * i + 1);
    exp.push([...cadena('l' + n), 0, 2 * i], [...cadena('s' + n), 0, 2 * i + 1]);
    cod.push([7, 0, 0x20, 0, ld, 0, 0, 0x0b], [9, 0, 0x20, 0, 0x20, 1, st, 0, 0, 0x0b]);
  });
  exp.push([...cadena('m'), 2, 0]);
  const vec = v => [v.length, ...v.flat()];
  const x = new WebAssembly.Instance(new WebAssembly.Module(new Uint8Array([0, 0x61, 0x73, 0x6d, 1, 0, 0, 0,
    ...sec(1, vec(tipos)), ...sec(3, vec(fun)), ...sec(5, [1, 0, 1]), ...sec(7, vec(exp)), ...sec(10, vec(cod))]))).exports;
  for (const [n, t] of casos) {
    const fila = T.find(f => f[1] === n && f[0] !== Uint8ClampedArray), C = fila[0], b = C.BYTES_PER_ELEMENT, a = new C(x.m.buffer), m = new C(1);
    const e = hazEscribe(), l = hazLee();
    for (let k = 0; k < 60; k++) fila[2].forEach((v, i) => {
      m[0] = v; const j = 5 + i;
      e(a, j, v); if (k % 20 === 0 || k === 59) igual(x['l' + n](j * b), m[0], 'WebAssembly lee ' + n);
      a[j] = m[0]; x['s' + n](j * b, v); if (k % 20 === 0 || k === 59) igual(l(a, j), m[0], 'WebAssembly escribe ' + n);
    });
  }
} else di('sin WebAssembly');
di(`typed arrays little-endian: ${hechas - malas} de ${hechas} bien` + (malas ? `, ${malas} MAL` : ''));
if (malas) throw new Error('typed-arrays-le: ' + malas + ' fallos');
