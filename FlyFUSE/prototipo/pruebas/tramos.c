/* Lo que FSKit nos pide por tramos, sin FSKit y sin núcleo (GPL 2 o posterior). Disco en memoria: no toca la imagen.
 * tramos imagen     Busca lo que podría colgar un Mac: llamadas que no vuelven, tramos vacíos, con huecos o fuera del disco,
 *                   y escrituras que dicen «bien» sin sitio. Si una llamada tarda más de 5 s, la alarma lo dice y termina. */
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include "flyvol.h"
static char *D; static int64_t T; static const char *paso="abrir"; static int mal, bien, roto;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(roto||o<0||o+n>T) return errno=EIO,-1; memcpy(b,D+o,n); return n; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(roto||o<0||o+n>T) return errno=EIO,-1; memcpy(D+o,b,n); return n; }
static void tarde(int s){ (void)s; char m[200]; int n=snprintf(m,200,"MAL  NO VUELVE: %s\n",paso); write(1,m,n); _exit(9); }
#define C(q,x) do { paso=q; alarm(5); int b_=(x); alarm(0); if(b_) bien++; else { mal++; printf("MAL  %s\n",q); } } while(0)
/* Lo que exige el núcleo: empieza donde se pidió, seguido, sin tramos vacíos y dentro del disco. */
static int sanos(fv_extent *e,int n,int64_t o,int esc){ if(n<=0) return 0; for(int i=0;i<n;i++){ if(e[i].length<=0||e[i].logical!=o) return 0; if(e[i].physical<0){ if(esc) return 0; } else if(e[i].physical+e[i].length>T) return 0; o+=e[i].length; } return 1; }
static int pide(flyvol *v,uint64_t i,int64_t o,int64_t l){ fv_extent e[32]; int n=0; int64_t f=o+l; while(o<f){ int r=fv_mapw(v,i,o,f-o,e,32,&n,0); if(r) return r; if(!sanos(e,n,o,1)) return -1; int64_t z=e[n-1].logical+e[n-1].length; for(int k=0;k<n;k++) memset(D+e[k].physical,'w',e[k].length); if(z>f) z=f; r=fv_finw(v,i,o,z-o,1,0); if(r) return r; o=z; } return 0; }
static int lee(flyvol *v,uint64_t i,int64_t o,int64_t l){ fv_extent e[32]; int n=0; int r=fv_extents(v,i,o,l,e,32,&n); return r?r:n?sanos(e,n,o,0)?0:-1:0; }
static int igual(flyvol *v,uint64_t i,int64_t o,int64_t l,char q){ char *b=malloc(l); int64_t r=fv_read(v,i,o,b,l); int k=r==l; for(int64_t j=0;j<l&&k;j++) k=b[j]==q; free(b); return k; }
int main(int c,char**a){ if(c<2) return 2; int f=open(a[1],O_RDONLY); struct stat s; if(f<0||fstat(f,&s)) return 2; T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); signal(SIGALRM,tarde);
	fv_disk k={NULL,T,512,rd,wr,NULL}; flyvol *v; int r=fv_open_disk(&k,1,&v); if(r){ printf("abrir %s\n",strerror(r)); return 1; } C("agrupar",!fv_agrupa(v)); uint64_t i; fv_attr z; char n[32]; static char x[300000]; memset(x,'a',sizeof x);
	/* que el sitio libre tenga basura: así se ve si algún hueco la enseña */
	{ int64_t o=0; paso="ensuciar"; alarm(30); fv_create(v,FV_ROOT,"b",0,&i); while(o<(150<<20)&&!pide(v,i,o,8<<20)) o+=8<<20; alarm(0); C("borrar la basura",!fv_remove(v,FV_ROOT,"b")&&!fv_sync(v)); }
	/* fichero que no es disperso, y pequeño que vive en su ficha */
	C("crear",!fv_create(v,FV_ROOT,"normal",0,&i)); C("escribir 20 MB por tramos",!pide(v,i,0,20<<20)); C("leer 20 MB",!lee(v,i,0,20<<20)&&igual(v,i,0,1<<20,'w'));
	C("crear chico",!fv_create(v,FV_ROOT,"chico",0,&i)&&fv_write(v,i,0,x,100)==100); C("leer chico por tramos",!lee(v,i,0,4096)&&igual(v,i,0,100,'a')); C("agrandar chico por tramos",!pide(v,i,100,5<<20)&&igual(v,i,0,100,'a')&&igual(v,i,100,1<<20,'w'));
	/* dispersos: con huecos dentro y al final, de tamaños que no llenan el último bloque */
	int64_t t[]={100,5000,70000,200000,1<<20}; for(int j=0;j<5;j++) for(int q=0;q<6;q++){ int64_t o[]={0,4096,8192,61440,65536,(t[j]+4095)&~4095LL}; char m[120]; snprintf(n,32,"d%d-%d",j,q); snprintf(m,120,"disperso de %lld, escribir en %lld",(long long)t[j],(long long)o[q]);
		C(m,!fv_create(v,FV_ROOT,n,0,&i)&&fv_write(v,i,3<<20,x,1000)==1000&&!fv_truncate(v,i,t[j])&&!pide(v,i,o[q],4096)&&igual(v,i,o[q],4096,'w')); if(o[q]) C(m,igual(v,i,0,o[q]<t[j]?o[q]:t[j],0)); C(m,!fv_getattr(v,i,&z)&&z.size==(uint64_t)(o[q]+4096>t[j]?o[q]+4096:t[j])); }
	C("disperso, todo seguido",!fv_create(v,FV_ROOT,"dt",0,&i)&&fv_write(v,i,3<<20,x,1000)==1000&&!pide(v,i,0,(3<<20)+1000)&&igual(v,i,0,3<<20,'w'));
	C("disperso, en medio de un hueco",!fv_create(v,FV_ROOT,"dm",0,&i)&&fv_write(v,i,3<<20,x,1000)==1000&&!pide(v,i,(1<<20)+8192,4096)&&igual(v,i,0,(1<<20)+8192,0)&&igual(v,i,(1<<20)+8192,4096,'w')&&igual(v,i,(1<<20)+12288,(2<<20)-12288,0)&&igual(v,i,3<<20,1000,'a'));
	C("disperso, lectura con huecos",!fv_create(v,FV_ROOT,"dl",0,&i)&&fv_write(v,i,3<<20,x,1000)==1000&&!lee(v,i,0,(3<<20)+1000)&&!lee(v,i,1<<20,4096)&&!lee(v,i,50<<20,4096));
	/* disco lleno: tiene que decir que no hay sitio, nunca «bien» sin tramos ni quedarse pensando */
	C("crear lleno",!fv_create(v,FV_ROOT,"lleno",0,&i)); int64_t o=0; paso="llenar el disco"; alarm(60); while(!(r=pide(v,i,o,8<<20))) o+=8<<20; alarm(0); C("lleno: error claro",r==ENOSPC); C("lleno: repite el error",pide(v,i,o+(8<<20),1<<20)==ENOSPC); C("lleno: sincroniza",!fv_sync(v)); C("lleno: el chico sigue",!fv_lookup(v,FV_ROOT,"chico",&i)&&igual(v,i,0,100,'a'));
	C("lleno: borrar",!fv_remove(v,FV_ROOT,"lleno")); r=fv_create(v,FV_ROOT,"tras-lleno",0,&i); if(!r) r=pide(v,i,0,8<<20); if(r) printf("  tras vaciar: %s\n",strerror(r)); C("lleno: vuelve a haber sitio",!r);
	/* el disco desaparece: todo tiene que contestar, y cerrar también */
	C("antes del tirón",!fv_create(v,FV_ROOT,"tiron",0,&i)&&!pide(v,i,0,1<<20)); roto=1; paso="disco arrancado"; alarm(5); fv_create(v,FV_ROOT,"x",0,&i); pide(v,i,1<<20,4<<20); lee(v,i,0,1<<20); fv_sync(v); fv_remove(v,FV_ROOT,"normal"); fv_reposo(v); alarm(0); C("arrancado: lo dice",fv_sync(v)!=0||fv_create(v,FV_ROOT,"y",0,&i)!=0); C("arrancado: cierra",(fv_close(v),1));
	printf("BIEN %d  MAL %d\n",bien,mal); return mal!=0; }
