// Prueba de argumentos-js.mjs con el motor 0.7.x (ADBLOCK_RS): una regla +js con un argumento de más hace fallar al motor, el
// control la detecta y, al quitarla, la lista pasa.
// Uso: node pruebas/argumentos-js.mjs [list.txt ya construida...]
//   Con listas construidas, comprueba además que ninguna lleva reglas de esas y que el motor responde en todos sus sitios.
import { createRequire } from 'module'
import fs from 'fs'
import { MAX_ARGUMENTOS, cuentaArgumentos, quitarReglas, sitiosConJs, comprobarLista, preguntar } from '../argumentos-js.mjs'
const require = createRequire(import.meta.url)
const { Engine, FilterSet } = require(process.env.ADBLOCK_RS || 'adblock-rs')

let fallos = 0
const ok = (nombre, cond, detalle = '') => { fallos += !cond; console.log(`${cond ? 'ok  ' : 'FALLO'} ${nombre}${!cond && detalle ? `: ${detalle}` : ''}`) }
const lanza = (f) => { try { f(); return '' } catch (e) { return e.message } }

for (const [regla, n] of [['ejemplo.test##+js(prueba)', 0], ['ejemplo.test##+js(prueba, a, b)', 2], ['ejemplo.test#@#+js(prueba, a)', 1],
  ['ejemplo.test#@#+js()', 0], ['ejemplo.test##+js(prueba, a\\, b, c)', 2], ["ejemplo.test##+js(prueba, 'a, b', c)", 3],
  ['ejemplo.test##+js(prueba, a, )', 2], ['ejemplo.test##+js(prueba, a\\)', 1], ['ejemplo.test##.anuncio', null], ['||ejemplo.test^$script,domain=a.test', null]]) {
  ok(`cuenta ${n} en «${regla}»`, cuentaArgumentos(regla) === n, String(cuentaArgumentos(regla)))
}

const con = (sitio, n) => `${sitio}##+js(prueba, ${Array.from({ length: n }, (_, i) => `a${i}`).join(', ')})`
const justa = ['||anuncio.test^', con('justa.test', MAX_ARGUMENTOS), 'coma.test##+js(prueba, 1\\, 2, 3, 4, 5, 6, 7, 8, 9, 10)']
const larga = [...justa, con('larga.test,otra.*', MAX_ARGUMENTOS + 1)]
ok('los sitios de las reglas', sitiosConJs(larga).join() === 'justa.test,coma.test,larga.test,otra.com', sitiosConJs(larga).join())
const r = preguntar(Engine, FilterSet, larga)
ok('con la regla, el motor falla en su sitio y no antes', r.falla === 'larga.test' && r.conScript === 2, JSON.stringify(r))
ok('sin ella, el motor responde en todos', preguntar(Engine, FilterSet, justa).falla === null)
ok('con la regla, el control corta', lanza(() => comprobarLista(Engine, FilterSet, larga)).includes('1 reglas +js'))
const q = quitarReglas(larga)
ok('quita esa y ninguna más', q.quitadas.length === 1 && q.lineas.join('\n') === justa.join('\n'))
ok('sin la regla, el control pasa', lanza(() => comprobarLista(Engine, FilterSet, q.lineas)) === '', lanza(() => comprobarLista(Engine, FilterSet, q.lineas)))

for (const f of process.argv.slice(2)) {
  const lineas = fs.readFileSync(f, 'utf8').split('\n'); let d; const t = Date.now()
  const e = lanza(() => { d = comprobarLista(Engine, FilterSet, lineas) })
  ok(`${f}${d ? `: ${d.sitios} sitios, ${d.conScript} con scriptlet, ${((Date.now() - t) / 1000).toFixed(1)} s` : ''}`, !e, e)
}
process.exit(fallos ? 1 : 0)
