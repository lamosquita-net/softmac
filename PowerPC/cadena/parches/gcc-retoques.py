# Retoques a GCC 15.3 (rama de Iain Sandoe) para Leopard ppc. Se aplican aquí para no copiar código GPL al repositorio.
# Uso: gcc-retoques.py carpeta-de-gcc. Se puede repetir; para si el código no es el esperado.
import sys
raiz=sys.argv[1]
def cambia(fichero,marca,pares):
    p=raiz+"/"+fichero; t=open(p,encoding="utf-8").read()
    if marca in t: print("ya estaba:",fichero); return
    for viejo,nuevo,veces in pares:
        if t.count(viejo)!=veces: sys.exit(f"{fichero}: esperaba {veces} de {viejo!r}, hay {t.count(viejo)}")
        t=t.replace(viejo,nuevo)
    open(p,"w",encoding="utf-8").write(t); print("cambiado:",fichero)

# 1. El compilador se cierra con cualquier catch de C++ en un .mm con el entorno Objective-C antiguo: un gcc_unreachable
#    corta antes de la rama que los atiende. Se dejan pasar los tipos que no son objetos de Objective-C.
cambia("gcc/objc/objc-next-runtime-abi-01.cc","#ifdef OBJCPLUS\n  if (type != error_mark_node",[(
"  tree ident, eh_id, decl, str;\n\n  gcc_unreachable ();\n",
"""  tree ident, eh_id, decl, str;

#ifdef OBJCPLUS
  if (type != error_mark_node
      && !(POINTER_TYPE_P (type)
	   && (objc_is_object_id (TREE_TYPE (type))
	       || TYPED_OBJECT (TREE_TYPE (type)))))
    return build_eh_type_type (type);
#endif
  gcc_unreachable ();
""",1)])

# 2. Al morir un hilo, Leopard llama a los destructores de las claves en el orden en que se crearon. La clave de emutls suele ser
#    la primera, así que se liberaba la memoria de las variables thread_local ANTES de que libstdc++ ejecutara sus destructores.
#    Se deja pasar dos de las cuatro vueltas que da el sistema antes de liberar (compiler-rt hace algo parecido).
cambia("libgcc/emutls.c","vueltas",[
("  pointer size;\n  void **data[];\n","  pointer size;\n  pointer vueltas;\n  void **data[];\n",1),
("  pointer size = arr->size;\n  pointer i;\n",
 "  pointer size = arr->size;\n  pointer i;\n\n  if (arr->vueltas < 2)\n    {\n      arr->vueltas++;\n      __gthread_setspecific (emutls_key, ptr);\n      return;\n    }\n",1),
("calloc (size + 1, sizeof (void *))","calloc (size + 2, sizeof (void *))",1),
("(size + 1) * sizeof (void *)","(size + 2) * sizeof (void *)",1)])
