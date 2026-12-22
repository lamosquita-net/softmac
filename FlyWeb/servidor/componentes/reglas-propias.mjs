// Reglas propias de la lista «defecto» (reglas-propias.txt): lectura, añadido y comprobación.
// Las usan empaquetar.mjs (si la comprobación falla, el componente «defecto» no se publica y bak conserva el anterior)
// y pruebas/reglas-propias.mjs.
import fs from 'fs'

const esComentario = (l) => !l.trim() || l.startsWith('!')

// Solo excepciones acotadas: «@@…$domain=…» sin dominios negados ni comodines de todo («*»). Una regla propia que
// bloquee algo, o que exceptúe en todas partes, cambiaría la lista más de lo que se pretende.
export function reglaValida (l) {
  const m = /^@@\|\|[a-z0-9.-]+\^\$domain=([a-z0-9.|-]+)$/.exec(l)
  return Boolean(m) && m[1].split('|').every((d) => d && !d.startsWith('~') && d.includes('.'))
}

export function leerReglasPropias (fichero) {
  const reglas = fs.readFileSync(fichero, 'utf8').split('\n').map((l) => l.trimEnd()).filter((l) => !esComentario(l))
  const malas = reglas.filter((l) => !reglaValida(l))
  if (malas.length) throw new Error(`reglas propias no admitidas: ${malas.join(' | ')}`)
  if (!reglas.length) throw new Error('reglas-propias.txt no tiene ninguna regla')
  return reglas
}

// La lista por defecto tal cual, más las reglas propias al final (nada más cambia).
export const añadirReglasPropias = (texto, reglas) => `${texto}\n${reglas.join('\n')}`

// Direcciones del antifraude de Stripe (las vistas en la prueba del 2026-12-22).
const COLECTORES = ['https://collector-pxm6kav5mu.px-cloud.net/b/s', 'https://collector-pxm6kav5mu.px-cdn.net/api/v2/collector',
  'https://collector-pxm6kav5mu.pxchk.net/b/s']
export const DIRECCIONES = [...COLECTORES.map((u) => [u, 'xmlhttprequest']), ['https://mpsnare.iesnare.com/snare.js', 'script']]
export const PERMITIDOS = ['https://stripe.com/', 'https://dashboard.stripe.com/', 'https://b.stripecdn.com/']
export const AJENO = 'https://example.com/'

function motorDe (Engine, FilterSet, lineas) {
  const fs_ = new FilterSet(true); fs_.addFilters(lineas)
  return new Engine(fs_, true)
}

// base y conPropias son listas (arrays de líneas). Devuelve la lista de fallos (vacía si todo bien).
//  - Desde stripe.com y desde el marco b.stripecdn.com las cuatro direcciones NO se bloquean.
//  - Desde example.com, lo que la lista base bloqueaba se sigue bloqueando (las reglas no abren nada más).
//    estricto: además exige que la base las bloquee (la prueba sin red usa una base que las bloquea).
export function comprobarReglasPropias (Engine, FilterSet, base, conPropias, estricto = false) {
  const antes = motorDe(Engine, FilterSet, base); const despues = motorDe(Engine, FilterSet, conPropias)
  const fallos = []
  for (const [url, tipo] of DIRECCIONES) {
    for (const origen of PERMITIDOS) {
      if (despues.check(url, origen, tipo)) fallos.push(`${url} sigue bloqueada desde ${origen}`)
    }
    const bloqueabaAntes = antes.check(url, AJENO, tipo)
    if (estricto && !bloqueabaAntes) fallos.push(`la lista base no bloquea ${url} desde ${AJENO} (la prueba esperaba que sí)`)
    if (bloqueabaAntes && !despues.check(url, AJENO, tipo)) fallos.push(`${url} ya no se bloquea desde ${AJENO}`)
  }
  return fallos
}
