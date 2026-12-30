/* Motor NTFS del núcleo FlyFUSE, sobre libntfs-3g (GPL 2 o posterior). Prototipo. */
#include "config.h"
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/stat.h>
#include "types.h"
#include "device.h"
#include "volume.h"
#include "cache.h"
#include "inode.h"
#include "attrib.h"
#include "dir.h"
#include "runlist.h"
#include "lcnalloc.h"
#include "unistr.h"
#include "ntfstime.h"
#include "logging.h"
#include "flyvol.h"
/* Fichero que se está escribiendo por tramos (los datos los pone otro: el núcleo de macOS). «tam» es su tamaño real;
 * «mapa», hasta dónde se han entregado tramos; «hecho», hasta dónde está escrito sin saltos (puede
 * pasar de «tam»: la última página va entera); «t», lo ya escrito que aún no enlaza con eso. */
#define NW 4096      /* cajones de la tabla de ficheros en uso */
typedef struct escr { struct escr *sig; uint64_t ino; int64_t tam, mapa, hecho; int toca, vuelo, n, cap; struct { int64_t a, b; } *t; } escr;
#define NCACHE 64
typedef struct { uint64_t ino; ntfs_inode *ni; ntfs_attr *na; uint64_t uso; int mapped, sucio; } abierto;
struct flyvol { ntfs_volume *vol; int fd, rw, dirty, error; /* error: algún cierre falló; se devuelve en el siguiente fv_sync */ pthread_mutex_t m; abierto c[NCACHE]; uint64_t reloj; escr *w[NW]; int marcado, fallo; time_t cambio; int hilo, para; pthread_t h; pthread_cond_t avisa; };
static struct ntfs_device_operations ops; static struct ntfs_device_operations *orig; static fv_counters cnt;
/* Capa de disco: todo lo que sale hacia el dispositivo va en bloques enteros de 4 KB, que es lo que exige /dev/rdiskN.
 * Los metadatos (trozos pequeños) se guardan en memoria con escritura inmediata: el orden de escritura no cambia. */
#define BL 4096
#define NB 4096                                      /* 16 MB */
static unsigned char cs[NB]; static unsigned char *cm; static s64 cq[NB]; static pthread_mutex_t CM=PTHREAD_MUTEX_INITIALIZER;
/* MODO AGRUPADO (fv_agrupa): los datos de control esperan en la memoria y salen juntos cada segundo, al sincronizar y al
 * expulsar. Reglas, que valen siempre: 1) los DATOS de los ficheros no esperan nunca; 2) antes de decirle a macOS dónde está un
 * trozo del disco, lo que hubiera pendiente ahí ya está escrito; 3) un sitio liberado no se vuelve a usar para datos hasta que
 * su liberación está en el disco (si no, un corte dejaría un fichero viejo con el contenido de otro); 4) los tramos salen en
 * el orden en que se tocaron por primera vez. */
static int agr, datos_, ns, volando, vn, nl, nlleno, vl, vlleno; static unsigned char cv[NB]; static unsigned long cn[NB], sq; static s64 *vq;   /* cs: sectores pendientes; cv: sectores que valen; vq: lo que se está escribiendo */
static struct { s64 a, b; } lib[512], nue[512]; static int nn_; static pthread_cond_t CC=PTHREAD_COND_INITIALIZER; static unsigned char *vbuf; static unsigned char *vm; static unsigned long *vs; static struct ntfs_device *vd;
static s64 pb=-1; static int pn, perr; static struct ntfs_device *pd;
static void jno_0(void);
static void cache_vacia(void){ if(!cm) cm=valloc((size_t)NB*BL); for(int i=0;i<NB;i++){ cq[i]=-1; cs[i]=0; cv[i]=0xff; } agr=datos_=ns=nl=nn_=nlleno=0; jno_0(); }
static s64 d_r(struct ntfs_device *d, void *b, s64 n, s64 o){ __sync_add_and_fetch(&cnt.reads,1); __sync_add_and_fetch(&cnt.rbytes,n); if((n|o)&(BL-1))__sync_add_and_fetch(&cnt.unaligned,1); return orig->pread(d,b,n,o); }
static s64 d_w(struct ntfs_device *d, const void *b, s64 n, s64 o){ __sync_add_and_fetch(&cnt.writes,1); __sync_add_and_fetch(&cnt.wbytes,n); if((n|o)&(BL-1))__sync_add_and_fetch(&cnt.unaligned,1); return orig->pwrite(d,b,n,o); }
/* Dos ahorros que no cambian el orden en que las cosas llegan al disco: lo que ya está igual no se escribe, y varias
 * escrituras SEGUIDAS del mismo sitio salen como una. «pn» bloques desde «pb» esperan en la caché; salen en cuanto toca
 * escribir en otro sitio, al sincronizar y al acabar cada operación (U). */
/* «chico»: bloques del volumen de menos de 4 KB. Entonces en los mismos 4 KB puede haber datos de un fichero que macOS está
 * escribiendo por su cuenta, y lo guardado aquí de ellos es viejo: al disco van SOLO los sectores cambiados, [pa,pz). */
static int chico; static s64 pa, pz;
/* Hueco del bloque b: donde está o, si no está, el que le toca (8 posibles; antes uno limpio que uno por escribir, y el menos usado) */
static unsigned long cu[NB], cr;
static int sitio(s64 b)
{ int g=(int)(((u64)b^((u64)b>>9)^((u64)b>>18))%(NB/8))*8, m=-1, mp=0; for(int i=g;i<g+8;i++){ if(cq[i]==b){ cu[i]=++cr; return i; } int p=cq[i]<0?0:pb>=0&&cq[i]>=pb&&cq[i]<pb+pn?3:cs[i]?2:1; if(m<0||p<mp||(p==mp&&cu[i]<cu[m])){ m=i; mp=p; } } cu[m]=++cr; return m; }
#define ESPERA(i) (pb>=0&&cq[i]>=pb&&cq[i]<pb+pn)      /* ese hueco lo ocupa algo del tramo pendiente */
static int sale_(void)
{ if(pb<0) return perr; s64 b=pb; int n=pn; pb=-1; unsigned char *t=n==1?cm+(size_t)sitio(b)*BL:valloc((size_t)n*BL); if(!t) return perr=ENOMEM; if(n>1) for(int k=0;k<n;k++) memcpy(t+(size_t)k*BL,cm+(size_t)sitio(b+k)*BL,BL);
  s64 x=chico?(pa&~(s64)511)-b*BL:0, y=chico?((pz+511)&~(s64)511)-b*BL:(s64)n*BL;
  if(d_w(pd,t+x,y-x,b*BL+x)!=y-x){ perr=errno?errno:EIO; for(int k=0;k<n;k++){ int i=sitio(b+k); if(cq[i]==b+k) cq[i]=-1; } } if(n>1) free(t); return perr; }
static void jno_0(void);
static int por_bloque(const void *a,const void *b){ s64 x=cq[*(const int*)a], y=cq[*(const int*)b]; return x<y?-1:x>y; }
typedef struct { unsigned long s; s64 o; unsigned char *p; s64 n; } tira;
/* DIARIO. Un grupo a medias podría dejar una carpeta ilegible. Por eso cada grupo se escribe antes, de una vez, en $LogFile: con
 * el disco montado para escribir, NTFS tiene esa zona vacía (todo 0xFF). Se usa solo la parte que Windows y ntfs-3g no miran para
 * saber si está vacía, y se vuelve a dejar a 0xFF antes de quitar la marca de «sucio». Tras un corte, FlyFUSE abre solo para leer
 * y enseña el último grupo entero, SIN escribirlo: arreglar el disco es cosa de chkdsk. */
#define JX 64
typedef struct { char m[8]; u64 suma, seq, n, total; } jcab; typedef struct { s64 o, n; } jent;
static struct { s64 l, f, n; } jx[JX]; static int jnx, jno, jnb; static s64 jcap, jusado, *jb; static unsigned char *jmk; static u64 jseq;
static struct ntfs_device *jd; static fv_disk fd_;
static u64 suma(const void *b, s64 n){ const u64 *p=b; u64 h=0x9E3779B97F4A7C15ULL^n; for(s64 i=0;i<n/8;i++){ h^=p[i]; h*=0xFF51AFD7ED558CCDULL; h^=h>>32; } return h; }
/* Dónde está la zona: se mira en el disco, sin ntfs-3g, porque tras un corte puede no abrir ni para leer. Sale siempre lo mismo
 * para el mismo disco. La ficha 2 ($LogFile) no cambia nunca mientras está montado. 0: bien */
static s64 f_pread0(struct ntfs_device *d,void *b,s64 n,s64 o);
static s64 jini;      /* dónde empieza $LogFile */
static int jabre(void)
{
	unsigned char b[4096] __attribute__((aligned(4096))); jcap=0; jnx=0; if(f_pread0(NULL,b,512,0)!=512||memcmp(b+3,"NTFS    ",8)) return EIO;
	s64 cl=(s64)(b[11]|b[12]<<8)*(b[13]>128?1<<(256-b[13]):b[13]), m=0; for(int i=7;i>=0;i--) m=m<<8|b[48+i]; int k=(signed char)b[64]; s64 t=k<0?(k<-12?0:1LL<<-k):k*cl; if(cl<512||m<=0||t<512||t>4096) return EIO;
	if(f_pread0(NULL,b,t,m*cl+2*t)!=t||memcmp(b,"FILE",4)) return EIO;
	int us=b[4]|b[5]<<8, un=b[6]|b[7]<<8; if(un!=t/512+1||us+2*un>510) return EIO; for(int i=1;i<un;i++){ unsigned char *f=b+i*512-2; if(memcmp(f,b+us,2)) return EIO; memcpy(f,b+us+2*i,2); }
	int p=b[20]|b[21]<<8; for(;;){ if(p+64>t) return EIO; u32 y=b[p]|b[p+1]<<8|b[p+2]<<16|(u32)b[p+3]<<24, l=b[p+4]|b[p+5]<<8|b[p+6]<<16|(u32)b[p+7]<<24; if(y==0xffffffff||y>0x80||l<24||p+l>t) return ENOTSUP; if(y==0x80&&!b[p+9]) { if(!b[p+8]) return ENOTSUP; break; } p+=l; }
	int fin=p+(b[p+4]|b[p+5]<<8), q=p+(b[p+32]|b[p+33]<<8); s64 z=0; for(int i=7;i>=0;i--) z=z<<8|b[p+48+i];
	struct { s64 l, f, n; } x[JX]; int nx=0; s64 lcn=0, l=0; while(q<fin&&b[q]){ int c=b[q]&15, d=b[q]>>4; if(!c||!d||c>8||d>8||q+1+c+d>fin||nx==JX) return ENOTSUP; s64 n=0, w=(signed char)b[q+c+d]; for(int i=c;i>0;i--) n=n<<8|b[q+i]; for(int i=d-1;i>0;i--) w=w*256+b[q+c+i]; lcn+=w; if(n<=0||lcn<=0||(lcn+n)*cl>fd_.size) return EIO; x[nx].l=l; x[nx].f=lcn*cl; x[nx++].n=n*cl; l+=n*cl; q+=1+c+d; }
	if(z<(1<<20)||z>l||!nx) return ENOTSUP; jini=x[0].f; s64 P=4096; while(P*2<=z) P*=2; s64 a=P/2, e=P; if(z-P>P/2){ a=P; e=z; } a+=4096; z=e-a; if(z>(4<<20)) z=4<<20; z&=~(s64)4095; if(z<(256<<10)) return ENOSPC;
	for(int i=0;i<nx;i++){ s64 u=x[i].l>a?x[i].l:a, v=x[i].l+x[i].n<a+z?x[i].l+x[i].n:a+z; if(u<v){ jx[jnx].l=u-a; jx[jnx].f=x[i].f+u-x[i].l; jx[jnx++].n=v-u; } }
	jcap=z; return 0;
}
static int jio(int esc, void *b, s64 n, s64 o)
{ for(int i=0;i<jnx&&n>0;i++) if(o>=jx[i].l&&o<jx[i].l+jx[i].n){ s64 l=jx[i].l+jx[i].n-o; if(l>n) l=n; s64 f=jx[i].f+o-jx[i].l; errno=0; if((esc?d_w(jd,b,l,f):d_r(jd,b,l,f))!=l) return errno?errno:EIO; b=(char*)b+l; o+=l; n-=l; } return n?EIO:0; }
static int jllena(s64 n){ int e=0; char *u=valloc(1<<18); if(!u) return ENOMEM; memset(u,0xff,1<<18); for(s64 o=0;o<n&&!e;o+=1<<18) e=jio(1,u,n-o<(1<<18)?n-o:1<<18,o); free(u); return e; }
/* Lo que se entrega a la capa de abajo llega al disco en cualquier orden: flyio lo ordena por sitio, y el propio disco también. Todo lo que el diario
 * promete («esto antes que aquello») necesita pedirlo aquí. Sin esto, un tirón dejaba cambios a medias y ningún diario con que rehacerlos (0.4). */
static int barrera(void){ errno=0; return orig->sync(jd)?errno?errno:EIO:0; }
static int jinvalida(void){ if(!jnb) return 0; jnb=0; int e=barrera(); if(!e) e=jllena(4096); return e?e:barrera(); }
static int jborra(void){ int e=0; if(jusado) e=jllena(jusado); if(!e) jusado=0; jnb=0; return e; }
/* Escribe el grupo en el diario. Si no cabe, no lo hay: vale lo de antes, el orden de los tramos. */
static int janota(tira *t, int n)
{
	s64 h=(sizeof(jcab)+n*sizeof(jent)+4095)&~4095LL, d=h; for(int i=0;i<n;i++) d+=t[i].n; s64 todo=(d+4095)&~4095LL; if(jno||todo>jcap) return jinvalida();
	unsigned char *b=valloc(todo); if(!b) return ENOMEM; memset(b,0,h); memset(b+d,0,todo-d); jcab *c=(jcab*)b; jent *e=(jent*)(c+1); memcpy(c->m,"FLYDIAR1",8); c->seq=++jseq; c->n=n; c->total=todo; d=h;
	for(int i=0;i<n;i++){ e[i].o=t[i].o; e[i].n=t[i].n; memcpy(b+d,t[i].p,t[i].n); d+=t[i].n; } c->suma=suma(b+16,todo-16);
	if(todo>jusado) jusado=todo; int r=jio(1,b,todo,0); free(b); if(!r) r=barrera(); if(r) return r;
	s64 *nb=malloc(vn*sizeof *nb); unsigned char *nm=malloc(vn); if(!nb||!nm){ free(nb); free(nm); return ENOMEM; } memcpy(nb,vq,vn*sizeof *nb); memcpy(nm,vm,vn);
	pthread_mutex_lock(&CM); free(jb); free(jmk); jb=nb; jmk=nm; jnb=vn; pthread_mutex_unlock(&CM); return 0;      /* jlibra_ lo mira a la vez */
}
static void jno_0(void){ jno=jnb=0; jusado=0; }
/* Diario encontrado al abrir solo para leer: se enseña encima de lo que hay en el disco */
static unsigned char *jr;
static void jencima(void *b, s64 n, s64 o){ if(!jr) return; jcab *c=(jcab*)jr; jent *e=(jent*)(c+1); s64 d=(sizeof(jcab)+c->n*sizeof(jent)+4095)&~4095LL; for(u64 i=0;i<c->n;d+=e[i++].n){ s64 x=e[i].o>o?e[i].o:o, y=e[i].o+e[i].n<o+n?e[i].o+e[i].n:o+n; if(x<y) memcpy((char*)b+(x-o),jr+d+(x-e[i].o),y-x); } }
static int jbusca(void)      /* 1: hay uno bueno */
{
	if(jabre()) return 0; unsigned char *b=valloc(4096); int r=b&&f_pread0(NULL,b,4096,jini)==4096; for(int i=0;i<4096&&r;i++) r=b[i]==0xff;      /* si otro sistema lo ha usado después, no vale */
	jcab *c=(jcab*)b; s64 t=0; jd=NULL;
	if(r) r=!jio(0,b,4096,0)&&!memcmp(c->m,"FLYDIAR1",8)&&c->total<=(u64)jcap&&c->total>=8192&&!(c->total&4095)&&c->n>0&&c->n<=(c->total/512); if(r) t=c->total; free(b); if(!r) return 0;
	jr=valloc(t); c=(jcab*)jr; r=jr&&!jio(0,jr,t,0)&&c->suma==suma(jr+16,t-16); if(r){ jent *e=(jent*)(c+1); s64 d=(sizeof(jcab)+c->n*sizeof(jent)+4095)&~4095LL; if(d>t) r=0; else for(u64 i=0;i<c->n&&r;i++){ if(e[i].n<=0||e[i].o<0||(d+=e[i].n)>t) r=0; } }
	if(!r){ free(jr); jr=NULL; } return r;
}
static int por_turno(const void *a,const void *b){ unsigned long x=((const tira*)a)->s, y=((const tira*)b)->s; return x<y?-1:x>y; }
static void espera_(s64 a, s64 b){ for(;;){ int hay=0; if(volando) for(int k=0;k<vn&&!hay;k++) hay=vq[k]>=a&&vq[k]<=b; if(!hay) return; pthread_cond_wait(&CC,&CM); } }
/* Aparta una copia de lo pendiente; pon() la escribe sin ningún cerrojo. 0: no había nada. */
static int toma_(void)
{
	while(volando) pthread_cond_wait(&CC,&CM); if(!ns){ nn_=0; return 0; } int *x=malloc(ns*sizeof *x), n=0; vq=malloc(ns*sizeof *vq); vm=malloc(ns); vs=malloc(ns*sizeof *vs); vbuf=valloc((size_t)ns*BL);
	if(!x||!vq||!vm||!vs||!vbuf){ perr=ENOMEM; free(x); free(vq); free(vm); free(vs); free(vbuf); return 0; }
	for(int i=0;i<NB;i++) if(cs[i]) x[n++]=i; qsort(x,n,sizeof *x,por_bloque);
	for(int k=0;k<n;k++){ int i=x[k]; vq[k]=cq[i]; vm[k]=cs[i]; vs[k]=cn[i]; memcpy(vbuf+(size_t)k*BL,cm+(size_t)i*BL,BL); cs[i]=0; }
	free(x); vn=n; ns=0; vl=nl; vlleno=nlleno; nn_=0; volando=1; return 1;
}
static void pon(void)
{
	int n=0, e=0; tira *t=malloc((size_t)vn*4*sizeof *t+sizeof *t); if(!t) e=ENOMEM;
	for(int k=0;k<vn&&t;k++) for(int a=0,b;a<8;a=b){ b=a+1; if(!(vm[k]>>a&1)) continue; while(b<8&&(vm[k]>>b&1)) b++; s64 o=vq[k]*BL+a*512; unsigned char *p=vbuf+(size_t)k*BL+a*512;
		if(n && t[n-1].o+t[n-1].n==o && t[n-1].p+t[n-1].n==p && t[n-1].n<(1<<20)){ t[n-1].n+=(b-a)*512; if(vs[k]<t[n-1].s) t[n-1].s=vs[k]; } else t[n++]=(tira){vs[k],o,p,(b-a)*512}; }
	if(t) qsort(t,n,sizeof *t,por_turno); jd=vd;
	/* Antes de pisar el diario, que esté en su sitio el grupo anterior y los datos de los que habla este. Si no cabe o no toca diario, uno a uno y en orden */
	if(t&&!(e=barrera())) e=janota(t,n); for(int k=0;k<n&&!e;k++){ errno=0; if(d_w(vd,t[k].p,t[k].n,t[k].o)!=t[k].n) e=errno?errno:EIO; else if(!jnb) e=barrera(); }
	pthread_mutex_lock(&CM); if(e) __atomic_store_n(&perr,e,__ATOMIC_RELAXED); free(t); free(vq); free(vm); free(vs); free(vbuf); vq=NULL; vn=0; volando=0; memmove(lib,lib+vl,(nl-vl)*sizeof *lib); nl-=vl; if(nlleno==vlleno) nlleno=0; pthread_cond_broadcast(&CC); pthread_mutex_unlock(&CM);
}
static int vuelca_(void){ if(toma_()){ pthread_mutex_unlock(&CM); pon(); pthread_mutex_lock(&CM); } return perr; }
static int sectores(s64 q, s64 o, s64 n){ s64 a=o-q*BL, b=o+n-q*BL; if(a<0) a=0; if(b>BL) b=BL; if(!chico) return 0xff; a/=512; b=(b+511)/512; return ((1<<b)-1)&~((1<<a)-1); }
/* Que en [o,o+n) no quede nada por escribir */
static void limpia_(s64 o, s64 n)
{ if(!agr||n<=0) return; s64 a=o/BL, b=(o+n-1)/BL; if(ns) for(int i=0;i<NB;i++) if(cs[i]&&cq[i]>=a&&cq[i]<=b&&(cs[i]&sectores(cq[i],o,n))){ vuelca_(); break; } espera_(a,b); }
/* Antes de escribir datos encima de algo que está en el diario, el diario deja de valer. Con un grupo de camino solo se espera si toca algo suyo o del
 * diario anterior: esperar siempre paraba la copia entera mientras un USB lento guardaba el grupo */
static int pisa(const s64 *q, const unsigned char *m, int k, s64 o, s64 n){ s64 a=o/BL, b=(o+n-1)/BL; for(int i=0;i<k;i++) if(q[i]>=a&&q[i]<=b&&(m[i]&sectores(q[i],o,n))) return 1; return 0; }
static void jlibra_(s64 o, s64 n){ if(!agr||n<=0) return; while(volando&&(pisa(vq,vm,vn,o,n)||pisa(jb,jmk,jnb,o,n))) pthread_cond_wait(&CC,&CM); if(!volando&&pisa(jb,jmk,jnb,o,n)){ int e=jinvalida(); if(e) perr=e; } }
static int reusa_(s64 o, s64 n){ if(!agr) return 0; if(nlleno) return 1; for(int k=0;k<nl;k++) if(lib[k].a<o+n&&o<lib[k].b) return 1; return 0; }
static int cb_;      /* bits del tamaño de bloque */
extern void (*ntfs_al_liberar)(s64, s64), (*ntfs_al_reservar)(s64, s64);
/* «nue»: repartido desde el último grupo. En el disco no consta que sea de nadie: si se suelta, puede usarse otra vez enseguida */
static void nuevo(s64 l, s64 n)
{ if(!agr) return; pthread_mutex_lock(&CM); s64 a=l<<cb_, b=(l+n)<<cb_; int k=0; while(k<nn_&&nue[k].b!=a&&nue[k].a!=b) k++; if(k<nn_){ if(nue[k].b==a) nue[k].b=b; else nue[k].a=a; } else if(nn_<512){ nue[nn_].a=a; nue[nn_++].b=b; } pthread_mutex_unlock(&CM); }
static void libre(s64 l, s64 n){ if(!agr) return; pthread_mutex_lock(&CM); s64 a=l<<cb_, b=(l+n)<<cb_; for(int k=0;k<nn_;k++) if(nue[k].a<=a&&b<=nue[k].b){ pthread_mutex_unlock(&CM); return; } if(nl>vl*volando && lib[nl-1].b==a) lib[nl-1].b=b; else if(nl<512){ lib[nl].a=a; lib[nl++].b=b; } else nlleno++; pthread_mutex_unlock(&CM); }
static int vuelca(void){ pthread_mutex_lock(&CM); int r=sale_(); if(agr) r=vuelca_(); pthread_mutex_unlock(&CM); return r; }
static int sale(void){ pthread_mutex_lock(&CM); int r=sale_(); if(agr&&(ns>NB/2||ns>jcap/BL/2)) r=vuelca_(); pthread_mutex_unlock(&CM); return r; }
static int w_sync(struct ntfs_device *d){ int e=vuelca(); if(e){ errno=e; return -1; } return orig->sync(d); }
static int w_close(struct ntfs_device *d){ int e=vuelca(), r=orig->close(d); if(e){ errno=e; return -1; } return r; }
static void olvida_(s64 o,s64 n){ sale_(); limpia_(o,n); jlibra_(o,n); if(n<=0) return; s64 a=o/BL, z=(o+n-1)/BL;
  if(z-a>NB/8){ for(int i=0;i<NB;i++) if(cq[i]>=a&&cq[i]<=z){ if(cs[i]) cv[i]&=~sectores(cq[i],o,n); else cq[i]=-1; } return; }
  for(s64 b=a;b<=z;b++){ int i=sitio(b); if(cq[i]==b){ if(cs[i]) cv[i]&=~sectores(b,o,n); else cq[i]=-1; } } }
static void cache_olvida(s64 o,s64 n){ pthread_mutex_lock(&CM); olvida_(o,n); pthread_mutex_unlock(&CM); }
static unsigned char *bloque(struct ntfs_device *d, s64 b)
{
	int i=sitio(b); unsigned char *p=cm+(size_t)i*BL;
	if(cq[i]!=b){ if(ESPERA(i)) sale_(); if(cs[i]) vuelca_(); espera_(b,b); cq[i]=-1; if(d_r(d,p,BL,b*BL)!=BL) return NULL; cq[i]=b; cv[i]=0xff; }
	else if(cv[i]!=0xff){ unsigned char t[BL] __attribute__((aligned(BL))); espera_(b,b); if(d_r(d,t,BL,b*BL)!=BL) return NULL; for(int k=0;k<8;k++) if(!(cv[i]>>k&1)) memcpy(p+k*512,t+k*512,512); cv[i]=0xff; }
	return p;
}
/* fv_write escribe en «dna». Lo que cae en sus bloques son datos aunque sea pequeño (la cola de un fichero), y va directo. Antes pasaba por el diario: se
 * escribía dos veces y con un salto más por fichero. El control no está nunca en los bloques de un fichero. */
static ntfs_attr *dna;
static int es_dato(s64 o){ if(datos_) return 1; if(!dna||!NAttrNonResident(dna)||!dna->rl) return 0; s64 l=o>>cb_; for(runlist_element *r=dna->rl;r->length;r++) if(r->lcn>=0&&l>=r->lcn&&l<r->lcn+r->length) return 1; return 0; }
static int en_memoria(s64 n, s64 o){ int r=agr&&n==65536; pthread_mutex_lock(&CM); for(s64 b=o/BL;r&&b<(o+n)/BL;b++){ int i=sitio(b); r=cq[i]==b&&cv[i]==0xff; } pthread_mutex_unlock(&CM); return r; }
static s64 w_pread(struct ntfs_device *d, void *b, s64 n, s64 o)
{
	if(n<=0) return 0; if(!((n|o)&(BL-1)) && n>=65536 && !en_memoria(n,o)){ pthread_mutex_lock(&CM); sale_(); limpia_(o,n); pthread_mutex_unlock(&CM); return d_r(d,b,n,o); }
	s64 h=0; pthread_mutex_lock(&CM);
	while(h<n){ s64 q=(o+h)/BL, x=(o+h)%BL, l=BL-x; if(l>n-h) l=n-h; unsigned char *p=bloque(d,q);
		if(!p){ s64 r=d_r(d,(char*)b+h,n-h,o+h); pthread_mutex_unlock(&CM); return r<0?r:h+r; }  /* cola del disco: no llega a 4 KB */
		memcpy((char*)b+h,p+x,l); h+=l; }
	pthread_mutex_unlock(&CM); return n;
}
static s64 w_pwrite(struct ntfs_device *d, const void *b, s64 n, s64 o)
{
	if(n<=0) return 0; { int e=__atomic_load_n(&perr,__ATOMIC_RELAXED); if(e){ errno=e; return -1; } }
	/* Lo grande son datos y va directo, salvo las fichas de carpeta de los volúmenes con bloques de 64 KB: son control y pasan por el diario */
	if(!((n|o)&(BL-1)) && n>=65536 && !(agr&&!datos_&&n==65536&&!memcmp(b,"INDX",4))){ pthread_mutex_lock(&CM); olvida_(o,n); if(reusa_(o,n)) vuelca_(); pthread_mutex_unlock(&CM); return d_w(d,b,n,o); }
	s64 i=o/BL, f=(o+n+BL-1)/BL, r=n; int igual=1; pthread_mutex_lock(&CM); int junta=agr&&!es_dato(o); if(agr&&!junta){ limpia_(o,n); if(!datos_){ jlibra_(o,n); if(reusa_(o,n)) vuelca_(); } }
	if(pb>=0 && (pb!=i||pn!=f-i||(chico&&(o>pz||o+n<pa))) && sale_()){ pthread_mutex_unlock(&CM); errno=perr; return -1; }      /* otro sitio: primero, lo anterior */
	for(s64 q=i;q<f;q++){ s64 x=q==i?o-i*BL:0, y=q==f-1?o+n-q*BL:BL; const char *de=(const char*)b+(q*BL+x-o); unsigned char *p;
		int h=sitio(q); if(x||y<BL||cq[h]==q){ p=bloque(d,q); if(!p){ sale_(); for(s64 k=i;k<f;k++){ int g=sitio(k); if(cq[g]==k){ if(cs[g]) vuelca_(); cq[g]=-1; } } r=d_w(d,b,n,o); pthread_mutex_unlock(&CM); return r; }   /* cola del disco: no llega a 4 KB */
			if((igual||junta) && !memcmp(p+x,de,y-x)) continue; igual=0; memcpy(p+x,de,y-x); }
		else { igual=0; if(ESPERA(h)) sale_(); if(cs[h]) vuelca_(); espera_(q,q); p=cm+(size_t)h*BL; memcpy(p,de,BL); cq[h]=q; cv[h]=0xff; }
		if(junta){ int k=sitio(q); if(!cs[k]){ ns++; cn[k]=++sq; } cs[k]|=sectores(q,o,n); if(vd!=d) vd=d; } }
	if(!igual && !junta){ if(pb<0||o<pa) pa=o; if(pb<0||o+n>pz) pz=o+n; pb=i; pn=f-i; pd=d; if(agr && sale_()){ errno=perr; r=-1; } }
	pthread_mutex_unlock(&CM); return r;
}
#define L(v) pthread_mutex_lock(&(v)->m)
/* Las carpetas NO se quedan abiertas entre operaciones: al cerrar un fichero, ntfs-3g reabre su carpeta para
 * actualizar el índice, y tenerla abierta dos veces puede dañarlo. */
static int fichas(flyvol *v);
/* Si el grupo sale por estar lleno, que lleve también lo de las fichas abiertas: si no, un corte justo ahí deja bloques ocupados que no son de nadie */
static int llena(void){ pthread_mutex_lock(&CM); int r=agr&&(ns>NB/2||ns>jcap/BL/2); pthread_mutex_unlock(&CM); return r; }
#define U(v) do { soltar_carpetas(v); if(llena()) fichas(v); if(sale()) (v)->fallo=1, (v)->error=EIO; pthread_mutex_unlock(&(v)->m); } while (0)
static void soltar_carpetas(flyvol *v);
static int er(void){ return errno ? errno : EIO; }

/* Dispositivo por funciones (FSKit). Solo hay un volumen por proceso, que es como FSKit lanza cada módulo. */
static s64 fpos;
static int f_open(struct ntfs_device *d,int fl){ NDevSetOpen(d); if((fl&O_ACCMODE)==O_RDONLY) NDevSetReadOnly(d); fpos=0; return 0; }
static int f_close(struct ntfs_device *d){ NDevClearOpen(d); return fd_.sync?fd_.sync(fd_.ctx):0; }
static s64 f_seek(struct ntfs_device *d,s64 o,int w){ (void)d; fpos=w==SEEK_SET?o:w==SEEK_CUR?fpos+o:fd_.size+o; return fpos; }
/* Un corte justo entre la tabla $MFT y su copia $MFTMirr las deja distintas, y ntfs-3g no abre el disco ni para leer.
 * En solo lectura se le enseña, en lugar de la copia, la tabla principal. En el disco no se cambia nada. */
static s64 esp_mft, esp_cop, esp_n;
static s64 f_pread0(struct ntfs_device *d,void *b,s64 n,s64 o);
static s64 f_pread(struct ntfs_device *d,void *b,s64 n,s64 o)
{ s64 r=f_pread0(d,b,n,o); if(r>0) jencima(b,r,o); s64 x=o>esp_cop?o:esp_cop, y=o+r<esp_cop+esp_n?o+r:esp_cop+esp_n; if(esp_n && r>0 && x<y ){ if(f_pread0(d,(char*)b+(x-o),y-x,esp_mft+(x-esp_cop))!=y-x) return -1; jencima((char*)b+(x-o),y-x,esp_mft+(x-esp_cop)); } return r; }
/* Las cuatro primeras fichas están dos veces. Si no abre: vuelta 0, la copia se lee del original; vuelta 1, el original se lee de la copia. */
static int espejo(int vuelta)
{ unsigned char b[512]; esp_n=0; if(f_pread0(NULL,b,512,0)!=512||memcmp(b+3,"NTFS    ",8)) return 0; s64 cl=(s64)(b[11]|b[12]<<8)*(b[13]>128?1<<(256-b[13]):b[13]), m=0, c=0; for(int i=7;i>=0;i--){ m=m<<8|b[48+i]; c=c<<8|b[56+i]; }
  int k=(signed char)b[64]; s64 t=k<0?1LL<<-k:k*cl; if(cl<512||m<=0||c<=0||t<512||t>65536) return 0; esp_mft=(vuelta?c:m)*cl; esp_cop=(vuelta?m:c)*cl; esp_n=4*t; return 1; }
static s64 f_pread0(struct ntfs_device *d,void *b,s64 n,s64 o)
{ (void)d; if(o>=fd_.size) return 0; if(o+n>fd_.size) n=fd_.size-o; if(!((n|o)&(fd_.sector-1))) return fd_.pread(fd_.ctx,b,n,o);
  s64 i=o&~(s64)(fd_.sector-1), t=((o+n+fd_.sector-1)&~(s64)(fd_.sector-1))-i; char *p=valloc(t); if(!p) return -1; s64 r=fd_.pread(fd_.ctx,p,t,i); if(r==t){ memcpy(b,p+(o-i),n); r=n; } else r=-1; free(p); return r; }
static s64 f_pwrite(struct ntfs_device *d,const void *b,s64 n,s64 o){ if((n|o)&(fd_.sector-1)){ errno=EINVAL; return -1; } NDevSetDirty(d); return fd_.pwrite(fd_.ctx,b,n,o); }
static s64 f_read(struct ntfs_device *d,void *b,s64 n){ s64 r=f_pread(d,b,n,fpos); if(r>0) fpos+=r; return r; }
static s64 f_write(struct ntfs_device *d,const void *b,s64 n){ s64 r=f_pwrite(d,b,n,fpos); if(r>0) fpos+=r; return r; }
static int f_sync(struct ntfs_device *d){ (void)d; return fd_.sync?fd_.sync(fd_.ctx):0; }
static int f_stat(struct ntfs_device *d,struct stat *s){ (void)d; memset(s,0,sizeof *s); s->st_mode=S_IFBLK|0600; s->st_size=fd_.size; s->st_blksize=BL; return 0; }
static int f_ioctl(struct ntfs_device *d,unsigned long r,void *a){ (void)d;(void)r;(void)a; errno=ENOTTY; return -1; }
static struct ntfs_device_operations fops={ .open=f_open,.close=f_close,.seek=f_seek,.read=f_read,.write=f_write,.pread=f_pread,.pwrite=f_pwrite,.sync=f_sync,.stat=f_stat,.ioctl=f_ioctl };
static int abrir(ntfs_volume *vol, const char *path, int rw, flyvol **out);
int fv_open_disk(const fv_disk *k, int rw, flyvol **out)
{
	fd_=*k; orig=&fops; ntfs_log_set_handler(ntfs_log_handler_null); ntfs_set_char_encoding("utf8"); errno=0;
#ifdef ENABLE_NFCONV
	ntfs_macosx_normalize_filenames(1);
#endif
	esp_n=0; free(jr); jr=NULL; int otra=0; struct ntfs_device *d;
abre:	d=ntfs_device_alloc("flyfuse",0,&fops,NULL); if(!d) return er(); errno=0;
	ntfs_volume *vol=ntfs_device_mount(d, rw?NTFS_MNT_NONE:NTFS_MNT_RDONLY); if(!vol){ int e=er(); ntfs_device_free(d); if(!rw && !jr && jbusca()) goto abre; if(e==EIO && !rw && otra<2 && espejo(otra++)) goto abre; esp_n=0; return e; }
	if(!rw && !jr && (vol->flags&VOLUME_IS_DIRTY) && jbusca()){ ntfs_umount(vol,TRUE); goto abre; }      /* hubo un corte: otra vez, con el diario encima */
	ntfs_create_lru_caches(vol);   /* lo hace ntfs_mount(), pero no ntfs_device_mount(); sin esto falla toda búsqueda por nombre */
	return abrir(vol,NULL,rw,out);
}
/* REPARAR tras un corte: el último grupo de nuestro diario se escribe en su sitio. Solo si el volumen sigue marcado «sucio» y, con el
 * diario encima, se abre. Primero todo el grupo y a disco; después se invalida el diario: si se corta aquí, se repite igual.
 * No quita la marca de «sucio»: eso, después de comprobar el volumen. *hecho: 1 si había diario y se ha aplicado. */
int fv_recupera(const fv_disk *k, int *hecho)
{
	*hecho=0; flyvol *v; int r=fv_open_disk(k,0,&v); if(r) return r; int sucio=v->dirty; r=fv_close(v); if(r) return r; if(!sucio||!jr) return 0;
	jcab *c=(jcab*)jr; jent *e=(jent*)(c+1); s64 d=(sizeof(jcab)+c->n*sizeof(jent)+4095)&~4095LL, t=c->total;
	for(u64 i=0;i<c->n;i++) if(((e[i].o|e[i].n)&511)||e[i].o+e[i].n>k->size) return EIO;
	unsigned char *b=valloc(1<<20); if(!b) return ENOMEM;      /* alineado, y en sectores enteros del disco */
	for(u64 i=0;i<c->n&&!r;d+=e[i++].n) for(s64 h=0;h<e[i].n&&!r;){ s64 sec=k->sector, a=(e[i].o+h)&~(sec-1), x=e[i].o+h-a, l=e[i].n-h; if(l>(1<<20)-2*sec) l=(1<<20)-2*sec; s64 z=(x+l+sec-1)&~(sec-1); errno=0;
		if((x||z!=l) && k->pread(k->ctx,b,z,a)!=z) r=errno?errno:EIO; else { memcpy(b+x,jr+d+h,l); if(k->pwrite(k->ctx,b,z,a)!=z) r=errno?errno:EIO; } h+=l; }
	if(!r && k->sync && k->sync(k->ctx)) r=errno?errno:EIO;
	if(!r){ struct ntfs_device dv={0}; struct ntfs_device_operations *w=orig; orig=&fops; jd=&dv; memset(b,0xff,4096); r=jio(1,b,4096,0); orig=w; jd=NULL; if(!r && k->sync && k->sync(k->ctx)) r=errno?errno:EIO; }
	free(b); (void)t; if(!r){ *hecho=1; free(jr); jr=NULL; } return r;
}
/* Tras fv_open_disk y fv_close: ¿había un diario nuestro sin aplicar? */
int fv_propio(void){ return jr!=NULL; }
/* ¿Dejó Windows algo suyo a medias? 0: no; EBUSY: hibernado; otro: su diario está sin aplicar. Lo mira ntfs-3g al abrir para escribir,
 * pero aquí ninguna escritura llega al disco. */
static s64 f_nada(struct ntfs_device *d,const void *b,s64 n,s64 o){ (void)d; (void)b; (void)o; return n; }
static s64 f_nadaw(struct ntfs_device *d,const void *b,s64 n){ (void)d; (void)b; fpos+=n; return n; }
int fv_ajeno(const fv_disk *k)
{
	fd_=*k; free(jr); jr=NULL; esp_n=0; static struct ntfs_device_operations no; no=fops; no.pwrite=f_nada; no.write=f_nadaw; ntfs_log_set_handler(ntfs_log_handler_null);
	int otra=0; struct ntfs_device *d;      /* un corte entre $MFT y su copia no es cosa de Windows: ntfsfix lo arregla */
abre:	d=ntfs_device_alloc("flyfuse",0,&no,NULL); if(!d) return ENOMEM; errno=0; ntfs_volume *vol=ntfs_device_mount(d,NTFS_MNT_NONE); if(!vol){ int e=er(); ntfs_device_free(d); if(e==EIO&&otra<2&&espejo(otra++)) goto abre; esp_n=0; return e==EPERM?EBUSY:e?e:EIO; } ntfs_umount(vol,TRUE); esp_n=0; return 0;
}
int fv_open(const char *path, int rw, flyvol **out)
{
	ntfs_log_set_handler(ntfs_log_handler_null);
	ntfs_set_char_encoding("utf8"); 
#ifdef ENABLE_NFCONV
	ntfs_macosx_normalize_filenames(1);
#endif
	/* Sin RECOVER ni IGNORE_HIBERFILE: si está hibernado o con el diario sin aplicar, NO se abre para escribir. */
	errno = 0;
	ntfs_volume *vol = ntfs_mount(path, rw ? NTFS_MNT_NONE : NTFS_MNT_RDONLY);
	return vol ? abrir(vol, path, rw, out) : er();
}
static int abrir(ntfs_volume *vol, const char *path, int rw, flyvol **out)
{
	flyvol *v = calloc(1, sizeof *v);
	v->vol = vol; v->rw = rw; v->dirty = !!(vol->flags & VOLUME_IS_DIRTY);
	if (rw && v->dirty) { ntfs_umount(vol, FALSE); free(v); return EROFS; }
	v->fd = path ? open(path, rw ? O_RDWR : O_RDONLY) : -1; if (v->fd >= 0) fcntl(v->fd, F_NOCACHE, 1);
	pthread_mutex_init(&v->m, NULL);
	cache_vacia(); pb=-1; perr=0; chico=vol->cluster_size<BL; cb_=vol->cluster_size_bits; ntfs_al_liberar=libre; ntfs_al_reservar=nuevo; orig = vol->dev->d_ops; ops = *orig; ops.pread = w_pread; ops.pwrite = w_pwrite; ops.sync = w_sync; ops.close = w_close; vol->dev->d_ops = &ops;
	ntfs_volume_get_free_space(vol);
	*out = v; return 0;
}
/* ntfs-3g no deja rastro si el disco se saca a medias. Se marca «sucio» justo ANTES del primer cambio; fv_close quita la
 * marca solo si todo ha ido bien. Windows también la entiende y revisa el disco. Así, conectar y mirar no lo marca. */
static int ensucia(flyvol *v)
{
	if (!v->rw) return EROFS; { struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); v->cambio=t.tv_sec; } if (v->marcado) return 0; errno = 0; if(vuelca()) return perr; jno=1;
	int mal=ntfs_volume_write_flags(v->vol, v->vol->flags | VOLUME_IS_DIRTY) || v->vol->dev->d_ops->sync(v->vol->dev); jno=0; if(mal) return er();
	v->marcado = 1; return 0;
}
static int soltar(abierto *a){ int r=0; if(!a->ni) return 0; if(a->sucio) ntfs_inode_update_times(a->ni, NTFS_UPDATE_MCTIME); if(a->na) ntfs_attr_close(a->na); if(ntfs_inode_close(a->ni)) r=er(); memset(a,0,sizeof *a); return r; }
static void soltar_carpetas(flyvol *v){ for(int i=0;i<NCACHE;i++) if(v->c[i].ni && !v->c[i].na && soltar(&v->c[i])) v->error=EIO; }
static void soltar_ino(flyvol *v, uint64_t ino){ for(int i=0;i<NCACHE;i++) if(v->c[i].ni && v->c[i].ino==ino) soltar(&v->c[i]); }
static abierto *coger(flyvol *v, uint64_t ino)
{
	abierto *viejo=&v->c[0];
	for(int i=0;i<NCACHE;i++){ if(v->c[i].ni && v->c[i].ino==ino){ v->c[i].uso=++v->reloj; return &v->c[i]; } if(v->c[i].uso<viejo->uso) viejo=&v->c[i]; }
	if(soltar(viejo)) v->error=EIO; errno=0;
	ntfs_inode *ni=ntfs_inode_open(v->vol, ino); if(!ni) return NULL;
	viejo->ni=ni; viejo->ino=ino; viejo->uso=++v->reloj;
	if(!(ni->mrec->flags & MFT_RECORD_IS_DIRECTORY)) { viejo->na=ntfs_attr_open(ni, AT_DATA, AT_UNNAMED, 0); if(!viejo->na){ int e=er(); soltar(viejo); errno=e; return NULL; } }
	return viejo;
}
static int asienta(flyvol *v, uint64_t ino);
/* Lo que aún está en las fichas abiertas pasa a la caché de control */
static int cambiada(ntfs_inode *n){ if(NInoDirty(n)||NInoFileNameDirty(n)||NInoAttrListDirty(n)) return 1; for(int i=0;i<n->nr_extents;i++) if(NInoDirty(n->extent_nis[i])) return 1; return 0; }      /* ntfs-3g las reescribe todas aunque no hayan cambiado */
static int fichas(flyvol *v){ int r=0; for(int i=0;i<NCACHE;i++) if(v->c[i].ni && (v->c[i].sucio||cambiada(v->c[i].ni))){ if(v->c[i].sucio){ ntfs_inode_update_times(v->c[i].ni,NTFS_UPDATE_MCTIME); v->c[i].sucio=0; } errno=0; if(ntfs_inode_sync(v->c[i].ni)) r=er(); } return r; }
static int sinc(flyvol *v, int final);
/* Con el cerrojo cogido: aparta lo pendiente, lo escribe SIN el cerrojo y lo vuelve a coger. */
static int suelta(flyvol *v){ int r=fichas(v); if(r) v->fallo=1; pthread_mutex_lock(&CM); int hay=toma_(); pthread_mutex_unlock(&CM); if(hay){ pthread_mutex_unlock(&v->m); pon(); L(v); } if(perr){ v->fallo=1; r=perr; } return r; }
static int reposo(flyvol *v){ struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec-v->cambio>5; }
#ifndef PAUSA
#define PAUSA 2
#endif
static void *reloj_(void *x)
{ flyvol *v=x; struct timespec s={1,0}; struct timespec a,b; L(v);      /* un lápiz USB puede tardar un segundo en saltar de los datos al control: entonces se espera más, hasta PAUSA */ while(!v->para){ pthread_cond_timedwait_relative_np(&v->avisa,&v->m,&s); if(v->para) break; if(!v->marcado) continue; clock_gettime(CLOCK_MONOTONIC,&a); int e=reposo(v)?sinc(v,0):suelta(v); if(e) v->error=e; clock_gettime(CLOCK_MONOTONIC,&b); { long ms=(b.tv_sec-a.tv_sec)*1000+(b.tv_nsec-a.tv_nsec)/1000000; s.tv_sec=ms<=200?1:ms<=PAUSA*500?PAUSA:ms>=3000?6:ms/500; } }      /* el doble de lo que ha tardado, hasta 6 s */ pthread_mutex_unlock(&v->m); return NULL; }
const int fv_necesita_agrupar=1;
int fv_agrupa(flyvol *v){ if(!v->rw||v->hilo) return 0; L(v); int r=vuelca(); if(!r) r=v->fd>=0?ENOTSUP:jabre(); if(!r){ jd=v->vol->dev; char *b=valloc(4096); jcab *c=(jcab*)b; if(!b||(r=jio(0,b,4096,0))) r=r?r:ENOMEM; else if(!memcmp(c->m,"FLYDIAR1",8)) r=jllena(c->total<=(u64)jcap&&!(c->total&4095)?c->total:jcap); free(b); } agr=!r; pthread_mutex_unlock(&v->m); if(r) return r; pthread_cond_init(&v->avisa,NULL); r=pthread_create(&v->h,NULL,reloj_,v); if(r) agr=0; else v->hilo=1; return r; }
int fv_close(flyvol *v){ int r=0; if(v->hilo){ L(v); v->para=1; pthread_cond_signal(&v->avisa); pthread_mutex_unlock(&v->m); pthread_join(v->h,NULL); } L(v); for(int i=0;i<NW;i++) while(v->w[i]){ v->w[i]->vuelo=0; int e=asienta(v,v->w[i]->ino); if(e) r=e; } for(int i=0;i<NCACHE;i++){ int e=soltar(&v->c[i]); if(e) r=e; } if(v->marcado && !r && !v->error && !v->fallo){ if(v->vol->dev->d_ops->sync(v->vol->dev) || jborra() || !(jno=1) || ntfs_volume_write_flags(v->vol, v->vol->flags & ~VOLUME_IS_DIRTY)) r=er(); } if(v->fd>=0) close(v->fd); if(ntfs_umount(v->vol, FALSE)) r=er(); if(v->error) r=v->error; pthread_mutex_unlock(&v->m); free(v); return r; }
int fv_statfs(flyvol *v, fv_info *i){ L(v); memset(i,0,sizeof *i); i->bsize=v->vol->cluster_size; i->blocks=v->vol->nr_clusters; i->bfree=v->vol->free_clusters>0?v->vol->free_clusters:0; i->readonly=!v->rw; i->dirty=v->dirty; if(v->vol->vol_name) strlcpy(i->name, v->vol->vol_name, sizeof i->name); U(v); return 0; }
/* Windows guarda a veces dos nombres del mismo enlace (largo y 8.3): el corto no cuenta. */
static int enlaces(ntfs_inode *ni){ int n=0; ntfs_attr_search_ctx *c=ntfs_attr_get_search_ctx(ni,NULL); if(!c) return 1;
	while(!ntfs_attr_lookup(AT_FILE_NAME,AT_UNNAMED,0,CASE_SENSITIVE,0,NULL,0,c)) if(((FILE_NAME_ATTR*)((u8*)c->attr+le16_to_cpu(c->attr->value_offset)))->file_name_type!=FILE_NAME_DOS) n++;
	ntfs_attr_put_search_ctx(c); errno=0; return n?n:1; }
static escr *esc(flyvol *v, uint64_t ino){ escr *w=v->w[ino%NW]; while(w&&w->ino!=ino) w=w->sig; return w; }
int fv_getattr(flyvol *v, uint64_t ino, fv_attr *a)
{
	L(v); abierto *o=coger(v,ino); if(!o){ int e=er(); U(v); return e==EIO?ESTALE:e; }
	memset(a,0,sizeof *a); a->ino=ino; a->dir=!o->na; a->nlink=a->dir?2:enlaces(o->ni);
	{ escr *w=esc(v,ino); a->size=!o->na?4096:w?w->tam:o->na->data_size; }
	/* Con el volumen abierto para escribir, TODO va por tramos: el otro camino de macOS (inhibitKernelOffloadedIO) se quedó bloqueado
	 * dentro del núcleo el 27-12 con una escritura grande. Quedan fuera los comprimidos y cifrados, que no se modifican, y los que
	 * viven en su ficha si casi no hay sitio para sacarlos de ella: ahí tampoco cabe una escritura grande. Solo para leer, nadie saca nada. */
	if(o->na){ ntfs_attr *n=o->na; int ficha=!NAttrNonResident(n)&&n->data_size, cola=NAttrNonResident(n)&&n->initialized_size<n->data_size&&(n->initialized_size&(BL-1));
		a->motor=NAttrCompressed(n)||NAttrEncrypted(n)?2:jr?1:v->rw?ficha&&v->vol->free_clusters*(s64)v->vol->cluster_size<(4<<20):ficha||cola; }
	a->alloc=o->na?(NAttrNonResident(o->na)?o->na->allocated_size:0):4096;
	a->mtime=ntfs2timespec(o->ni->last_data_change_time); a->ctime=ntfs2timespec(o->ni->last_mft_change_time);
	a->atime=ntfs2timespec(o->ni->last_access_time); a->btime=ntfs2timespec(o->ni->creation_time);
	U(v); return 0;
}
/* NOMBRES. Windows no admite " * : < > ? \ | ni los signos de control, ni que un nombre acabe en espacio o punto; el Mac, sí (la barra del Finder llega aquí
 * como «:»). Se guardan con un signo de recambio y se enseñan otra vez como eran. Antes se contestaba «no vale», y el Finder dejaba la carpeta a medias (0.4.2).
 * Los de recambio son los de Linux en Windows (WSL, Cygwin): U+F000 más el signo. NO los de Apple (U+F001…F029): hay carpetas de Mac con el mismo nombre dos
 * veces, una con «:» y otra con U+F022, y se mezclaban. Por eso mismo los que coincidirían con esos (control, comillas y espacio) van en U+F080 más el signo. */
#define NOM 3100
static int recambio(int c, int final){ return c<0x20||c=='"'||(c==' '&&final)?0x80+c:strchr("*:<>?\\|",c)||(c=='.'&&final)?c:0; }
static const char *a_disco(const char *n, char *b, int fin)
{
	size_t h=0; for(const char *p=n;*p&&h<NOM-4;p++){ unsigned char c=*p; int k=c<0x80?recambio(c,fin&&!p[1]):0; if(k){ b[h++]=(char)0xEF; b[h++]=(char)(0x80|k>>6); b[h++]=(char)(0x80|(k&63)); } else b[h++]=c; }
	b[h]=0; return b;
}
static void a_mac(char *s)
{ char *d=s; for(char *p=s;*p;){ unsigned char *u=(unsigned char*)p; int k=u[0]==0xEF&&u[1]>=0x80&&u[1]<=0x83&&u[2]>=0x80?(u[1]&3)<<6|(u[2]&63):0, c=k&0x7F; if(k&&c&&c<0x7F&&recambio(c,!p[3])==k){ *d++=c; p+=3; } else *d++=*p++; } *d=0; }
/* Como se llama (o se llamará) en el disco. Si ya hay uno que acaba en espacio o punto de verdad (de Linux o de la 0.4), es ese. Con el cerrojo cogido */
static const char *en_disco(flyvol *v, uint64_t dir, const char *n, char *b)
{
	size_t l=strlen(n); a_disco(n,b,1); if(!l||(n[l-1]!=' '&&n[l-1]!='.')) return b; abierto *d=coger(v,dir); if(!d||d->na) return b; int e=errno; char t[NOM]; a_disco(n,t,0);
	if(ntfs_inode_lookup_by_mbsname(d->ni,b)==(u64)-1&&ntfs_inode_lookup_by_mbsname(d->ni,t)!=(u64)-1) strcpy(b,t); errno=e; return b;
}
int fv_lookup(flyvol *v, uint64_t dir, const char *name, uint64_t *ino)
{
	char nb[NOM]; L(v); name=en_disco(v,dir,name,nb); int r=0; abierto *d=coger(v,dir);
	if(!d) r=er(); else { errno=0; u64 m=ntfs_inode_lookup_by_mbsname(d->ni,name); if(m==(u64)-1) r=er()==EIO?ENOENT:er(); else { *ino=MREF(m); if(*ino<16 && *ino!=5) r=ENOENT; } }
	U(v); return r;
}
struct dctx { fv_dircb cb; void *ctx; s64 desde; int pend, stop; uint64_t ino; char *name; int dir; };
static int filldir(void *x, const ntfschar *n, const int len, const int type, const s64 pos, const MFT_REF m, const unsigned dt)
{
	struct dctx *c=x; if(pos<c->desde) return 0;
	if(type==FILE_NAME_DOS || (MREF(m)<16 && MREF(m)!=5)) return 0;
	if(c->pend){ c->pend=0; if(c->cb(c->ctx,c->ino,c->name,c->dir,pos)){ free(c->name); c->name=NULL; c->stop=1; return -1; } free(c->name); c->name=NULL; }
	char *s=NULL; if(ntfs_ucstombs(n,len,&s,0)<0) return 0; a_mac(s);
	if(!strcmp(s,".")||!strcmp(s,"..")){ free(s); return 0; }
	c->pend=1; c->ino=MREF(m); c->name=s; c->dir=(dt==NTFS_DT_DIR); return 0;
}
int fv_readdir(flyvol *v, uint64_t dir, uint64_t cookie, fv_dircb cb, void *ctx, int *eof)
{
	L(v); int r=0; struct dctx c={cb,ctx,(s64)cookie}; s64 pos=cookie; abierto *d=coger(v,dir); *eof=0;
	/* ntfs-3g 2026.12.17: al reanudar, ntfs_readdir() lee el mapa de bloques desde el bit 0 y no desde el que toca.
	 * Se evita empezando siempre en un bloque múltiplo de 8 y saltando lo que ya se dio. */
	{ s64 m=v->vol->mft_record_size, g=8*(s64)v->vol->indx_record_size; if(pos>=m) pos=((pos-m)/g)*g+m; } errno=0;
	if(!d) r=er(); else if(d->na) r=ENOTDIR;
	else if(ntfs_readdir(d->ni,&pos,&c,filldir) && !c.stop) r=er();
	else if(!c.stop){ *eof=1; if(c.pend && cb(ctx,c.ino,c.name,c.dir,pos)) *eof=0; }
	free(c.name); U(v); return r;
}
/* Traduce un tramo del fichero a tramos del disco. Es lo que FSKit pide en blockmapFile. Con el cerrojo cogido. */
static int mapa2(flyvol *v, abierto *o, int64_t off, int64_t len, fv_extent *e, int max, int *n, int escribir)
{
	ntfs_attr *na=o->na; int cb=v->vol->cluster_size_bits; int64_t fin=off+len, tope, val; *n=0;
	if(!NAttrNonResident(na)||NAttrCompressed(na)||NAttrEncrypted(na)) return ENOTSUP;   /* va por el motor */
	if(!o->mapped){ if(ntfs_attr_map_whole_runlist(na)) return er(); o->mapped=1; }
	escr *w=esc(v,o->ino); val=na->initialized_size; tope=na->data_size; if(w){ if(w->mapa>val) val=w->mapa; if(w->tam>tope) tope=w->tam; }
	/* La última página se da entera si el fichero la tiene reservada; nunca más allá: sería de otro fichero. */
	if(escribir) tope=na->allocated_size; else { tope=(tope+BL-1)&~(int64_t)(BL-1); if(tope>na->allocated_size) tope=na->allocated_size; if(val>=na->data_size) val=tope; }
	if(fin>tope) fin=tope;
	while(off<fin && *n<max){
		int64_t l; if(!escribir && off>=val){ e[*n]=(fv_extent){off,-1,fin-off}; (*n)++; break; }  /* nunca enseñar basura */
		runlist_element *rl=ntfs_attr_find_vcn(na,off>>cb); if(!rl) return er();
		l=((rl->vcn+rl->length)<<cb)-off; if(l>fin-off) l=fin-off; if(!escribir && off+l>val) l=val-off;
		e[*n]=(fv_extent){off, rl->lcn>=0 ? ((rl->lcn-rl->vcn)<<cb)+off 	: -1, l}; (*n)++; off+=l;
	}
	if(agr){ int re=0; pthread_mutex_lock(&CM); for(int i=0;i<*n;i++) if(e[i].physical>=0){ limpia_(e[i].physical,e[i].length); if(escribir) re|=reusa_(e[i].physical,e[i].length); } pthread_mutex_unlock(&CM);
		if(re){ int r=fichas(v); if(!r) r=vuelca(); if(r) return r; } }
	return 0;
}
/* --- escritura por tramos --- */
static int pon_tam(abierto *o, int64_t datos, int64_t ini)
{
	ntfs_attr *na=o->na; if(!NAttrNonResident(na)) return EIO; if(na->data_size==datos && na->initialized_size==ini) return 0;
	ntfs_attr_search_ctx *c=ntfs_attr_get_search_ctx(o->ni,NULL); int r=0; errno=0;
	if(!c||ntfs_attr_lookup(AT_DATA,AT_UNNAMED,0,CASE_SENSITIVE,0,NULL,0,c)) r=er();
	else { c->attr->data_size=cpu_to_sle64(datos); c->attr->initialized_size=cpu_to_sle64(ini); na->data_size=datos; na->initialized_size=ini;
		o->ni->data_size=datos; o->ni->allocated_size=na->allocated_size; NInoFileNameSetDirty(o->ni); ntfs_inode_mark_dirty(c->ntfs_ino); }
	if(c) ntfs_attr_put_search_ctx(c); return r;
}
static int ceros(flyvol *v, abierto *o, int64_t a, int64_t b)      /* pone a cero [a,b) en el disco */
{
	fv_extent e[64]; int n, r=0; static const char z[65536];
	while(a<b && !r){ if((r=mapa2(v,o,a,b-a,e,64,&n,1))) break; if(!n) return EIO;
		for(int i=0;i<n && !r;i++){ if(e[i].physical>=0) for(int64_t h=0;h<e[i].length;){ int64_t l=e[i].length-h; if(l>65536) l=65536; cache_olvida(e[i].physical+h,l); datos_=1; s64 q=v->vol->dev->d_ops->pwrite(v->vol->dev,z,l,e[i].physical+h); datos_=0; if(q!=l){ r=er(); break; } h+=l; } a=e[i].logical+e[i].length; } }
	return r;
}
static void quita_w(flyvol *v, uint64_t ino){ for(escr **p=&v->w[ino%NW];*p;p=&(*p)->sig) if((*p)->ino==ino){ escr *w=*p; *p=w->sig; free(w->t); free(w); return; } }
/* Devuelve el espacio reservado de más y olvida la escritura en curso. Con tramos aún en vuelo no hace nada. */
static int asienta(flyvol *v, uint64_t ino)
{
	escr *w=esc(v,ino); if(!w||w->vuelo>0) return 0; int64_t t=w->tam; int toca=w->toca, x; quita_w(v,ino); if(!toca) return 0; ntfs_cluster_close_gap(v->vol); if((x=ensucia(v))) return x;
	abierto *o=coger(v,ino); if(!o) return er(); if(!o->na||!NAttrNonResident(o->na)) return 0;
	int64_t cs=v->vol->cluster_size, ini=o->na->initialized_size; if(ini>t) ini=t;
	if(o->na->allocated_size>((t+cs-1)&~(cs-1))){ int r=pon_tam(o,o->na->allocated_size,ini); errno=0; o->mapped=0; if(!r&&ntfs_attr_truncate(o->na,t)) r=er(); return r; }
	return pon_tam(o,t,ini);
}
static int a_tramos(abierto *o){ errno=0; if(NAttrNonResident(o->na)) return 0; o->mapped=0; return ntfs_attr_force_non_resident(o->na)?er():0; }
/* Entrada del fichero en la tabla; se crea la primera vez que se entrega un tramo suyo, sea para leer o para escribir.
 * REGLA: al núcleo se le dan páginas enteras y las escribe cuando quiere, sin preguntar otra vez. Por eso lo que sobra de la
 * última página se pone a cero ANTES de entregarla, y desde entonces el motor no vuelve a escribir en ella. */
static escr *w_de(flyvol *v, abierto *o, int *err)
{
	escr *w=esc(v,o->ino); *err=0; if(w) return w; ntfs_attr *na=o->na; int64_t a=na->initialized_size, b=(a+BL-1)&~(int64_t)(BL-1); if(b>na->allocated_size) b=na->allocated_size;
	if(b>a && v->rw && NAttrNonResident(na)){ char z[BL]; fv_extent e[8]; int n, hay=0;
		if((*err=mapa2(v,o,a,b-a,e,8,&n,1))) return NULL;
		for(int i=0;i<n;i++) if(e[i].physical>=0){ if(v->vol->dev->d_ops->pread(v->vol->dev,z,e[i].length,e[i].physical)!=e[i].length){ *err=er(); return NULL; } for(int64_t k=0;k<e[i].length;k++) hay|=z[k];}
		if(hay && ((*err=ensucia(v))||(*err=ceros(v,o,a,b)))) return NULL; }
	if(!(w=calloc(1,sizeof *w))){ *err=ENOMEM; return NULL; }
	w->ino=o->ino; w->tam=na->data_size; w->mapa=w->hecho=b>a?b:a; w->sig=v->w[o->ino%NW]; v->w[o->ino%NW]=w; return w;
}
static void apunta(escr *w, int64_t a, int64_t b){ if(w->n==w->cap){ w->cap=w->cap?w->cap*2:8; w->t=realloc(w->t,w->cap*sizeof *w->t); } w->t[w->n].a=a; w->t[w->n++].b=b; }
/* Lo confirmado avanza mientras los tramos terminados enlacen; después guarda tamaño y límite en la ficha del fichero. */
static int avanza(abierto *o, escr *w)
{ int64_t ini=o->na->initialized_size; if(w->hecho>ini) ini=w->hecho; for(int k=1;k;){ k=0; for(int i=0;i<w->n;i++) if(w->t[i].a<=ini){ if(w->t[i].b>ini) ini=w->t[i].b; w->t[i]=w->t[--w->n]; k=1; break; } } w->hecho=ini; return pon_tam(o,w->tam,ini<w->tam?ini:w->tam); }
/* Rellena con ceros de lo último entregado hasta «b». Con el espacio ya reservado. */
static int rellena(flyvol *v, abierto *o, escr *w, int64_t b){ int64_t a=w->mapa; int r; if(b<=a) return 0; if((r=ceros(v,o,a,b))) return r; w->mapa=b; apunta(w,a,b); return 0; }
/* Prepara [off,off+len) para que otro escriba los datos: reserva sitio, sin huecos, y dice dónde. */
int fv_mapw(flyvol *v, uint64_t ino, int64_t off, int64_t len, fv_extent *e, int max, int *n, int cuenta)
{
	int r; L(v); *n=0; if((r=ensucia(v))){ U(v); return r; } abierto *o=coger(v,ino); if(!o) r=er(); else if(!o->na) r=EISDIR; else if(NAttrCompressed(o->na)||NAttrEncrypted(o->na)) r=ENOTSUP; else r=a_tramos(o);
	if(!r){ ntfs_attr *na=o->na; int64_t bl=v->vol->cluster_size<BL?BL:v->vol->cluster_size, fin=(off+len+bl-1)&~(bl-1), pag=(off+len+BL-1)&~(int64_t)(BL-1); escr *w=w_de(v,o,&r); if(!w){ U(v); return r; } w->toca=1;
		if(fin>na->allocated_size){ int64_t d=na->data_size, ini=na->initialized_size, mas=w->tam/2; if(mas>(64<<20)) mas=64<<20; mas&=~(bl-1);
			if(mas/v->vol->cluster_size>v->vol->free_clusters/8) mas=0;      /* de más, para que quede seguido; casi lleno, lo justo */
			errno=0; o->mapped=0; if(ntfs_attr_truncate_solid(na,fin+mas)){ r=er(); if(mas){ errno=0; r=ntfs_attr_truncate_solid(na,fin)?er():0; } }
			int q=pon_tam(o,d,ini); if(!r) r=q; }
		if(!r && off>w->mapa && !(r=rellena(v,o,w,off))){ if(off>w->tam && len>0) { int64_t t=w->tam; w->tam=off; r=avanza(o,w); w->tam=t; } else r=avanza(o,w); }
		if(!r && pag>w->mapa){ int64_t z=off+len>w->mapa?off+len:w->mapa; int64_t z0=z&~(int64_t)(BL-1); if(z0<w->mapa||z0<off) z0=z; /* página nueva: entera, sin tener que leerla */ if(pag>z && !(r=ceros(v,o,z0,pag))) apunta(w,z,pag); if(!r) w->mapa=pag; }   /* lo entregado es la página entera, también si solo crece su cola */
		if(!r) r=mapa2(v,o,off,pag-off,e,max,n,1);
		for(int i=0;i<*n && !r;i++) if(e[i].physical<0){      /* hueco de un fichero disperso: se le da sitio de verdad */
			static const char z[65536]; int64_t ini=na->initialized_size, dat=na->data_size, antes=e[i].logical; for(int64_t h=0;h<e[i].length&&!r;){ int64_t l=e[i].length-h; if(l>65536) l=65536; errno=0;
				if(na->initialized_size<e[i].logical+h) na->initialized_size=e[i].logical+h;   /* si no, ntfs-3g pone a cero desde lo confirmado hasta aquí, y ahí ya puede haber escrito macOS */
				if(ntfs_attr_pwrite(na,e[i].logical+h,l,z)!=l) r=er(); h+=l; }
			{ int q=pon_tam(o,dat,ini); if(!r) r=q; }   /* sigue sin confirmar hasta que lleguen los datos; el hueco puede estar más allá del final: el tamaño no cambia */
			o->mapped=0; if(!r) r=mapa2(v,o,off,pag-off,e,max,n,1); i=-1;
			for(int k=0;k<*n&&!r;k++) if(e[k].physical<0&&e[k].logical<=antes) r=EIO; }   /* cada vuelta tiene que avanzar: aquí, un bucle sin fin deja colgado el Mac */
		if(!r){ for(int i=0;i<*n;i++) cache_olvida(e[i].physical,e[i].length); if(cuenta) w->vuelo++; if(!off&&len<65536&&w->tam<65536) ntfs_cluster_close_gap(v->vol); /* pequeño: el siguiente, justo detrás. macOS tarda en soltarlo, y un lápiz USB salta de zona en cada uno */ } }
	U(v); return r;
}
/* Los datos de [off,off+len) han llegado al disco (bien=1) o no. Solo se da por válido lo que enlaza sin saltos. */
int fv_finw(flyvol *v, uint64_t ino, int64_t off, int64_t len, int bien, int cuenta)
{
	int r=0; L(v); escr *w=esc(v,ino); if(cuenta && w && w->vuelo>0) w->vuelo--; if(!bien||len<=0){ U(v); return 0; }
	if((r=ensucia(v))){ U(v); return r; } abierto *o=coger(v,ino); if(!o) r=er(); else if(!o->na||!NAttrNonResident(o->na)) r=EIO;
	else if((w=w_de(v,o,&r))){ w->toca=1; if(off+len>o->na->allocated_size) len=o->na->allocated_size-off; if(off+len>w->mapa){ w->mapa=(off+len+BL-1)&~(int64_t)(BL-1); if(w->mapa>o->na->allocated_size) w->mapa=o->na->allocated_size; } if(off+len>w->tam) w->tam=off+len; 
		/* Los ha escrito otro: lo que el motor tuviera guardado de esas páginas ya no vale. */
		for(int64_t x=off&~(int64_t)(BL-1), z=(off+len+BL-1)&~(int64_t)(BL-1); x<z && !r;){ fv_extent e[32]; int n; if((r=mapa2(v,o,x,z-x,e,32,&n,1))||!n) break; for(int i=0;i<n;i++){ if(e[i].physical>=0) cache_olvida(e[i].physical,e[i].length); x=e[i].logical+e[i].length; } }
		if(!r){ apunta(w,off,off+len); r=avanza(o,w); } ntfs_inode_update_times(o->ni,NTFS_UPDATE_MCTIME); }
	U(v); return r;
}
int fv_asienta(flyvol *v, uint64_t ino){ L(v); int r=asienta(v,ino); U(v); return r; }
static int mapa(flyvol *v, abierto *o, int64_t off, int64_t len, fv_extent *e, int max, int *n){ return mapa2(v,o,off,len,e,max,n,0); }
int fv_extents(flyvol *v, uint64_t ino, int64_t off, int64_t len, fv_extent *e, int max, int *n)
{ L(v); abierto *o=coger(v,ino); int r=!o?er():!o->na?EISDIR:mapa(v,o,off,len,e,max,n);
  if(r==ENOTSUP && v->rw && !NAttrNonResident(o->na) && !(r=ensucia(v)) && !(r=a_tramos(o))) r=mapa(v,o,off,len,e,max,n);
  if(!r && v->rw){ int q; if(!esc(v,ino)){ if(!w_de(v,o,&q)) r=q; else r=mapa(v,o,off,len,e,max,n); } } U(v); return r; }
int64_t fv_read_motor(flyvol *v, uint64_t ino, int64_t off, void *buf, size_t len)
{ L(v); abierto *o=coger(v,ino); int64_t r=!o?-er():!o->na?-EISDIR:0; if(!r){ errno=0; r=ntfs_attr_pread(o->na,off,len,buf); if(r<0) r=-er(); } U(v); return r; }
static s64 d_datos(flyvol *v, void *p, s64 n, s64 o)
{ if(!((n|o)&(BL-1))) return v->fd>=0?pread(v->fd,p,n,o):f_pread(NULL,p,n,o);   /* el tramo final del fichero no es múltiplo de 4 KB */
  s64 i=o&~(s64)(BL-1), t=((o+n+BL-1)&~(s64)(BL-1))-i; char *q=valloc(t); if(!q) return -1; s64 r=v->fd>=0?pread(v->fd,q,t,i):f_pread(NULL,q,t,i); if(r>=o-i+n){ memcpy(p,q+(o-i),n); r=n; } else r=-1; free(q); return r; }
int64_t fv_read(flyvol *v, uint64_t ino, int64_t off, void *buf, size_t len)
{
	fv_extent e[64]; int n, r; int64_t hecho=0;
	while((size_t)hecho<len){
		L(v); abierto *o=coger(v,ino); r=!o?er():!o->na?EISDIR:0; if(!r){ escr *w=esc(v,ino); int64_t t=w?w->tam:o->na->data_size; if(off+hecho>=t){ U(v); break; } if((int64_t)len>t-off) len=t-off; r=mapa(v,o,off+hecho,len-hecho,e,64,&n); } U(v);
		if(r==ENOTSUP){ int64_t x=fv_read_motor(v,ino,off+hecho,(char*)buf+hecho,len-hecho); return x<0?x:hecho+x; }
		if(r) return -r; if(!n) break;
		for(int i=0;i<n;i++){ char *p=(char*)buf+(e[i].logical-off);     /* los datos se leen SIN el cerrojo */
			if(e[i].physical<0) memset(p,0,e[i].length);
			else { __sync_add_and_fetch(&cnt.reads,1); __sync_add_and_fetch(&cnt.rbytes,e[i].length); if(d_datos(v,p,e[i].length,e[i].physical)!=e[i].length) return -EIO; }
			hecho+=e[i].length; }
	}
	return hecho;
}
int64_t fv_write(flyvol *v, uint64_t ino, int64_t off, const void *buf, size_t len)
{
	if(!v->rw) return -EROFS;
	L(v); int64_t r=-ensucia(v); if(!r) r=-asienta(v,ino); abierto *o=r?NULL:coger(v,ino); if(!r) r=!o?-er():!o->na?-EISDIR:0;
	if(!r && (NAttrCompressed(o->na)||NAttrEncrypted(o->na))) r=-ENOTSUP;
	if(!r){ size_t h=0; dna=o->na; while(h<len){ errno=0; s64 x=ntfs_attr_pwrite(o->na,off+h,len-h,(const char*)buf+h); if(x<=0){ r=h?(int64_t)h:-(errno?errno:ENOSPC); break; } h+=x; } dna=NULL; if(h==len) r=h; o->mapped=0; ntfs_inode_update_times(o->ni,NTFS_UPDATE_MCTIME); if(off==0 && len<65536) ntfs_cluster_close_gap(v->vol); }
	U(v); return r;
}
int fv_truncate(flyvol *v, uint64_t ino, int64_t size)
{
	int r; L(v); if((r=ensucia(v))){ U(v); return r; } abierto *o=coger(v,ino); r=!o?er():!o->na?EISDIR:0; if(r){ U(v); return r; }
	ntfs_attr *na=o->na; int raro=NAttrCompressed(na)||NAttrEncrypted(na)||NAttrSparse(na); errno=0;
	if(!raro && !NAttrNonResident(na) && !na->data_size && size) r=a_tramos(o);
	if(!r && !raro && NAttrNonResident(na)){
		escr *w=w_de(v,o,&r); if(!w){ U(v); return r; } w->toca=1; int64_t t=w->tam;
		if(size>t){      /* crecer: sitio de verdad y sin escribir; se lee como ceros porque queda sin confirmar */
			int64_t d=na->data_size, ini=na->initialized_size; o->mapped=0;
			if(size>na->allocated_size){ if(ntfs_attr_truncate_solid(na,size)){ int e=er(); pon_tam(o,d,ini); r=e; } else r=pon_tam(o,d,ini); }
			if(r==ENOSPC){ r=asienta(v,ino); o=coger(v,ino); errno=0; if(!r && (!o||ntfs_attr_truncate(o->na,size))) r=er(); w=NULL; }      /* no cabe: con huecos */
			if(!r && w){ int64_t f=(w->mapa+BL-1)&~(int64_t)(BL-1); if(f>na->allocated_size) f=na->allocated_size; r=rellena(v,o,w,f); if(!r){ w->tam=size; r=avanza(o,w); } } if(size<65536) ntfs_cluster_close_gap(v->vol); }
		else if(size<t){ int64_t ini=na->initialized_size; if(ini>size) ini=size; int64_t p=(size+BL-1)&~(int64_t)(BL-1); if(p>na->allocated_size) p=na->allocated_size; /* con bloques de menos de 4 KB la página puede no caber */ if(w->mapa>size && p>size) r=ceros(v,o,size,p<w->mapa?p:w->mapa); if(w->mapa>p) w->mapa=p; if(w->hecho>=size) w->hecho=w->mapa; w->tam=size; for(int i=0;i<w->n;i++) if(w->t[i].b>size){ w->t[i].b=size; if(w->t[i].a>size) w->t[i].a=size; }
			/* La última página se conserva ENTERA: macOS aún puede escribirla, y lo que se soltara sería de otro. Lo que sobra lo devuelve asienta(). */
			o->mapped=0; if(!r && !(r=pon_tam(o,na->allocated_size,ini))){ errno=0; if(ntfs_attr_truncate(na,p)) r=er(); int q=NAttrNonResident(na)?pon_tam(o,size,ini):na->data_size==size?0:EIO; /* vacío: vuelve a la ficha */ if(!r) r=q; } } }
	else if(!r){ r=asienta(v,ino); o=coger(v,ino); if(!o) r=er(); else na=o->na; if(!r && size!=na->data_size){ errno=0; if(ntfs_attr_truncate(na,size)) r=er(); } }
	if(o){ o->mapped=0; ntfs_inode_update_times(o->ni,NTFS_UPDATE_MCTIME); } U(v); return r;
}
int fv_alloc(flyvol *v, uint64_t ino, int64_t size)
{ int r; L(v); if((r=ensucia(v))){ U(v); return r; } abierto *o=coger(v,ino); r=!o?er():!o->na?EISDIR:0; if(!r&&(NAttrCompressed(o->na)||NAttrEncrypted(o->na))) r=ENOTSUP; if(!r){ errno=0; if(ntfs_attr_truncate_solid(o->na,size)) r=er(); o->mapped=0; ntfs_inode_update_times(o->ni,NTFS_UPDATE_MCTIME); } U(v); return r; }
int fv_commit(flyvol *v, uint64_t ino, int64_t valido)
{
	L(v); abierto *o=coger(v,ino); int r=!o?er():!o->na?EISDIR:0;
	if(!r && NAttrNonResident(o->na) && valido>o->na->initialized_size && valido<=o->na->data_size){
		ntfs_attr_search_ctx *c=ntfs_attr_get_search_ctx(o->ni,NULL); errno=0;
		if(!c||ntfs_attr_lookup(AT_DATA,AT_UNNAMED,0,CASE_SENSITIVE,0,NULL,0,c)) r=er();
		else { c->attr->initialized_size=cpu_to_sle64(valido); o->na->initialized_size=valido; ntfs_inode_mark_dirty(c->ntfs_ino); ntfs_inode_update_times(o->ni,NTFS_UPDATE_MCTIME); }
		if(c) ntfs_attr_put_search_ctx(c); }
	U(v); return r;
}
int64_t fv_write_directo(flyvol *v, uint64_t ino, int64_t off, const void *buf, size_t len)
{
	fv_extent e[64]; int n,r; int64_t h=0; if(!v->rw) return -EROFS;
	while((size_t)h<len){ L(v); abierto *o=coger(v,ino); r=!o?er():!o->na?EISDIR:off>o->na->initialized_size?EINVAL:mapa2(v,o,off+h,len-h,e,64,&n,1); U(v); if(r) return -r; if(!n) break;
		for(int i=0;i<n;i++){ if(e[i].physical<0) return -EINVAL; __sync_add_and_fetch(&cnt.writes,1); __sync_add_and_fetch(&cnt.wbytes,e[i].length); if(v->fd<0) return -ENOTSUP; if(pwrite(v->fd,(const char*)buf+(e[i].logical-off),e[i].length,e[i].physical)!=e[i].length) return -EIO; cache_olvida(e[i].physical,e[i].length); h+=e[i].length; } }
	return h;
}
static int ucs(const char *n, ntfschar **u, int *l){ *u=NULL; *l=ntfs_mbstoucs(n,u); if(*l<=0||*l>255){ free(*u); return ENAMETOOLONG; } if(ntfs_forbidden_chars(*u,*l,FALSE)){ free(*u); return EINVAL; } return 0; }
int fv_create(flyvol *v, uint64_t dir, const char *name, int isdir, uint64_t *ino)
{
	if(!v->rw) return EROFS; ntfschar *u; char nb[NOM]; L(v); name=en_disco(v,dir,name,nb); int l, r=ucs(name,&u,&l); if(r){ U(v); return r; }
	if((r=ensucia(v))){ U(v); free(u); return r; } abierto *d=coger(v,dir); if(!d) r=er(); else { errno=0;
		if(ntfs_inode_lookup_by_mbsname(d->ni,name)!=(u64)-1) r=EEXIST;
		else { errno=0; ntfs_inode *ni=ntfs_create(d->ni,const_cpu_to_le32(0),u,l,isdir?S_IFDIR:S_IFREG); if(!ni) r=er(); else { *ino=ni->mft_no; ntfs_inode_update_mbsname(d->ni,name,ni->mft_no); /* ntfs-3g recuerda los «no existe» */ ntfs_inode_update_times(d->ni,NTFS_UPDATE_MCTIME); if(ntfs_inode_close_in_dir(ni,d->ni)) r=er(); } } }
	U(v); free(u); return r;
}
static int busca(flyvol *v, uint64_t dir, const char *name, uint64_t *ino)
{ abierto *d=coger(v,dir); if(!d) return er(); if(d->na) return ENOTDIR; errno=0; u64 m=ntfs_inode_lookup_by_mbsname(d->ni,name); if(m==(u64)-1) return er()==EIO?ENOENT:er(); *ino=MREF(m); return *ino<16&&*ino!=5?ENOENT:0; }
static int quitar(flyvol *v, uint64_t dir, const char *name)
{
	ntfschar *u; int l, r=ucs(name,&u,&l); if(r) return r; errno=0;
	abierto *d=coger(v,dir); u64 m=d?ntfs_inode_lookup_by_mbsname(d->ni,name):(u64)-1;
	if(m==(u64)-1) r=ENOENT; else if(MREF(m)<16) r=EPERM; else { soltar_ino(v,MREF(m)); soltar_ino(v,dir); errno=0; /* si era el último nombre, ya no hay nada que asentar */
		ntfs_inode *dn=ntfs_inode_open(v->vol,dir), *ni=ntfs_inode_open(v->vol,MREF(m));
		if(!dn||!ni) r=er(); else if(ntfs_delete(v->vol,NULL,ni,dn,u,l)) r=er(); /* cierra los dos */ }
	free(u); return r;
}
int fv_remove(flyvol *v, uint64_t dir, const char *name){ char nb[NOM]; L(v); name=en_disco(v,dir,name,nb); int r=ensucia(v); if(!r){ uint64_t i; if(!busca(v,dir,name,&i)) asienta(v,i); r=quitar(v,dir,name); } U(v); return r; }
static int enlaza(flyvol *v, uint64_t ino, uint64_t dir, const char *name)
{
	ntfschar *u; int l, r=ucs(name,&u,&l); if(r) return r; soltar_ino(v,ino); soltar_ino(v,dir); errno=0;
	ntfs_inode *ni=ntfs_inode_open(v->vol,ino), *d=ni?ntfs_inode_open(v->vol,dir):NULL;
	if(!ni||!d) r=er(); else if(ntfs_link(ni,d,u,l)) r=er(); else ntfs_inode_update_mbsname(d,name,ni->mft_no);
	if(ni && ntfs_inode_close(ni) && !r) r=er(); if(d && ntfs_inode_close(d) && !r) r=er(); free(u); return r;
}
static int al_disco(flyvol *v){ int e=agr?fichas(v):0; if(e) return e; errno=0; return v->vol->dev->d_ops->sync(v->vol->dev)?er():0; }
int fv_link(flyvol *v, uint64_t ino, uint64_t dir, const char *name)
{ uint64_t x; char nb[NOM]; L(v); name=en_disco(v,dir,name,nb); int r=ensucia(v); if(!r) r=busca(v,dir,name,&x)?enlaza(v,ino,dir,name):EEXIST; U(v); return r; }
/* Nombre que se le da al fichero sustituido mientras dura el cambio. Se ve a propósito: si hay un corte, es la copia buena. */
static void aparte(const char *n, uint64_t ino, char *s, size_t t){ size_t l=strlen(n); if(l>180){ l=180; while(l && (n[l]&0xC0)==0x80) l--; } snprintf(s,t,"%.*s.flyfuse-%llx",(int)l,n,(unsigned long long)ino); }
/* Renombrar encima de otro: el destino se aparta con otro nombre ANTES de quitarlo, y no se borra hasta que el nuevo está
 * en su sitio. Haya el corte donde haya, siempre queda entero el viejo, el nuevo o los dos.
 * Si «ap» no es NULL, el sustituido no se borra: se devuelve ahí su nombre (FSKit puede tenerlo abierto). */
int fv_rename(flyvol *v, uint64_t dir, const char *name, uint64_t nd, const char *nn, char *ap)
{
	uint64_t src, dst=0; char t[NOM+32], n1[NOM], n2[NOM]; int r, sd=0; if(ap) *ap=0; L(v); name=en_disco(v,dir,name,n1); nn=en_disco(v,nd,nn,n2);
	if((r=ensucia(v))||(r=busca(v,dir,name,&src))) goto fin;
	{ int e=busca(v,nd,nn,&dst); if(e==ENOENT) dst=0; else if(e){ r=e; goto fin; } }
	if(dir==nd && !strcmp(name,nn)) goto fin;
	{ abierto *o=coger(v,src); if(!o){ r=er(); goto fin; } sd=!o->na; }
	if(sd && nd!=dir) for(uint64_t i=nd;i!=FILE_root;){      /* una carpeta no puede acabar dentro de sí misma */
		if(i==src){ r=EINVAL; goto fin; } soltar_ino(v,i); errno=0; ntfs_inode *n=ntfs_inode_open(v->vol,i), *p=n?ntfs_dir_parent_inode(n):NULL; uint64_t k=p?p->mft_no:FILE_root; if(p) ntfs_inode_close(p); if(n) ntfs_inode_close(n); else { r=er(); goto fin; } i=k; }
	if(dst==src){      /* mismo fichero: o solo cambian mayúsculas, o son dos enlaces y no hay nada que hacer */
		ntfschar *a=NULL,*b=NULL; int la=ntfs_mbstoucs(name,&a), lb=ntfs_mbstoucs(nn,&b), ig=dir==nd&&la>0&&lb>0&&ntfs_names_are_equal(a,la,b,lb,IGNORE_CASE,v->vol->upcase,v->vol->upcase_len); free(a); free(b);
		if(!ig) goto fin; aparte(nn,src,t,sizeof t);
		if(!(r=enlaza(v,src,nd,t)) && !(r=quitar(v,dir,name)) && !(r=enlaza(v,src,nd,nn))) r=quitar(v,nd,t); goto fin; }
	if(dst){ abierto *o=coger(v,dst); if(!o){ r=er(); goto fin; }
		if(!o->na){ if(!sd) r=EISDIR; else if(ntfs_check_empty_dir(o->ni)) r=er(); if(!r) r=quitar(v,nd,nn); dst=0; }
		else if(sd) r=ENOTDIR;
		else { aparte(nn,dst,t,sizeof t); if((!agr||!(r=al_disco(v)))&&!(r=enlaza(v,dst,nd,t))&&!(r=al_disco(v))){ r=quitar(v,nd,nn); } }
		if(r) goto fin; }
	 r=enlaza(v,src,nd,nn); if(r){ if(dst && !enlaza(v,dst,nd,nn)) quitar(v,nd,t); goto fin; }
	if((r=al_disco(v))) goto fin; if((r=quitar(v,dir,name))) goto fin;
	if(dst){ if(ap) strcpy(ap,t); else { asienta(v,dst); r=quitar(v,nd,t); } }
fin:	U(v); return r;
}
/* Nombre tal como está guardado (mayúsculas incluidas) de «ino» dentro de «dir». */
int fv_nombre(flyvol *v, uint64_t dir, uint64_t ino, const char *name, char *s, size_t t)
{
	char nb[NOM]; L(v); name=en_disco(v,dir,name,nb); ntfschar *u=NULL; int l=ntfs_mbstoucs(name,&u), r=ENOENT; abierto *o=l>0?coger(v,ino):NULL; ntfs_attr_search_ctx *c=o?ntfs_attr_get_search_ctx(o->ni,NULL):NULL;
	while(c && r && !ntfs_attr_lookup(AT_FILE_NAME,AT_UNNAMED,0,CASE_SENSITIVE,0,NULL,0,c)){ FILE_NAME_ATTR *f=(FILE_NAME_ATTR*)((u8*)c->attr+le16_to_cpu(c->attr->value_offset));
		if(MREF_LE(f->parent_directory)==dir && ntfs_names_are_equal(f->file_name,f->file_name_length,u,l,IGNORE_CASE,v->vol->upcase,v->vol->upcase_len)){ char *m=NULL; if(ntfs_ucstombs(f->file_name,f->file_name_length,&m,0)>=0 && (a_mac(m),1) && strlcpy(s,m,t)<t) r=0; free(m); } }
	if(c) ntfs_attr_put_search_ctx(c); U(v); free(u); return r;
}
int fv_settimes(flyvol *v, uint64_t ino, const struct timespec *m, const struct timespec *b, const struct timespec *a)
{ L(v); int r=ensucia(v); abierto *o=r?NULL:coger(v,ino); if(!r&&!o) r=er(); if(o){ if(m) o->ni->last_data_change_time=timespec2ntfs(*m); if(b) o->ni->creation_time=timespec2ntfs(*b); if(a) o->ni->last_access_time=timespec2ntfs(*a);
	ntfs_inode_update_times(o->ni,NTFS_UPDATE_CTIME); if(m) o->sucio=0; NInoFileNameSetDirty(o->ni); ntfs_inode_mark_dirty(o->ni); } U(v); return r; }
/* Todo al disco y, si no queda nada a medias ni ha habido fallos, se quita la marca de «sucio»: en reposo, el disco se puede
 * sacar sin que nadie lo dé por estropeado. El siguiente cambio la vuelve a poner antes de tocar nada. */
static int sinc(flyvol *v, int final)
{
	int r=0, vuelo=0; if(!v->rw||!v->marcado) return 0;
	for(int i=0;i<NW;i++) for(escr *w=v->w[i],*x;w;w=x){ x=w->sig; if(final){ w->vuelo=0; int e=asienta(v,w->ino); if(e) r=e; } else vuelo+=w->vuelo>0; }
	{ int e=fichas(v); if(e) r=e; }
	errno=0; if(v->vol->dev->d_ops->sync(v->vol->dev)) r=er(); if(v->error){ r=v->error; v->error=0; } if(r) v->fallo=1;
	struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t);      /* macOS pide sincronizar sin parar: a media faena la marca se queda */
	if(!vuelo && !v->fallo && (final || t.tv_sec-v->cambio>5)){ errno=0; int e=jborra(); if(e) r=e; else { jno=1; if(ntfs_volume_write_flags(v->vol, v->vol->flags & ~VOLUME_IS_DIRTY)||v->vol->dev->d_ops->sync(v->vol->dev)) r=er(); else v->marcado=0; jno=0; } }
	return r;
}
/* La primera mitad de fv_sync: entrega las fichas pendientes a la capa de abajo, sin esperar al disco. Quien llama vacía luego esa
 * capa SIN el cerrojo, para no parar a los demás. Devuelve -1 si lleva un rato en reposo: entonces toca fv_sync, que quita la marca. */
int fv_entrega(flyvol *v)
{
	int r=0; L(v); struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t);
	if(!v->rw||!v->marcado) r=0; else if(t.tv_sec-v->cambio>5) r=-1;
	else for(int i=0;i<NCACHE;i++) if(v->c[i].ni){ if(v->c[i].sucio){ ntfs_inode_update_times(v->c[i].ni,NTFS_UPDATE_MCTIME); v->c[i].sucio=0; } errno=0; if(ntfs_inode_sync(v->c[i].ni)){ r=er(); v->fallo=1; v->error=r; } }
	U(v); return r;
}
int fv_sync(flyvol *v){ L(v); int r; if(agr && v->marcado && !reposo(v)){ r=suelta(v); if(v->error){ r=v->error; v->error=0; } } else r=sinc(v,0); U(v); return r; }
int fv_reposo(flyvol *v){ L(v); int r=sinc(v,1); U(v); return r; }
void fv_get_counters(flyvol *v, fv_counters *c, int reset){ (void)v; *c=cnt; if(reset) memset(&cnt,0,sizeof cnt); }
/* Los enlaces simbólicos son de ext; los de NTFS, de momento, se ven como ficheros. */
int fv_readlink(flyvol *v, uint64_t ino, char *s, size_t t){ (void)v; (void)ino; (void)s; (void)t; return EINVAL; }
int fv_symlink(flyvol *v, uint64_t dir, const char *n, const char *d, uint64_t *ino){ (void)v; (void)dir; (void)n; (void)d; (void)ino; return ENOTSUP; }
