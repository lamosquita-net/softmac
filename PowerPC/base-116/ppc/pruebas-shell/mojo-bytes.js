// Bytes que escribe y lee mojo_bindings_lite.js, sin navegador: node mojo-bytes.js <mojo_bindings_lite.js>
// Lo pasa dos veces, como máquina little-endian y como big-endian (kBigEndianHost). node ya se parece al V8 de FlyWeb: sus typed arrays son little-endian.
const fs = require('fs'), vm = require('vm'), T = fs.readFileSync(process.argv[2], 'utf8').replace(/^goog\.provide.*$/gm, ''), B = 'mojo.internal.kBigEndianHost = true;';
if (!T.includes(B)) { console.log('no es el fichero de PowerPC'); process.exit(2); }
let mal = 0; const ve = (n, v, q) => { const s = x => JSON.stringify(x, (_, y) => typeof y == 'bigint' ? y + 'n' : y), ok = s(v) === s(q); if (!ok) mal++; console.log((ok ? 'BIEN ' : 'MAL  ') + n + (ok ? '' : ': ' + s(v) + ', se esperaba ' + s(q))); };
for (const big of [false, true]) {
  const g = { console, TextEncoder, TextDecoder, mojo: { internal: {} } }; g.self = g; vm.createContext(g); vm.runInContext(big ? T : T.replace(B, ''), g);
  const M = g.mojo.internal, I = M.interfaceSupport, p = big ? 'big-endian: ' : 'little-endian: ', le = !big;
  ve(p + 'orden del anfitrión', M.kHostLittleEndian, le);
  const tubo = () => ({ watch: () => ({ cancel() {} }), close() {}, writeMessage() { return 0; } });
  const Uno = class { constructor(h) { this.handle = h; } }, R = {}; M.Struct(R, 'Tres', [M.StructField('a', 0, 0, M.AssociatedInterfaceRequest(Uno), null, false, 0),
    M.StructField('b', 4, 0, M.AssociatedInterfaceRequest(Uno), null, false, 0), M.StructField('n', 8, 0, M.Uint32, 0, false, 0)], [[0, 24]]);
  const spec = (R.$ || R).structSpec, de = I.createEndpoint(tubo());
  const v = {}; for (const k of ['a', 'b']) { const x = I.Endpoint.createAssociatedPair().endpoint0; v[k] = new Uno(x); } v.n = 0x01020304;
  const m = new M.Message(de, 0, M.kMessageFlagExpectsResponse, 7, 0x11223344, spec, v), d = new DataView(m.buffer);
  const c = M.deserializeMessageHeader(d);
  ve(p + 'número de petición, 64 bits', d.getBigUint64(24, le), 0x11223344n); ve(p + 'número de petición, leído', c.requestId, 0x11223344); ve(p + 'versión y mensaje', [c.headerVersion, c.ordinal], [2, 7]);
  const s = 40 + Number(d.getBigUint64(40, le)); ve(p + 'cuántas interfaces asociadas', d.getUint32(s + 4, le), 2);
  const ids = [d.getUint32(s + 8, le), d.getUint32(s + 12, le)]; ve(p + 'sus números, seguidos y pequeños', [ids[1] - ids[0], (ids[0] & 0x7fffffff) < 100], [1, true]);
  const o = new M.Decoder(new DataView(m.buffer, c.headerSize), [], { endpoint: de }).decodeStructInline(spec);
  ve(p + 'sus números, leídos', [o.a.handle.interfaceId_, o.b.handle.interfaceId_], ids); ve(p + 'el entero de al lado', o.n, 0x01020304);
  // Un campo de cada tamaño: lo escrito se mira byte a byte, como lo vería C++, y se vuelve a leer.
  const campos = [['i64', 0, M.Int64, -0x0102030405060708n, 'getBigInt64'], ['u64', 8, M.Uint64, 0xF102030405060708n, 'getBigUint64'], ['f64', 16, M.Double, -1234.5678, 'getFloat64'],
    ['f32', 24, M.Float, 1.5, 'getFloat32'], ['i32', 28, M.Int32, -0x01020304, 'getInt32'], ['u32', 32, M.Uint32, 0xF1020304, 'getUint32'], ['i16', 36, M.Int16, -0x0102, 'getInt16'], ['u16', 38, M.Uint16, 0xF102, 'getUint16'],
    ['b0', 40, M.Bool, true, 0], ['b1', 40, M.Bool, false, 1], ['b2', 40, M.Bool, true, 2]];
  const Q = {}; M.Struct(Q, 'Todos', campos.map(([n, o, tipo]) => M.StructField(n, o, n[0] == 'b' ? +n[1] : 0, tipo, 0, false, 0)), [[0, 56]]);
  const w = {}; for (const c of campos) w[c[0]] = c[3];
  const q = new M.Message(de, 0, 0, 1, 0, (Q.$ || Q).structSpec, w), b = new DataView(q.buffer, 24), r = new M.Decoder(b, [], {}).decodeStructInline((Q.$ || Q).structSpec);
  for (const [n, o, , x, lee] of campos) ve(p + n, [typeof lee == 'number' ? !!(b.getUint8(8 + o) >> (big ? 7 - lee : lee) & 1) : b[lee](8 + o, le), r[n]], [x, x]);
}
console.log('FIN ' + mal + ' mal'); process.exit(mal ? 1 : 0);
