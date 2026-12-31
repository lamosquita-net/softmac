; Tabla de saltos como las de GCC: distancias negativas dentro de __text que otool lee como fctid, fcfid y fctidz.
; compilar.sh hace otra copia con verdad.s pegado detrás: instrucciones que un G4 no tiene.
	.machine ppc970
	.text
	.align 2
	.globl _salta
_salta:
	cmplwi cr0,r3,4
	bgtlr cr0
	slwi r3,r3,2
	lis r9,ha16(L_tabla)
	la r9,lo16(L_tabla)(r9)
	lwzx r3,r3,r9
	add r3,r3,r9
	mtctr r3
	bctr
	.align 2
L_tabla:
	.long 0xfffffe5c
	.long 0xfffffe9c
	.long 0xfffffe5e
	.long 0xffff069c
	.long 0x00000014
