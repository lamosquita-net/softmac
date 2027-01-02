// d8 --enable-inspector inspector-texto.js
// Los mensajes de depuración llevan texto: latino, no latino y pares suplentes. Ida (JSON -> V8) y vuelta (V8 -> JSON).
// Con ppc-0004 sin poner, en PowerPC el texto no latino llega con los bytes cambiados y el resultado no coincide.
let respuestas = {}, mal = 0, n = 0;
function receive(m) { const o = JSON.parse(m); if (o.id) respuestas[o.id] = o; }
function manda(method, params) { const id = ++n; send(JSON.stringify({id, method, params})); return respuestas[id]; }
function manda_escapado(method, params) {  // todo lo no ASCII como \uXXXX
  const id = ++n;
  send(JSON.stringify({id, method, params}).replace(/[\u0080-\uffff]/g, c => '\\u' + c.charCodeAt(0).toString(16).padStart(4, '0')));
  return respuestas[id];
}
function igual(que, sale, espera) {
  if (sale === espera) { print('bien', que); return; }
  mal++; const h = s => typeof s === 'string' ? [...Array(s.length).keys()].map(i => s.charCodeAt(i).toString(16)).join(' ') : String(s);
  print('MAL', que, '| sale', h(sale), '| espera', h(espera));
}
const textos = {
  ascii: 'hola', latino: 'año ñandú ÿ', euro: '€3,14', griego: 'αβγ Ω', ruso: 'Привет', chino: '漢字かな',
  emoji: '💩👬', suplente_suelto: 'a\ud83dz', mezcla: 'añ€漢💩', simetrico: '\u0101\u4e4e', largo: '€ñ漢'.repeat(5000)
};
for (const [nombre, t] of Object.entries(textos)) for (const [como, f] of [['tal cual', manda], ['escapado', manda_escapado]]) {
  let r = f('Runtime.evaluate', {expression: JSON.stringify(t) + '.split("").map(c => c.charCodeAt(0)).join()', returnByValue: true});
  igual(`${nombre}, ${como}, ida`, r?.result?.result?.value, t.split('').map(c => c.charCodeAt(0)).join());
  r = f('Runtime.evaluate', {expression: JSON.stringify(t), returnByValue: true});
  igual(`${nombre}, ${como}, ida y vuelta`, r?.result?.result?.value, t);
}
// Un campo que V8 guarda tal cual del mensaje, sin pasar por JavaScript.
globalThis.objeto = {'ключ€': 'válor漢'};
const o = manda('Runtime.evaluate', {expression: 'objeto', objectGroup: 'grupo€'}).result.result.objectId;
const p = manda('Runtime.getProperties', {objectId: o, ownProperties: true}).result.result[0];
igual('nombre de propiedad', p.name, 'ключ€'); igual('valor de propiedad', p.value.value, 'válor漢');
const f = manda('Runtime.callFunctionOn', {objectId: o, functionDeclaration: 'function(a) { return this["ключ€"] + a; }', arguments: [{value: '€漢'}], returnByValue: true});
igual('argumento de función', f.result.result.value, 'válor漢€漢');
print('FIN', mal, 'mal');
if (mal) quit(1);
