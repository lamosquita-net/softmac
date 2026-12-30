// ¿a partir de qué índice falla «in»? Array disperso, objeto normal y typed array aparte
function mira(nombre, crea) { let r = [];
  for (const i of [5, 100000, 9999999, 16777215, 16777216, 99999999, 536870911, 536870912, 1073741823, 1073741824, 2147483647, 2147483648, 4294967293, 4294967294, 4294967295, 4294967296, 9007199254740991]) {
    const o = crea(); o[i] = 1; r.push(i + ':' + (i in o ? 1 : 0) + (Reflect.has(o, i) ? 1 : 0) + (Object.hasOwn(o, i) ? 1 : 0) + (o[i] === 1 ? 1 : 0) + (delete o[i] ? 1 : 0) + (Object.hasOwn(o, i) ? 1 : 0)); }
  print(nombre + ' (in, has, hasOwn, leer, delete, queda):\n  ' + r.join(' ')); }
mira('array', () => []); mira('objeto', () => ({}));
