#!/usr/bin/env python3
"""¿Alguna clase de Objective-C pisa las variables de su madre? Se pasa después de enlazar, con el programa y sus frameworks juntos:
    revisa-clases.py programa [framework...]
En Leopard de 32 bits cada clase lleva fijo el sitio de sus variables. Con -fobjc-fragile-hidden-ivars una madre puede esconder
alguna; una hija compilada en otro fichero no la cuenta y las dos escriben en la misma memoria. Sale con 1 si encuentra alguna.
Las madres que son del sistema no están en los ficheros: esas las mira revisa-clases.c al arrancar."""
import re, struct, sys

def lee(ruta):
    d = open(ruta, 'rb').read()
    if d[:4] == b'\xca\xfe\xba\xbe':
        for i in range(struct.unpack('>I', d[4:8])[0]):
            cpu, _, des, tam, _ = struct.unpack('>5I', d[8 + 20 * i:28 + 20 * i])
            if cpu == 18: d = d[des:des + tam]; break
        else: sys.exit(f'{ruta}: no lleva ppc de 32 bits')
    if d[:4] != b'\xfe\xed\xfa\xce' or struct.unpack('>I', d[4:8])[0] != 18: sys.exit(f'{ruta}: no es Mach-O ppc de 32 bits')
    trozos, clases, p = [], None, 28
    for _ in range(struct.unpack('>I', d[16:20])[0]):
        orden, tam = struct.unpack('>2I', d[p:p + 8])
        if orden == 1:
            vma, vtam, des, ftam = struct.unpack('>4I', d[p + 24:p + 40]); trozos.append((vma, ftam, des))
            for k in range(struct.unpack('>I', d[p + 48:p + 52])[0]):
                s = d[p + 56 + 68 * k:p + 124 + 68 * k]
                if s[:16].rstrip(b'\0') == b'__class' and s[16:32].rstrip(b'\0') == b'__OBJC': clases = struct.unpack('>2I', s[32:40])
        p += tam
    def en(v, n):
        for vma, ftam, des in trozos:
            if vma <= v and v + n <= vma + ftam: return d[des + v - vma:des + v - vma + n]
        sys.exit(f'{ruta}: dirección {v:#x} fuera del fichero')
    def texto(v):
        if not v: return ''
        for vma, ftam, des in trozos:
            if vma <= v < vma + ftam: a = des + v - vma; return d[a:d.index(b'\0', a)].decode('utf-8', 'replace')
        sys.exit(f'{ruta}: texto {v:#x} fuera del fichero')
    r = {}
    if clases:
        for v in range(clases[0], clases[0] + clases[1], 48):   # isa, madre, nombre, versión, info, tamaño, variables…
            _, madre, nombre, _, _, tam, iv = struct.unpack('>7I', en(v, 28)); vs = []
            if iv:
                n = struct.unpack('>I', en(iv, 4))[0]
                for k in range(n): a, t, o = struct.unpack('>3I', en(iv + 4 + 12 * k, 12)); vs.append((o, texto(a), texto(t)))
            r[texto(nombre)] = (texto(madre), tam, sorted(vs), ruta)
    return r

CORTOS = {'c': 1, 'C': 1, 'B': 1, 's': 2, 'S': 2}
def acaba(v):   # dónde acaba una variable corta; None si no se sabe
    m = re.fullmatch(r'\[(\d+)([cCBsS])\]|([cCBsS])', v[2])
    return v[0] + (int(m[1]) * CORTOS[m[2]] if m[1] else CORTOS[m[3]]) if m else None

def main():
    todas = {}
    for f in sys.argv[1:]:
        for n, c in lee(f).items():
            if n in todas: print(f'AVISO: la clase {n} está en {todas[n][3]} y en {f}')
            todas[n] = c
    malas = fuera = 0
    for n, (madre, tam, vs, f) in sorted(todas.items()):
        if madre not in todas: fuera += bool(madre); continue
        _, mtam, mvs, _ = todas[madre]; por = ''
        if tam < mtam: por = f'ocupa {tam} y su madre {mtam}'
        elif vs:
            o = vs[0][0]   # el tamaño de la madre va redondeado a 4: en los 3 últimos bytes puede empezar bien una variable corta
            if o < mtam - 3 or (mvs and o <= mvs[-1][0]): por = f'empieza en {o} ({vs[0][1]}) y su madre acaba en {mtam}'
            elif o < mtam and mvs and (acaba(mvs[-1]) or mtam) > o: por = f'empieza en {o} ({vs[0][1]}), dentro de {mvs[-1][1]}'
        if por: malas += 1; print(f'MAL: {n} pisa a {madre}: {por} [{f}]')
    print(f'{len(todas)} clases, {fuera} con la madre en otro sitio, {malas} mal'); return malas != 0
if len(sys.argv) < 2: sys.exit(__doc__)
sys.exit(main())
