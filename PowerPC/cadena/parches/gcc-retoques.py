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

# 3. Con -mcpu=970 en 32 bits (que activa -mpowerpc64) una llamada estropea la mitad alta de r14-r31. El pase PRE lo tenía en cuenta
#    en una de sus dos cuentas y en la otra no, y perdía la parte alta de algunas direcciones: «li r9,0» en vez de «addis r9,r31,ha16(…)».
#    Es el PR97497 de GCC, corregido en su rama principal (4a56ba8c8ec2) pero no en la 15.3.
cambia("gcc/gcse-common.cc","function-abi.h",[
('#include "df.h"\n','#include "df.h"\n#include "regs.h"\n#include "function-abi.h"\n',1),
("	    bitmap_clear_bit (bmap[DF_REF_BB (def)->index], indx);\n	}\n",
"""	    bitmap_clear_bit (bmap[DF_REF_BB (def)->index], indx);

	  bool a_medias = false;
	  if (HARD_REGISTER_P (x))
	    for (int k = 0; k < NUM_ABI_IDS && !a_medias; k++)
	      if (function_abis[k].initialized_p ())
		a_medias = overlaps_hard_reg_set_p
		  (function_abis[k].full_and_partial_reg_clobbers ()
		   & ~function_abis[k].full_reg_clobbers (),
		   GET_MODE (x), REGNO (x));
	  if (a_medias)
	    {
	      bitmap_iterator bi;
	      unsigned bb_index;
	      EXECUTE_IF_SET_IN_BITMAP (blocks_with_calls, 0, bb_index, bi)
		bitmap_clear_bit (bmap[bb_index], indx);
	    }
	}
""",1)])
#    El arreglo oficial no cuenta las llamadas a funciones «const» (muchas de matemáticas lo son) y con ellas el fallo seguía. Aquí sí.
cambia("gcc/gcse.cc","const_calls_too",[(
"		record_last_reg_set_info (insn, regno);\n\n	      if (! RTL_CONST_OR_PURE_CALL_P (insn)\n",
"""		record_last_reg_set_info (insn, regno);

	      /* const_calls_too: compute_transp needs these calls too.  */
	      if (!hard_reg_set_empty_p
		    (callee_clobbers
		     & ~insn_callee_abi (insn).full_reg_clobbers ()))
		bitmap_set_bit (blocks_with_calls, current_bb->index);

	      if (! RTL_CONST_OR_PURE_CALL_P (insn)
""",1)])

# 4. «bool» de 1 byte en 32 bits, como en las demás máquinas de Chromium; -mno-one-byte-bool devuelve el de 4 bytes de Leopard.
#    Cada objeto lleva su marca: uno de 4 bytes pide un símbolo que nadie define y el enlace falla. Clang hace lo mismo.
cambia("gcc/config/darwin.opt","Init(1)\nSet sizeof(bool)",[
("Target RejectNegative Var(darwin_one_byte_bool)\nSet sizeof(bool)","Target Var(darwin_one_byte_bool) Init(1)\nSet sizeof(bool)",1)])
cambia("gcc/config/rs6000/rs6000.cc","l_flyweb_bool_1",[(
'  fprintf (asm_out_file, "\\t.machine %s\\n", mapping[i].name);\n}\n\n#endif /* TARGET_MACHO */',
'''  fprintf (asm_out_file, "\\t.machine %s\\n", mapping[i].name);

  if (!TARGET_64BIT)
    fputs (darwin_one_byte_bool
	   ? "\\t.set l_flyweb_bool_1, 1\\n"
	   : "\\t.section __DATA,__fw_bool,regular,no_dead_strip\\n"
	     "\\t.long ___MEZCLA_bool_de_4_bytes_con_bool_de_1_byte\\n\\t.text\\n",
	   asm_out_file);
}

#endif /* TARGET_MACHO */''',1)])

# 5. Con -ffixed-cr2 -ffixed-cr3 -ffixed-cr4 (ver «Application Enhancer» en el README) GCC no usa esos registros, pero tampoco los guardaba
#    si un ensamblador en línea los pisa o la función llama a __builtin_unwind_init: quien llamaba se los encontraba cambiados.
cambia("gcc/config/rs6000/rs6000-logue.cc","IN_RANGE (reg, CR2_REGNO, CR4_REGNO)",[(
"  return !call_used_or_fixed_reg_p (reg) && df_regs_ever_live_p (reg);\n}\n\n/* Return the first fixed-point",
"""  /* The caller still owns cr2-cr4 on Darwin when -ffixed-* keeps us from
     allocating them.  */
  return ((!call_used_or_fixed_reg_p (reg)
	   || (DEFAULT_ABI == ABI_DARWIN
	       && IN_RANGE (reg, CR2_REGNO, CR4_REGNO)))
	  && df_regs_ever_live_p (reg));
}

/* Return the first fixed-point""",1)])

# 6. Sin excepciones (como Chromium), shrink_to_fit() de vector, deque y string no devolvía memoria: la rama sin «try» no hacía nada.
#    Hace lo mismo que la otra; quedarse sin memoria sin excepciones ya termina el programa. Lo encontró G5-BASE.
cambia("libstdc++-v3/include/bits/alloc_traits.h","no try needed",[(
"	catch(...)\n	  { return false; }\n#else\n	return false;\n#endif\n",
"""	catch(...)
	  { return false; }
#else // no try needed
	_Tp(__make_move_if_noexcept_iterator(__c.begin()),
	    __make_move_if_noexcept_iterator(__c.end()),
	    __c.get_allocator()).swap(__c);
	return true;
#endif
""",1)])
cambia("libstdc++-v3/include/bits/basic_string.tcc","no try needed",[(
"	catch (...)\n	  { /* swallow the exception */ }\n#endif\n",
"""	catch (...)
	  { /* swallow the exception */ }
#else // no try needed
      else if (__length < __capacity)
	{
	  pointer __tmp = _S_allocate(_M_get_allocator(), __length + 1);
	  this->_S_copy(__tmp, _M_data(), __length + 1);
	  _M_dispose();
	  _M_data(__tmp);
	  _M_capacity(__length);
	}
#endif
""",1)])

# 7. ~unique_ptr borraba el objeto y después ponía el puntero a cero; libc++, la única con la que se prueba Chromium, al revés. Si el
#    objeto, al destruirse, mira a quien lo guarda, veía un objeto a medio destruir en vez de un cero. Lo encontró G5-BASE.
#    El std::move hace falta: hay borradores cuyo «pointer» solo se puede mover. Prueba: pruebas/unique_ptr.
def orden(arg): return ("\tauto& __ptr = _M_t._M_ptr();\n\tif (__ptr != nullptr)\n\t  get_deleter()(%s);\n\t__ptr = pointer();\n" % arg,
    "\tpointer __ptr = std::move(_M_t._M_ptr());\n\t_M_t._M_ptr() = pointer();\n\tif (__ptr != nullptr)\n\t  get_deleter()(%s);\n" % arg, 1)
cambia("libstdc++-v3/include/bits/unique_ptr.h","pointer __ptr = std::move(_M_t._M_ptr());",[orden("std::move(__ptr)"),orden("__ptr")])

# 8. Lo mismo en list::clear, ~list y function = nullptr: primero se quita de quien lo guarda y después se destruye, como libc++.
#    En la lista, el último nodo sigue apuntando a la cabecera, así que el recorrido acaba igual. clear() ya no la vacía al final: lo que
#    un destructor meta en la lista se queda, también como libc++. Prueba: pruebas/unique_ptr.
cambia("libstdc++-v3/include/bits/list.tcc","_M_init(); // antes",[("""      typename _Node_base::_Base_ptr __cur = _M_impl._M_node._M_next;
      while (__cur != _M_impl._M_node._M_base())
""","""      typename _Node_base::_Base_ptr __cur = _M_impl._M_node._M_next;
      _M_init(); // antes de destruir, para que nadie vea nodos borrados
      while (__cur != _M_impl._M_node._M_base())
""",1)])
cambia("libstdc++-v3/include/bits/stl_list.h","{ _Base::_M_clear(); }",[("""      {
	_Base::_M_clear();
	_Base::_M_init();
      }
""","""      { _Base::_M_clear(); }
""",1)])
cambia("libstdc++-v3/include/bits/std_function.h","_Manager_type __manager = _M_manager;",[("""	    _M_manager(_M_functor, _M_functor, __destroy_functor);
	    _M_manager = nullptr;
	    _M_invoker = nullptr;
""","""	    _Manager_type __manager = _M_manager;
	    _M_manager = nullptr;
	    _M_invoker = nullptr;
	    __manager(_M_functor, _M_functor, __destroy_functor);
""",1)])
