#!/usr/bin/env python3
"""Páginas que hablan con C++ por Mojo desde JavaScript, para ver que los booleanos llegan a su sitio en los dos sentidos. Uso: mojo.py <src> <out> <carpeta del lote>
   mojo.html usa bindings_lite.js, el de las páginas internas; mojo-viejo.html, el de lib/. Van con las cámaras y micrófonos falsos de Chromium: no tocan los del equipo."""
import os, re, sys
S, O, D = sys.argv[1:4]; GEN = f'{S}/out/{O}/gen/'; orden = []
def ve(m, encima=()):
    if m in orden or m in encima: return
    for i in re.findall(r'^import "([^"]+)"', open(f'{S}/{m}').read(), re.M): ve(i, encima + (m,))
    orden.append(m)
ve('third_party/blink/public/mojom/mediastream/media_devices.mojom')
COMUN = r"""
const L=[],r=document.getElementById('r');const pon=(n,ok,d)=>{L.push((ok?'BIEN ':'MAL ')+n+(d===undefined?'':': '+d));r.textContent=L.join('\n');console.log(L[L.length-1])};
const caso=async(n,f)=>{try{const d=await Promise.race([f(),new Promise((_,x)=>setTimeout(()=>x('sin respuesta en 30 s'),30000))]);pon(n,true,d)}catch(e){pon(n,false,String(e&&e.stack||e))}};
const di=(c,m)=>{if(!c)throw new Error(m)};
const quiero=location.hash.slice(1).split('-');   // lo mismo que se le dice a C++ con hardware-support=
(async()=>{let m;
 await caso('Mojo en la página',()=>{di(typeof Mojo!='undefined','no hay Mojo');m=abre();return typeof m});
 // De JavaScript a C++: cinco booleanos seguidos. Solo las combinaciones que C++ admite; con las demás cierra el proceso.
 await caso('cinco booleanos, de JavaScript a C++',async()=>{let n=0;const mal=[];
  for(let b=1;b<32;b++){const[a,v,s,cv,ca]=[1,2,4,8,16].map(x=>!!(b&x));if(!(a||v||s)||(cv&&!v)||(ca&&!a))continue;
   console.log('pide '+[a,v,s,cv,ca].map(Number).join(''));
   const q=await m.enumerateDevices(a,v,s,cv,ca),d=q.enumeration.map(x=>x.length>0);d.push(q.videoInputDeviceCapabilities.length>0,q.audioInputDeviceCapabilities.length>0);
   n++;const p=[a,v,s,cv,ca];if(p.some((x,i)=>x!=d[i])){mal.push(p.map(Number).join('')+' dio '+d.map(Number).join(''));console.log('CAMBIADO '+mal[mal.length-1])}}
  di(n==17&&!mal.length,n+' combinaciones; '+mal.join(', '));return n+' combinaciones'});
 // De C++ a JavaScript: tres booleanos seguidos, y alrededor números de varios tamaños.
 await caso('tres booleanos, de C++ a JavaScript',async()=>{const q=await m.getVideoInputCapabilities(),v=q.videoInputDeviceCapabilities;di(v.length>0,'ninguna cámara falsa');
  for(const x of v){const c=x.controlSupport;for(const k of['pan','tilt','zoom'])di(c[k]===quiero.includes(k),k+' es '+c[k]+' y se pidió '+quiero)}
  const f=v[0].formats;di(f.length>0&&f.every(z=>z.frameSize.width>=96&&z.frameSize.width<=3840&&z.frameSize.height>=96&&z.frameSize.height<=2160&&z.frameRate>=1&&z.frameRate<=60),JSON.stringify(f.slice(0,3)));
  return v.length+' cámaras, '+f.length+' formatos, '+f[0].frameSize.width+'x'+f[0].frameSize.height+' a '+f[0].frameRate});
 // C++ deja a cero lo que acompaña a la estructura «native» (ToVectorAudioInputDeviceCapabilitiesPtr solo la copia a ella): se ve que lo de detrás está en su sitio.
 await caso('micrófonos, de C++ a JavaScript',async()=>{const v=(await m.getAudioInputCapabilities()).audioInputDeviceCapabilities;di(v.length>0,'ningún micrófono falso');
  for(const x of v)di(x.deviceId.length>0&&x.isValid===false&&x.channels===0&&x.sampleRate===0&&Number(x.latency.microseconds)===0,x.isValid+' '+x.channels+' '+x.sampleRate+' '+x.latency.microseconds);
  return v.length+' micrófonos'});
 console.log('FIN '+L.filter(x=>x.startsWith('MAL')).length+' mal')})();
"""
for nombre, base, fin, abre in (('mojo', 'mojo/public/js/mojo_bindings_lite.js', '-lite.js', 'const abre=()=>blink.mojom.MediaDevicesDispatcherHost.getRemote();'),
    ('mojo-viejo', 'mojo/public/js/mojo_bindings.js', '.js', 'const abre=()=>{const p=new blink.mojom.MediaDevicesDispatcherHostPtr();Mojo.bindInterface(blink.mojom.MediaDevicesDispatcherHost.name,mojo.makeRequest(p).handle);return p};')):
    js = ['<script>\n' + open(GEN + f).read().replace('</script', '<\\/script') + '\n</script>' for f in [base] + [m + fin for m in orden]]
    # El validador viejo solo dice qué no le gusta: que diga también dónde, y los bytes del mensaje.
    js[0] = re.sub(r'return validationError\.([A-Z_]+);', lambda m: m.group(0) if m.group(1) == 'NONE' else
        f"return donde(this, arguments[0], '{m.group(1)}');", js[0]).replace('function Validator(message) {', '''function donde(v, o, e) {
    const b = new Uint8Array(v.message.buffer.arrayBuffer);
    console.log('RECHAZADO ' + e + ' en ' + o + ' de ' + b.length + ' ' + new Error().stack.split('\\n').slice(2, 7).map(x => x.trim().split(' ')[1]).join(' < ') +
        ' ' + Array.from(b.slice(0, 400), x => x.toString(16).padStart(2, '0')).join('').replace(/(.{8})/g, '$1 '));
    return validationError[e];
  }

  function Validator(message) {''', 1)
    # AudioParameters es una estructura «native» de C++, que JavaScript no lee en ningún equipo. Se le dice lo que mide (cabecera y dos punteros) para que la salte.
    for viejo, nuevo in (('[[0, 8],]', '[[0, 24],]'), ('{version: 0, numBytes: 8}', '{version: 0, numBytes: 24}')):
        k = 1 + orden.index('media/mojo/mojom/audio_parameters.mojom'); js[k] = js[k].replace(viejo, nuevo)
    assert js[k].count('24]' if nombre == 'mojo' else 'numBytes: 24') == 1
    js[1:1] = ['<script>if(mojo.config)mojo.config.autoLoadMojomDeps=false</script>']
    open(f'{D}/{nombre}.html', 'w').write('<!doctype html><meta charset=utf-8><title>FlyWeb G5: Mojo en JavaScript</title><pre id=r>Sin JavaScript</pre>' + '\n'.join(js) + '<script>' + abre + COMUN + '</script>')
