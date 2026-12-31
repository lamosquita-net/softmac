// Claves con escapes en JSON.parse. Uso: d8 json-claves.js
// Escribe una línea por caso que falla y acaba con «BIEN n» o «FALLO n de m» (y un error, para que d8 salga con estado 1).
var vivos = [], k = 0, total = 0, mal = 0;
// Cada caso usa una primera clave única: así la forma del objeto tiene una sola continuación posible y el atajo se usa.
// Los objetos se preparan con el propio JSON.parse; con {} tendrían otra forma y no se vería nada.
// «cola» va detrás en el texto: con una letra fuera de Latin-1, el analizador es el de 16 bits.
function caso(vista, texto, debe, valor, cola) {
  var p = 'zq' + (k++);
  for (var i = 0; i < 3; i++) {
    var o = {}; o[p] = 1; o[vista] = valor;
    vivos.push(JSON.parse(JSON.stringify(o)));
  }
  var uno = '{"' + p + '":1,"' + texto + '":2' + cola + '}';
  var r = Object.keys(JSON.parse(uno))[1];
  var a = Object.keys(JSON.parse('[' + uno + ',' + uno + ']')[1])[1];
  total++;
  if (r !== debe || a !== debe) {
    mal++;
    print('FALLO ' + JSON.stringify([vista, texto, cola]) + ': ' + JSON.stringify([r, a]) + ', debe ' + JSON.stringify(debe));
  }
}
['', ',"\u20ac":3'].forEach(function (cola) {
  [1, 'x', null].forEach(function (valor) {
    [['\\', '\\u0061', 'a'], ['\\u0061', '\\u0061', 'a'], ['\\u', '\\u0061', 'a'], ['\\u006', '\\u0061', 'a'],
     ['\\', '\\n', '\n'], ['\\n', '\\n', '\n'], ['\\', '\\"', '"'],
     ['a\\', 'a\\u0062', 'ab'], ['a\\u', 'a\\u0062', 'ab'], ['a\\u0062', 'a\\u0062', 'ab'],
     // Sin escapes, o con la clave buena ya vista: tienen que seguir bien.
     ['ab', 'ab', 'ab'], ['ab', 'a\\u0062', 'ab'], ['', '', '']
    ].forEach(function (c) { caso(c[0], c[1], c[2], valor, cola); });
  });
});
print(mal ? 'FALLO ' + mal + ' de ' + total : 'BIEN ' + total);
if (mal) throw new Error('claves con escapes');
