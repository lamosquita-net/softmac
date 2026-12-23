'use strict';
/* Maqueta. No guarda nada: al recargar vuelve todo a su sitio. */

const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = (t) => String(t).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const llano = (t) => String(t).normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
const cuerpo = $('#cuerpo');
const E = { quien: CASA, centro: CASA, anio: 1932, tipo: 'todo', persona: '', rama: null, vista: null, consulta: '' };

/* ---------- Familia ---------- */
const P = (id) => PERSONAS[id];
const entero = (id) => `${P(id).nombre} ${P(id).apellidos}`;
const corto = (id) => `${P(id).nombre} ${P(id).apellidos.split(' ')[0]}`;
const vivo = (p) => !p.muere && HOY - p.nace < 105;
const fechas = (p) => `${p.lugarN || p.id !== 'amparo' ? p.nace : 'hacia ' + p.nace} – ${p.muere || (vivo(p) ? '' : '?')}`.trim().replace(/–$/, '– hoy');
const padres = (id) => [P(id).padre, P(id).madre].filter(Boolean);
const bodaDe = (id) => BODAS.find((b) => b[0] === id || b[1] === id);
const pareja = (id) => { const b = bodaDe(id); return b ? (b[0] === id ? b[1] : b[0]) : null; };
const hijos = (id) => Object.values(PERSONAS).filter((p) => p.padre === id || p.madre === id).sort((a, b) => a.nace - b.nace).map((p) => p.id);
const hermanos = (id) => { const p = P(id); return Object.values(PERSONAS).filter((q) => q.id !== id && ((p.padre && q.padre === p.padre) || (p.madre && q.madre === p.madre))).sort((a, b) => a.nace - b.nace).map((q) => q.id); };
const mediosDe = (id) => MEDIOS.filter((m) => (m.de || []).includes(id) || (m.gente || []).some((g) => g[0] === id));
const medio = (id) => MEDIOS.find((m) => m.id === id);

function subir(id, meta, n = 0) { if (id === meta) return n; for (const q of padres(id)) { const r = subir(q, meta, n + 1); if (r !== null) return r; } return null; }
function parentesco(id) {
  if (id === CASA) return 'Persona principal';
  const m = P(id).sexo === 'm', g = (h, f) => (m ? f : h);
  const s = subir(CASA, id), b = subir(id, CASA);
  if (s) return [g('Padre', 'Madre'), g('Abuelo', 'Abuela'), g('Bisabuelo', 'Bisabuela'), g('Tatarabuelo', 'Tatarabuela')][s - 1];
  if (b) return [g('Hijo', 'Hija'), g('Nieto', 'Nieta')][b - 1];
  if (hermanos(CASA).includes(id)) return g('Hermano', 'Hermana');
  if (pareja(CASA) === id) return g('Marido', 'Mujer');
  if (padres(CASA).some((x) => hermanos(x).includes(id))) return g('Tío', 'Tía');
  if (hermanos(CASA).some((x) => hijos(x).includes(id))) return g('Sobrino', 'Sobrina');
  if (hijos(CASA).some((x) => pareja(x) === id)) return g('Yerno', 'Nuera');
  return 'Familia';
}
// Ramas que lleva cada persona (según los cuatro abuelos de la persona principal)
function ramas(id, visto = {}) {
  if (visto[id]) return visto[id];
  const propias = Object.keys(RAMAS).filter((r) => RAMAS[r].raiz === id || subir(RAMAS[r].raiz, id) !== null);
  if (propias.length) return (visto[id] = propias);
  return (visto[id] = [...new Set(padres(id).flatMap((x) => ramas(x, visto)))]);
}
const color = (r) => `var(--${r})`;
function mezcla(id, modo = 'conic') {
  const r = ramas(id); if (!r.length) return color('N'); if (r.length === 1) return color(r[0]);
  const n = 100 / r.length, trozos = r.map((x, i) => `${color(x)} ${i * n}% ${(i + 1) * n}%`).join(', ');
  return modo === 'conic' ? `conic-gradient(${trozos})` : `linear-gradient(180deg, ${trozos})`;
}
const cara = (id, t = 46) => `<span class="anillo" style="--t:${t}px;background:${mezcla(id)}">${retrato(id)}</span>`;

function hechos(id) {
  const p = P(id), pr = PRUEBAS[id] || {}, l = [];
  p._h ||= (() => {
    if (p.lugarN || pr.n) l.push({ anio: p.nace, t: 'Nacimiento', lugar: p.lugarN, d: '', prueba: pr.n });
    else l.push({ anio: p.nace, t: 'Nacimiento, fecha calculada', lugar: '', d: '', prueba: null });
    const b = bodaDe(id); if (b) l.push({ anio: b[2], t: `Boda con ${entero(pareja(id))}`, corto: 'Boda', lugar: b[3], d: '', prueba: b[4] });
    for (const h of HECHOS[id] || []) l.push({ anio: h[0], t: h[1], lugar: h[2], d: h[3], prueba: h[4] });
    if (p.muere) l.push({ anio: p.muere, t: 'Muerte', lugar: p.lugarM, d: `A los ${p.muere - p.nace} años`, prueba: pr.m });
    return l.sort((x, y) => x.anio - y.anio);
  })();
  return p._h;
}

/* ---------- Avisos ---------- */
let reloj;
function avisar(texto, deshacer) {
  $('#aviso')?.remove(); clearTimeout(reloj);
  const d = document.createElement('div'); d.id = 'aviso'; d.setAttribute('role', 'status');
  d.innerHTML = `<span>${esc(texto)}</span>`;
  if (deshacer) { const b = document.createElement('button'); b.textContent = 'Deshacer'; b.onclick = () => { deshacer(); d.remove(); }; d.append(b); }
  cuerpo.append(d); reloj = setTimeout(() => d.remove(), 6000);
}

/* ---------- 1. Árbol ---------- */
const CW = 122, CH = 112, SEP = 18, ALTO = 146, CARA = 62, MED = -CH / 2 + CARA / 2; // MED: altura del centro del retrato
let cam = { x: 0, y: 0, k: 1 }, limites = null;

function colocar(foco) {
  const n = new Map(), lin = [], huecos = [];
  const pon = (id, x, y) => n.set(id, { x, y });
  const ancho = (id, d) => { const pp = d < 3 ? padres(id) : []; return pp.length ? Math.max(CW + SEP, pp.reduce((s, q) => s + ancho(q, d + 1), 0)) : CW + SEP; };
  const sube = (id, x, y, d) => {
    const pp = padres(id);
    if (d >= 3 && pp.length) return;
    if (!pp.length) { if (d < 3) { huecos.push({ id, x, y: y - CH / 2 - 34 }); lin.push({ d: `M${x} ${y - CH / 2}V${y - CH / 2 - 18}`, ids: [] }); } return; }
    const w = pp.map((q) => ancho(q, d + 1)); let cx = x - w.reduce((a, b) => a + b, 0) / 2; const yy = y - ALTO, xs = [];
    pp.forEach((q, i) => { const px = cx + w[i] / 2; cx += w[i]; pon(q, px, yy); xs.push(px); });
    pp.forEach((q, i) => { lin.push({ d: `M${xs[i]} ${yy + MED}H${x}V${y - CH / 2}`, ids: [q, id] }); sube(q, xs[i], yy, d + 1); });
  };
  const anchoB = (id, d) => { const par = pareja(id), propio = (par ? 2 * CW + 10 : CW) + SEP; const h = d < 2 ? hijos(id) : []; return Math.max(propio, h.reduce((s, q) => s + anchoB(q, d + 1), 0)); };
  const baja = (id, cx, y, d) => { // cx = centro de la pareja
    const h = d < 2 ? hijos(id) : []; if (!h.length) return;
    let x = cx - h.reduce((s, q) => s + anchoB(q, d + 1), 0) / 2; const yy = y + ALTO;
    for (const q of h) {
      const w = anchoB(q, d + 1), c = x + w / 2, par = pareja(q); x += w;
      const qx = par ? c - (CW + 10) / 2 : c; pon(q, qx, yy);
      if (par) { pon(par, qx + CW + 10, yy); lin.push({ d: `M${qx} ${yy + MED}H${qx + CW + 10}`, ids: [q, par] }); }
      lin.push({ d: `M${cx} ${y + (d || pareja(id) ? MED : CH / 2)}V${yy - CH / 2 - 17}H${qx}V${yy - CH / 2}`, ids: [id, q] });
      baja(q, c, yy, d + 1);
    }
  };
  pon(foco, 0, 0); sube(foco, 0, 0, 0);
  const par = pareja(foco); let der = 0;
  if (par) { pon(par, CW + 10, 0); der = CW + 10; lin.push({ d: `M0 ${MED}H${CW + 10}`, ids: [foco, par] }); }
  hermanos(foco).forEach((h, i) => { const x = -(i + 1) * (CW + SEP); pon(h, x, 0); lin.push({ d: `M0 ${-CH / 2 - 17}H${x}V${-CH / 2}`, ids: [h] }); });
  baja(foco, der / 2, 0, 0);
  return { n, lin, huecos };
}

function verArbol() {
  cuerpo.className = 'con-lateral';
  cuerpo.innerHTML = `<section id="arbol" class="pantalla" aria-label="Árbol"><div id="lienzo"><svg class="lineas"></svg></div>
    <div id="leyenda" class="flota">${Object.entries(RAMAS).map(([k, r]) => `<button data-rama="${k}" aria-pressed="false"><i class="punto" style="background:${color(k)}"></i>${r.nombre}</button>`).join('')}</div>
    <div id="zoom" class="flota"><button data-z="0.8" aria-label="Alejar">−</button><button data-z="1.25" aria-label="Acercar">+</button><button data-z="todo">Ver todo</button><button data-z="casa">Volver a ${P(CASA).nombre}</button></div>
  </section><aside id="lateral" aria-label="Persona elegida"></aside>`;
  const z = $('#arbol');
  let a = null;
  z.addEventListener('pointerdown', (e) => { if (e.target.closest('button')) return; a = { x: e.clientX - cam.x, y: e.clientY - cam.y }; z.setPointerCapture(e.pointerId); z.classList.add('arrastra'); });
  z.addEventListener('pointermove', (e) => { if (a) { cam.x = e.clientX - a.x; cam.y = e.clientY - a.y; mueve(); } });
  const suelta = () => { a = null; z.classList.remove('arrastra'); };
  z.addEventListener('pointerup', suelta); z.addEventListener('pointercancel', suelta);
  z.addEventListener('wheel', (e) => { e.preventDefault(); const r = z.getBoundingClientRect(); if (e.ctrlKey || e.metaKey || Math.abs(e.deltaY) >= 100) zoom(Math.exp(-e.deltaY * (e.ctrlKey ? .01 : .0015)), e.clientX - r.left, e.clientY - r.top); else { cam.x -= e.deltaX; cam.y -= e.deltaY; mueve(); } }, { passive: false });
  z.addEventListener('click', (e) => {
    const c = e.target.closest('[data-id]'), g = e.target.closest('[data-z]'), r = e.target.closest('[data-rama]'), h = e.target.closest('[data-hueco]');
    if (c) { E.quien = c.dataset.id; pintaArbol(); }
    else if (g) { const v = g.dataset.z; if (v === 'todo') encuadra(); else if (v === 'casa') centrar(CASA); else zoom(+v, z.clientWidth / 2, z.clientHeight / 2); }
    else if (r) { E.rama = E.rama === r.dataset.rama ? null : r.dataset.rama; pintaArbol(); }
    else if (h) avisar(`Aquí se escribirían los padres de ${P(h.dataset.hueco).nombre} sin salir del árbol. En la maqueta no se añaden personas.`);
  });
  z.addEventListener('dblclick', (e) => { const c = e.target.closest('[data-id]'); if (c) centrar(c.dataset.id); });
  pintaArbol(); encuadra();
}
function mueve() { const l = $('#lienzo'); if (l) l.style.transform = `translate(${cam.x}px,${cam.y}px) scale(${cam.k})`; }
function zoom(f, x, y) { const k = Math.min(2, Math.max(.25, cam.k * f)); cam.x = x - (x - cam.x) * k / cam.k; cam.y = y - (y - cam.y) * k / cam.k; cam.k = k; mueve(); }
function encuadra() {
  const z = $('#arbol'), b = limites, m = 30, pie = 56;
  cam.k = Math.min(1.1, (z.clientWidth - m * 2) / (b.x2 - b.x1), (z.clientHeight - m * 2 - pie) / (b.y2 - b.y1));
  cam.x = (z.clientWidth - (b.x1 + b.x2) * cam.k) / 2; cam.y = (z.clientHeight - pie - (b.y1 + b.y2) * cam.k) / 2; mueve();
}
function centrar(id) { E.centro = E.quien = id; pintaArbol(); encuadra(); }
function pintaArbol() {
  const { n, lin, huecos } = colocar(E.centro), l = $('#lienzo');
  if (!n.has(E.quien)) E.quien = E.centro;
  const viejas = new Map($$('.carta', l).map((c) => [c.dataset.id, c]));
  const xs = [], ys = [];
  for (const [id, q] of n) {
    let c = viejas.get(id); viejas.delete(id); const p = P(id);
    if (!c) { c = document.createElement('button'); c.dataset.id = id; c.innerHTML = `${cara(id, CARA)}<span class="datos"><span class="nombre">${esc(p.nombre)}</span><span class="ape">${esc(p.apellidos.split(' ')[0])}</span><span class="suave chico num">${fechas(p)}</span></span>`; l.append(c); }
    c.className = 'carta' + (id === E.quien ? ' elegida' : '') + (E.rama && !ramas(id).includes(E.rama) ? ' apagada' : '');
    c.style.transform = `translate(${q.x - CW / 2}px,${q.y - CH / 2}px)`; xs.push(q.x); ys.push(q.y);
  }
  for (const c of viejas.values()) c.remove();
  $$('.hueco', l).forEach((h) => h.remove());
  for (const h of huecos) { const b = document.createElement('button'); b.className = 'hueco'; b.dataset.hueco = h.id; b.textContent = 'Añadir padres'; b.style.transform = `translate(${h.x - 66}px,${h.y - 17}px)`; l.append(b); ys.push(h.y); }
  $('.lineas', l).innerHTML = lin.map((s) => `<path d="${s.d}"${s.ids.includes(E.quien) ? ' class="viva"' : ''}/>`).join('');
  limites = { x1: Math.min(...xs) - CW / 2, x2: Math.max(...xs) + CW / 2, y1: Math.min(...ys) - CH / 2, y2: Math.max(...ys) + CH / 2 };
  $$('[data-rama]').forEach((b) => b.setAttribute('aria-pressed', b.dataset.rama === E.rama));
  pintaLateral();
}
function pintaLateral() {
  const id = E.quien, p = P(id), m = mediosDe(id);
  $('#lateral').innerHTML = `<div class="cab">${cara(id, 76)}<div><h2>${esc(entero(id))}</h2><p class="suave num">${fechas(p)}</p><p class="suave">${parentesco(id)}${p.oficio ? ' · ' + p.oficio : ''}</p></div></div>
    <div class="acciones"><a class="boton fuerte" style="text-decoration:none" href="#ficha/${id}">Abrir ficha</a>${id !== E.centro ? '<button class="boton" id="centra">Centrar el árbol aquí</button>' : ''}</div>
    <ul class="lista-hechos">${hechos(id).map((h) => `<li><span class="num suave">${h.anio}</span><span>${esc(h.t)}${h.lugar ? `<br><span class="suave chico">${esc(h.lugar)}</span>` : ''}</span></li>`).join('')}</ul>
    ${m.length ? `<div class="tira">${m.slice(0, 6).map((x) => `<button data-medio="${x.id}" aria-label="${esc(x.titulo)}">${escena(x)}</button>`).join('')}</div>` : '<p class="suave">Todavía no hay fotos ni documentos.</p>'}`;
  const c = $('#centra'); if (c) c.onclick = () => centrar(id);
}

/* ---------- 2. Ficha ---------- */
function verFicha(id) {
  if (P(id)) E.quien = id; id = E.quien;
  const p = P(id), hs = hechos(id), fin = p.muere || (vivo(p) ? HOY : p.nace + 70), m = mediosDe(id);
  const x = (a) => Math.max(0, Math.min(100, (a - p.nace) / (fin - p.nace) * 100));
  const falta = [];
  if (!p.padre && !p.madre) falta.push('Quiénes fueron sus padres'); if (!p.lugarN) falta.push('Dónde nació');
  if (!p.muere && !vivo(p)) falta.push('Cuándo y dónde murió'); const sp = hs.filter((h) => !h.prueba).length; if (sp) falta.push(sp === 1 ? 'La prueba de 1 hecho' : `Las pruebas de ${sp} hechos`);
  const grupo = (t, l) => (l.length ? `<h3>${t}</h3>${l.map((q) => `<button data-ficha="${q}">${cara(q, 42)}<span><span class="nombre">${esc(entero(q))}</span><br><span class="suave chico num">${fechas(P(q))}</span></span></button>`).join('')}` : '');
  // Rótulos de la vida: solo los que caben sin pisarse
  let ult = -20;
  const marcas = hs.map((h, i) => { const q = x(h.anio), cabe = q - ult >= 13; if (cabe) ult = q; return `<button class="${h.prueba ? '' : 'sin'}" style="left:${q}%" data-hecho="${i}" aria-label="${h.anio}, ${esc(h.t)}" title="${h.anio} · ${esc(h.t)}"></button>${cabe ? `<span class="a num" style="left:${q}%">${h.anio}</span><span class="b" style="left:${q}%">${esc((h.corto || h.t).split(/,| al | a la | la «/)[0])}</span>` : ''}`; }).join('');
  cuerpo.className = '';
  cuerpo.innerHTML = `<section id="ficha" class="pantalla" aria-label="Ficha"><div class="hoja">
    <div class="cab">${cara(id, 116)}<div><h1>${esc(entero(id))}</h1><p class="num">${fechas(p)}${p.muere ? ` · vivió ${p.muere - p.nace} años` : vivo(p) ? ` · ${HOY - p.nace} años` : ''}</p><p class="suave">${parentesco(id)}${p.oficio ? ' · ' + p.oficio : ''}${vivo(p) ? ' · No se comparte: persona viva' : ''}</p></div>
      <div class="acciones"><button class="boton" id="alarbol">Ver en el árbol</button><button class="boton" id="altiempo">Ver en el tiempo</button></div></div>
    <div class="vida"><div class="eje"></div>${marcas}</div>
    <div class="dos"><div>
      <section><h2>Su vida</h2><div class="bloque">${hs.map((h, i) => filaHecho(h, i)).join('')}</div></section>
      ${NOTAS[id] ? `<section><h2>Lo que se cuenta</h2><p style="max-width:62ch;font-size:15.5px;line-height:1.6">${esc(NOTAS[id])}</p></section>` : ''}
      ${m.length ? `<section><h2>Fotos y documentos</h2><div class="tira">${m.map((q) => `<button data-medio="${q.id}" aria-label="${esc(q.titulo)}" title="${esc(q.titulo)}">${escena(q)}</button>`).join('')}</div></section>` : ''}
    </div><div>
      ${falta.length ? `<section class="falta"><h2>Falta por saber</h2><ul>${falta.map((f) => `<li>${f}</li>`).join('')}</ul></section>` : ''}
      <section><h2>Su familia</h2><div class="gente">${grupo('Padres', padres(id)) + grupo('Pareja', [pareja(id)].filter(Boolean)) + grupo('Hijos', hijos(id)) + grupo('Hermanos', hermanos(id))}</div></section>
    </div></div></div></section>`;
  $('#alarbol').onclick = () => { E.centro = id; ir('arbol'); };
  $('#altiempo').onclick = () => { E.anio = Math.round((p.nace + fin) / 2); ir('tiempo'); };
  $('#ficha').addEventListener('click', (e) => {
    const h = e.target.closest('[data-hecho]'), ed = e.target.closest('[data-editar]'), no = e.target.closest('[data-cancelar]');
    if (h) { const f = $(`#h${h.dataset.hecho}`); f.scrollIntoView({ block: 'center', behavior: 'smooth' }); f.classList.remove('resalta'); void f.offsetWidth; f.classList.add('resalta'); }
    if (ed) { const i = +ed.dataset.editar; $$('.hecho form').forEach((f) => f.remove()); editar(id, i); }
    if (no) $$('.hecho form').forEach((f) => f.remove());
  });
}
function filaHecho(h, i) {
  const m = h.prueba && medio(h.prueba);
  return `<div class="hecho" id="h${i}"><div class="fila"><span class="num suave">${h.anio}</span><span><b>${esc(h.t)}</b>${h.lugar ? `<br>${esc(h.lugar)}` : ''}${h.d ? `<br><span class="suave">${esc(h.d)}</span>` : ''}</span>
    <span class="derecha">${m ? `<button class="prueba enlace" data-medio="${m.id}">Ver prueba</button>` : '<span class="prueba no">Sin prueba</span>'}<button class="prueba enlace" data-editar="${i}" aria-label="Cambiar ${esc(h.t)}">Cambiar</button></span></div></div>`;
}
function editar(id, i) {
  const h = hechos(id)[i], f = document.createElement('form');
  f.innerHTML = `<label for="ea">Año</label><input id="ea" inputmode="numeric" pattern="[0-9]{4}" required value="${h.anio}"><label for="el">Lugar</label><input id="el" value="${esc(h.lugar)}" list="lugares"><datalist id="lugares">${lugares().map((l) => `<option value="${esc(l)}">`).join('')}</datalist><label for="ed">Detalle</label><input id="ed" value="${esc(h.d)}"><div class="acciones"><button class="boton fuerte">Guardar</button><button type="button" class="boton" data-cancelar>Cancelar</button></div>`;
  f.onsubmit = (e) => {
    e.preventDefault(); const antes = { ...h };
    Object.assign(h, { anio: +$('#ea').value, lugar: $('#el').value.trim(), d: $('#ed').value.trim() }); sincroniza(id, h); verFicha(id);
    avisar('Cambio guardado', () => { Object.assign(h, antes); sincroniza(id, h); if ($('#ficha')) verFicha(id); });
  };
  $(`#h${i}`).append(f); $('#ea').focus(); $('#ea').select();
}
function sincroniza(id, h) { const p = P(id); if (h.t.startsWith('Nacimiento')) { p.nace = h.anio; p.lugarN = h.lugar; } if (h.t === 'Muerte') { p.muere = h.anio; p.lugarM = h.lugar; } if (h.corto === 'Boda') { const b = bodaDe(id); b[2] = h.anio; b[3] = h.lugar; delete P(pareja(id))._h; } }
const lugares = () => [...new Set([...Object.values(PERSONAS).flatMap((p) => [p.lugarN, p.lugarM]), ...MEDIOS.map((m) => m.lugar)])].filter(Boolean).sort((a, b) => a.localeCompare(b, 'es'));

/* ---------- 3. Línea de tiempo ---------- */
const T0 = 1830, T1 = 2030, px = (a) => (a - T0) / (T1 - T0) * 100;
function verTiempo() {
  const grupos = [...Object.keys(RAMAS).map((r) => [r, Object.values(PERSONAS).filter((p) => ramas(p.id).join() === r)]), ['N', Object.values(PERSONAS).filter((p) => ramas(p.id).length !== 1)]];
  cuerpo.className = '';
  cuerpo.innerHTML = `<section id="tiempo" class="pantalla" aria-label="Línea de tiempo"><div id="tcab"><span class="anio" id="anio"></span><div><p id="frase" aria-live="polite"></p><input type="range" id="regla" min="${T0}" max="${HOY}" aria-label="Año"></div><button class="boton" id="mfotos"></button></div>
    <div id="tgraf"><div class="tzona">${Array.from({ length: 10 }, (_, i) => T0 + i * 20).map((a) => `<div class="decada num" style="left:${px(a)}%">${a}</div>`).join('')}
      ${HISTORIA.map(([a, b, t]) => `<div class="epoca" style="left:${px(a)}%;width:max(3px,${px(b) - px(a)}%)"><span>${t}</span></div>`).join('')}<div id="cursor"></div>
      ${grupos.map(([r, l]) => `<div class="grupo">${l.sort((a, b) => a.nace - b.nace).map((p) => { const fin = p.muere || (vivo(p) ? HOY : p.nace + 60), b = bodaDe(p.id); return `<div class="trow" data-t="${p.id}" data-a="${p.nace}" data-b="${fin}"><button class="quien" data-ficha="${p.id}">${esc(corto(p.id))}</button><div class="barra${p.muere || vivo(p) ? '' : ' duda'}" style="left:${px(p.nace)}%;width:${px(fin) - px(p.nace)}%;background:${mezcla(p.id, 'lineal')}"></div>${b ? `<i class="boda" style="left:${px(b[2])}%" title="Boda, ${b[2]}"></i>` : ''}</div>`; }).join('')}</div>`).join('')}
    <div style="height:150px"></div></div></div></section>`;
  const z = $('.tzona');
  const lee = (e) => { const r = z.getBoundingClientRect(), a = Math.round(T0 + (e.clientX - r.left) / r.width * (T1 - T0)); if (a >= T0 && a <= HOY) ponAnio(a); };
  $('#tgraf').addEventListener('pointermove', lee); $('#tgraf').addEventListener('pointerdown', lee);
  $('#regla').oninput = (e) => ponAnio(+e.target.value);
  $('#mfotos').onclick = () => ir('fotos', 'd' + Math.floor(E.anio / 10) * 10);
  ponAnio(E.anio);
}
function ponAnio(a) {
  E.anio = a; $('#anio').textContent = a; $('#regla').value = a; $('#cursor').style.left = px(a) + '%';
  const v = [];
  $$('.trow').forEach((r) => { const viva = a >= +r.dataset.a && a <= +r.dataset.b; r.classList.toggle('vive', viva); $('.edad', r)?.remove(); if (viva) { v.push(r.dataset.t); const s = document.createElement('span'); s.className = 'edad num'; s.style.left = px(a) + '%'; s.textContent = a - r.dataset.a; r.append(s); } });
  const pasa = [...new Set(v.flatMap((id) => hechos(id).filter((h) => h.anio === a).map((h) => h.corto === 'Boda' ? `Boda de ${[id, pareja(id)].sort().map((q) => P(q).nombre).join(' y ')}` : h.t.startsWith('Nacimiento') ? `Nace ${P(id).nombre}` : h.t === 'Muerte' ? `Muere ${P(id).nombre}` : `${P(id).nombre}: ${h.t.toLowerCase()}`)))];
  const ep = HISTORIA.find((h) => a >= h[0] && a <= h[1]);
  $('#frase').innerHTML = `<b>${v.length === 1 ? 'Vivía 1 persona' : `Vivían ${v.length} personas`}</b> del árbol${ep ? ` · ${ep[2]}` : ''}${pasa.length ? ` · ${esc(pasa.join(' · '))}` : ''}`;
  const d = Math.floor(a / 10) * 10, n = MEDIOS.filter((m) => Math.floor(m.anio / 10) * 10 === d).length, b = $('#mfotos');
  b.textContent = n ? `Ver los ${n} recuerdos de ${d}` : `Sin fotos de ${d}`; if (n === 1) b.textContent = `Ver el recuerdo de ${d}`; b.disabled = !n;
}

/* ---------- 4. Fotos y documentos ---------- */
function verFotos(arg) {
  const lista = MEDIOS.filter((m) => (E.tipo === 'todo' || m.tipo === E.tipo) && (!E.persona || mediosDe(E.persona).includes(m))).sort((a, b) => a.anio - b.anio);
  const dec = Map.groupBy ? Map.groupBy(lista, (m) => Math.floor(m.anio / 10) * 10) : lista.reduce((r, m) => { const d = Math.floor(m.anio / 10) * 10; r.set(d, [...(r.get(d) || []), m]); return r; }, new Map());
  const con = Object.keys(PERSONAS).filter((id) => mediosDe(id).length).sort((a, b) => entero(a).localeCompare(entero(b), 'es'));
  cuerpo.className = '';
  cuerpo.innerHTML = `<section id="fotos" class="pantalla" aria-label="Fotos y documentos"><div class="filtros">${[['todo', 'Todo'], ['foto', 'Fotos'], ['doc', 'Documentos']].map(([k, t]) => `<button class="ficha-f" data-tipo="${k}" aria-pressed="${E.tipo === k}">${t}</button>`).join('')}
    <select class="boton" id="quien" aria-label="Persona"><option value="">Cualquier persona</option>${con.map((id) => `<option value="${id}"${E.persona === id ? ' selected' : ''}>${esc(entero(id))}</option>`).join('')}</select>
    <span class="suave">${lista.length === 1 ? '1 recuerdo' : lista.length + ' recuerdos'}</span></div>
    ${[...dec].map(([d, l]) => `<div class="dec" id="d${d}"><h2>${d}</h2><div class="rejilla">${l.map((m) => `<button class="foto" data-medio="${m.id}"><span class="marco">${escena(m)}</span><b>${esc(m.titulo)}</b><span class="suave chico">${m.gente && m.gente.some((g) => !g[0]) ? 'Por identificar' : m.anio + (m.lugar ? ' · ' + esc(m.lugar) : '')}</span></button>`).join('')}</div></div>`).join('') || '<p style="padding:30px 0">Con estos filtros no hay nada. Prueba con otra persona o con «Todo».</p>'}</section>`;
  $$('[data-tipo]').forEach((b) => (b.onclick = () => { E.tipo = b.dataset.tipo; verFotos(); }));
  $('#quien').onchange = (e) => { E.persona = e.target.value; verFotos(); };
  if (arg && /^d\d{4}$/.test(arg)) $('#' + arg)?.scrollIntoView();
}
let volverFoco = null;
function abrir(mid) {
  const m = medio(mid); if (!m) return;
  if (!$('#visor')) volverFoco = document.activeElement;
  $('#visor')?.remove(); const orden = [...MEDIOS].sort((a, b) => a.anio - b.anio), i = orden.indexOf(m);
  const gente = [...new Set([...(m.gente || []).map((g) => g[0]), ...(m.de || [])])].filter(Boolean), sin = (m.gente || []).filter((g) => !g[0]).length;
  const v = document.createElement('div'); v.id = 'visor'; v.setAttribute('role', 'dialog'); v.setAttribute('aria-label', m.titulo);
  v.innerHTML = `<div class="grande"><div class="acciones"><button class="boton" data-cierra>Volver</button><span style="flex:1"></span><button class="boton" data-ir="${orden[i - 1]?.id || ''}" ${i ? '' : 'disabled'}>Anterior</button><button class="boton" data-ir="${orden[i + 1]?.id || ''}" ${i < orden.length - 1 ? '' : 'disabled'}>Siguiente</button></div><div class="lamina">${escena(m, true).replace('xMidYMid slice', 'xMidYMid meet')}</div></div>
    <div class="info"><div><h2>${esc(m.titulo)}</h2><p class="suave num">${m.anio}${m.lugar ? ' · ' + esc(m.lugar) : ''}</p></div>
    ${m.texto ? `<div><h3>Lo que dice</h3><p class="transcrito">${esc(m.texto)}</p></div>` : ''}
    ${gente.length ? `<div class="gente"><h3>${m.tipo === 'doc' ? 'Personas que nombra' : 'Quién sale'}</h3>${gente.map((q) => `<button data-ficha="${q}" data-senala="${q}">${cara(q, 42)}<span><span class="nombre">${esc(entero(q))}</span><br><span class="suave chico">${m.anio - P(q).nace > 0 ? `con ${m.anio - P(q).nace} años` : m.anio === P(q).nace ? 'recién nacido' : 'aún no había nacido'}</span></span></button>`).join('')}</div>` : ''}
    ${sin ? `<div class="falta"><b>${sin} caras sin nombre</b><p>Pulsa una cara para decir quién es.</p></div>` : ''}</div>`;
  cuerpo.append(v); $('[data-cierra]', v).focus();
  v.addEventListener('click', (e) => {
    if (e.target.closest('[data-cierra]')) cerrarVisor();
    const ir2 = e.target.closest('[data-ir]'); if (ir2?.dataset.ir) abrir(ir2.dataset.ir);
    tocaCara(e.target.closest('[data-cara]'));
  });
  v.addEventListener('keydown', (e) => { if (e.key === 'Enter' && e.target.matches('[data-cara]')) tocaCara(e.target); if (e.key === 'ArrowRight') $$('[data-ir]', v)[1].click(); if (e.key === 'ArrowLeft') $$('[data-ir]', v)[0].click(); });
  const senala = (e, on) => { const b = e.target.closest?.('[data-senala]'); if (b) $(`[data-cara="${b.dataset.senala}"]`, v)?.classList.toggle('on', on); };
  v.addEventListener('mouseover', (e) => senala(e, true)); v.addEventListener('mouseout', (e) => senala(e, false));
}
function tocaCara(c) { if (!c) return; if (c.dataset.cara) { cerrarVisor(); ir('ficha', c.dataset.cara); } else avisar('Aquí se elegiría a la persona de una lista, empezando por quienes vivían en 1949.'); }
function cerrarVisor() { $('#visor')?.remove(); if (volverFoco?.isConnected) volverFoco.focus(); }

/* ---------- 5. Buscar ---------- */
const EJEMPLOS = ['nacidos en Puertoclaro antes de 1930', 'Quintelar', 'sin padres', 'fotos con Elvira', 'vivos en 1918', 'imprenta'];
function entiende(q) {
  let r = ' ' + llano(q) + ' '; const f = [], ver = [];
  const saca = (re, fn) => { const m = r.match(re); if (m) { fn(m); r = r.replace(m[0], ' '); } };
  saca(/ vivos en (\d{4})(?= )/, (m) => { const a = +m[1]; f.push((p) => p.nace <= a && (p.muere || (vivo(p) ? HOY : p.nace + 60)) >= a); ver.push(`Vivían en ${a}`); });
  saca(/ sin padres(?= )/, () => { f.push((p) => !p.padre && !p.madre); ver.push('Sin padres conocidos'); });
  saca(/ sin (fotos|foto)(?= )/, () => { f.push((p) => !mediosDe(p.id).some((m) => m.tipo === 'foto')); ver.push('Sin fotos'); });
  saca(/ antes de(l)? (\d{4})(?= )/, (m) => { f.push((p) => p.nace < +m[2]); ver.push(`Nacidos antes de ${m[2]}`); });
  saca(/ despues de(l)? (\d{4})(?= )/, (m) => { f.push((p) => p.nace > +m[2]); ver.push(`Nacidos después de ${m[2]}`); });
  let lugar = null;
  for (const l of lugares()) saca(new RegExp(` (nacid[oa]s? )?en ${llano(l)}(?= )`), () => { lugar = l; f.push((p) => p.lugarN === l); ver.push(`Nacidos en ${l}`); });
  let soloMedios = false; saca(/ (fotos|foto|documentos|documento)( con| de)?(?= )/, (m) => { soloMedios = m[1].startsWith('f') ? 'foto' : 'doc'; ver.push(soloMedios === 'foto' ? 'Solo fotos' : 'Solo documentos'); });
  const pal = r.split(/\s+/).filter((w) => w && !['nacidos', 'nacido', 'nacida', 'nacidas', 'de', 'en', 'con', 'el', 'la', 'los', 'las', 'y'].includes(w));
  return { f, ver, pal, soloMedios, lugar };
}
function marca(t, pal) {
  const base = llano(t); if (base.length !== t.length) return esc(t);
  const rs = pal.map((w) => [base.indexOf(w), w.length]).filter((x) => x[0] >= 0).sort((a, b) => a[0] - b[0]); let o = '', i = 0;
  for (const [a, n] of rs) { if (a < i) continue; o += esc(t.slice(i, a)) + `<mark>${esc(t.slice(a, a + n))}</mark>`; i = a + n; } return o + esc(t.slice(i));
}
function verBuscar() {
  cuerpo.className = '';
  cuerpo.innerHTML = `<section id="buscar" class="pantalla" aria-label="Buscar"><div class="bus"><input id="q" type="search" aria-label="Qué buscas" placeholder="Un nombre, un lugar, un año…" value="${esc(E.consulta)}"><div class="entendido"></div><div id="salida"></div></div></section>`;
  const q = $('#q'); q.oninput = () => { E.consulta = q.value; $('#rapida').value = q.value; resultados(); }; q.focus(); q.setSelectionRange(q.value.length, q.value.length);
  $('#buscar').addEventListener('click', (e) => { const x = e.target.closest('[data-ej]'); if (x) { q.value = E.consulta = $('#rapida').value = x.dataset.ej; resultados(); q.focus(); } });
  resultados();
}
function resultados() {
  const { f, ver, pal, soloMedios } = entiende(E.consulta), nada = !E.consulta.trim();
  const ej = EJEMPLOS.map((x) => `<button class="ficha-f" data-ej="${x}">${x}</button>`).join('');
  $('.entendido').innerHTML = nada ? `<span class="suave">Prueba con</span>${ej}` : ver.map((v) => `<em>${esc(v)}</em>`).join('') + (pal.length ? `<em>Contiene «${esc(pal.join(' '))}»</em>` : '');
  if (nada) { $('#salida').innerHTML = ''; return; }
  const cabe = (t) => pal.every((w) => llano(t).includes(w));
  const pers = soloMedios ? [] : Object.values(PERSONAS).filter((p) => f.every((g) => g(p)) && (!pal.length || cabe(`${entero(p.id)} ${p.oficio} ${p.lugarN}`))).sort((a, b) => a.nace - b.nace);
  const med = f.length && !soloMedios ? [] : MEDIOS.filter((m) => (!soloMedios || m.tipo === soloMedios) && cabe(`${m.titulo} ${m.lugar} ${m.anio} ${m.texto || ''} ${soloMedios ? [...(m.gente || []).map((g) => g[0]), ...(m.de || [])].filter(Boolean).map(entero).join(' ') : ''}`));
  const hec = f.length || soloMedios || !pal.length ? [] : Object.keys(PERSONAS).flatMap((id) => [...hechos(id).filter((h) => h.corto !== 'Boda' && !/^(Nac|Muerte)/.test(h.t)).map((h) => [id, `${h.anio}. ${h.t}. ${h.d}`]), ...(NOTAS[id] ? [[id, NOTAS[id]]] : [])]).filter((x) => cabe(x[1]));
  $('#salida').innerHTML = [
    pers.length && `<h2>${pers.length === 1 ? '1 persona' : pers.length + ' personas'}</h2>` + pers.map((p) => `<button class="res" data-ficha="${p.id}">${cara(p.id, 46)}<span><span class="nombre"><b>${marca(entero(p.id), pal)}</b></span><br><span class="suave num">${fechas(p)}${p.lugarN ? ' · ' + esc(p.lugarN) : ''}</span></span><span class="der suave">${parentesco(p.id)}<br>${p.oficio ? marca(p.oficio, pal) : ''}</span></button>`).join(''),
    hec.length && `<h2>En sus vidas</h2>` + hec.map(([id, t]) => `<button class="res" data-ficha="${id}">${cara(id, 46)}<span><b>${esc(corto(id))}</b><br>${marca(t, pal)}</span></button>`).join(''),
    med.length && `<h2>Fotos y documentos</h2>` + med.map((m) => `<button class="res" data-medio="${m.id}"><span class="mini">${escena(m)}</span><span><b>${marca(m.titulo, pal)}</b><br><span class="suave num">${m.anio}${m.lugar ? ' · ' + esc(m.lugar) : ''}</span></span></button>`).join(''),
  ].filter(Boolean).join('') || `<p style="padding:10px">No hay nada con eso. Quita una palabra o prueba con:</p><div class="filtros" style="padding:6px 10px">${ej}</div>`;
}

/* ---------- Ir de una pantalla a otra ---------- */
function ir(v, arg) { const h = '#' + v + (arg ? '/' + arg : ''); if (location.hash === h) ruta(); else location.hash = h; }
function ruta() {
  const [v0, arg] = location.hash.slice(1).split('/'), v = ['arbol', 'ficha', 'tiempo', 'fotos', 'buscar'].includes(v0) ? v0 : 'arbol';
  E.vista = v; $$('#nav a').forEach((a) => (a.hash === '#' + v ? a.setAttribute('aria-current', 'page') : a.removeAttribute('aria-current')));
  ({ arbol: verArbol, ficha: verFicha, tiempo: verTiempo, fotos: verFotos, buscar: verBuscar })[v](arg);
}
cuerpo.addEventListener('click', (e) => {
  const f = e.target.closest('[data-ficha]'), m = e.target.closest('[data-medio]');
  if (f) { $('#visor')?.remove(); ir('ficha', f.dataset.ficha); } else if (m) abrir(m.dataset.medio);
});
$('#rapida').addEventListener('input', (e) => { E.consulta = e.target.value; if (E.vista !== 'buscar') ir('buscar'); else { $('#q').value = E.consulta; resultados(); } });
$('#rapida').addEventListener('keydown', (e) => { if (e.key === 'Enter') { E.consulta = e.target.value; ir('buscar'); } });
addEventListener('keydown', (e) => {
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); ir('buscar'); }
  if (e.key === 'Escape') cerrarVisor();
});
function tema(t) { document.documentElement.dataset.tema = t; $('#tema').textContent = t === 'noche' ? 'Día' : 'Noche'; }
$('#tema').onclick = () => tema(document.documentElement.dataset.tema === 'noche' ? 'dia' : 'noche');
tema(matchMedia('(prefers-color-scheme: dark)').matches ? 'noche' : 'dia');
addEventListener('hashchange', ruta);
addEventListener('resize', () => { if (E.vista === 'arbol') encuadra(); });
ruta();
