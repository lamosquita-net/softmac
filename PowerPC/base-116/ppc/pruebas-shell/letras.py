#!/usr/bin/env python3
"""Páginas de prueba de las letras web para el G5. Uso: letras.py <src de Chromium con third_party/test_fonts> <carpeta>   Pide fontTools.
   letras.html comprueba sola; letras-foto.html es para mirarla; letras-suelta.html abre y cierra documentos con letras distintas, para ver si se sueltan.
   Las letras no están en el repositorio: Arimo, Tinos y Cousine (Apache 2.0) y Ahem (dominio público) salen de test_fonts; la de color se hace aquí."""
import base64, io, os, struct, sys, zlib
from fontTools import subset
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont, newTable
from fontTools.ttLib.tables.sbixGlyph import Glyph
from fontTools.ttLib.tables.sbixStrike import Strike
F, D = sys.argv[1] + '/third_party/test_fonts/test_fonts/', sys.argv[2]
def datos(f, **k):
    b = io.BytesIO(); f.save(b, **k); return b.getvalue()
def corta(n):
    f = TTFont(F + n); o = subset.Options(); o.layout_features = ['*']; o.hinting = True; o.name_IDs = ['*']; o.notdef_outline = True
    s = subset.Subsetter(o); s.populate(unicodes=[*range(0x20, 0x180), *range(0x2013, 0x2027), 0x20ac]); s.subset(f); return f
def png(lado):  # rojo, verde, azul y marrón, para ver si se cambia el orden de los colores
    q = [[(255, 0, 0), (0, 255, 0)], [(0, 0, 255), (200, 100, 50)]]
    z = b''.join(b'\0' + b''.join(bytes((*q[y * 2 // lado][x * 2 // lado], 255)) for x in range(lado)) for y in range(lado))
    t = lambda n, d: struct.pack('>I', len(d)) + n + d + struct.pack('>I', zlib.crc32(n + d))
    return b'\x89PNG\r\n\x1a\n' + t(b'IHDR', struct.pack('>IIBBBBB', lado, lado, 8, 6, 0, 0, 0)) + t(b'IDAT', zlib.compress(z)) + t(b'IEND', b'')
def color():
    b = FontBuilder(1000, isTTF=True); g = ['.notdef', 'X']; b.setupGlyphOrder(g); b.setupCharacterMap({0x58: 'X'})
    p = TTGlyphPen(None); p.moveTo((0, 0)); p.lineTo((0, 1000)); p.lineTo((1000, 1000)); p.lineTo((1000, 0)); p.closePath(); x = p.glyph()
    b.setupGlyf({'.notdef': TTGlyphPen(None).glyph(), 'X': x}); b.setupHorizontalMetrics({n: (1000, 0) for n in g}); b.setupHorizontalHeader(ascent=1000, descent=0)
    b.setupNameTable({'familyName': 'Cuatro Colores', 'styleName': 'Regular'}); b.setupOS2(sTypoAscender=1000, usWinAscent=1000); b.setupPost()
    s = b.font['sbix'] = newTable('sbix'); s.version, s.flags = 1, 1; k = Strike(ppem=40, resolution=72)
    k.glyphs['.notdef'] = Glyph(glyphName='.notdef'); k.glyphs['X'] = Glyph(glyphName='X', graphicType='png ', originOffsetX=0, originOffsetY=0, imageData=png(40)); s.strikes[40] = k
    return datos(b.font)
ar = corta('Arimo-Regular.ttf'); AR = datos(ar); ANCHO = sum(ar['hmtx'][ar.getBestCmap()[ord(c)]][0] for c in 'Hamburgo 123') / ar['head'].unitsPerEm
ASC = ar['hhea'].ascent / ar['head'].unitsPerEm
ah = TTFont(F + 'Ahem.ttf')
for n in ah['name'].names:
    if n.nameID in (1, 4, 6, 16): n.string = 'Courier'   # por dentro se llama como una del sistema
L = {'arimo': AR, 'negrita': datos(corta('Arimo-Bold.ttf')), 'tinos': datos(corta('Tinos-Regular.ttf')), 'cousine': datos(corta('Cousine-Regular.ttf')), 'color': color(), 'falsa': datos(ah)}
B = {k: base64.b64encode(v).decode() for k, v in L.items()}
cara = lambda n, k, x='': '@font-face{font-family:%s;src:url(data:font/ttf;base64,%s)%s}' % (n, B[k], x)
AYUDA = r"""const L=[],r=document.getElementById('r');const pon=(n,ok,d)=>{L.push((ok?'BIEN ':'MAL ')+n+(d===undefined?'':': '+d));r.textContent=L.join('\n');console.log(L[L.length-1])};
const caso=async(n,f)=>{try{const d=await Promise.race([f(),new Promise((_,x)=>setTimeout(()=>x('sin respuesta en 150 s'),150000))]);pon(n,true,d)}catch(e){pon(n,false,String(e&&e.stack||e))}};
const di=(c,m)=>{if(!c)throw new Error(m)};const u8=s=>Uint8Array.from(atob(s),c=>c.charCodeAt(0));
const pinta=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c.getContext('2d')};const px=(g,x,y)=>[...g.getImageData(x,y,1,1).data];
const fin=()=>{const s='FIN '+L.filter(x=>x.startsWith('MAL')).length+' mal de '+L.length;L.push(s);r.textContent=L.join('\n');console.log(s)};
// Dibuja un texto y da su tinta, su ancho y los bytes
const tinta=(f,t,w=260,h=60)=>{const g=pinta(w,h);g.font=f;g.fillText(t,5,42);const d=g.getImageData(0,0,w,h).data;let s=0;for(let i=3;i<d.length;i+=4)s+=d[i];return{s,w:g.measureText(t).width,d:d.join()}};
"""
open(D + '/letras.html', 'w').write('<!doctype html><meta charset=utf-8><title>FlyWeb G5: letras</title><style>' + cara('Web', 'arimo') + cara('Negra', 'negrita', ';font-weight:700') + cara('Color', 'color') + cara('Falsa', 'falsa') +
  'body{margin:0;background:#fff}pre{margin:8px;font:12px Menlo,Monaco,monospace}</style><pre id=r>Sin JavaScript</pre><script>' + AYUDA + 'const B=' + repr(B) + ',ANCHO=%r,ASC=%r;' % (ANCHO, ASC) + r"""
(async()=>{
 const antes=tinta('30px Courier','iiii WWWW');
 await caso('cargar las cuatro',async()=>{for(const f of ['30px Web','bold 30px Negra','30px Color','30px Falsa'])di((await document.fonts.load(f,'X')).length==1,f);return 'ok'});
 await caso('normal: ancho y altura',()=>{const g=pinta(9,9);g.font='40px Web';const m=g.measureText('Hamburgo 123');di(Math.abs(m.width-40*ANCHO)<.6,m.width+', se espera '+40*ANCHO);di(Math.abs(m.fontBoundingBoxAscent-40*ASC)<1.1,'altura '+m.fontBoundingBoxAscent+', se espera '+40*ASC);di(tinta('40px Web','Ham').s>1e5,'sin tinta');return m.width.toFixed(2)});
 await caso('normal: la letra no es la de respaldo',()=>{di(tinta('40px Web','Rag').d!=tinta('40px Helvetica','Rag').d&&tinta('40px Web','Rag').d!=tinta('40px Times','Rag').d,'igual que una del sistema');return 'ok'});
 await caso('negrita simulada',()=>{const a=tinta('36px Web','Hamburgo'),b=tinta('bold 36px Web','Hamburgo');di(b.s>a.s*1.04,a.s+' y '+b.s);return (b.s/a.s).toFixed(2)+' veces la tinta'});
 await caso('inclinada simulada',()=>{const a=tinta('36px Web','HIl'),b=tinta('italic 36px Web','HIl');di(a.d!=b.d&&Math.abs(b.s/a.s-1)<.1,a.s+' y '+b.s);return 'ok'});
 await caso('negrita de verdad',()=>{const a=tinta('36px Web','Hamburgo'),b=tinta('bold 36px Negra','Hamburgo');di(b.s>a.s*1.1,a.s+' y '+b.s);return (b.s/a.s).toFixed(2)+' veces la tinta'});
 await caso('tamaños pequeños',()=>{let p=0;for(const t of [8,9,10,11,12,13,14,16]){const s=tinta(t+'px Web','Hamburgo').s/t/t;di(!p||Math.abs(s/p-1)<.2,t+' px: '+s+' tras '+p);p=s}return 'ok'});
 await caso('color (sbix)',()=>{const g=pinta(60,60);g.font='40px Color';g.fillText('X',10,50);const q=[px(g,20,20),px(g,40,20),px(g,20,40),px(g,40,40)].join(' | ');di(q=='255,0,0,255 | 0,255,0,255 | 0,0,255,255 | 200,100,50,255',q);return 'ok'});
 await caso('respaldo: otros alfabetos',()=>{const o=[];for(const e of ['','bold ','italic '])for(const t of ['\u6F22\u5B57','\u304B\u306A','\uD55C\uAE00','\u042F\u0436','\u03A9\u03BB','\u0627\u0644','\u05D0\u05D1','\u0E01\u0E02','\u2605','\u2203\u2211']){const x=tinta(e+'30px Web',t);if(!x.s||!x.w)o.push(e+t)}di(!o.length,'sin tinta: '+o);return '30 textos'});
 await caso('respaldo: el chino sale como sin letra web',()=>{const a=tinta('30px Web','\u6F22\u5B57'),b=tinta('30px Helvetica','\u6F22\u5B57');di(Math.abs(a.w-b.w)<.1&&a.w>=59,a.w+' y '+b.w);return a.d==b.d?'idéntico':'mismo ancho, otro dibujo'});
 await caso('respaldo: caracteres que nadie tiene',()=>{for(const t of ['\u{1F600}','\u2764\uFE0F','\u{1F1EA}\u{1F1F8}','\u{20000}','\uE123','\u{10FFFD}','a\u0301\u0302\u0303'])tinta('30px Web',t);return 'sin caídas'});
 await caso('respaldo: en la página, mezclado',()=>{const d=document.createElement('div');d.style.cssText='font:20px Web;width:300px';d.textContent='Hola \u6F22\u5B57 \u0416 \u{1F600} fin '.repeat(20);document.body.append(d);const h=d.getBoundingClientRect().height;d.remove();di(h>100,h);return h+' px'});
 await caso('FontFace desde JavaScript',async()=>{const f=new FontFace('Js',u8(B.tinos));await f.load();document.fonts.add(f);const a=tinta('40px Js','Rag');di(a.s>1e4&&a.d!=tinta('40px Web','Rag').d&&a.d!=tinta('40px Lucida Grande','Rag').d,a.s);document.fonts.delete(f);di(tinta('40px Js, Helvetica','Rag').d==tinta('40px Helvetica','Rag').d,'sigue tras quitarla');return 'ok'});
 await caso('letra dañada: cortada',async()=>{for(const n of [0,3,12,200,3000]){let e='';try{await new FontFace('Rota',u8(B.arimo).slice(0,n)).load()}catch(x){e=x.name}di(e,n+' bytes: la da por buena')}return 'rechazadas'});
 await caso('letra dañada: bytes al azar',async()=>{let s=7,ok=0,no=0;const a=()=>(s=(s*1103515245+12345)%2147483648)/2147483648;for(let i=0;i<60;i++){const b=u8(i%3?B.arimo:B.color);for(let k=0;k<1+i%8;k++)b[Math.floor(a()*(i%2?b.length:600))]=Math.floor(a()*256);try{const f=new FontFace('Azar'+i,b);await f.load();document.fonts.add(f);tinta('30px Azar'+i,'Hamburgo X \u6F22');document.fonts.delete(f);ok++}catch(e){no++}}return ok+' se dibujan, '+no+' rechazadas, sin caídas'});
 await caso('letra dañada: la página usa la de respaldo',async()=>{const c=document.createElement('style');c.textContent='@font-face{font-family:Mala;src:url(data:font/ttf;base64,'+B.arimo.slice(0,4000)+')}';document.head.append(c);try{await document.fonts.load('30px Mala')}catch(e){}di(tinta('40px Mala, Helvetica','Rag').d==tinta('40px Helvetica','Rag').d,'no es la de respaldo');return 'ok'});
 await caso('letra que se llama como una del sistema',()=>{const f=tinta('30px Falsa','iiii WWWW'),d=tinta('30px Courier','iiii WWWW');di(d.d==antes.d&&d.w==antes.w,'Courier ha cambiado: '+antes.w+' y '+d.w);di(Math.abs(f.w-270)<.5,'Falsa mide '+f.w);return 'Courier no cambia'});
 fin();
})();
</script>""")
fila = lambda t: f'<tr><td class=n>{t}<td style="font:{t}px Web">Hamburgo, la web: áéíñ 0123<td style="font:{t}px Helvetica">Hamburgo, la web: áéíñ 0123'
open(D + '/letras-foto.html', 'w').write('<!doctype html><meta charset=utf-8><title>FlyWeb G5: aspecto de las letras</title><style>' + cara('Web', 'arimo') + cara('Web', 'negrita', ';font-weight:700') + cara('Solo', 'arimo') + cara('WebT', 'tinos') + cara('WebC', 'cousine') +
  'body{margin:6px 10px;background:#fff;color:#000;width:860px}td{padding:0 16px 0 0;white-space:nowrap}.n{font:10px Monaco;color:#777}p{margin:5px 0;line-height:1.3}.o{background:#222;color:#eee;padding:4px}</style><table cellspacing=0><tr class=n><td><td>letra web (Arimo)<td>del sistema (Helvetica)' +
  ''.join(map(fila, (10, 11, 12, 13, 14, 16, 18, 24))) + '</table>'
  '<p style="font:14px Web">Texto con letra web y <span style="font-family:Helvetica">una parte con la del sistema</span> en la misma línea, con <b>negrita web</b>, <b style="font-family:Helvetica">negrita del sistema</b> y más texto web para ver el grosor en un párrafo de verdad.'
  '<p style="font:13px Solo">Simuladas: <b>negrita web simulada</b>, <i>inclinada web simulada</i>. <span style="font-family:Helvetica">Sistema: <b>negrita</b>, <i>inclinada</i>.</span> Respaldo: 漢字 かな 한글 Жя.'
  '<p style="font:14px WebT">Letra web con remates (Tinos), 14 px: el veloz murciélago. <span style="font-family:Times">Del sistema (Times): el veloz murciélago.</span>'
  '<p style="font:12px WebC">Letra web de paso fijo (Cousine): x = a[1]; <span style="font-family:Courier">Courier: x = a[1];</span>'
  '<p class=o style="font:13px Web">Clara sobre oscuro, letra web, 13 px. <span style="font-family:Helvetica">Clara sobre oscuro, del sistema, 13 px.</span>'
  '<p class=o style="font:13px Web;background:#1a5fb4;color:#fff">Blanco sobre azul, letra web. <span style="font-family:Helvetica">Blanco sobre azul, del sistema.</span>'
  '<p style="font:13px Web;color:#777">Gris, letra web. <span style="font-family:Helvetica">Gris, del sistema.</span> <span style="color:#00c;text-decoration:underline">Enlace web</span> <span style="color:#00c;text-decoration:underline;font-family:Helvetica">enlace del sistema</span>'
  '<script>document.fonts.ready.then(()=>requestAnimationFrame(()=>setTimeout(()=>console.log("FIN 0 mal"),500)))</script>')
open(D + '/letras-suelta.html', 'w').write('<!doctype html><meta charset=utf-8><title>FlyWeb G5: soltar letras</title><pre id=r></pre><script>' + AYUDA + 'const B=' + repr(base64.b64encode(open(F + 'Arimo-Regular.ttf', 'rb').read()).decode()) + r""";
// Cada vuelta es un documento con su letra, distinta de las demás (cambia fontRevision), que se dibuja y se cierra. #n: cuántas vueltas.
// #nc: control, los mismos documentos sin letra web. #nv: al final dibuja una sola letra web a 3000 tamaños, para echar las demás de la caché de Skia (2048 letras y tamaños). #nhM: M tamaños de Helvetica, la del sistema, sin vaciar el canvas; #nfM: vaciándolo cada 20; #ndM: M tamaños en el texto de la página. #neM: igual, y sigue escribiendo tras recoger basura: Blink solo limpia sus letras al volver a colocar texto.
(async()=>{const K=(location.hash.match(/[cvhdfe]/)||[''])[0],N=parseInt(location.hash.slice(1))||5;await caso(N+' documentos',async()=>{let h=0;const b=u8(B),v=new DataView(b.buffer);for(let i=0;i<v.getUint16(4);i++)if(v.getUint32(12+16*i)==0x68656164)h=v.getUint32(20+16*i);di(h,'sin head');
 for(let i=0;i<N;i++){v.setUint32(h+4,65536+i);const u=URL.createObjectURL(new Blob([b],{type:'font/ttf'})),m=document.createElement('iframe');document.body.append(m);if(K!='c'){const f=new m.contentWindow.FontFace('Una','url('+u+')');m.contentDocument.fonts.add(f);await f.load()}const c=m.contentDocument.createElement('canvas'),g=c.getContext('2d');m.contentDocument.body.append(c);g.font='20px Una';di(K=='c'||Math.abs(g.measureText('Hamburgo').width-93.38)<.3,g.measureText('Hamburgo').width);g.fillText('Hamburgo '+i,5,30);di(g.getImageData(0,0,150,40).data.some(x=>x),'sin tinta');await new Promise(s=>setTimeout(s));m.remove();URL.revokeObjectURL(u);if(self.gc)gc()}return 'ok'});
 const M=(location.hash.match(/[vhdfe](\d*)$/)||[])[1]||3000;
 if(K=='d'||K=='e')await caso('texto de página con '+M+' tamaños',async()=>{const p=document.createElement('p');p.textContent='Hamburgo, la web';p.style.fontFamily='Helvetica';document.body.append(p);for(let i=0;i<M;i++){p.style.fontSize=(8+i/100)+'px';p.offsetWidth;await new Promise(s=>setTimeout(s,20))}p.remove();return 'ok'});
 if(K&&'vhf'.includes(K))await caso('dibujar con '+M+' tamaños',async()=>{const g=pinta(60,60);if(K=='v'){const f=new FontFace('Llena',u8(B));document.fonts.add(f);await f.load()}for(let i=0;i<M;i++){g.font=(8+i/100)+'px '+(K=='v'?'Llena':'Helvetica');g.fillText('a',5,50);if(K=='f'&&i%20==0)g.getImageData(0,0,1,1);if(i%(K=='f'?20:500)==0)await new Promise(s=>setTimeout(s))}return 'ok'});
 for(let i=0;i<5;i++){if(self.gc)gc();await new Promise(s=>setTimeout(s,300));if(K=='e'){const p=document.createElement('p');p.textContent='Otra';p.style.font=(30+i)+'px Helvetica';document.body.append(p);p.offsetWidth;await new Promise(s=>setTimeout(s,100))}}fin()})();
</script>""")
