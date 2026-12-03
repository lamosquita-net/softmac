// Firma en bak de los componentes de Shields de FlyWeb (plan B). Sin dependencias: solo Node (≥ 18) y este
// directorio (zip.mjs, crx3.mjs). Lo ejecuta flyweb-firma.service una vez al día, como el usuario flywebfirma.
//
// 1. Descarga indice.json y los zips sin firmar que construye GitHub Actions (release «shields» del repo).
// 2. Comprueba cada zip: SHA-256 del índice; solo manifest.json y sus ficheros de datos; la clave del manifest es la
//    NUESTRA; la versión es mayor que la ya firmada (nada de volver atrás); en el catálogo (regional_catalog.json
//    para la 1.x y list_catalog.json para la 2.0), cada lista apunta a nuestro ID y nuestra clave, sin repetir
//    componente y con los permisos de uBlock Origin como máximo; una lista no pierde más de la mitad de sus reglas.
// 3. resources.json (el único componente con JavaScript; el de la 1.x «recursos» y el de la 2.0 «recursos-20») solo se
//    firma si su SHA-256 está en el fichero de aprobados, que mantiene el HUMANO. Si no, no se firma y se avisa con el hash.
// 4. Firma (CRX3 + prueba de publicador), deja <salida>/release/<id>/extension_<versión>.crx, catalog.json
//    (go-update) y _estado.json (público), y lo sube a ns2 con rsync (clave restringida a ese directorio).
// 5. Con --google, copia además los componentes de Google sin volver a firmarlos (google.mjs) y los añade al catálogo.
//
// Uso: node firmar.mjs --origen <URL o dir> --claves <dir> --salida <dir> --aprobados <fichero> [--google] [--subir <host ssh>]
import { execFileSync } from 'child_process'
import crypto from 'crypto'
import fs from 'fs'
import path from 'path'
import { leerZip } from './zip.mjs'
import { firmarCrx, idDe, spki } from './crx3.mjs'
import { espejoGoogle } from './google.mjs'

const args = process.argv.slice(2)
const opt = (n) => { const i = args.indexOf(n); return i >= 0 ? args[i + 1] : undefined }
const ORIGEN = opt('--origen'); const CLAVES = opt('--claves'); const SALIDA = opt('--salida')
const APROBADOS = opt('--aprobados'); const SUBIR = opt('--subir'); const GOOGLE = args.includes('--google')
if (!ORIGEN || !CLAVES || !SALIDA || !APROBADOS) {
  console.error('Uso: node firmar.mjs --origen <URL o dir> --claves <dir> --salida <dir> --aprobados <f> [--google] [--subir <host>]')
  process.exit(2)
}

const sha256 = (b) => crypto.createHash('sha256').update(b).digest('hex')
const traer = async (nombre) => {
  if (!/^https:\/\//.test(ORIGEN)) return fs.readFileSync(path.join(ORIGEN, nombre))
  const r = await fetch(`${ORIGEN.replace(/\/$/, '')}/${nombre}`)
  if (r.status !== 200) throw new Error(`${nombre}: HTTP ${r.status}`)
  return Buffer.from(await r.arrayBuffer())
}
const leerClave = (nombre) => {
  const f = path.join(CLAVES, `${nombre}.pem`)
  if (fs.statSync(f).mode & 0o077) throw new Error(`${f}: permisos demasiado abiertos (debe ser 0600)`)
  return fs.readFileSync(f, 'utf8')
}
const escribir = (f, d) => { fs.writeFileSync(f + '.tmp', d); fs.renameSync(f + '.tmp', f) }
const versionValida = (v) => /^\d{1,5}\.\d{1,5}\.\d{1,5}$/.test(v) && v.split('.').every((p) => +p < 65536)
const mayor = (a, b) => { const x = a.split('.').map(Number); const y = b.split('.').map(Number); for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] > y[i]; return false }
const contarReglas = (t) => t.split('\n').filter((l) => l && !l.startsWith('!') && !l.startsWith('[')).length
// Datos locales: lo que lee la 1.57 de la carpeta 1/. Greaselion debe ir vacío: bak nunca firma scripts inyectables.
const DATOS_LOCALES = ['1/debounce.json', '1/clean-urls.json', '1/request-otr.json', '1/https-upgrade-exceptions-list.txt',
  '1/localhost-permission-allow-list.txt', '1/Greaselion.json']
// catalogo: un solo componente con el catálogo de la 1.x (regional_catalog.json) y el de la 2.0 (list_catalog.json), siempre los dos.
// recursos-20: los recursos de la 2.0 (adblock-rust 0.8), con su propio ID y clave; 'recursos' queda congelado para la 1.x.
const FICHEROS = (n) => n === 'recursos' || n === 'recursos-20' ? ['resources.json'] : n === 'catalogo' ? ['regional_catalog.json', 'list_catalog.json'] : n === 'datos-locales' ? DATOS_LOCALES : ['list.txt']
const NOMBRE = /^(defecto|primera-parte|recursos|recursos-20|catalogo|datos-locales|lista-[A-Za-z0-9-]{1,64})$/

const ESTADO = path.join(SALIDA, 'firmado.json')
const estado = fs.existsSync(ESTADO) ? JSON.parse(fs.readFileSync(ESTADO, 'utf8')) : {}
const aprobados = new Set(fs.readFileSync(APROBADOS, 'utf8').split('\n').map((l) => l.replace(/#.*/, '').trim()).filter(Boolean))
const publicador = leerClave('publicador')
const fallos = []; const pendientes = []

const indice = JSON.parse(await traer('indice.json'))
// El catálogo se comprueba contra nuestras claves de lista: primero se leen todas las que tenemos.
const nuestras = Object.fromEntries(fs.readdirSync(CLAVES).filter((f) => /^lista-.*\.pem$/.test(f))
  .map((f) => { const der = spki(fs.readFileSync(path.join(CLAVES, f), 'utf8')); return [f.slice(6, -4), { id: idDe(der), b64: der.toString('base64') }] }))

// list_catalog.json (2.0): cada entrada usa NUESTRO ID y NUESTRA clave (la de su lista regional, o la de la lista por
// defecto o la de primera parte, que tienen ID propio), sin repetir componente, y solo con los permisos de uBlock Origin
// (bit 0): bak nunca firma un catálogo que dé más permisos a una lista.
const propias = Object.fromEntries(['defecto', 'primera-parte'].filter((n) => fs.existsSync(path.join(CLAVES, `${n}.pem`)))
  .map((n) => { const der = spki(fs.readFileSync(path.join(CLAVES, `${n}.pem`), 'utf8')); return [n, { id: idDe(der), b64: der.toString('base64') }] }))
// nuestras es un objeto normal: sin hasOwn, un uuid «constructor» o «__proto__» devolvería algo del prototipo.
const deLista = (uuid) => typeof uuid === 'string' && Object.hasOwn(nuestras, uuid) ? nuestras[uuid] : undefined
const usaClave = (comp, k) => typeof comp?.component_id === 'string' && typeof comp?.base64_public_key === 'string' &&
  comp.component_id === k.id && comp.base64_public_key === k.b64
const validarCatalogo20 = (catalogo) => {
  if (!Array.isArray(catalogo) || !catalogo.length) throw new Error('list_catalog.json vacío o no es una lista')
  for (const n of ['defecto', 'primera-parte']) if (!propias[n]) throw new Error(`en bak falta la clave de ${n}`)
  const vistos = new Set()
  for (const e of catalogo) {
    const comp = e?.list_text_component
    const k = deLista(e?.uuid) ?? Object.values(propias).find((p) => p.id === comp?.component_id)
    if (typeof e?.uuid !== 'string' || !k || !usaClave(comp, k)) {
      throw new Error(`la lista ${e?.uuid} del list_catalog no usa nuestra clave`)
    }
    if (vistos.has(k.id)) throw new Error(`el componente ${k.id} sale dos veces en list_catalog`)
    vistos.add(k.id)
    if (!Number.isInteger(e.permission_mask) || e.permission_mask < 0 || e.permission_mask > 1) throw new Error(`${e.uuid}: permission_mask no válido`)
    for (const b of ['hidden', 'default_enabled', 'first_party_protections']) if (typeof e[b] !== 'boolean') throw new Error(`${e.uuid}: ${b} no es booleano`)
    for (const t of ['title', 'desc', 'url', 'support_url']) if (typeof e[t] !== 'string') throw new Error(`${e.uuid}: ${t} no es texto`)
    for (const u of [e.url, e.support_url]) if (u && !/^https:\/\//.test(u)) throw new Error(`${e.uuid}: enlace que no es https`)
    if (!Array.isArray(e.langs) || !e.langs.every((l) => typeof l === 'string')) throw new Error(`${e.uuid}: langs no válido`)
    if (e.platforms !== undefined && !(Array.isArray(e.platforms) && e.platforms.every((l) => typeof l === 'string'))) throw new Error(`${e.uuid}: platforms no válido`)
  }
  // Sin la lista por defecto y la de primera parte, la 2.0 se quedaría sin bloqueo de serie: no se firma.
  for (const n of ['defecto', 'primera-parte']) {
    if (!vistos.has(propias[n].id)) throw new Error(`list_catalog no lleva la entrada de ${n}`)
  }
}

for (const c of indice.componentes ?? []) {
  try {
    if (!NOMBRE.test(c.nombre)) throw new Error('nombre no válido')
    const clave = leerClave(c.nombre); const der = spki(clave); const id = idDe(der)
    const prev = estado[c.nombre]
    const zip = await traer(`${c.nombre}.zip`)
    if (sha256(zip) !== c.sha256) throw new Error('el SHA-256 del zip no coincide con el índice')
    const ficheros = leerZip(zip)
    const esperados = ['manifest.json', ...FICHEROS(c.nombre)]
    if (ficheros.size !== esperados.length || !esperados.every((f) => ficheros.has(f))) throw new Error(`contenido inesperado: ${[...ficheros.keys()]}`)
    const m = JSON.parse(ficheros.get('manifest.json'))
    if (m.manifest_version !== 2 || m.key !== der.toString('base64')) throw new Error('el manifest no lleva nuestra clave')
    if (!versionValida(m.version) || m.version !== c.version) throw new Error(`versión no válida: ${m.version}`)
    const datos = FICHEROS(c.nombre).length === 1 ? ficheros.get(FICHEROS(c.nombre)[0])
      : Buffer.concat(FICHEROS(c.nombre).flatMap((f) => [Buffer.from(f + '\0'), ficheros.get(f), Buffer.from('\0')]))
    const contenido = sha256(datos)
    if (prev && prev.contenido === contenido) { console.log(`= ${c.nombre.padEnd(46)} sin cambios (${prev.version})`); continue }
    if (prev && !mayor(m.version, prev.version)) throw new Error(`versión ${m.version} no posterior a la firmada (${prev.version})`)
    let reglas
    if (c.nombre === 'recursos' || c.nombre === 'recursos-20') {
      const recursos = JSON.parse(datos)
      if (c.nombre === 'recursos-20') {
        // Defensa en profundidad antes de pedir la aprobación: ningún scriptlet «trusted» (nombre o alias trusted-…, ni los
        // alias rpnt.js / replace-node-text.js de uno) y ningún recurso con permisos propios.
        const malo = recursos.find((r) => [r.name, ...(r.aliases ?? [])].some((n) => /^trusted-|^(rpnt|replace-node-text)\.js$/.test(n)) || (r.permission ?? 0) !== 0)
        if (malo) throw new Error(`recursos-20 lleva un recurso «trusted» o con permisos: ${malo.name}`)
      }
      if (!aprobados.has(contenido)) { pendientes.push(contenido); throw new Error(`recursos nuevos SIN APROBAR: ${contenido}`) }
    } else if (c.nombre === 'catalogo') {
      for (const e of JSON.parse(ficheros.get('regional_catalog.json'))) {
        const k = deLista(e?.uuid)
        if (!k || !usaClave(e.list_text_component, k)) {
          throw new Error(`la lista ${e.uuid} del catálogo no usa nuestra clave`)
        }
      }
      validarCatalogo20(JSON.parse(ficheros.get('list_catalog.json')))
    } else if (c.nombre === 'datos-locales') {
      reglas = 0
      for (const f of DATOS_LOCALES) {
        const t = ficheros.get(f).toString('utf8')
        if (f === '1/Greaselion.json') { if (t.trim() !== '[]') throw new Error('Greaselion.json no está vacío'); continue }
        if (f.endsWith('.json')) {
          const r = JSON.parse(t)
          if (!Array.isArray(r) || !r.every((x) => x && Array.isArray(x.include))) throw new Error(`${f}: formato inesperado`)
          reglas += r.length
        } else reglas += t.split('\n').filter((l) => l.trim() && !l.trim().startsWith('#')).length
      }
      if (prev?.reglas && reglas < prev.reglas / 2) throw new Error(`${reglas} reglas frente a ${prev.reglas}; no se firma`)
    } else {
      reglas = contarReglas(datos.toString('utf8'))
      if (prev?.reglas && reglas < prev.reglas / 2) throw new Error(`${reglas} reglas frente a ${prev.reglas}; no se firma`)
    }
    const crx = firmarCrx(zip, clave, [publicador])
    const dir = path.join(SALIDA, 'release', id); fs.mkdirSync(dir, { recursive: true })
    const nombre = `extension_${m.version.replace(/\./g, '_')}.crx`
    escribir(path.join(dir, nombre), crx)
    // Se conservan la versión nueva y la anterior (descargas en curso); el resto se borra.
    const quedan = new Set([nombre, prev && `extension_${prev.version.replace(/\./g, '_')}.crx`])
    for (const f of fs.readdirSync(dir)) if (!quedan.has(f)) fs.rmSync(path.join(dir, f))
    estado[c.nombre] = { id, titulo: m.name, version: m.version, contenido, sha256: sha256(crx), tamano: crx.length, reglas }
    console.log(`+ ${c.nombre.padEnd(46)} ${m.version} ${id}${reglas !== undefined ? ` ${reglas} reglas` : ''}`)
  } catch (e) {
    fallos.push(`${c.nombre}: ${e.message}`)
  }
}
for (const f of indice.fallos ?? []) fallos.push(`(construcción) ${f}`)
if (Array.isArray(indice.esperados)) for (const n of Object.keys(estado)) if (!indice.esperados.includes(n)) { delete estado[n]; console.log(`- ${n} (ya no está en listas.json)`) }

// Google: los que ya estaban se quedan en el catálogo aunque hoy falle la consulta.
const google = GOOGLE ? await espejoGoogle(SALIDA) : { componentes: [], fallos: [], avisos: [] }
fallos.push(...google.fallos)

const cat = [...Object.values(estado), ...google.componentes].map((e) => ({ ID: e.id, Version: e.version, SHA256: e.sha256, Title: e.titulo, Size: e.tamano }))
escribir(path.join(SALIDA, 'catalog.json'), JSON.stringify(cat, null, 1))
escribir(path.join(SALIDA, '_estado.json'), JSON.stringify({ firmado: new Date().toISOString(), ublock: indice.ublock,
  componentes: Object.entries(estado).map(([nombre, e]) => ({ nombre, id: e.id, version: e.version })),
  google: google.componentes.map((e) => ({ nombre: e.titulo, id: e.id, version: e.version })),
  fallos: fallos.length, avisos: google.avisos, recursos_pendientes: pendientes }, null, 1))
escribir(ESTADO, JSON.stringify(estado, null, 1))

// Subida: primero los CRX, después el catálogo (que nunca apunte a un fichero que aún no está) y al final la limpieza.
if (SUBIR) {
  const rsync = (...a) => execFileSync('rsync', ['-rt', '--chmod=D755,F644', ...a], { stdio: 'inherit' })
  rsync(path.join(SALIDA, 'release') + '/', `${SUBIR}:release/`)
  rsync(path.join(SALIDA, 'catalog.json'), path.join(SALIDA, '_estado.json'), `${SUBIR}:`)
  rsync('--delete', path.join(SALIDA, 'release') + '/', `${SUBIR}:release/`)
}
for (const a of google.avisos) console.error('AVISO ' + a)
for (const f of fallos) console.error('FALLO ' + f)
for (const p of pendientes) console.error(`Para aprobar los recursos, tras revisarlos: echo ${p} >> ${APROBADOS}`)
process.exit(fallos.length ? 1 : 0)
