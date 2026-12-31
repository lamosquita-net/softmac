// Coste de leer y escribir typed arrays, ns por elemento. Uso: d8 medir-typed-arrays.js  (unos 10 s)
const N = 4096, V = 2000;
function mide(nombre, f, a) { f(a, 50); f(a, 50); const t = performance.now(); const r = f(a, V); const ns = (performance.now() - t) * 1e6 / (N * V); print(nombre + ': ' + ns.toFixed(2) + ' ns' + (r === undefined ? '' : '  (' + r + ')')); }
// Una función por tipo, y con texto distinto: V8 comparte entre las de igual texto lo que aprende de los tipos, y el acceso dejaría de ser monomórfico.
let unica = 0; const nueva = (...x) => { x.push(x.pop() + ' //' + unica++); return new Function(...x); };
const lee = () => nueva('a', 'v', 'let s = 0; for (let j = 0; j < v; j++) for (let i = 0; i < a.length; i++) s += a[i]; return s;');
const leeE = () => nueva('a', 'v', 'let s = 0; for (let j = 0; j < v; j++) for (let i = 0; i < a.length; i++) s = (s + a[i]) | 0; return s;');
const escribe = x => nueva('a', 'v', 'for (let j = 0; j < v; j++) for (let i = 0; i < a.length; i++) a[i] = ' + x + ';');
print('orden de bytes: ' + (new Uint8Array(new Uint32Array([1]).buffer)[0] ? 'little' : 'big'));
for (const T of [Uint8Array, Int16Array, Uint16Array, Int32Array]) { const a = new T(N).fill(3); mide('leer ' + T.name, leeE(), a); mide('escribir ' + T.name, escribe('i'), a); }
for (const T of [Uint32Array, Float32Array, Float64Array]) { const a = new T(N).fill(1.5); mide('leer ' + T.name, lee(), a); mide('escribir ' + T.name, escribe(T === Uint32Array ? 'i' : 'i + 0.5'), a); }
{ const a = new Array(N).fill(1.5); mide('leer Array de double', lee(), a); mide('escribir Array de double', escribe('i + 0.5'), a); }
for (const le of [true, false]) { const d = new DataView(new ArrayBuffer(N * 8));
  mide('DataView getFloat64 ' + (le ? 'LE' : 'BE'), nueva('d', 'v', `let s = 0; for (let j = 0; j < v; j++) for (let i = 0; i < ${N * 8}; i += 8) s += d.getFloat64(i, ${le}); return s;`), d); }
