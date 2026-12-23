# FlyFUSE-disco.icns: el icono de los discos montados con FlyFUSE.
#   python3 hacer-icns.py <carpeta recursos>      (en un Mac actual: usa sips para el JPEG 2000)
# 16, 32, 128 y 512 van tal como están dibujados (disco-16.png, ...). 48 se reduce del de 64, que Leopard no admite
# como tamaño propio, y 256 del de 512. La reducción es por área y con el color premultiplicado.
# 16, 32, 48 y 128: tipos clásicos (is32, il32, ih32, it32 con sus máscaras). 256 y 512 (ic08, ic09): JPEG 2000, que
# Leopard entiende. PNG no: eso llega con 10.7, y Leopard rechazaría el fichero entero.
# FlyShare PPC lleva una copia del icns en SMB/recursos.
import os, subprocess, tempfile
import zlib, struct, sys
def leer_png(f):
    d=open(f,'rb').read(); assert d[:8]==b'\x89PNG\r\n\x1a\n'
    i=8; idat=b''; 
    while i<len(d):
        n,t=struct.unpack('>I4s',d[i:i+8]); c=d[i+8:i+8+n]; i+=12+n
        if t==b'IHDR': w,h,bd,ct,_,_,il=struct.unpack('>IIBBBBB',c)
        elif t==b'IDAT': idat+=c
    assert bd==8 and il==0 and ct in (2,6), (bd,ct,il)
    bpp=4 if ct==6 else 3; raw=zlib.decompress(idat); st=w*bpp; out=[]; prev=bytearray(st); p=0
    for y in range(h):
        ft=raw[p]; p+=1; line=bytearray(raw[p:p+st]); p+=st
        for x in range(st):
            a=line[x-bpp] if x>=bpp else 0; b=prev[x]; c=prev[x-bpp] if x>=bpp else 0
            if ft==1: line[x]=(line[x]+a)&255
            elif ft==2: line[x]=(line[x]+b)&255
            elif ft==3: line[x]=(line[x]+(a+b)//2)&255
            elif ft==4:
                pa,pb,pc=abs(b-c),abs(a-c),abs(a+b-2*c)
                pr=a if pa<=pb and pa<=pc else (b if pb<=pc else c); line[x]=(line[x]+pr)&255
        prev=line
        for x in range(w): out.append(tuple(line[x*bpp:x*bpp+bpp])+((255,) if bpp==3 else ()))
    return w,h,out
def rle(ch):
    o=bytearray(); i=0; n=len(ch)
    while i<n:
        j=i
        while j<n and j-i<130 and ch[j]==ch[i]: j+=1
        if j-i>=3: o+=bytes([j-i+125,ch[i]]); i=j; continue
        lit=bytearray()
        while i<n and len(lit)<128:
            j=i
            while j<n and j-i<3 and ch[j]==ch[i]: j+=1
            if j-i>=3: break
            lit.append(ch[i]); i+=1
        o+=bytes([len(lit)-1])+lit
    return bytes(o)
def bloque(t,data): return t+struct.pack('>I',len(data)+8)+data
def clasico(f,tipo,mask,ceros=False):
    w,h,px=leer_png(f)
    # el color se guarda «premultiplicado» en las zonas transparentes: mejor sin franjas, con el color tal cual
    rgb=b''.join(rle(bytes(p[k] for p in px)) for k in range(3))
    return bloque(tipo,(b'\0\0\0\0' if ceros else b'')+rgb)+bloque(mask,bytes(p[3] for p in px))

# uso: python3 hacer-icns.py <carpeta recursos>
def pesos(n,W):
    k=W/n; out=[]
    for i in range(n):
        a,b=i*k,(i+1)*k; out.append([(j,min(b,j+1)-max(a,j)) for j in range(int(a),min(W,int(b-1e-9)+1))])
    return out
def reducir(W,H,px,n):
    pre=[(r*a,g*a,b*a,a) for r,g,b,a in px]; P=pesos(n,W); filas=[]
    for y in range(H):
        r=pre[y*W:(y+1)*W]; filas.append([[sum(r[j][c]*w for j,w in p) for c in range(4)] for p in P])
    out=bytearray(); area=(W/n)**2
    for p in P:
        out.append(0)
        for x in range(n):
            s=[sum(filas[j][x][c]*w for j,w in p) for c in range(4)]
            a=s[3]
            out+=bytes([min(255,round(s[c]/a)) if a else 0 for c in range(3)]+[min(255,round(a/area))])
    return bytes(out)
def ch(t,d): return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))

R=sys.argv[1]; T=tempfile.mkdtemp()
for n,de in ((48,64),(256,512)):
    W,H,px=leer_png(f'{R}/disco-{de}.png')
    open(f'{T}/{n}.png','wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',n,n,8,6,0,0,0))
        +ch(b'IDAT',zlib.compress(reducir(W,H,px,n),9))+ch(b'IEND',b''))
def jp2(tipo,f):
    subprocess.check_call(['sips','-s','format','jp2',f,'--out',T+'/j.jp2'],stdout=subprocess.DEVNULL)
    return bloque(tipo,open(T+'/j.jp2','rb').read())
partes=[clasico(R+'/disco-16.png',b'is32',b's8mk'), clasico(R+'/disco-32.png',b'il32',b'l8mk'),
        clasico(T+'/48.png',b'ih32',b'h8mk'), clasico(R+'/disco-128.png',b'it32',b't8mk',True),
        jp2(b'ic08',T+'/256.png'), jp2(b'ic09',R+'/disco-512.png')]
cuerpo=b''.join(partes)
open(R+'/FlyFUSE-disco.icns','wb').write(b'icns'+struct.pack('>I',len(cuerpo)+8)+cuerpo)
