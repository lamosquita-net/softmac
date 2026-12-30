// ¿Se encuentran los índices altos? Entre 2^31 y 2^32-2 pasan por texto; sin -fno-strict-aliasing, GCC leía "4294967294" como 4 y «in» daba false.
// La idea y los índices son de codeG5. Uso: d8 [opciones] indices-altos.js
let malas = 0, n = 0;
for (const [nombre, crea] of [['array', () => []], ['objeto', () => ({})]])
  for (const i of [5, 100000, 9999999, 16777215, 16777216, 99999999, 536870911, 536870912, 1073741823, 1073741824, 2147483647, 2147483648, 4294967293, 4294967294, 4294967295, 4294967296, 9007199254740991]) {
    const o = crea(); o[i] = 1; const t = String(i), otro = crea(); otro[t] = 1;
    const r = [i in o, Reflect.has(o, i), Object.hasOwn(o, i), o[i] === 1, t in o, o[t] === 1, i in otro, otro[i] === 1, Object.keys(o)[0] === t, delete o[i], !Object.hasOwn(o, i), !(i in o)];
    n += r.length; if (r.includes(false)) { malas++; print('MAL ' + nombre + ' ' + i + ': ' + r.map(Number).join('')); }
  }
{ const k = 0xffffffff - 1, a = []; a[k - 1] = 'v-1'; a[k] = 'v'; let visto; n++;
  try { a.reduceRight((s, v, i) => { visto = i; throw 0; }, 0); } catch (e) {} if (visto !== k) { malas++; print('MAL reduceRight empieza en ' + visto); } }
print('índices altos: ' + n + ' comprobaciones, ' + malas + ' MAL');
if (malas) throw new Error('indices-altos: ' + malas + ' fallos');
