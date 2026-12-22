// Prueba de reglas-propias.txt con el motor que diga ADBLOCK_RS (0.7.x para la 1.57) o ADBLOCK_RS_20 (0.8.x para la 2.0):
// el CI la pasa con los dos. Las cuatro direcciones del antifraude de Stripe pasan desde stripe.com y desde el marco
// b.stripecdn.com y se siguen bloqueando desde example.com; las reglas propias son solo excepciones acotadas, y la lista
// por defecto solo cambia en ellas.
// Uso: node pruebas/reglas-propias.mjs [list.txt de «defecto» ya construida]
//   Con la lista construida, comprueba que termina con las reglas propias y que, quitándolas, bloquean desde example.com.
import { createRequire } from 'module'
import fs from 'fs'
import { leerReglasPropias, reglaValida, añadirReglasPropias, comprobarReglasPropias } from '../reglas-propias.mjs'
const require = createRequire(import.meta.url)
const { Engine, FilterSet } = require(process.env.ADBLOCK_RS || 'adblock-rs')

let fallos = 0
const ok = (nombre, cond, detalle = '') => { fallos += !cond; console.log(`${cond ? 'ok  ' : 'FALLO'} ${nombre}${!cond && detalle ? `: ${detalle}` : ''}`) }
const DIR = 'https://collector-pxm6kav5mu.px-cloud.net/b/s'
const aqui = (f) => new URL(f, import.meta.url).pathname

const propias = leerReglasPropias(aqui('../reglas-propias.txt'))
ok('el fichero tiene las cuatro reglas', propias.length === 4, String(propias.length))
ok('todas son excepciones acotadas con $domain=', propias.every(reglaValida))

// Reglas que NO se admiten.
for (const mala of ['||px-cloud.net^', '@@||px-cloud.net^', '@@||px-cloud.net^$domain=~stripe.com', '@@||px-cloud.net^$domain=stripe.com|*',
  '@@||px-cloud.net^$script', '##.anuncio', '@@||px-cloud.net^$domain=localhost']) {
  ok(`rechaza «${mala}»`, !reglaValida(mala))
}

if (process.argv[2]) {
  // Lista «defecto» ya construida (list.txt del zip).
  const lineas = fs.readFileSync(process.argv[2], 'utf8').split('\n')
  ok('termina con las reglas propias, en orden', JSON.stringify(lineas.slice(-propias.length)) === JSON.stringify(propias))
  const base = lineas.slice(0, -propias.length)
  ok('las reglas propias no están antes (solo una vez)', propias.every((r) => !base.includes(r)))
  const f = comprobarReglasPropias(Engine, FilterSet, base, lineas)
  ok('direcciones de Stripe con la lista construida', f.length === 0, f.join(' | '))
} else {
  // Base sintética que bloquea los cuatro dominios en cualquier página, como la lista por defecto.
  const base = ['||px-cloud.net^', '||px-cdn.net^', '||pxchk.net^', '||iesnare.com^', '||ads.example.net^']
  const con = añadirReglasPropias(base.join('\n'), propias).split('\n')
  ok('añadir deja la base igual y las reglas al final', JSON.stringify(con.slice(0, base.length)) === JSON.stringify(base) &&
    JSON.stringify(con.slice(base.length)) === JSON.stringify(propias))
  const f = comprobarReglasPropias(Engine, FilterSet, base, con, true)
  ok('stripe.com y b.stripecdn.com pasan; example.com se sigue bloqueando', f.length === 0, f.join(' | '))
  // Sin las reglas, la comprobación tiene que dar fallos (la prueba no es vacía).
  ok('sin las reglas propias la comprobación falla', comprobarReglasPropias(Engine, FilterSet, base, base, true).length > 0)
  // Otros dominios y otras páginas no cambian.
  const fsx = new FilterSet(true); fsx.addFilters(con); const motor = new Engine(fsx, true)
  ok('ads.example.net sigue bloqueado desde stripe.com', motor.check('https://ads.example.net/a.js', 'https://stripe.com/', 'script'))
  ok('px-cloud.net desde otra-stripe.com.example.org se bloquea', motor.check(DIR, 'https://stripe.com.example.org/', 'xmlhttprequest'))
}
console.log(fallos ? `${fallos} FALLOS` : 'todo bien')
process.exit(fallos ? 1 : 0)
