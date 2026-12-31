#!/usr/bin/python3 -I
"""¿Puede otro usuario de este Mac llegar al disco por el puerto del servidor local? (GPL 2 o posterior)
ajeno.py <carpeta con flyfuse_X.fs> <ntfs|ext4> <imagen propia, se formatea> [vueltas]
Se hace pasar por otro usuario (el servidor no distingue quién llama: solo vale la llave) y, sin ella:
 1) con el volumen montado, pide la raíz y prueba las 21 operaciones NFS sin identificador, con ceros, con la llave vieja y con llaves al azar;
 2) mientras se monta, vigila los puertos y pide la raíz antes de que lo haga macOS. Solo imágenes, sin sudo."""
import os, sys, socket, struct, subprocess as sp, threading, time, re
FS, F, IMG = sys.argv[1:4]; N = int(sys.argv[4]) if len(sys.argv) > 4 else 20; X = 'ntfs' if F == 'ntfs' else 'ext'
R = f'{FS}/flyfuse_{X}.fs/Contents/Resources'; P = os.path.realpath(os.path.dirname(IMG)) + '/ajeno-' + F; os.makedirs(P, exist_ok=True); os.environ['FLYFUSE_NFS'] = '1'
mal = 0
def di(ok, t):
    global mal; mal += not ok; print('BIEN' if ok else 'MAL ', t, flush=True)
def pide(pu, prog, pr, cuerpo=b'', plazo=3):
    aut = struct.pack('>I', 0) + b'\0\0\0\0' + struct.pack('>III', 777, 777, 0)      # otro usuario: 777
    m = struct.pack('>IIIIII', 7, 0, 2, prog, 3, pr) + struct.pack('>II', 1, len(aut)) + aut + b'\0' * 8 + cuerpo
    s = socket.create_connection(('127.0.0.1', pu), plazo); s.settimeout(plazo); s.sendall(struct.pack('>I', len(m) | 1 << 31) + m)
    def lee(n):
        b = b''
        while len(b) < n:
            z = s.recv(n - len(b))
            if not z: raise EOFError
            b += z
        return b
    r = lee(struct.unpack('>I', lee(4))[0] & 0x7fffffff); s.close(); return struct.unpack('>I', r[24:28])[0] if len(r) >= 28 else None
raiz = lambda pu: pide(pu, 100005, 1, struct.pack('>I', 1) + b'/\0\0\0')
def servidor():
    r = sp.run(['pgrep', '-f', f'{R}/flynfs {D}'], capture_output=True, text=True).stdout.split(); return int(r[0]) if r else 0
def puerto(pid):
    t = sp.run(['/usr/sbin/lsof', '-nP', '-a', '-p', str(pid), '-iTCP', '-sTCP:LISTEN'], capture_output=True, text=True).stdout; m = re.search(r'127\.0\.0\.1:(\d+)', t); return int(m[1]) if m else 0
def quita():
    sp.run(['umount', P], stderr=sp.DEVNULL); t = time.time()
    while servidor() and time.time() - t < 12: time.sleep(.05)
    return time.time() - t
monta = lambda: sp.run([f'{R}/mount_flyfuse_{X}', D, P], capture_output=True, text=True)
D = sp.run(['hdiutil', 'attach', '-nomount', IMG], capture_output=True, text=True).stdout.split()[0]
try:
    sp.run([f'{R}/newfs_flyfuse_{X}'] + ([] if X == 'ntfs' else ['-4']) + ['-v', 'ajeno', D], check=True, capture_output=True)
    r = monta(); di(os.path.ismount(P), 'monta ' + F + ' ' + r.stderr.strip()[:150]); pid = servidor(); pu = puerto(pid)
    with open(P + '/secreto', 'w') as f: f.write('clave' * 100); f.flush(); os.fsync(f.fileno())
    di(raiz(pu) == 13, 'montado: pedir la raíz da «no permitido»')
    vieja = struct.pack('<QQ', 0x464c59465553, 5); fh = lambda b: struct.pack('>I', len(b)) + b + b'\0' * (-len(b) % 4); nom = fh(b'secreto')
    falsos = {'sin identificador': fh(b''), 'ceros': fh(bytes(16)), 'la llave vieja': fh(vieja), 'corto': fh(b'\5' * 8), 'enorme': struct.pack('>I', 0xfffffff0)}
    falsos.update({f'al azar {k}': fh(os.urandom(8) + struct.pack('<Q', 5)) for k in range(200)}); cuela = []
    for q, b in falsos.items():
        for pr in range(1, 22):
            e = pide(pu, 100003, pr, b + (nom if pr in (3, 8, 9, 10, 12, 13, 14) else struct.pack('>QII', 0, 5, 2) + fh(b'xxxxx')) + b + nom + bytes(64))
            if e != 10001: cuela.append((q, pr, e))
    di(not cuela, f'{len(falsos) * 21} peticiones con identificador falso: todas rechazadas {cuela[:4]}')
    pide(pu, 100005, 3); time.sleep(.3); di(os.path.ismount(P) and servidor() == pid, 'una despedida falsa no cierra el volumen')
    di(open(P + '/secreto').read() == 'clave' * 100 and sorted(x for x in os.listdir(P) if x[0] != '.') == ['secreto'], 'el volumen sigue igual'); di(quita() < 5, 'se desmonta y el servidor acaba')
    # 2) adelantarse: se pregunta en cuanto aparece el puerto
    robos = fallos = vistos = 0
    for k in range(N):
        fin = []; res = []
        def espia():
            while not fin:
                q = servidor(); p = puerto(q) if q else 0
                if not p: continue
                try:
                    while not fin: res.append(raiz(p)); time.sleep(.0005)
                except (OSError, EOFError): pass
                return
        if k < N // 2: h = threading.Thread(target=espia); h.start(); monta(); t = time.time()
        if k < N // 2:
            while not res and time.time() - t < 3: time.sleep(.02)
            fin.append(1); h.join(); fallos += not os.path.ismount(P)
        else:      # el servidor solo, sin nadie que lo monte: el peor caso, todo el tiempo para adelantarse
            s = sp.Popen([f'{R}/flynfs', D, '-w'], stdout=sp.PIPE, stderr=sp.DEVNULL, text=True, env={**os.environ, 'FLY_PUNTO': P}); res.append(raiz(int(s.stdout.readline().split()[0]))); s.terminate(); s.wait()
        vistos += len(res); robos += any(x == 0 for x in res); quita()
    di(vistos >= N and not robos and not fallos, f'adelantarse al montar, {N} veces y {vistos} intentos: {robos} consiguen la llave, {fallos} montajes fallidos')
finally:
    if os.path.ismount(P): quita()
    sp.run(['hdiutil', 'detach', D], capture_output=True)
print('TODO BIEN' if not mal else f'{mal} MAL'); sys.exit(mal > 0)
