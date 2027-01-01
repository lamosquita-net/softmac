# Retoques a ld64 (darwin-xtools de Iain Sandoe) para la cadena de Leopard ppc. Uso: ld64-retoques.py carpeta-de-darwin-xtools
# Se puede repetir; para si el código no es el esperado.
import sys
p=sys.argv[1]+"/ld64/src/ld/parsers/macho_relocatable_file.cpp"; t=open(p,encoding="utf-8").read()

# ld une las cadenas @"…"/CFSTR iguales comparando el texto al que apunta cada una, pero miraba el principio del átomo del texto sin
# sumarle el desplazamiento. clang -O2 junta en un solo símbolo (_MergedGlobals) los textos con acentos (UTF-16) de un fichero, así
# que todos parecían el mismo y quedaba solo el primero: el programa leía otra cadena. Ahora se suma el desplazamiento y la
# longitud sale de la propia cadena (su cuarto campo), no del tamaño del átomo.
if "desplazamiento" in t: print("ya estaba: cadenas con acentos"); sys.exit()
ini=t.index("const uint8_t* CFStringSection<A>::targetContent("); fin=t.index("ObjC1ClassSection<A>::elementSizeAtAddress",ini)
c=t[ini:fin]
for viejo,nuevo in [
("		const Atom<A>* target = dynamic_cast<const Atom<A>*>(targetAtom);\n",
"""		const Atom<A>* target = dynamic_cast<const Atom<A>*>(targetAtom);
		int64_t desplazamiento = 0;
		for (ld::Fixup::iterator f = fit; !f->lastInCluster(); ) {
			++f;
			if ( f->kind == ld::Fixup::kindAddAddend )
				desplazamiento += f->u.addend;
			else if ( f->kind == ld::Fixup::kindSubtractAddend )
				desplazamiento -= f->u.addend;
		}
		const uint64_t queda = targetAtom->size() - desplazamiento;
		if ( (desplazamiento < 0) || ((uint64_t)desplazamiento >= targetAtom->size()) ) {
			*count = 0;
			return NULL;
		}
"""),
("			*count = targetAtom->size();\n","			*count = queda;\n"),
("			*count = (targetAtom->size()+1)/2; // round up incase of buggy compiler that has only one trailing zero byte\n",
"""			const uint64_t largo = A::P::getP(((const pint_t*)atom->contentPointer())[3]);
			if ( largo > queda/2 ) {
				*ct = contentUnknown;
				*count = 0;
				return NULL;
			}
			*count = largo; // sin el cero final
"""),
("		return target->contentPointer();\n","		return target->contentPointer() + desplazamiento;\n"),
("			--charCount; // don't add last 0x0000 to hash because some buggy compilers only have trailing single byte\n",""),
# El mismo comienzo ya no basta: una cadena puede empezar donde otra y ser más corta.
("	if ( cstringContent == rhsStringContent ) \n","	if ( cstringContent == rhsStringContent && charCount == rhsCharCount ) \n"),
]:
    if c.count(viejo)!=1: sys.exit(f"ld64: esperaba 1 de {viejo!r}, hay {c.count(viejo)}")
    c=c.replace(viejo,nuevo)
open(p,"w",encoding="utf-8").write(t[:ini]+c+t[fin:]); print("cambiado: cadenas con acentos")
