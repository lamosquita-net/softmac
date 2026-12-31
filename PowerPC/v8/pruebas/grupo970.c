/* ¿Qué separa de verdad un guardado y su lectura en el 970? El port usa ori r2,r2,0 (cierra grupo en POWER6). Mide cada separador en las
   secuencias que genera V8, y la conversión de double a entero con y sin FPSCR. fctidz, extsw y std son del 970.
   Compilar con -O2 -mcpu=970 -fno-gcse: sin -fno-gcse, GCC 15.3 pierde la base de algunas constantes. */
#include <mach/mach_time.h>
#include <stdio.h>
#define N 10000000
typedef unsigned u32; typedef union { double d; float f; u32 w[2]; } D;
static double ms(unsigned long long t){ static mach_timebase_info_data_t b; if(!b.denom) mach_timebase_info(&b); return (double)t*b.numer/b.denom/1e6; }
static volatile double sd; static volatile u32 sw; static int mal; static u32 F[1024];
#define ESPERA(c) if(!(c)){ mal++; printf("MAL: %s\n",#c); }
#define MIDE(n, c) { int v,i; double mejor=1e9; for(v=0;v<3;v++){ unsigned long long t=mach_absolute_time(); for(i=0;i<N;i++){ c; } t=mach_absolute_time()-t; if(ms(t)<mejor) mejor=ms(t); } printf("  %-44s %6.2f ns\n",n,mejor*1e6/N); }
#define EN static inline __attribute__((always_inline))
#define JUEGO(S, SEP) \
EN double leef32_##S(const u32 *p){ D t; double f; u32 a; __asm__ volatile("lwbrx %2,0,%3\n stw %2,%1\n" SEP "lfs %0,%1":"=f"(f),"=o"(t),"=&r"(a):"b"(p)); return f; } \
EN void escf32_##S(u32 *p,double x){ D t; u32 a; __asm__ volatile("stfs %3,%0\n" SEP "lwz %1,%0\n stwbrx %1,0,%2":"=o"(t),"=&r"(a):"b"(p),"f"(x):"memory"); } \
EN int aent_##S(double x){ D t; double f; int r; __asm__ volatile("fctiwz %1,%3\n stfd %1,%2\n" SEP "lwz %0,4+%2":"=r"(r),"=&f"(f),"=o"(t):"f"(x)); return r; } \
EN double adob_##S(int i,double k){ D t; double f; __asm__ volatile("stw %2,%1\n stw %3,4+%1\n" SEP "lfd %0,%1":"=f"(f),"=o"(t):"r"(0x43300000),"r"(i^0x80000000)); return f-k; } \
EN double aext_##S(int i){ D t; double f; long x; __asm__ volatile("extsw %2,%3\n std %2,%1\n" SEP "lfd %0,%1\n fcfid %0,%0":"=f"(f),"=o"(t),"=&r"(x):"r"(i)); return f; } \
static void mide_##S(const char *n){ double x,s; u32 z=0; printf("%s\n",n); \
 s=0; MIDE("leer Float32 invertido", s+=leef32_##S(F+(i&1023))) x=1; MIDE("escribir Float32 invertido", x+=1; escf32_##S(F+512+(i&511),x)) \
 x=0.5; MIDE("double a entero, fctiwz", x+=1.25; z^=aent_##S(x)) s=0; MIDE("entero a double, resta", s+=adob_##S(i,4503601774854144.0)) \
 s=0; MIDE("entero a double, std y fcfid (970)", s+=aext_##S(i)) sd=s; sw=z; \
 ESPERA(leef32_##S(F+9)==4.5) ESPERA(aent_##S(-7.9)==-7) ESPERA(adob_##S(-7,4503601774854144.0)==-7) ESPERA(aext_##S(-7)==-7) }
#define NOP "nop\n "
JUEGO(nada, "") JUEGO(ori, "ori r2,r2,0\n ") JUEGO(uno, NOP) JUEGO(dos, NOP NOP) JUEGO(tres, NOP NOP NOP) JUEGO(cuatro, NOP NOP NOP NOP)
/* double a int32 módulo 2^32: devuelve 1 si el resultado vale y 0 si hay que ir a la rutina */
EN int conFpscr(double x,int *r){ D t; double f; u32 c; int v; __asm__ volatile("mtfsb0 23\n fctiwz %1,%4\n stfd %1,%2\n nop\n nop\n nop\n lwz %0,4+%2\n mcrfs cr7,5\n mfcr %3":"=r"(v),"=&f"(f),"=o"(t),"=r"(c):"f"(x):"cr7"); *r=v; return !(c&1); }
EN int con970(double x,int *r){ D t; double f; u32 h; __asm__ volatile("fctidz %1,%3\n stfd %1,%2\n nop\n nop\n nop\n lwz %0,%2":"=r"(h),"=&f"(f),"=o"(t):"f"(x)); *r=t.w[1]; return h-0x7fffffffu>1u; }
int main(void){ int i,r; double x; u32 z=0; for(i=0;i<1024;i++){ D g; g.f=i*0.5f; F[i]=__builtin_bswap32(g.w[0]); }
  mide_nada("sin separar"); mide_ori("ori r2,r2,0 (lo del port)"); mide_uno("1 nop"); mide_dos("2 nop"); mide_tres("3 nop"); mide_cuatro("4 nop");
  puts("double a int32 con comprobación de rango (3 nop)");
  x=0.5; MIDE("fctiwz y FPSCR (lo del port)", x+=1.25; z+=conFpscr(x,&r); z^=r) x=0.5; MIDE("fctidz y mitad alta (970)", x+=1.25; z+=con970(x,&r); z^=r)
  x=1e12; MIDE("fctidz, no cabe en 32", x+=1.25; z+=con970(x,&r); z^=r) sw=z;
  ESPERA(conFpscr(5.5,&r)&&r==5) ESPERA(!conFpscr(3e9,&r)) ESPERA(con970(4294967301.0,&r)&&r==5) ESPERA(con970(-4294967301.0,&r)&&r==-5) ESPERA(!con970(1e20,&r)) ESPERA(!con970(-1e20,&r)) ESPERA(!con970(0.0/0.0*x,&r)) ESPERA(!con970(1.0/0.0,&r)) ESPERA(con970(-0.5,&r)&&r==0)
  printf("errores: %d\n",mal); return mal!=0; }
