"""Cuánto tarda quitar a alguien en un árbol grande. Lo deshace al acabar."""
import sys, time; A = list(sys.argv)
import puente, editar
a = puente.Arbol.abre(A[1]); editar.copia = lambda a: None; h = next(x.handle for x in a.db.iter_people() if len(x.get_family_handle_list()) and x.get_main_parents_family_handle() and x.handle != a.principal()); n = a.total()
t = time.time(); q = editar.que_pasa(a, h); print("explicar %.2fs" % (time.time() - t)); t = time.time(); editar.quita(a, h); print("quitar %.2fs" % (time.time() - t), a.total() == n - 1); a.deshacer(); print("deshecho", a.total() == n); a.cerrar()
