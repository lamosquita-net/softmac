"""El paso de la carpeta de datos al nombre nuevo, con una carpeta personal de mentira."""
import hashlib, os, subprocess, sys, tempfile
AQUI = os.path.dirname(os.path.abspath(__file__)); H = tempfile.mkdtemp(prefix="genea-"); S = H + "/Library/Application Support/"; V, N = S + "Genealogia-prototipo", S + "Alcurnia"; os.makedirs(S)
def corre(codigo, ruta=AQUI):
    e = {k: x for k, x in os.environ.items() if k != "GENEA_DATOS"}; e["HOME"] = H
    r = subprocess.run([sys.executable, "-c", f"import sys; sys.path.insert(0, {ruta!r}); import puente as p\n" + codigo], env=e, capture_output=True, text=True); assert r.returncode == 0, r.stderr[-900:]; return r.stdout.strip().split("\n")[-1]
def huellas(d): return {os.path.relpath(os.path.join(a, f), d): hashlib.sha256(open(os.path.join(a, f), "rb").read()).hexdigest() for a, _, fs in os.walk(d) for f in fs if not f.endswith(("-wal", "-shm", "lock"))}
n = 0
def es(q, a, b):
    global n
    assert a == b, f"{q}: {a!r} en vez de {b!r}"; n += 1
# Un árbol hecho con el nombre viejo y una edición encima
os.makedirs(V); c = corre("import editar as e\np.DATOS\na=p.Arbol.abre(p.FAMILIA); h=a.principal(); v=e.datos(a,h); e.guarda(a,h,v,dict(v,nombre='Prueba')); print(a.carpeta); a.cerrar()", AQUI)
if os.path.islink(V): os.unlink(V); os.rename(N, V)  # se deja como estaba antes del cambio de nombre
c = c.replace("/Alcurnia/", "/Genealogia-prototipo/"); open(V + "/preferencias.ini", "w").write("[General]\nultimo=" + c + "\n"); antes = huellas(V); assert len(antes) > 3
es("pasa al nombre nuevo", corre("print(p.DATOS)"), N); es("el viejo es un enlace", (os.path.islink(V), os.path.realpath(V)), (True, os.path.realpath(N))); d = huellas(N); es("no falta ni cambia nada", {k: d.get(k) for k in antes}, antes)
es("el árbol sigue, con su cambio", corre(f"a=p.Arbol.abre({c!r}); print(a.total(), a.nombre_de(a.principal()).split()[0], a.carpeta == {c!r}); a.cerrar()"), "28 Prueba True"); es("en la lista", corre("print(len(p.importados()))"), "1"); es("la segunda vez, igual", corre("print(p.DATOS)"), N)
H = tempfile.mkdtemp(prefix="genea-"); es("un Mac limpio", corre("print(p.DATOS)"), H + "/Library/Application Support/Alcurnia"); print("PRUEBAS BIEN:", n)
