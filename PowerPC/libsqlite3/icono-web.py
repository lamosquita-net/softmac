# Uso: python3 icono-web.py ../web/libsqlite3.png
# Icono genérico de biblioteca: cilindro de base de datos, 32x32, trazo negro de un píxel y gris, a juego con el ratón.
import zlib, struct, math, sys
N=32; cx=15.5; rx=10.5; ry=3.2; top=7.0; bot=24.0
def en_elipse(x,y,cy): return ((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2<=1
def en_forma(x,y):
    if x<0 or y<0 or x>=N or y>=N: return False
    return en_elipse(x,y,top) or en_elipse(x,y,bot) or (top<=y+.5<=bot and abs(x+.5-cx)<=rx)
img=[[(0,0,0,0)]*N for _ in range(N)]
for y in range(N):
    for x in range(N):
        if not en_forma(x,y): continue
        if en_elipse(x,y,top): c=0xF4
        else:
            t=(x+.5-(cx-rx))/(2*rx)          # sombreado suave: más claro a la izquierda
            c=int(0xE4-0x30*t)
        img[y][x]=(c,c,c,255)
        if any(not en_forma(x+dx,y+dy) for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))): img[y][x]=(0,0,0,255)
def arco(cy):
    for x in range(N):
        u=(x+.5-cx)/rx
        if abs(u)<1:
            y=int(round(cy+ry*math.sqrt(1-u*u)-.5))
            if en_forma(x,y): img[y][x]=(0,0,0,255)
for cy in (top, top+17/3, top+34/3): arco(cy)
filas=b''.join(b'\0'+bytes(v for p in fila for v in p) for fila in img)
def trozo(t,d): return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff)
png=b'\x89PNG\r\n\x1a\n'+trozo(b'IHDR',struct.pack('>IIBBBBB',N,N,8,6,0,0,0))+trozo(b'IDAT',zlib.compress(filas,9))+trozo(b'IEND',b'')
open(sys.argv[1],'wb').write(png)
