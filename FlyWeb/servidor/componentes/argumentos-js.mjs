// Reglas +js(...) que no admite el motor de la 1.x (adblock-rust 0.7.9).
//
// Sus plantillas tienen nueve huecos ({{1}}..{{9}}) y el motor no tolera una regla con más argumentos. Las 2.x (0.8.11) y
// 3.x (0.13.3) sí. Como el list.txt es el mismo para todas, esas reglas salen de la lista: quitarReglas().
// La cuenta es la del motor 0.7.x, no la de uBlock Origin: separa en cada coma sin barra delante, TAMBIÉN dentro de comillas.
// comprobarLista() es el control antes de publicar: vuelve a contar y pregunta al motor por cada sitio que nombra una regla +js.
export const MAX_ARGUMENTOS = 9 // sin contar el nombre del scriptlet

const JS = /^([^#]*)#@?#\+js\((.*)\)$/
const partes = (regla) => regla.trim().match(JS)

// Copia de parse_scriptlet_args (adblock-rust 0.7.9 y 0.7.17), sin el nombre. null si no es una regla +js.
export function cuentaArgumentos (regla) {
  const m = partes(regla); if (!m) return null
  const args = m[2].replace(/\\+$/, '')
  return args.trim() ? args.split(',').filter((p, i, t) => i === t.length - 1 || !p.endsWith('\\')).length - 1 : 0
}
const sobra = (regla) => (cuentaArgumentos(regla) ?? 0) > MAX_ARGUMENTOS

export function quitarReglas (lineas) {
  return { lineas: lineas.filter((l) => !sobra(l)), quitadas: lineas.filter(sobra) }
}

// Sitios que nombran las reglas +js, como nombres de host (ejemplo.* → ejemplo.com).
export function sitiosConJs (lineas) {
  const s = new Set()
  for (const l of lineas) for (const h of partes(l)?.[1].split(',') ?? []) if (h.trim()) s.add(h.trim().replace(/^~/, '').replace(/\.\*$/, '.com'))
  return [...s]
}

// Un recurso de prueba por cada nombre que usan las reglas: así el resultado no depende de qué recursos tenga instalados cada uno.
function recursosDePrueba (lineas) {
  const nombres = new Set()
  for (const l of lineas) { const n = partes(l)?.[2].split(',')[0].trim().replace(/\.js$/, ''); if (n) nombres.add(n) }
  const content = Buffer.from([1, 2, 3, 4, 5, 6, 7, 8, 9].map((i) => `{{${i}}}`).join(' ')).toString('base64')
  return [...nombres].map((n) => ({ name: `${n}.js`, aliases: [], kind: { mime: 'application/javascript' }, content }))
}

// Lanza un error si la lista no se puede publicar. Devuelve los sitios preguntados y en cuántos hubo algo que inyectar.
export function comprobarLista (Engine, FilterSet, lineas) {
  const malas = lineas.filter(sobra)
  if (malas.length) throw new Error(`${malas.length} reglas +js con más de ${MAX_ARGUMENTOS} argumentos: ${malas[0].slice(0, 120)}`)
  const r = preguntar(Engine, FilterSet, lineas)
  if (r.falla) throw new Error(`el motor falla en ${r.falla}`)
  if (r.sitios && !r.conScript) throw new Error('el motor no inyecta nada en ningún sitio: la comprobación no vale')
  return r
}

// Solo la pregunta al motor, sin contar argumentos. Para en el primer sitio que falla: después, el motor ya no responde bien en ninguno.
export function preguntar (Engine, FilterSet, lineas) {
  const fsx = new FilterSet(true); fsx.addFilters(lineas)
  const motor = new Engine(fsx, true); motor.useResources(recursosDePrueba(lineas))
  const sitios = sitiosConJs(lineas); let conScript = 0
  for (const s of sitios) {
    try { conScript += Boolean(motor.urlCosmeticResources(`https://${s}/`).injected_script) } catch { return { sitios: sitios.length, conScript, falla: s } }
  }
  return { sitios: sitios.length, conScript, falla: null }
}
