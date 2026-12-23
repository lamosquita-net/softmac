/* Retratos, fotos y documentos dibujados con código: no hay ninguna imagen real. */
'use strict';

function semilla(t) { let h = 7; for (const c of String(t)) h = (h * 31 + c.charCodeAt(0)) >>> 0; return h; }

// Colores de una "foto" según su época
function tono(anio) {
  if (anio < 1960) return { cielo: '#d9cbb0', suelo: '#a8926c', lejos: '#c3b08c', piel: ['#e8d3ae', '#dcc49b'], ropa: ['#4a3b28', '#6b573a', '#87714d', '#f0e4c8'], pelo: ['#33281a', '#57452c', '#8a7651'], linea: '#4a3b28', blanco: '#f3e9d2' };
  if (anio < 1990) return { cielo: '#a9cbd0', suelo: '#d9b983', lejos: '#7ba38f', piel: ['#eac3a0', '#d9a983'], ropa: ['#c0573b', '#2f6f7d', '#dba53a', '#5a6b3b'], pelo: ['#3a2518', '#6d4526', '#a6793f'], linea: '#3d4a45', blanco: '#f8f0df' };
  return { cielo: '#8fc4e2', suelo: '#e7d3a7', lejos: '#5d9bb8', piel: ['#f0c9a8', '#d9a27c'], ropa: ['#e0604c', '#2b7fa8', '#f0b63f', '#3f8f68'], pelo: ['#2c1e17', '#6a4429', '#8a5a30'], linea: '#2b4550', blanco: '#ffffff' };
}

// Figura de busto o entera, con la cara centrada en (x, y)
function figura(x, y, r, id, anio, opc = {}) {
  const t = tono(anio), s = semilla(id || x), p = id ? PERSONAS[id] : null;
  const mujer = p ? p.sexo === 'm' : s % 2 === 0;
  const edad = p ? anio - p.nace : 35;
  const piel = t.piel[s % 2], pelo = edad > 62 ? (anio < 1960 ? '#cdbf9f' : '#d5d2cc') : t.pelo[s % 3];
  const ropa = opc.ropa || t.ropa[s % (anio < 1960 ? 3 : 4)];
  const largo = opc.largo ?? 6;
  let o = '';
  if (mujer) o += `<path d="M${x - r * 1.12} ${y + r * 1.15} Q${x - r * 1.35} ${y - r * 1.35} ${x} ${y - r * 1.25} Q${x + r * 1.35} ${y - r * 1.35} ${x + r * 1.12} ${y + r * 1.15}Z" fill="${pelo}"/>`;
  const b = r * (mujer ? 1.7 : 1.95);
  o += mujer && largo > 3
    ? `<path d="M${x - b} ${y + r * 3.4} Q${x - b} ${y + r * 1.5} ${x} ${y + r * 1.4} Q${x + b} ${y + r * 1.5} ${x + b} ${y + r * 3.4} L${x + b * 1.15} ${y + r * largo} H${x - b * 1.15}Z" fill="${ropa}"/>`
    : `<path d="M${x - b} ${y + r * largo} V${y + r * 2.6} Q${x - b} ${y + r * 1.5} ${x} ${y + r * 1.4} Q${x + b} ${y + r * 1.5} ${x + b} ${y + r * 2.6} V${y + r * largo}Z" fill="${ropa}"/>`;
  o += `<rect x="${x - r * .36}" y="${y + r * .6}" width="${r * .72}" height="${r * 1.05}" rx="${r * .3}" fill="${piel}"/>`;
  if (!mujer) o += `<path d="M${x - r * .5} ${y + r * 1.45} L${x} ${y + r * 2.3} L${x + r * .5} ${y + r * 1.45}Z" fill="${t.blanco}"/>`;
  o += `<ellipse cx="${x}" cy="${y}" rx="${r * .86}" ry="${r}" fill="${piel}"/>`;
  o += mujer
    ? `<path d="M${x - r * .92} ${y + r * .1} Q${x - r * .8} ${y - r * 1.2} ${x + r * .1} ${y - r * 1.12} Q${x + r * .95} ${y - r * 1.05} ${x + r * .92} ${y + r * .1} Q${x + r * .6} ${y - r * .6} ${x - r * .1} ${y - r * .62} Q${x - r * .7} ${y - r * .5} ${x - r * .92} ${y + r * .1}Z" fill="${pelo}"/>`
    : `<path d="M${x - r * .9} ${y - r * .05} Q${x - r * .95} ${y - r * 1.15} ${x} ${y - r * 1.13} Q${x + r * .95} ${y - r * 1.15} ${x + r * .9} ${y - r * .05} Q${x + r * .72} ${y - r * .6} ${x + (s % 3 - 1) * r * .4} ${y - r * .58} Q${x - r * .72} ${y - r * .6} ${x - r * .9} ${y - r * .05}Z" fill="${pelo}"/>`;
  if (!mujer && s % 3 === 0 && edad > 25) o += `<path d="M${x - r * .42} ${y + r * .5} Q${x} ${y + r * .22} ${x + r * .42} ${y + r * .5} Q${x} ${y + r * .62} ${x - r * .42} ${y + r * .5}Z" fill="${pelo}"/>`;
  return o;
}

function retrato(id) {
  const p = PERSONAS[id];
  const anio = Math.min(p.nace + 38, p.muere || HOY, HOY), t = tono(anio);
  return `<svg viewBox="0 0 100 100" aria-hidden="true"><rect width="100" height="100" fill="${t.cielo}"/>${figura(50, 45, 20, id, anio, { largo: 3 })}</svg>`;
}

function escena(m, caras) {
  const a = m.anio, t = tono(a), R = 23;
  let o = '';
  if (m.tipo === 'doc') return documento(m);
  const mar = (y) => `<rect y="${y}" width="600" height="${400 - y}" fill="${t.lejos}"/><path d="M0 ${y + 22}H600M40 ${y + 44}H560" stroke="${t.blanco}" stroke-opacity=".35" stroke-width="3" stroke-dasharray="60 34"/>`;
  o += `<rect width="600" height="400" fill="${t.cielo}"/>`;
  if (m.forma === 'faro') {
    o += mar(250) + `<path d="M330 400 Q400 262 600 250 V400Z" fill="${t.suelo}"/><path d="M430 268 L446 92 H494 L510 268Z" fill="${t.blanco}"/><path d="M438 180 H502 L506 222 H434Z" fill="${t.linea}"/><rect x="450" y="62" width="40" height="30" fill="${t.linea}"/><path d="M444 62 L470 38 L496 62Z" fill="${t.linea}"/><path d="M0 330 Q170 296 400 340 V400 H0Z" fill="${t.suelo}"/>`;
  } else if (m.forma === 'boda') {
    o += `<rect y="318" width="600" height="82" fill="${t.suelo}"/><path d="M70 320 V110 Q300 -50 530 110 V320 H490 V128 Q300 -4 110 128 V320Z" fill="${t.lejos}"/><rect x="270" y="50" width="60" height="90" rx="30" fill="${t.blanco}" opacity=".55"/>`;
  } else if (m.forma === 'barco') {
    o += mar(230) + `<path d="M280 252 H560 L520 330 H320Z" fill="${t.linea}"/><path d="M280 252 H560 L556 264 H284Z" fill="${t.blanco}"/><path d="M420 252 V70" stroke="${t.linea}" stroke-width="8"/><path d="M428 82 L530 236 H428Z" fill="${t.blanco}"/><path d="M0 330 H600 V400 H0Z" fill="${t.suelo}"/>`;
  } else if (m.forma === 'casa') {
    o += `<rect x="110" y="60" width="400" height="280" fill="${t.blanco}"/><rect x="150" y="92" width="320" height="42" fill="${t.ropa[1]}"/><text x="310" y="121" text-anchor="middle" font-family="Avenir Next, Ubuntu, sans-serif" font-weight="700" font-size="23" fill="${t.blanco}">FOTOS QUINTELAR</text><rect x="330" y="160" width="140" height="120" fill="${t.lejos}"/><rect x="205" y="160" width="92" height="180" fill="${t.linea}"/><g fill="${t.blanco}"><rect x="346" y="178" width="46" height="34"/><rect x="406" y="178" width="46" height="34"/><rect x="346" y="226" width="106" height="36"/></g><rect y="340" width="600" height="60" fill="${t.suelo}"/>`;
  } else if (m.forma === 'playa') {
    o += mar(170) + `<path d="M0 262 Q300 220 600 270 V400 H0Z" fill="${t.suelo}"/><path d="M505 330 V170" stroke="${t.linea}" stroke-width="6"/><path d="M430 190 Q505 90 580 190Z" fill="${t.ropa[0]}"/><path d="M480 190 Q505 108 530 190Z" fill="${t.blanco}"/>`;
  } else {
    o += mar(200) + `<rect y="300" width="600" height="100" fill="${t.suelo}"/><path d="M0 300H600" stroke="${t.linea}" stroke-width="4"/><path d="M40 300 V240 M560 300 V240" stroke="${t.linea}" stroke-width="12"/>`;
  }
  const g = m.gente || [];
  for (const [id, x, y] of g) {
    const nino = id && a - PERSONAS[id].nace < 13;
    const novia = m.forma === 'boda' && x === 338;
    o += figura(x, y, nino ? 17 : R, id || 'x' + x, a, { largo: Math.max(3, (374 - y) / (nino ? 17 : R)), ropa: novia ? t.blanco : undefined });
  }
  if (a < 1960) o += `<rect x="9" y="9" width="582" height="382" fill="none" stroke="${t.blanco}" stroke-width="18"/>`;
  if (caras) for (const [id, x, y] of g) {
    const n = id ? PERSONAS[id].nombre : '¿Quién es?';
    o += `<g class="cara${id ? '' : ' nadie'}" tabindex="0" role="button" aria-label="${id ? 'Abrir a ' + n : 'Persona sin identificar'}" data-cara="${id || ''}"><rect x="${x - 32}" y="${y - 35}" width="64" height="70" rx="9"/><text x="${x}" y="${y - 43}" text-anchor="middle">${n}</text></g>`;
  }
  return `<svg viewBox="0 0 600 400" ${caras ? '' : 'preserveAspectRatio="xMidYMid slice" aria-hidden="true"'}>${o}</svg>`;
}

function documento(m) {
  const s = semilla(m.id), papel = ['#ece0c4', '#e6d8b8', '#efe6d0'][s % 3], tinta = '#3d3527';
  let o = `<rect width="600" height="400" fill="#7d7464"/><g transform="rotate(${(s % 5 - 2) * .5} 300 200)"><rect x="${m.forma === 'libro' ? 60 : 120}" y="16" width="${m.forma === 'libro' ? 480 : 360}" height="368" fill="${papel}"/>`;
  const renglones = (x, y, w, n, k) => {
    let r = '';
    for (let i = 0; i < n; i++) {
      const fin = i === n - 1 ? w * .55 : w; let d = `M${x} ${y + i * 21}`;
      for (let q = 7, j = 0; q < fin; q += 7, j++) { const v = (semilla(k + i * 97 + j * 13) >> 3) % 9; d += v === 0 ? ` m7 0` : ` q3.5 ${-v - 2} 7 0`; }
      r += `<path d="${d}" fill="none" stroke="${tinta}" stroke-width="1.6" opacity=".8"/>`;
    }
    return r;
  };
  if (m.forma === 'libro') {
    o += `<path d="M300 16 V384" stroke="${tinta}" stroke-opacity=".35" stroke-width="5"/>` + renglones(90, 78, 180, 12, m.id) + renglones(330, 78, 180, 8, m.id + 'b') + `<path d="M330 270 H510 M330 300 H510 M330 330 H510" stroke="${tinta}" stroke-opacity=".3"/>`;
  } else {
    o += `<text x="300" y="62" text-anchor="middle" font-family="Georgia, serif" font-size="19" fill="${tinta}">${m.forma === 'partida' ? 'REGISTRO CIVIL' : m.lugar.toUpperCase()}</text><path d="M210 74 H390" stroke="${tinta}"/>` + renglones(152, 112, 292, 9, m.id) + renglones(290, 336, 130, 1, m.id + 'f');
    o += `<g fill="none" stroke="#4a4f8c" stroke-width="3" opacity=".65" transform="rotate(-14 200 330)"><circle cx="200" cy="328" r="34"/><circle cx="200" cy="328" r="25"/><path d="M186 328H214M200 314V342"/></g>`;
  }
  return `<svg viewBox="0 0 600 400" preserveAspectRatio="xMidYMid slice" aria-hidden="true">${o}</g></svg>`;
}
