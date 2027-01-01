#!/usr/bin/python3 -I
"""CMAKE_CROSSCOMPILING_EMULATOR para V8: `correr-ppc.py programa args...`

La 7,1 no ejecuta ppc. Cada programa tiene una clave (sus bytes, sus argumentos y sus ficheros .tq):
 1. si lotes/<programa>-<clave>/salida existe, se copia lo generado a su sitio;
 2. si no, y hay un gemelo compilado para la 7,1 en obra/host, se usa (solo generadores que no dependen de la máquina);
 3. si no, se prepara el lote para el G5 y se para la construcción. Con la salida recogida, se repite ninja.
G5V8_SIN_GEMELOS=1 obliga a pasar por el G5 (para comprobar que los gemelos dan lo mismo).
"""
import hashlib, os, shutil, subprocess, sys

R = os.environ["G5V8"]
prog, args = os.path.abspath(sys.argv[1]), sys.argv[2:]
nombre = os.path.basename(prog)
strip = os.environ["G5"] + "/cadena/bin/powerpc-apple-darwin9-strip"

# Traduce argumentos: (argumentos en el G5, [(relativa en salida/, destino en la 7,1)], ficheros de entrada)
def traducir():
    if nombre == "torque":
        o, raiz = args[args.index("-o") + 1], args[args.index("-v8-root") + 1]
        tq = [a for a in args if a.endswith(".tq")]
        g5 = ["-o", "salida/torque-generated", "-v8-root", "v8"] + tq
        return g5, [("torque-generated", o)], [(os.path.join(raiz, t), "v8/" + t) for t in tq]
    if nombre == "mksnapshot":
        g5, sal, i = [], [], 0
        while i < len(args):
            if args[i] in ("--embedded_src", "--startup_src"):
                b = os.path.basename(args[i + 1])
                g5 += [args[i], "salida/" + b]; sal.append((b, args[i + 1])); i += 2
            else:
                g5.append(args[i]); i += 1
        # En FlyWeb los datos de ICU van en un fichero, que mksnapshot busca a su lado. El d8 suelto los lleva dentro.
        icu = os.path.join(os.path.dirname(prog), "icudtb.dat")
        return g5, sal, [(icu, "icudtb.dat")] if os.path.exists(icu) else []
    b = os.path.basename(args[0])
    return ["salida/" + b], [(b, args[0])], []

g5, salidas, entradas = traducir()
h = hashlib.sha256(open(prog, "rb").read())
h.update("\0".join(g5).encode())
for ruta, _ in entradas:
    h.update(open(ruta, "rb").read())
lote = os.path.join(R, "lotes", nombre + "-" + h.hexdigest()[:12])

def copiar(desde):
    for rel, dest in salidas:
        o = os.path.join(desde, rel)
        if os.path.isdir(o): shutil.copytree(o, dest, dirs_exist_ok=True)
        elif rel == "embedded.S":   # con DEBUG lleva marcas «.line n, "fichero"», que el as de cctools no admite
            with open(o) as e, open(dest, "w") as d: d.writelines(l for l in e if not l.startswith((".line ", ".file ")))
        else: shutil.copyfile(o, dest)

if os.path.exists(lote + "/salida/BIEN"):
    copiar(lote + "/salida"); print("correr-ppc: %s, del G5 (%s)" % (nombre, os.path.basename(lote))); sys.exit(0)

gemelo = os.path.join(R, "obra/host", nombre)
if nombre != "mksnapshot" and os.path.exists(gemelo) and not os.environ.get("G5V8_SIN_GEMELOS"):
    extra = ["-m32"] if nombre == "torque" else []
    print("correr-ppc: %s, con el gemelo de la 7,1" % nombre)
    sys.exit(subprocess.call([gemelo] + extra + args))

os.makedirs(lote + "/salida", exist_ok=True)
shutil.copyfile(prog, lote + "/" + nombre); os.chmod(lote + "/" + nombre, 0o755)
subprocess.check_call([strip, "-S", lote + "/" + nombre])
if b"/Users/" in open(lote + "/" + nombre, "rb").read():
    sys.exit("correr-ppc: %s lleva una ruta de esta máquina; no sale" % nombre)
dirs = {"salida"}
for ruta, rel in entradas:
    d = os.path.join(lote, rel); os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copyfile(ruta, d)
    if nombre == "torque": dirs.add("salida/torque-generated/" + os.path.dirname(rel[3:]))
with open(lote + "/orden.sh", "w") as f:
    f.write('#!/bin/bash\n# Ejecutar en el G5 dentro de esta carpeta: bash orden.sh\ncd "$(dirname "$0")" || exit 1\nulimit -c 0\n')
    f.write("mkdir -p %s\n" % " ".join(sorted(dirs)))
    f.write("( time ./%s %s ) > salida/registro.txt 2>&1\ne=$?\necho \"estado=$e\" >> salida/registro.txt\n" % (nombre, " ".join(g5)))
    f.write('if [ $e -ne 0 ] && [ -x /usr/bin/gdb ]; then printf "run\\nbt 40\\ninfo registers\\nx/24i \\$pc-48\\ninfo sharedlibrary\\nkill\\nquit\\n" > salida/gdb.txt; '
            '/usr/bin/gdb -batch -x salida/gdb.txt --args ./%s %s > salida/gdb-salida.txt 2>&1 < /dev/null; fi\n' % (nombre, " ".join(g5)))
    f.write('grep -q "malloc: \\*\\*\\*" salida/registro.txt && e=99\n[ $e -eq 0 ] && touch salida/BIEN\ntail -20 salida/registro.txt\nexit $e\n')
sys.exit("correr-ppc: FALTA EL G5 -> %s" % lote)
