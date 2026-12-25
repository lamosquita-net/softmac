import os, sys, time
A = list(sys.argv); import puente, exportar
a = puente.Arbol.abre(puente.EJEMPLO if A[1] == "ejemplo" else A[1]); print(a.total(), exportar.perdidas(a.db))
for q in (dict(), dict(vivos=True, adn=True, privado=True, fotos=True)):
    t = time.time(); f = os.path.join(puente.DATOS, f"medida-{len(q)}.ged"); print(q, exportar.a_gedcom(a, f, **q), "%.1fs" % (time.time() - t), os.path.getsize(f))
t = time.time(); print("gramps", exportar.a_gramps(a, os.path.join(puente.DATOS, "medida.gramps")), "%.1fs" % (time.time() - t))
