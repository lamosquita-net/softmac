// Prueba larga de memoria: crea y suelta objetos de todo tipo y comprueba que no se estropean ni se acumulan.
// Uso: d8 --expose-gc memoria-larga.js -- MINUTOS
const MIN = +(globalThis.arguments && arguments[0]) || 1, fin = Date.now() + MIN * 60000;
let semilla = 12345; const az = n => (semilla = (Math.imul(semilla, 1103515245) + 12345) >>> 0) % n;
let malas = 0, vueltas = 0; const ig = (que, a, b) => { if (!Object.is(a, b)) { if (malas++ < 20) print('MAL ' + que + ' vuelta ' + vueltas + ': ' + a + ' / ' + b); } };
const VIVOS = 3000, vivos = new Array(VIVOS), mapa = new Map(), debiles = new WeakMap(); let recogidos = 0, registrados = 0;
const fr = new FinalizationRegistry(() => recogidos++);
const bytesWasm = new Uint8Array([0, 97, 115, 109, 1, 0, 0, 0, 1, 7, 1, 96, 2, 127, 127, 1, 127, 3, 2, 1, 0, 7, 5, 1, 1, 102, 0, 0, 10, 9, 1, 7, 0, 32, 0, 32, 1, 106, 11]);
function nuevo(n) { // cada objeto lleva su número, y con él se puede comprobar entero
  switch (n % 9) {
    case 0: return { n, a: n + 0.5, b: 'x' + n, c: { d: [n, n + 1] } };
    case 1: { const t = new Float64Array(1 + n % 500); t.fill(n + 0.25); return t; }
    case 2: { const t = new Int32Array(1 + n % 2000); t[t.length - 1] = n; return t; }
    case 3: { const a = []; for (let i = 0; i < n % 200; i++) a.push(i & 1 ? n + i : n + i + 0.5); return a; }
    case 4: return ('t' + n).repeat(1 + n % 40);
    case 5: { const m = new Map(); for (let i = 0; i < n % 50; i++) m.set('k' + i, n + i); return m; }
    case 6: return () => n;
    case 7: return (BigInt(n) << 100n) + BigInt(n);
    case 8: { const o = {}; for (let i = 0; i < n % 30; i++) o['p' + (n + i)] = i; return o; }
  }
}
function comprueba(n, o) {
  switch (n % 9) {
    case 0: ig('objeto', o.n + o.a + o.b + o.c.d[1], n + n + 0.5 + 'x' + n + (n + 1)); break;
    case 1: ig('Float64Array', o[o.length - 1], n + 0.25); ig('largo', o.length, 1 + n % 500); break;
    case 2: ig('Int32Array', o[o.length - 1], n); break;
    case 3: ig('largo de array', o.length, n % 200); for (let i = 0; i < o.length; i += 17) ig('array', o[i], i & 1 ? n + i : n + i + 0.5); break;
    case 4: ig('texto', o, ('t' + n).repeat(1 + n % 40)); break;
    case 5: ig('mapa', o.size, n % 50); if (o.size) ig('mapa k', o.get('k' + (o.size - 1)), n + o.size - 1); break;
    case 6: ig('función', o(), n); break;
    case 7: ig('BigInt', o, (BigInt(n) << 100n) + BigInt(n)); break;
    case 8: ig('propiedades', Object.keys(o).length, n % 30); break;
  }
}
const usado = async () => { gc(); const p = performance.measureMemory(); gc(); return (await p).total.jsMemoryEstimate; };
const medidas = []; let contador = 0, proxima = 0; const paso = MIN * 60000 / 12, t0 = Date.now();
async function tanda() {
  for (let k = 0; k < 4000; k++) {
    const i = az(VIVOS), v = vivos[i]; if (v) { comprueba(v.n, v.o); if (v.clave) { ig('WeakMap', debiles.get(v.clave), v.n); } mapa.delete(v.n); }
    const n = contador++, clave = k % 10 ? null : {}, o = nuevo(n); vivos[i] = { n, o, clave }; mapa.set(n, o);
    if (clave) { debiles.set(clave, n); fr.register(clave, 0); registrados++; }
  }
  const f = new Function('a', 'let s=0; for(let i=0;i<300;i++) s+=a*i+' + vueltas + '; return s'); ig('código nuevo', f(2), 89700 + 300 * vueltas);
  if (vueltas % 20 === 0) { ig('wasm', new WebAssembly.Instance(new WebAssembly.Module(bytesWasm)).exports.f(vueltas, 3), vueltas + 3); const m = new WebAssembly.Memory({ initial: 16 }); new Uint32Array(m.buffer)[262143] = vueltas; ig('memoria wasm', new Uint32Array(m.buffer)[262143], vueltas); }
  if (vueltas % 50 === 0) { const g = new ArrayBuffer(16 << 20); new Uint8Array(g)[g.byteLength - 1] = 7; ig('16 MB', new Uint8Array(g)[(16 << 20) - 1], 7); }
  if (vueltas % 10 === 0) { const j = JSON.parse(JSON.stringify(Array.from({ length: 200 }, (_, i) => ({ i, t: 'ñ' + i, d: i / 3 })))); ig('JSON', j[199].d, 199 / 3); }
  try { (function r(x) { return x ? r(x - 1) + 1 : 0; })(1e6); } catch (e) { ig('pila', e instanceof RangeError, true); }
  ig('mapa y vivos', mapa.size, vivos.filter(Boolean).length); vueltas++;
  const t = Date.now();
  if (t - t0 >= proxima) { proxima += paso; medidas.push(await usado()); print(((t - t0) / 60000).toFixed(1) + ' min: ' + vueltas + ' tandas, montón ' + (medidas.at(-1) / 1048576).toFixed(1) + ' MB, recogidos ' + recogidos + ' de ' + registrados + ', mal ' + malas); }
  if (t < fin) setTimeout(paso1, 0); else await final();
}
async function final() {
  vivos.forEach(v => v && comprueba(v.n, v.o)); const m = await usado(), base = medidas[2] || medidas[0];
  const crece = m > base * 1.3 + 4e6;
  print('memoria larga: ' + vueltas + ' tandas, ' + contador + ' objetos, ' + malas + ' mal; montón ' + (base / 1048576).toFixed(1) + ' -> ' + (m / 1048576).toFixed(1) + ' MB' + (crece ? ' CRECE' : '') + '; recogidos ' + recogidos + ' de ' + registrados);
  if (malas || crece || recogidos < registrados * 0.5) throw new Error('memoria-larga: FALLO');
}
function paso1() { tanda().catch(e => { print(e.stack || e); quit(1); }); }
paso1();
