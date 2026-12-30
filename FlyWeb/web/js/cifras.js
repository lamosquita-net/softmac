// Cifras de FlyWeb: lee cifras.csv (fecha,tipo,dmg,descargas) y rellena la tabla. Sin dependencias ni nada externo.
'use strict'
document.addEventListener('DOMContentLoaded', async () => {
  const enUso = document.getElementById('en-uso')
  const tabla = document.getElementById('tabla')
  const tablaLin = document.getElementById('tabla-linux')
  const tablaSw = document.getElementById('tabla-software')
  try {
    const r = await fetch('cifras.csv', { cache: 'no-cache' })
    if (!r.ok) throw new Error(r.status)
    const filas = (await r.text()).trim().split('\n').slice(1).map((l) => l.split(','))
    const hace30 = new Date(Date.now() - 30 * 864e5).toISOString().slice(0, 10)
    const v = {}
    const lin = {}
    const sw = {}
    for (const [fecha, tipo, dmg, n] of filas) {
      if (tipo === 'lin') {
        const y = (lin[dmg] ??= { n: 0, n30: 0 })
        y.n += Number(n)
        if (fecha >= hace30) y.n30 += Number(n)
        continue
      }
      if (tipo === 'sw' || tipo === 'gh') {
        const z = (sw[dmg] ??= { sw: 0, sw30: 0, gh: 0 })
        z[tipo] += Number(n)
        if (tipo === 'sw' && fecha >= hace30) z.sw30 += Number(n)
        continue
      }
      if (tipo !== 'web' && tipo !== 'act') continue
      const x = (v[dmg] ??= { web: 0, act: 0, web30: 0, act30: 0 })
      x[tipo] += Number(n)
      if (fecha >= hace30) x[tipo + '30'] += Number(n)
    }
    const num = (s) => s.replace(/^FlyWeb-|\.dmg$/g, '').split('.').map(Number)
    const orden = Object.keys(v).sort((a, b) => {
      const x = num(a); const y = num(b)
      for (let i = 0; i < Math.max(x.length, y.length); i++) if ((x[i] ?? 0) !== (y[i] ?? 0)) return (y[i] ?? 0) - (x[i] ?? 0)
      return 0
    })
    for (const dmg of orden) {
      const tr = tabla.insertRow()
      for (const c of [dmg.replace(/^FlyWeb-|\.dmg$/g, ''), v[dmg].web30, v[dmg].web, v[dmg].act30, v[dmg].act]) tr.insertCell().textContent = c
    }
    const verLin = (s) => s.replace(/^flyweb_|_amd64\.deb$/g, '')
    const numLin = (s) => verLin(s).split(/[.-]/).map(Number)
    const ordenLin = Object.keys(lin).sort((a, b) => {
      const x = numLin(a); const y = numLin(b)
      for (let i = 0; i < Math.max(x.length, y.length); i++) if ((x[i] ?? 0) !== (y[i] ?? 0)) return (y[i] ?? 0) - (x[i] ?? 0)
      return 0
    })
    for (const deb of ordenLin) {
      const tr = tablaLin.insertRow()
      for (const c of [verLin(deb), lin[deb].n30, lin[deb].n]) tr.insertCell().textContent = c
    }
    if (!ordenLin.length) tablaLin.insertRow().insertCell().textContent = 'Todavía no hay descargas contadas.'
    // Otro software: un título y una tabla por programa, versión más nueva arriba. Lo que no se reconoce va a «Otros».
    const programa = (f) => {
      const base = f.replace(/\.(dmg|tar\.gz|dylib|zip|pkg)$/, '')
      const m = base.match(/^(.*?)-?(\d+(?:\.\d+)*)$/)
      if (!m || !m[1]) return { id: 'zz-otros', titulo: 'Otros', ver: [], nombre: base }
      const pref = m[1]
      let id = pref.toLowerCase().replace(/-?ppc$/, '')
      let titulo = pref.replace(/-?PPC$/i, '')
      const ver = m[2].split('.').map(Number)
      // FlyFUSE: los del G5 son FlyFUSE-ppc-… y los que salieron antes de ese nombre (0.1 a 0.6); los demás, los de Mac.
      if (/^flyfuse(-ppc)?$/i.test(pref)) {
        const ppc = /ppc$/i.test(pref) || (ver[0] === 0 && (ver[1] ?? 0) <= 6)
        id = ppc ? 'flyfuse-b-ppc' : 'flyfuse-a-mac'
        titulo = ppc ? 'FlyFUSE para PowerPC (Leopard)' : 'FlyFUSE para Mac (macOS 10.14 o posterior)'
      }
      return { id, titulo, ver, nombre: base.replace(/-(?=[0-9]+(\.[0-9]+)*$)/, ' ') }
    }
    const grupos = {}
    for (const f of Object.keys(sw)) {
      const p = programa(f)
      ;(grupos[p.id] ??= { titulo: p.titulo, filas: [] }).filas.push({ ...p, f })
    }
    for (const id of Object.keys(grupos).sort()) {
      const g = grupos[id]
      g.filas.sort((a, b) => {
        for (let i = 0; i < Math.max(a.ver.length, b.ver.length); i++) if ((a.ver[i] ?? 0) !== (b.ver[i] ?? 0)) return (b.ver[i] ?? 0) - (a.ver[i] ?? 0)
        return a.nombre < b.nombre ? -1 : 1
      })
      const h = document.createElement('h3')
      h.textContent = g.titulo
      const caja = document.createElement('div')
      caja.className = 'tabla-ancha'
      const t = document.createElement('table')
      t.className = 'cifras'
      const cab = t.insertRow()
      for (const c of ['Programa', 'Desde nuestra web, 30 días', 'Desde nuestra web, total', 'GitHub (sin IP), total']) cab.appendChild(document.createElement('th')).textContent = c
      for (const x of g.filas) {
        const tr = t.insertRow()
        for (const c of [x.nombre, sw[x.f].sw30, sw[x.f].sw, sw[x.f].gh]) tr.insertCell().textContent = c
      }
      caja.appendChild(t)
      tablaSw.append(h, caja)
    }
    if (!Object.keys(sw).length) tablaSw.textContent = 'Todavía no hay descargas contadas.'
    const ultima = orden[0]
    const fechas = filas.filter((f) => f[1] !== 'sw' && f[1] !== 'gh').map((f) => f[0]).sort()
    const desde = fechas[0]
    const hasta = fechas[fechas.length - 1]
    enUso.textContent = ultima
      ? `FlyWeb ${ultima.replace(/^FlyWeb-|\.dmg$/g, '')} en uso (aprox.): ${v[ultima].web + v[ultima].act}. Contado del ${desde} al ${hasta}; se actualiza cada hora (el día de hoy, hasta la última hora).`
      : 'Todavía no hay descargas contadas.'
  } catch (e) {
    enUso.textContent = 'No se han podido cargar las cifras.'
  }
})
