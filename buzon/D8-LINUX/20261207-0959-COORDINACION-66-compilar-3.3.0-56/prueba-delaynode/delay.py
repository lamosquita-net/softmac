# LOCAL-25 · prueba del autobloqueo de DelayNode en una web. Uso: delay.py <puerto> <dir-de-páginas>
# Orden: Offline (control, delay), tiempo real (control, delay); el close() del de tiempo real con DelayNode va al final.
import sys, time, socket
sys.path.insert(0, '/Users/titin/proyectos/softmac/temp/local20/p300'); from cdpc import Browser
port, D = int(sys.argv[1]), sys.argv[2]
b = Browser(port); print('versión:', b.version.get('Browser'))
def ev_corte(br, sid, expr, s, **kw):
    br.ws.s.settimeout(s)
    try: return br.ev(sid, expr, **kw)
    except socket.timeout: return 'SIN RESPUESTA en %d s' % s
    finally: br.ws.s.settimeout(120)
def vivo(br, sid):
    t = time.time(); r = ev_corte(br, sid, '1+1', 10, awaitp=False); return '%s (%d ms)' % (r, (time.time() - t) * 1000)
for conDelay in (False, True):
    tag = 'CON DelayNode' if conDelay else 'sin DelayNode (control)'
    tid, sid = b.new('file://%s/offline.html' % D); time.sleep(2)
    print('\n== OfflineAudioContext, %s' % tag)
    print('  startRendering:', ev_corte(b, sid, 'prueba(%s, 10000)' % str(conDelay).lower(), 30))
    print('  pestaña responde:', vivo(b, sid))
    b.ws.call('Target.closeTarget', {'targetId': tid})
for conDelay in (False, True):
    tag = 'CON DelayNode' if conDelay else 'sin DelayNode (control)'
    tid, sid = b.new('file://%s/rt.html' % D); time.sleep(2)
    print('\n== tiempo real, %s' % tag)
    print('  estado tras resume:', ev_corte(b, sid, 'prueba(%s)' % str(conDelay).lower(), 20, gesture=True))
    t1 = b.ev(sid, 'ctx.currentTime', awaitp=False); time.sleep(3); t2 = b.ev(sid, 'ctx.currentTime', awaitp=False)
    print('  currentTime: %s → %s en 3 s' % (t1, t2))
    print('  ctx.state:', b.ev(sid, 'ctx.state', awaitp=False), '| pestaña responde:', vivo(b, sid))
    print('  click en la página (Input):', 'ok' if 'error' not in b.ws.call('Input.dispatchMouseEvent', {'type': 'mousePressed', 'x': 10, 'y': 10, 'button': 'left', 'clickCount': 1}, sid) else 'error')
    print('  ctx.close() con corte de 5 s en JS:', ev_corte(b, sid, 'Promise.race([ctx.close().then(()=>"cerrado"), new Promise(r=>setTimeout(()=>r("close() no termina en 5 s"),5000))])', 20))
    if conDelay:  # la conexión puede quedar descolocada: otra conexión nueva para mirar la pestaña
        b2 = Browser(port); s2 = b2.attach(tid)
        print('  pestaña responde después (conexión nueva):', vivo(b2, s2))
        tid3, sid3 = b2.new('file://%s/offline.html' % D); time.sleep(2)
        print('  otra pestaña nueva responde:', vivo(b2, sid3))
        print('  Target.closeTarget de la colgada:', ev_corte(b2, None, '0', 1) if False else b2.ws.call('Target.closeTarget', {'targetId': tid}).get('result'))
        b = b2
    else:
        print('  pestaña responde después:', vivo(b, sid)); b.ws.call('Target.closeTarget', {'targetId': tid})
print('\nBrowser.close: enviado'); b.ws.s.settimeout(15)
try: b.close()
except Exception as e: print('Browser.close sin respuesta:', e)
