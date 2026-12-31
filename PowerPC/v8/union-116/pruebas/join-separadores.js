// Array.prototype.join y los separadores que no caben (crbug 522126182). Para d8:
//   d8 join-separadores.js            comprobaciones rápidas; acaba en BIEN <n>
//   d8 join-separadores.js -- largo   el caso del fallo: sin el arreglo, un proceso de 32 bits escribe fuera de una cadena. Sin
//                                     el arreglo recorre 4.000 millones de huecos: puede tardar muchos minutos en caerse.
let bien = 0, mal = 0;
function caso(nombre, hecho, esperado) {
  let r;
  try { r = hecho(); } catch (e) { r = e instanceof RangeError ? 'RangeError' : String(e); }
  if (r === esperado) { bien++; } else { mal++; print('MAL ' + nombre + ': ' + String(r).slice(0, 60) + ' y no ' + String(esperado).slice(0, 60)); }
}
if (arguments[0] === 'largo') {
  const a = new Array(0xfffffffc);
  a[0] = 'A'.repeat(0x100000);
  caso('largo', () => a.join(',').length, 'RangeError');
} else {
  // La cadena más larga: 2^28-16 en 32 bits, 2^29-24 en 64.
  let L = 2 ** 28 - 16;
  try { 'a'.repeat(L + 1); L = 2 ** 29 - 24; } catch (e) {}
  const largo = (n, s) => () => new Array(n).join(s).length;
  for (const s of [1, 2, 3, 7, 1000, 65536]) {
    const sep = 'x'.repeat(s), n = Math.floor(L / s);
    caso('justo ' + s, largo(n + 1, sep), n * s);
    caso('uno más ' + s, largo(n + 2, sep), 'RangeError');
  }
  // Productos que dan la vuelta en 31 y en 32 bits.
  for (const [n, s] of [[65537, 65536], [65537, 32768], [65538, 65536], [131073, 32768], [2 ** 20 + 1, 4096], [2 ** 20 + 1, 2048]]) {
    const sep = 'x'.repeat(s);
    caso('vuelta ' + n + ' ' + s, largo(n, sep), 'RangeError');
    caso('vuelta con elemento ' + n + ' ' + s, () => { const a = new Array(n); a[0] = 'q'; return a.join(sep).length; }, 'RangeError');
    caso('objeto ' + n + ' ' + s, () => Array.prototype.join.call({length: n, 0: 'q'}, sep).length, 'RangeError');
    caso('typed array ' + n + ' ' + s, () => new Uint8Array(n).join(sep).length, 'RangeError');
  }
  for (const n of [2 ** 28, 2 ** 29, 2 ** 30, 2 ** 30 + 1, 2 ** 31 - 1, 2 ** 31, 2 ** 32 - 1]) {
    caso('muy largo ' + n, () => n > L ? largo(n + (n == L + 1 ? 1 : 0), ',')() : 'RangeError', n - 1 > L ? 'RangeError' : (n > L ? n : 'RangeError'));
    caso('sin separador ' + n, () => new Array(n).join(''), '');
  }
  caso('toLocaleString', () => { const a = new Array(2 ** 32 - 1); a[0] = 1; return a.toLocaleString(); }, 'RangeError');
  // Longitudes raras de objetos, que llegan como número con decimales, texto o negativas.
  const une = Array.prototype.join, o = {0: 'a', 1: 'b', 2: 'c'};
  const con = length => () => une.call(Object.assign({length}, o), '-');
  for (const [l, e] of [[3.5, 'a-b-c'], [3.0, 'a-b-c'], ['3', 'a-b-c'], [1.9, 'a'], [0.5, ''], [-1, ''], [NaN, ''], [-0, ''], [{valueOf: () => 2.7}, 'a-b']])
    caso('length ' + String(l), con(l), e);
  let d = 1.5; d *= 2;  // 3 guardado en un campo double
  caso('length double', con(d), 'a-b-c');
  // Contra una versión hecha a mano, con huecos, vacíos y repetidos.
  const valores = [undefined, null, '', 'a', 'a', 'ñ', '€', 7, 1.5, true, [1, [2]], 'bb'];
  let x = 12345;
  const azar = n => (x = (Math.imul(x, 1103515245) + 12345) >>> 0, (x >>> 8) % n);
  for (let i = 0; i < 400; i++) {
    const n = azar(30), a = new Array(n), sep = ['', ',', '--', '€', 'abc'][azar(5)];
    let e = '';
    for (let k = 0; k < n; k++) {
      if (azar(3)) a[k] = valores[azar(valores.length)];
      if (k) e += sep;
      if (a[k] !== undefined && a[k] !== null) e += String(a[k]);
    }
    if (i % 4 == 0) { a[100000] = 'z'; a.length = n; }  // de diccionario
    caso('azar ' + i, () => a.join(sep), e);
  }
}
print(mal ? 'FALLO ' + mal + ' de ' + (bien + mal) : 'BIEN ' + bien);
