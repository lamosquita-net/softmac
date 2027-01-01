; int llama_vigilada(int (*f)(int), int dato, unsigned valores, int *vuelta)
; Hace de código del sistema: pone «valores» en cr2, cr3 y cr4, llama a f(dato) y devuelve qué bits han cambiado (0 = intactos).
	.text
	.align 2
	.globl _llama_vigilada
_llama_vigilada:
	mflr r0
	mfcr r12
	stw r0,8(r1)
	stw r12,4(r1)
	stmw r29,-12(r1)
	stwu r1,-96(r1)
	mr r29,r5
	mr r30,r6
	mtcrf 0x38,r5
	mr r12,r3
	mr r3,r4
	mtctr r12
	bctrl
	mfcr r0
	stw r3,0(r30)
	xor r3,r0,r29
	rlwinm r3,r3,0,8,19
	addi r1,r1,96
	lmw r29,-12(r1)
	lwz r0,8(r1)
	lwz r12,4(r1)
	mtlr r0
	mtcrf 0x38,r12
	blr
; void como_ape(void): deja cr2 del revés sin guardarlo, como hace el código que mete Application Enhancer.
	.align 2
	.globl _como_ape
_como_ape:
	mfcr r12
	xoris r12,r12,0xf0
	mtcrf 0x20,r12
	blr
