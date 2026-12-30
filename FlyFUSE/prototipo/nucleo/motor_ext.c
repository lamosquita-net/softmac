/* Motor ext2/ext3/ext4 del núcleo FlyFUSE (GPL 2 o posterior). Prototipo. Escrito desde cero a partir del formato; de lwext4 solo se
 * usa ext4_hash.c (BSD), que calcula el orden de los nombres en las carpetas con índice.
 *
 * CÓMO ESCRIBE. Todo lo de control (fichas, carpetas, mapas) se cambia en memoria y sale junto cada segundo, al sincronizar y al
 * expulsar: es una «transacción». Antes de tocar su sitio va entera al diario del propio ext3/ext4, en su formato, así que tras un
 * corte la recupera cualquier Linux, e2fsck o FlyFUSE. Reglas:
 *  1) los DATOS no esperan y no pasan por el diario; un trozo nuevo no consta en el disco como del fichero hasta que sus datos han
 *     llegado (fv_finw). Hasta entonces solo está reservado en memoria: un corte no deja basura a la vista ni sitio perdido;
 *  2) lo liberado no se reutiliza hasta que la transacción que lo libera está en el diario;
 *  3) en el diario solo cuenta la última transacción, y la nueva nunca la pisa: se escribe en la otra parte.
 * ext2 no tiene diario: se marca «sin cerrar» mientras se trabaja y, tras un corte, hace falta e2fsck.
 * Sin dependencias del orden de bytes de la máquina: sirve también para PowerPC. */
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/ioctl.h>
#ifdef __APPLE__
#include <sys/disk.h>
#include <CoreFoundation/CoreFoundation.h>
#endif
#include "flyvol.h"
typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32; typedef uint64_t u64; typedef int64_t s64;
int ext2_htree_hash(const char *, int, const u32 *, int, u32 *, u32 *);
/* --- bytes --- */
static u32 g2(const void *p){ const u8 *b=p; return b[0]|b[1]<<8; }
static u32 g4(const void *p){ const u8 *b=p; return b[0]|b[1]<<8|b[2]<<16|(u32)b[3]<<24; }
static void p2(void *p, u32 x){ u8 *b=p; b[0]=x; b[1]=x>>8; }
static void p4(void *p, u32 x){ u8 *b=p; b[0]=x; b[1]=x>>8; b[2]=x>>16; b[3]=x>>24; }
static u32 G4(const void *p){ const u8 *b=p; return (u32)b[0]<<24|b[1]<<16|b[2]<<8|b[3]; }      /* el diario va al revés */
static void P4(void *p, u32 x){ u8 *b=p; b[0]=x>>24; b[1]=x>>16; b[2]=x>>8; b[3]=x; }
static u32 T32[8][256]; static u16 T16[256]; static pthread_once_t una=PTHREAD_ONCE_INIT;
static void tablas(void){ for(u32 i=0;i<256;i++){ u32 c=i, d=i; for(int k=0;k<8;k++){ c=c&1?c>>1^0x82F63B78:c>>1; d=d&1?d>>1^0xA001:d>>1; } T32[0][i]=c; T16[i]=d; } for(int t=1;t<8;t++) for(int i=0;i<256;i++) T32[t][i]=T32[t-1][i]>>8^T32[0][T32[t-1][i]&255]; }
static u32 crc(u32 c, const void *p, size_t n)
{ const u8 *b=p; while(n>=8){ u32 a=c^g4(b), d=g4(b+4); c=T32[7][a&255]^T32[6][a>>8&255]^T32[5][a>>16&255]^T32[4][a>>24]^T32[3][d&255]^T32[2][d>>8&255]^T32[1][d>>16&255]^T32[0][d>>24]; b+=8; n-=8; } while(n--) c=c>>8^T32[0][(c^*b++)&255]; return c; }
static u32 crc4(u32 c, u32 x){ u8 b[4]; p4(b,x); return crc(c,b,4); }
static u32 crc16(u32 c, const void *p, size_t n){ const u8 *b=p; while(n--) c=(c>>8)^T16[(c^*b++)&255]; return c&0xffff; }
/* --- posiciones en el superbloque, la ficha del fichero y la del grupo --- */
enum { S_INODOS=0, S_BLOQUES=4, S_LIBRES=12, S_ILIBRES=16, S_PRIMERO=20, S_LOGB=24, S_BPG=32, S_IPG=40, S_MAGIA=56, S_ESTADO=58, S_REV=76, S_TINODO=88, S_COMPAT=92, S_INCOMPAT=96, S_ROCOMPAT=100, S_UUID=104, S_NOMBRE=120, S_RGDT=206, S_JINO=224, S_HUERF=232, S_SEMILLA=236, S_HASHV=252, S_TGRUPO=254, S_METABG=260, S_BLOQUESH=336, S_LIBRESH=344, S_EXTRA=350, S_BANDERAS=352, S_COPIAS=588, S_SEMCRC=624, S_CRC=1020 };
enum { C_DIARIO=4, C_DIRINDEX=0x20, C_SPARSE2=0x200, C_RAPIDO=0x400 };
enum { I_TIPO=2, I_RECUPERA=4, I_METABG=0x10, I_TRAMOS=0x40, I_64=0x80, I_MMP=0x100, I_FLEX=0x200, I_SEMILLA=0x2000, I_GRANDIR=0x4000 };
enum { R_SPARSE=1, R_GRANDE=2, R_GDTCRC=0x10, R_DNLINK=0x20, R_CRC=0x400 };
enum { F_MODO=0, F_UID=2, F_TAM=4, F_ATIME=8, F_CTIME=12, F_MTIME=16, F_DTIME=20, F_GID=24, F_ENLACES=26, F_BLOQ=28, F_BAND=32, F_MAPA=40, F_GEN=100, F_ACL=104, F_TAMH=108, F_BLOQH=116, F_ACLH=118, F_UIDH=120, F_GIDH=122, F_CRC=124, F_EXTRA=128, F_CRCH=130, F_CTIMEX=132, F_MTIMEX=136, F_ATIMEX=140, F_BTIME=144, F_BTIMEX=148 };
enum { B_INMUTABLE=0x10, B_INDICE=0x1000, B_ENORME=0x40000, B_TRAMOS=0x80000, B_INCRUSTADO=0x10000000 };
enum { GR_ISIN=1, GR_BSIN=2, GR_ICERO=4 };      /* mapa de fichas sin hacer, mapa de bloques sin hacer, tabla a cero */
/* --- estructuras --- */
typedef struct bl { struct bl *sig; u64 n; u8 *d; u8 suc, vue, visto, fijo; u32 uso; } bl;      /* bloque de control en memoria */
/* Trozo de fichero. W: consta en el disco. U: consta como «sin escribir» (se lee a ceros). V: U, y macOS va a escribirlo.
 * D: reservado solo en memoria, y macOS va a escribirlo. R: reservado de más, sin entregar a nadie. */
enum { W, U_, V_, D_, R_ };
typedef struct { u64 p; u32 l, n; u8 k; } tr;
typedef struct { u64 k, b; } arb;
#define SUELTO (~0ULL)      /* reservado, sin usar */
#define SOBRA (~1ULL)       /* era del árbol y ya no hace falta en su sitio */
typedef struct nodo { struct nodo *sig; u32 ino, uso; u8 *r; s64 tam; tr *t; int n, cap; u8 cargado, suc, tsuc; int vuelo; arb *a; int na, ca; u32 pista; } nodo;
typedef struct { u8 *ov; u8 bs, is, gs; } grupo;      /* ov: reservado o pendiente de soltar; lo demás, qué hay que volver a sumar */
typedef struct { u64 p, n; } par;
#define NT 16384
#ifndef NN
#define NN 4096
#define CACHE (64<<20)      /* memoria para bloques de control */
#endif
struct flyvol {
	fv_disk k; int fd, rw, sucio0, fallo, tope; pthread_mutex_t m, dm; pthread_cond_t cc, avisa; fv_counters cnt;
	bl *t[NT]; int nb, ns; u32 reloj; nodo *nd[NN]; int nn;
	u32 bs, lb, isz, ng, bpg, ipg, pri, dsz, semilla, compat, incompat, ro; u64 bloques; int crcs; bl *sbl; u8 *sb;
	grupo *g; u32 *gl; int ngl; u64 res, pend, cur; par *pl; int npl, cpl, vl;
	int marcado, endisco, volando, hilo, para, vuelo, rec; pthread_t h; time_t cambio; u8 *sb0; u32 gen;
	nodo *jn; u8 *jsb; u32 jpri, jfin, jpos, jseq, jcomp0, jinc0; int jcap, seco;
	u64 *vq; u8 *vb; int vn; };
/* --- disco --- */
static int64_t arch_r(void *c, void *b, int64_t n, int64_t o){ return pread((int)(intptr_t)c,b,n,o); }
static int64_t arch_w(void *c, const void *b, int64_t n, int64_t o){ return pwrite((int)(intptr_t)c,b,n,o); }
static int arch_s(void *c){ int f=(int)(intptr_t)c;
#ifdef DKIOCSYNCHRONIZECACHE
	if(!ioctl(f,DKIOCSYNCHRONIZECACHE)) return 0;
#endif
	return fsync(f); }
static int d_r(flyvol *v, void *b, s64 n, s64 o){ __sync_add_and_fetch(&v->cnt.reads,1); __sync_add_and_fetch(&v->cnt.rbytes,n); s64 h=0; while(h<n){ errno=0; s64 r=v->k.pread(v->k.ctx,(char*)b+h,n-h,o+h); if(r<=0) return errno?errno:EIO; h+=r; } return 0; }
static int d_w(flyvol *v, const void *b, s64 n, s64 o){ if(!v->rw) return EROFS; __sync_add_and_fetch(&v->cnt.writes,1); __sync_add_and_fetch(&v->cnt.wbytes,n); s64 h=0; while(h<n){ errno=0; s64 r=v->k.pwrite(v->k.ctx,(const char*)b+h,n-h,o+h); if(r<=0) return errno?errno:EIO; h+=r; } return 0; }
static int barrera(flyvol *v){ return v->k.sync&&v->k.sync(v->k.ctx)?EIO:0; }
static int tiene(flyvol *v, u32 ro){ return (v->ro&ro)!=0; }
/* --- bloques de control en memoria. Un bloque pedido vale hasta el final de la operación: solo se tiran al terminar (U) --- */
static bl *hay(flyvol *v, u64 n){ bl *b=v->t[n%NT]; while(b&&b->n!=n) b=b->sig; if(b) b->uso=++v->reloj; return b; }
static bl *pon_b(flyvol *v, u64 n){ bl *b=calloc(1,sizeof *b); if(!b) return NULL; if(posix_memalign((void**)&b->d,v->bs<4096?512:4096,v->bs)){ free(b); return NULL; } b->n=n; b->uso=++v->reloj; b->sig=v->t[n%NT]; v->t[n%NT]=b; v->nb++; return b; }
static void quita_b(flyvol *v, u64 n){ for(bl **p=&v->t[n%NT];*p;p=&(*p)->sig) if((*p)->n==n){ bl *b=*p; *p=b->sig; if(b->suc) v->ns--; free(b->d); free(b); v->nb--; return; } }
static bl *lee(flyvol *v, u64 n){ bl *b=hay(v,n); if(b) return b; if(n>=v->bloques) return NULL; if(!(b=pon_b(v,n))) return NULL; if(d_r(v,b->d,v->bs,(s64)n*v->bs)){ quita_b(v,n); return NULL; } return b; }
static bl *cero_b(flyvol *v, u64 n){ bl *b=hay(v,n); if(!b) b=pon_b(v,n); if(b){ memset(b->d,0,v->bs); b->visto=1; } return b; }
static void sucia(flyvol *v, bl *b){ if(!b->suc){ b->suc=1; v->ns++; } }
/* --- grupos --- */
static u64 g_ini(flyvol *v, u32 g){ return v->pri+(u64)g*v->bpg; }
static u32 g_tam(flyvol *v, u32 g){ u64 q=v->bloques-g_ini(v,g); return q<v->bpg?(u32)q:v->bpg; }
static int potencia(u32 g, u32 b){ while(g>1&&g%b==0) g/=b; return g==1; }
static int con_super(flyvol *v, u32 g){ if(!g) return 1; if(v->compat&C_SPARSE2) return g==g4(v->sb+S_COPIAS)||g==g4(v->sb+S_COPIAS+4); return !tiene(v,R_SPARSE)||g==1||potencia(g,3)||potencia(g,5)||potencia(g,7); }
static u8 *ficha_g(flyvol *v, u32 g, bl **q){ u32 por=v->bs/v->dsz, i=g/por; u64 n=v->pri+1+i; if((v->incompat&I_METABG)&&i>=g4(v->sb+S_METABG)) n=g_ini(v,i*por)+con_super(v,i*por); bl *b=lee(v,n); if(q) *q=b; return b?b->d+(g%por)*v->dsz:NULL; }
static u64 g_dir(flyvol *v, const u8 *d, int o){ return g4(d+o)|(v->dsz>=64?(u64)g4(d+o+32)<<32:0); }
static u32 g_num(flyvol *v, const u8 *d, int o, int oh){ return g2(d+o)|(v->dsz>=64?g2(d+oh)<<16:0); }
static void g_pon(flyvol *v, u8 *d, int o, int oh, u32 x){ p2(d+o,x); if(v->dsz>=64) p2(d+oh,x>>16); }
static void toca_g(flyvol *v, u32 g){ if(!v->g[g].gs){ v->g[g].gs=1; v->gl[v->ngl++]=g; } }
static void marca_bits(u8 *m, u32 a, u32 z){ while(a<z&&(a&7)){ m[a>>3]|=1<<(a&7); a++; } if(z-a>=8&&a<z){ memset(m+(a>>3),0xff,(z-a)>>3); a+=(z-a)&~7u; } for(;a<z;a++) m[a>>3]|=1<<(a&7); }
static void borra_bits(u8 *m, u32 a, u32 z){ while(a<z&&(a&7)){ m[a>>3]&=~(1<<(a&7)); a++; } if(z-a>=8&&a<z){ memset(m+(a>>3),0,(z-a)>>3); a+=(z-a)&~7u; } for(;a<z;a++) m[a>>3]&=~(1<<(a&7)); }
/* Mapa de bloques o de fichas del grupo. Si el disco dice que está «sin hacer», se hace aquí. */
static bl *mapa_g(flyvol *v, u32 g, int fichas)
{
	bl *q; u8 *d=ficha_g(v,g,&q); if(!d) return NULL; u64 n=g_dir(v,d,fichas?4:0); if(n<v->pri||n>=v->bloques) return NULL; int sin=(v->ro&(R_CRC|R_GDTCRC))&&(g2(d+18)&(fichas?GR_ISIN:GR_BSIN)); bl *b=hay(v,n); if(b&&b->visto) return b;
	if(sin){ if(!(b=cero_b(v,n))) return NULL; if(fichas) marca_bits(b->d,v->ipg,v->bs*8);
		else { u32 m=0; int cs=con_super(v,g); u32 por=v->bs/v->dsz, mb=g/por; if((v->incompat&I_METABG)&&mb>=g4(v->sb+S_METABG)){ m=cs; if(g%por==0||g%por==1||g%por==por-1) m++; } else if(cs) m=1+((v->incompat&I_METABG)?g4(v->sb+S_METABG):(v->ng+por-1)/por)+g2(v->sb+S_RGDT);
			marca_bits(b->d,0,m); u64 a=g_ini(v,g), z=a+g_tam(v,g), x[2]={g_dir(v,d,0),g_dir(v,d,4)}, t=g_dir(v,d,8); for(int i=0;i<2;i++) if(x[i]>=a&&x[i]<z) marca_bits(b->d,x[i]-a,x[i]-a+1); u64 te=t+((u64)v->ipg*v->isz+v->bs-1)/v->bs; if(t<a) t=a; if(te>z) te=z; if(t<te) marca_bits(b->d,t-a,te-a); marca_bits(b->d,z-a,v->bs*8); }
		return b; }
	if(!(b=lee(v,n))) return NULL; if(v->crcs){ u32 c=crc(v->semilla,b->d,fichas?v->ipg/8:v->bpg/8), h=g2(d+(fichas?26:24))|(v->dsz>=64?g2(d+(fichas?58:56))<<16:0); if((v->dsz>=64?c:c&0xffff)!=h) return NULL; } b->visto=1; return b;
}
static u64 sb_libres(flyvol *v){ return g4(v->sb+S_LIBRES)|((v->incompat&I_64)?(u64)g4(v->sb+S_LIBRESH)<<32:0); }
static void sb_suma(flyvol *v, s64 x){ u64 n=sb_libres(v)+x; p4(v->sb+S_LIBRES,(u32)n); if(v->incompat&I_64) p4(v->sb+S_LIBRESH,n>>32); sucia(v,v->sbl); }
static u64 quedan(flyvol *v){ u64 l=sb_libres(v), q=v->res+v->pend; return l>q?l-q:0; }
static u8 *ov(flyvol *v, u32 g){ if(!v->g[g].ov) v->g[g].ov=calloc(1,v->bs); return v->g[g].ov; }
static void en_grupos(flyvol *v, u64 p, u64 n, void (*f)(flyvol*,u32,u32,u32,void*), void *x){ while(n){ u32 g=(u32)((p-v->pri)/v->bpg), i=(u32)((p-v->pri)%v->bpg); u64 l=v->bpg-i; if(l>n) l=n; f(v,g,i,i+(u32)l,x); p+=l; n-=l; } }
static void f_ov(flyvol *v, u32 g, u32 a, u32 z, void *x){ u8 *o=ov(v,g); if(!o) return; if(x) marca_bits(o,a,z); else borra_bits(o,a,z); }
static void f_disco(flyvol *v, u32 g, u32 a, u32 z, void *x)
{ bl *q, *b=mapa_g(v,g,0); u8 *d=ficha_g(v,g,&q); if(!b||!d){ v->fallo=EIO; return; } if(x) marca_bits(b->d,a,z); else borra_bits(b->d,a,z); sucia(v,b); p2(d+18,g2(d+18)&~GR_BSIN); u32 l=g_num(v,d,12,44); g_pon(v,d,12,44,x?l-(z-a):l+(z-a)); sucia(v,q); v->g[g].bs=1; toca_g(v,g); }
static void pendiente(flyvol *v, u64 p, u64 n){ v->pend+=n; if(v->npl>v->vl&&v->pl[v->npl-1].p+v->pl[v->npl-1].n==p){ v->pl[v->npl-1].n+=n; return; } if(v->npl==v->cpl){ v->cpl=v->cpl?v->cpl*2:256; v->pl=realloc(v->pl,v->cpl*sizeof *v->pl); } v->pl[v->npl].p=p; v->pl[v->npl++].n=n; }
static void fija(flyvol *v, u64 p, u64 n){ en_grupos(v,p,n,f_disco,v); en_grupos(v,p,n,f_ov,NULL); v->res-=n; sb_suma(v,-(s64)n); }      /* de reservado a constar */
static void afloja(flyvol *v, u64 p, u64 n){ en_grupos(v,p,n,f_disco,NULL); en_grupos(v,p,n,f_ov,v); v->res+=n; sb_suma(v,n); }              /* al revés */
static void libera(flyvol *v, u64 p, u64 n){ en_grupos(v,p,n,f_disco,NULL); en_grupos(v,p,n,f_ov,v); sb_suma(v,n); pendiente(v,p,n); }
static void suelta_r(flyvol *v, u64 p, u64 n, int ya){ v->res-=n; if(ya) en_grupos(v,p,n,f_ov,NULL); else pendiente(v,p,n); }
/* --- buscar sitio --- */
static u64 pal(const u8 *m, const u8 *o, u32 i){ u64 x=g4(m+i)|(u64)g4(m+i+4)<<32; if(o) x|=g4(o+i)|(u64)g4(o+i+4)<<32; return x; }
static u32 sigue(const u8 *m, const u8 *o, u32 i, u32 z, int ocupado)      /* primer bit libre (u ocupado) desde i */
{ while(i<z){ u64 x=pal(m,o,(i>>6)*8); if(!ocupado) x=~x; x>>=i&63; if(x){ i+=__builtin_ctzll(x); return i<z?i:z; } i=(i|63)+1; } return z; }
/* Reserva hasta «n» bloques seguidos lo más cerca posible de «meta»; prefiere un hueco donde quepan todos. */
static int reserva(flyvol *v, u64 meta, u32 n, int margen, u64 *p, u32 *l)
{
	u64 q=quedan(v); if(q<=(u64)margen) return ENOSPC; if(n>q-margen) n=(u32)(q-margen); if(n>v->bpg-v->bpg/8) n=v->bpg-v->bpg/8; if(meta<v->pri||meta>=v->bloques) meta=v->pri;
	u32 g0=(u32)((meta-v->pri)/v->bpg), i0=(u32)((meta-v->pri)%v->bpg); u64 mp=0; u32 ml=0, vistos=0;
	for(u32 k=0;k<=v->ng;k++){ u32 g=(g0+k)%v->ng, z=g_tam(v,g), i=k?0:i0; if(k==v->ng) z=i0; u8 *d=ficha_g(v,g,NULL); if(!d) return EIO; u32 lg=g_num(v,d,12,44); if(!lg||(lg<n&&lg<=ml)) continue; bl *b=mapa_g(v,g,0); if(!b) return EIO; u8 *o=v->g[g].ov;
		if(!k&&i<z){ u32 e=sigue(b->d,o,i,z,1); if(e>i){ u32 c=e-i; if(c>=n||c>=256||(c*4>=n)){ mp=g_ini(v,g)+i; ml=c>n?n:c; goto listo; } } }      /* justo detrás de lo anterior */
		while(i<z){ i=sigue(b->d,o,i,z,0); if(i>=z) break; u32 e=sigue(b->d,o,i,z,1); if(e-i>ml){ ml=e-i; mp=g_ini(v,g)+i; if(ml>=n){ ml=n; goto listo; } } i=e; }
		if(++vistos>=64&&ml>=n/8+1) break; }
	if(!ml) return ENOSPC; if(ml>n) ml=n;
listo:	en_grupos(v,mp,ml,f_ov,v); v->res+=ml; *p=mp; *l=ml; return 0;
}
/* --- fichas de fichero --- */
static bl *tabla(flyvol *v, u32 ino, u32 *o){ u32 g=(ino-1)/v->ipg, i=(ino-1)%v->ipg; if(!ino||g>=v->ng) return NULL; u8 *d=ficha_g(v,g,NULL); if(!d) return NULL; u64 x=(u64)i*v->isz; *o=x%v->bs; return lee(v,g_dir(v,d,8)+x/v->bs); }
static u32 sem(flyvol *v, nodo *d){ return crc4(crc4(v->semilla,d->ino),g4(d->r+F_GEN)); }
static int extra(flyvol *v, const u8 *r, int o){ return v->isz>128&&o+4<=128+(int)g2(r+F_EXTRA); }
static u32 crc_f(flyvol *v, nodo *d, u8 *r){ u32 a=g2(r+F_CRC), b=v->isz>128?g2(r+F_CRCH):0; int alto=extra(v,r,F_EXTRA); p2(r+F_CRC,0); if(alto) p2(r+F_CRCH,0); u32 c=crc(sem(v,d),r,v->isz); p2(r+F_CRC,a); if(alto) p2(r+F_CRCH,b); return alto?c:c&0xffff; }
static int modo(nodo *d){ return g2(d->r)&0xF000; }
static int es_dir(nodo *d){ return modo(d)==S_IFDIR; }
static int es_fic(nodo *d){ return modo(d)==S_IFREG; }
static int por_tramos(nodo *d){ return (g4(d->r+F_BAND)&B_TRAMOS)!=0; }
static u64 acl(flyvol *v, nodo *d){ return g4(d->r+F_ACL)|((v->incompat&I_64)?(u64)g2(d->r+F_ACLH)<<32:0); }
static int corto(flyvol *v, nodo *d){ return modo(d)==S_IFLNK&&d->tam<60&&!por_tramos(d)&&g4(d->r+F_BLOQ)==(acl(v,d)?v->bs/512:0); }
static nodo *tengo(flyvol *v, u32 ino){ nodo *d=v->nd[ino%NN]; while(d&&d->ino!=ino) d=d->sig; if(d) d->uso=++v->reloj; return d; }
static nodo *pon_n(flyvol *v, u32 ino){ nodo *d=calloc(1,sizeof *d); if(!d) return NULL; if(!(d->r=calloc(1,v->isz))){ free(d); return NULL; } d->ino=ino; d->uso=++v->reloj; d->sig=v->nd[ino%NN]; v->nd[ino%NN]=d; v->nn++; return d; }
static void quita_n(flyvol *v, u32 ino){ for(nodo **p=&v->nd[ino%NN];*p;p=&(*p)->sig) if((*p)->ino==ino){ nodo *d=*p; *p=d->sig; v->vuelo-=d->vuelo; free(d->r); free(d->t); free(d->a); free(d); v->nn--; return; } }
static nodo *coge(flyvol *v, u32 ino, int *e)
{
	nodo *d=tengo(v,ino); if(d) return d; u32 o; bl *b=tabla(v,ino,&o); if(!b){ *e=ino&&(ino-1)/v->ipg<v->ng?EIO:ESTALE; return NULL; } if(!(d=pon_n(v,ino))){ *e=ENOMEM; return NULL; } memcpy(d->r,b->d+o,v->isz);
	if(!g2(d->r+F_ENLACES)||!g2(d->r)){ quita_n(v,ino); *e=ESTALE; return NULL; }
	if(v->crcs){ u32 h=g2(d->r+F_CRC)|(extra(v,d->r,F_EXTRA)?g2(d->r+F_CRCH)<<16:0); if(crc_f(v,d,d->r)!=h){ quita_n(v,ino); *e=EIO; return NULL; } }
	d->tam=g4(d->r+F_TAM); if(es_fic(d)||(es_dir(d)&&(v->incompat&I_GRANDIR))) d->tam|=(s64)((u64)g4(d->r+F_TAMH)<<32); if(d->tam<0||(es_dir(d)&&d->tam%v->bs)){ quita_n(v,ino); *e=EIO; return NULL; } return d;
}
/* --- lista de tramos --- */
static int sitio(nodo *d, u32 l){ int a=0, z=d->n; while(a<z){ int m=(a+z)/2; if((u64)d->t[m].l+d->t[m].n<=l) a=m+1; else z=m; } return a; }      /* primer tramo que acaba después de l */
static int hazhueco(nodo *d, int i){ if(d->n==d->cap){ int c=d->cap?d->cap*2:4; tr *t=realloc(d->t,c*sizeof *t); if(!t) return ENOMEM; d->t=t; d->cap=c; } memmove(d->t+i+1,d->t+i,(d->n-i)*sizeof *d->t); d->n++; return 0; }
static int mete(nodo *d, int i, tr x){ int e=hazhueco(d,i); if(!e) d->t[i]=x; return e; }
static int parte(nodo *d, u32 l)      /* deja un corte en l; devuelve el primer tramo que empieza en l o después */
{ int i=sitio(d,l); if(i<d->n&&d->t[i].l<l){ tr x=d->t[i]; u32 h=l-x.l; if(hazhueco(d,i+1)) return -1; d->t[i].n=h; x.l=l; x.p+=h; x.n-=h; d->t[i+1]=x; i++; } return i; }
static void une(nodo *d, int a, int z){ if(a<1) a=1; if(z>d->n-1) z=d->n-1; for(int i=z;i>=a;i--){ tr *x=&d->t[i-1], *y=&d->t[i]; if(x->k==y->k&&x->l+x->n==y->l&&x->p+x->n==y->p&&(u64)x->n+y->n<0x7fffffff){ x->n+=y->n; memmove(y,y+1,(d->n-i-1)*sizeof *y); d->n--; } } }
static int anade(nodo *d, u32 l, u32 n, u64 p, int k){ if(d->n){ tr *x=&d->t[d->n-1]; if((u64)x->l+x->n>l) return EIO; if(x->k==k&&x->l+x->n==l&&x->p+x->n==p&&x->n<0x3fffffff){ x->n+=n; return 0; } } return mete(d,d->n,(tr){p,l,n,k}); }
static int arbol(nodo *d, u64 k, u64 b){ if(d->na==d->ca){ int c=d->ca?d->ca*2:4; arb *a=realloc(d->a,c*sizeof *a); if(!a) return ENOMEM; d->a=a; d->ca=c; } d->a[d->na].k=k; d->a[d->na++].b=b; return 0; }
static int dentro(flyvol *v, u64 p, u64 n){ return p>v->pri&&p<v->bloques&&n<=v->bloques-p; }
#define CLAVE(nivel,i) ((u64)(nivel)<<56|(i))
static int carga_x(flyvol *v, nodo *d, const u8 *h, int nivel, u32 max, u32 *cu)
{
	u32 n=g2(h+2); if(g2(h)!=0xF30A||(int)g2(h+6)!=nivel||n>max||g2(h+4)>max||n>g2(h+4)) return EIO; int e=0;
	for(u32 i=0;i<n&&!e;i++){ const u8 *x=h+12+12*i; if(!nivel){ u32 l=g2(x+4), u=l>32768; if(u) l-=32768; u64 p=g4(x+8)|(u64)g2(x+6)<<32; if(!l||!dentro(v,p,l)||(u64)g4(x)+l>0xffffffffULL) return EIO; e=anade(d,g4(x),l,p,u?U_:W); }
		else { u64 p=g4(x+4)|(u64)g2(x+8)<<32; if(!dentro(v,p,1)) return EIO; bl *b=lee(v,p); if(!b) return EIO; u32 mx=(v->bs-12)/12; if(v->crcs&&!b->visto){ u32 q=g2(b->d+4); if(q>mx||crc(sem(v,d),b->d,12+12*q)!=g4(b->d+12+12*q)) return EIO; } b->visto=1; if((e=arbol(d,CLAVE(nivel-1,cu[nivel-1]++),p))) return e; e=carga_x(v,d,b->d,nivel-1,mx,cu); } }
	return e;
}
static int carga_i(flyvol *v, nodo *d, u64 p, int nivel, u64 i)      /* bloque de punteros número i de su nivel */
{ if(!dentro(v,p,1)) return EIO; bl *b=lee(v,p); if(!b) return EIO; b->visto=1; int e=arbol(d,CLAVE(nivel,i),p); u32 por=v->bs/4; for(u32 k=0;k<por&&!e;k++){ u64 x=g4(b->d+4*k); if(!x) continue; if(nivel==1){ u64 l=12+i*por+k; if(!dentro(v,x,1)||l>0xfffffffeULL) return EIO; e=anade(d,(u32)l,1,x,W); } else e=carga_i(v,d,x,nivel-1,i*por+k+1); } return e; }
static int carga(flyvol *v, nodo *d)
{
	if(d->cargado) return 0; if(!es_fic(d)&&!es_dir(d)&&!(modo(d)==S_IFLNK&&!corto(v,d))) return EINVAL; if(g4(d->r+F_BAND)&B_INCRUSTADO) return ENOTSUP; u8 *m=d->r+F_MAPA; int e=0; d->n=d->na=0;
	if(por_tramos(d)){ u32 cu[8]={0}; int pr=g2(m+6); e=pr>5?EIO:carga_x(v,d,m,pr,4,cu); }
	else { for(int i=0;i<12&&!e;i++) if(g4(m+4*i)){ if(!dentro(v,g4(m+4*i),1)) e=EIO; else e=anade(d,i,1,g4(m+4*i),W); } for(int k=1;k<=3&&!e;k++) if(g4(m+44+4*k)) e=carga_i(v,d,g4(m+44+4*k),k,0); }
	if(e){ d->n=d->na=0; return e; } d->cargado=1; return 0;
}
/* Cuántos bloques de árbol harían falta con los tramos de ahora, por lo alto */
static int precisa(flyvol *v, nodo *d)
{
	if(por_tramos(d)){ u64 m=2; for(int i=0;i<d->n;i++) m+=(d->t[i].n+32766)/32767; if(m<=4) return 0; u32 x=(v->bs-12)/12; u64 l=(m+x-1)/x, s=l; while(l>4){ l=(l+x-1)/x; s+=l; } return (int)s; }
	u32 por=v->bs/4; s64 u1=-1, u2=-1; int s=0, t3=0; for(int i=0;i<d->n;i++){ u64 z=(u64)d->t[i].l+d->t[i].n-1; if(z<12) continue; u64 a=d->t[i].l<12?0:d->t[i].l-12; s64 a1=a/por, z1=(z-12)/por; if(a1<=u1) a1=u1+1; if(z1>=a1){ s+=z1-a1+1; u1=z1; } if(z1>=1){ s64 b1=a/por; if(b1<1) b1=1; s64 a2=(b1-1)/por, z2=(z1-1)/por; if(a2<=u2) a2=u2+1; if(z2>=a2){ s+=z2-a2+1; u2=z2; } if(z2>=1) t3=1; } } return s+t3;
}
static int asegura(flyvol *v, nodo *d){ int q=precisa(v,d); while(d->na<q){ u64 p; u32 n; int e=reserva(v,g_ini(v,(d->ino-1)/v->ipg),1,0,&p,&n); if(e) return e; if((e=arbol(d,SUELTO,p))) return e; } return 0; }
/* Bloque del árbol para esa posición: el que ya tenía, uno que sobre o uno de los reservados. «seco»: solo apunta cuáles se quedan. */
static u64 del_arbol(flyvol *v, nodo *d, u64 k, u8 *us)
{ int s=-1; for(int i=0;i<d->na;i++){ if(d->a[i].k==k){ us[i]=1; return d->a[i].b; } if(d->a[i].k==SOBRA||(d->a[i].k==SUELTO&&s<0)) s=i; } if(v->seco) return 1; if(s<0) return 0; if(d->a[s].k==SUELTO) fija(v,d->a[s].b,1); d->a[s].k=k; us[s]=1; quita_b(v,d->a[s].b); return d->a[s].b; }
static int guarda_b(flyvol *v, u64 p, const u8 *x, u64 *sale){ if(!p) return ENOSPC; if(sale) *sale=p; if(v->seco) return 0; bl *b=hay(v,p); if(!b||memcmp(b->d,x,v->bs)){ if(!b) b=pon_b(v,p); if(!b) return ENOMEM; memcpy(b->d,x,v->bs); sucia(v,b); } b->visto=1; return 0; }
static int cod_x(flyvol *v, nodo *d, u8 *us)      /* escribe los tramos que constan en forma de árbol de ext4 */
{
	int m=0, c=0, e=0; u8 *x=NULL, *t=malloc(v->bs); if(!t) return ENOMEM;
	for(int i=0;i<d->n;i++){ int k=d->t[i].k; if(k>=D_) continue; k=k!=W; u32 l=d->t[i].l, n=d->t[i].n, tp=k?32767:32768; u64 p=d->t[i].p;
		while(n){ if(m){ u8 *y=x+12*(m-1); u32 yn=g2(y+4), yk=yn>32768; if(yk) yn-=32768; if((int)yk==k&&g4(y)+yn==l&&(g4(y+8)|(u64)g2(y+6)<<32)+yn==p&&yn<tp){ u32 q=tp-yn; if(q>n) q=n; p2(y+4,yn+q+(k?32768:0)); l+=q; p+=q; n-=q; continue; } }
			if(m==c){ c=c?c*2:64; u8 *z=realloc(x,12*c); if(!z){ free(x); free(t); return ENOMEM; } x=z; } u8 *y=x+12*m++; u32 q=n>tp?tp:n; p4(y,l); p2(y+4,q+(k?32768:0)); p2(y+6,p>>32); p4(y+8,(u32)p); l+=q; p+=q; n-=q; } }
	u8 *h=d->r+F_MAPA; int nivel=0; u32 por=(v->bs-12)/12;
	while(m>4&&!e){ int hs=(m+por-1)/por; u8 *up=calloc(hs,12); if(!up){ e=ENOMEM; break; }
		for(int i=0;i<hs&&!e;i++){ int n=m-i*por>por?por:m-i*por; memset(t,0,v->bs); p2(t,0xF30A); p2(t+2,n); p2(t+4,por); p2(t+6,nivel); memcpy(t+12,x+12*i*por,12*n); if(v->crcs) p4(t+12+12*por,crc(sem(v,d),t,12+12*por)); u64 p=0; e=guarda_b(v,del_arbol(v,d,CLAVE(nivel,i),us),t,&p); u8 *y=up+12*i; memcpy(y,x+12*i*por,4); p4(y+4,(u32)p); p2(y+8,p>>32); }
		free(x); x=up; m=hs; nivel++; }
	if(!e){ memset(h,0,60); p2(h,0xF30A); p2(h+2,m); p2(h+4,4); p2(h+6,nivel); if(m) memcpy(h+12,x,12*m); } free(x); free(t); return e;
}
typedef struct { nodo *d; u8 *us, *t[4]; s64 ab[4]; int e; } ci;      /* un bloque de punteros abierto por nivel */
static void cierra(flyvol *v, ci *c, int k)
{ s64 i=c->ab[k], q; if(i<0||c->e) return; u64 p=0; if((c->e=guarda_b(v,del_arbol(v,c->d,CLAVE(k,i),c->us),c->t[k],&p))) return; if(!i) p4(c->d->r+F_MAPA+44+4*k,(u32)p); else { q=(i-1)/(v->bs/4); if(c->ab[k+1]!=q){ cierra(v,c,k+1); c->ab[k+1]=q; } p4(c->t[k+1]+4*((i-1)%(v->bs/4)),(u32)p); } memset(c->t[k],0,v->bs); c->ab[k]=-1; }
static int cod_i(flyvol *v, nodo *d, u8 *us)      /* lo mismo, a la manera de ext2 y ext3 */
{
	u32 por=v->bs/4; u8 *h=d->r+F_MAPA; ci c={d,us,{0},{-1,-1,-1,-1},0}; for(int k=1;k<4;k++) if(!(c.t[k]=calloc(1,v->bs))) c.e=ENOMEM; if(!c.e) memset(h,0,60);
	for(int i=0;i<d->n&&!c.e;i++) if(d->t[i].k<D_) for(u32 j=0;j<d->t[i].n&&!c.e;j++){ u32 l=d->t[i].l+j, p=(u32)(d->t[i].p+j); if(l<12){ p4(h+4*l,p); continue; } s64 q=(l-12)/por; if(q!=c.ab[1]){ cierra(v,&c,1); c.ab[1]=q; } p4(c.t[1]+4*((l-12)%por),p); }
	for(int k=1;k<4;k++) cierra(v,&c,k); for(int k=1;k<4;k++) free(c.t[k]); return c.e;
}
static int codifica(flyvol *v, nodo *d)      /* de la ficha en memoria al bloque de la tabla */
{
	u8 *r=d->r; int e=0; u32 o; if(!d->suc) return 0;
	if(d->cargado&&d->tsuc){ u8 *us=calloc(d->na+1,1); if(!us) return ENOMEM; if(d->na){ v->seco=1; e=por_tramos(d)?cod_x(v,d,us):cod_i(v,d,us); v->seco=0; if(e){ free(us); return e; } for(int i=0;i<d->na;i++) if(!us[i]&&d->a[i].k!=SUELTO) d->a[i].k=SOBRA; memset(us,0,d->na); }
		e=por_tramos(d)?cod_x(v,d,us):cod_i(v,d,us); int j=0; for(int i=0;i<d->na;i++){ if(d->a[i].k!=SUELTO&&!us[i]){ quita_b(v,d->a[i].b); libera(v,d->a[i].b,1); } else { us[j]=us[i]; d->a[j++]=d->a[i]; } } d->na=j; free(us); if(e) return e; d->tsuc=0; }
	if(d->cargado){ u64 s=0; for(int i=0;i<d->n;i++) if(d->t[i].k<D_) s+=d->t[i].n; for(int i=0;i<d->na;i++) s+=d->a[i].k!=SUELTO; if(acl(v,d)) s++; s*=v->bs/512; u32 b=g4(r+F_BAND)&~B_ENORME; if(s>>32&&(v->ro&8)){ if(s>>48){ b|=B_ENORME; s/=v->bs/512; } p2(r+F_BLOQH,s>>32); } else if(v->ro&8) p2(r+F_BLOQH,0); p4(r+F_BLOQ,(u32)s); p4(r+F_BAND,b); }
	p4(r+F_TAM,(u32)d->tam); if(es_fic(d)||(es_dir(d)&&(v->incompat&I_GRANDIR))) p4(r+F_TAMH,d->tam>>32); bl *b=tabla(v,d->ino,&o); if(!b) return EIO;
	if(v->crcs){ u32 c=crc_f(v,d,r); p2(r+F_CRC,c); if(extra(v,r,F_EXTRA)) p2(r+F_CRCH,c>>16); } if(memcmp(b->d+o,r,v->isz)){ memcpy(b->d+o,r,v->isz); sucia(v,b); } d->suc=0; return 0;
}
static int fichas(flyvol *v){ int r=0; for(int i=0;i<NN;i++) for(nodo *d=v->nd[i];d;d=d->sig) if(d->suc){ int e=codifica(v,d); if(e) r=e; } return r; }
static void sumas(flyvol *v)      /* las sumas de control que faltan, una sola vez por grupo de cambios */
{
	for(int i=0;i<v->ngl;i++){ u32 g=v->gl[i]; grupo *x=&v->g[g]; bl *q; u8 *d=ficha_g(v,g,&q); if(!d){ v->fallo=EIO; continue; }
		if(v->crcs){ for(int k=0;k<2;k++) if(k?x->is:x->bs){ bl *b=mapa_g(v,g,k); if(!b){ v->fallo=EIO; continue; } u32 c=crc(v->semilla,b->d,k?v->ipg/8:v->bpg/8); p2(d+(k?26:24),c); if(v->dsz>=64) p2(d+(k?58:56),c>>16); } p2(d+30,0); p2(d+30,crc(crc4(v->semilla,g),d,v->dsz)); }
		else if(tiene(v,R_GDTCRC)){ u8 n[4]; p4(n,g); u32 c=crc16(crc16(crc16(0xffff,v->sb+S_UUID,16),n,4),d,30); if(v->dsz>32) c=crc16(c,d+32,v->dsz-32); p2(d+30,c); }
		sucia(v,q); x->bs=x->is=x->gs=0; }
	v->ngl=0; if(v->crcs) p4(v->sb+S_CRC,crc(~0u,v->sb,S_CRC));
}
/* --- diario (formato jbd2, números al revés) --- */
#define JM 0xC03B3998u
enum { J_TIPO=4, J_SEQ=8, J_BS=12, J_MAX=16, J_PRI=20, J_NSEQ=24, J_INI=28, J_COMPAT=36, J_INC=40, J_RO=44, J_UUID=48, J_TCRC=80, J_NRAP=84, J_CRC=252 };
enum { JI_REV=1, JI_64=2, JI_ASIN=4, JI_V2=8, JI_V3=16, JI_RAP=32 };
static int jio(flyvol *v, int esc, void *b, u32 l, u32 n){ nodo *d=v->jn; while(n){ int i=sitio(d,l); if(i>=d->n||d->t[i].l>l||d->t[i].k!=W) return EIO; u32 h=l-d->t[i].l, c=d->t[i].n-h; if(c>n) c=n; s64 o=(s64)(d->t[i].p+h)*v->bs; int e=esc?d_w(v,b,(s64)c*v->bs,o):d_r(v,b,(s64)c*v->bs,o); if(e) return e; b=(u8*)b+(size_t)c*v->bs; l+=c; n-=c; } return 0; }
static int jcirc(flyvol *v, u8 *b, u32 pos, u32 n){ u32 a=v->jfin-pos; if(a>n) a=n; int e=jio(v,1,b,pos,a); if(!e&&n>a) e=jio(v,1,b+(size_t)a*v->bs,v->jpri,n-a); return e; }
static u32 jsuma(const u8 *j){ u8 t[1024]; memcpy(t,j,1024); P4(t+J_CRC,0); return crc(~0u,t,1024); }
static int jcabeza(flyvol *v, u32 ini, u32 seq, int final){ u8 *j=v->jsb; P4(j+J_INI,ini); P4(j+J_NSEQ,seq); u32 c=v->jcomp0, i=v->jinc0; if(!final){ c&=~1u; i=(i&~(JI_V2|JI_ASIN|JI_RAP))|JI_V3|((v->incompat&I_64)?JI_64:0); } P4(j+J_COMPAT,c); P4(j+J_INC,i); if(i&(JI_V2|JI_V3)){ j[J_TCRC]=4; P4(j+J_CRC,jsuma(j)); } else { j[J_TCRC]=0; P4(j+J_CRC,0); } return jio(v,1,j,0,1); }
static u32 jsem(const u8 *j){ return crc(~0u,j+J_UUID,16); }
/* Escribe la transacción entera a continuación de la anterior y después apunta a ella. */
static int jescribe(flyvol *v, u64 *q, u8 *dat, int n)
{
	u32 bs=v->bs, por=(bs-12-4-16)/16, nd=(n+por-1)/por, tot=nd+n+1, s=jsem(v->jsb), seq=v->jseq, w=0; u8 *b; if(posix_memalign((void**)&b,4096,(size_t)tot*bs)) return ENOMEM; int e;
	for(int i=0;i<n;){ u8 *c=b+(size_t)w++*bs; memset(c,0,bs); P4(c,JM); P4(c+4,1); P4(c+8,seq); u8 *t=c+12; for(u32 k=0;k<por&&i<n;k++,i++){ u8 *x=b+(size_t)w++*bs; memcpy(x,dat+(size_t)i*bs,bs); u32 f=k?2:0; if(G4(x)==JM){ P4(x,0); f|=1; } if(k==por-1||i==n-1) f|=8; u8 sq[4]; P4(sq,seq); P4(t,(u32)q[i]); P4(t+4,f); P4(t+8,q[i]>>32); P4(t+12,crc(crc(s,sq,4),x,bs)); t+=16; if(!k){ memcpy(t,v->jsb+J_UUID,16); t+=16; } } P4(c+bs-4,crc(s,c,bs)); }
	u8 *c=b+(size_t)w++*bs; memset(c,0,bs); P4(c,JM); P4(c+4,2); P4(c+8,seq); time_t a=time(NULL); P4(c+48,(u64)a>>32); P4(c+52,(u32)a); P4(c+16,crc(s,c,bs));
	e=jcirc(v,b,v->jpos,tot); free(b); if(!e) e=barrera(v); if(!e) e=jcabeza(v,v->jpos,seq,0); if(!e) e=barrera(v); if(e) return e;
	v->jpos+=tot; if(v->jpos>=v->jfin) v->jpos-=v->jfin-v->jpri; v->jseq+=2; /* así, quien repase la anterior no sigue con esta si quedó a medias */ return 0;
}
/* Repasa el diario de un disco que no se cerró bien. «aplica» recibe cada bloque en orden. */
typedef struct { u64 b; u32 s; } anul; static int s32_menor(u32 a, u32 b){ return (int32_t)(a-b)<0; }
static int jrepasa(flyvol *v, int (*aplica)(flyvol*,u64,const u8*), int *nap)
{
	u8 *j=v->jsb; u32 bs=v->bs, ini=G4(j+J_INI), s0=G4(j+J_NSEQ), inc=G4(j+J_INC), fin=s0, sm=jsem(j); int v3=inc&JI_V3, v2=inc&JI_V2, alto=inc&JI_64, tt=v3?16:(v2?10:8)+(alto?4:0), cola=v2||v3?4:0, e=0; *nap=0; if(!ini) return 0; if(ini<v->jpri||ini>=v->jfin) return EIO;
	u8 *b=malloc(bs), *x=malloc(bs); anul *an=NULL; int na=0; if(!b||!x){ free(b); free(x); return ENOMEM; }
	#define SIG(p) ((p)+1>=v->jfin?v->jpri:(p)+1)
	for(int vuelta=0;vuelta<2&&!e;vuelta++){ u32 p=ini, s=s0, dado=0;
		for(;;){ if(vuelta&&s==fin) break; if(dado++>v->jfin||jio(v,0,b,p,1)||G4(b)!=JM||G4(b+8)!=s) break; u32 t=G4(b+4); p=SIG(p);
			if(t==1){ if(cola){ u32 c=G4(b+bs-4); P4(b+bs-4,0); if(crc(sm,b,bs)!=c) break; } int mal=0; for(u32 o=12;o+tt<=bs-cola;){ u8 *g=b+o; u32 f=v3?G4(g+4):((u32)g[6]<<8|g[7]); u64 q=G4(g)|(alto?(u64)G4(g+8)<<32:0); o+=tt; if(!(f&2)) o+=16; dado++;
					if(vuelta||v3||v2){ if((e=jio(v,0,x,p,1))) break; u8 sq[4]; P4(sq,s); u32 c=crc(crc(sm,sq,4),x,bs); if((v3&&c!=G4(g+12))||(v2&&(c&0xffff)!=((u32)g[4]<<8|g[5]))) mal=1; if(vuelta&&!mal){ if(f&1) P4(x,JM); int an_=0; for(int k=0;k<na;k++) if(an[k].b==q&&(s32_menor(s,an[k].s)||an[k].s==s)) an_=1; if(!an_){ if(q>=v->bloques){ e=EIO; break; } if((e=aplica(v,q,x))) break; (*nap)++; } } }
					p=SIG(p); if(f&8) break; }
				if(mal||e) break; }
			else if(t==2){ if(cola){ u32 c=G4(b+16); P4(b+16,0); if(crc(sm,b,bs)!=c) break; } s++; if(!vuelta) fin=s; }
			else if(t==5){ if(cola){ u32 c=G4(b+bs-4); P4(b+bs-4,0); if(crc(sm,b,bs)!=c) break; } if(!vuelta){ u32 n=G4(b+12), z=alto?8:4; if(n>bs) break; for(u32 o=16;o+z<=n;o+=z){ if(!(na&255)){ anul *y=realloc(an,(na+256)*sizeof *an); if(!y){ e=ENOMEM; break; } an=y; } an[na].b=alto?(u64)G4(b+o)<<32|G4(b+o+4):G4(b+o); an[na++].s=s; } } }
			else break; }
		if(!vuelta){ int k=0; for(int i=0;i<na;i++) if(s32_menor(an[i].s,fin)) an[k++]=an[i]; na=k; } }      /* lo que anuló una transacción sin terminar no cuenta */
	v->jseq=fin+2; free(b); free(x); free(an); return e;
}
static int ap_mem(flyvol *v, u64 n, const u8 *x){ bl *b=hay(v,n); if(!b) b=pon_b(v,n); if(!b) return ENOMEM; memcpy(b->d,x,v->bs); b->fijo=1; b->visto=0; return 0; }
static int ap_disco(flyvol *v, u64 n, const u8 *x){ quita_b(v,n); return d_w(v,x,v->bs,(s64)n*v->bs); }
/* --- sacar lo pendiente al disco --- */
static int sb_directo(flyvol *v, u8 *b){ if(v->crcs) p4(b+v->tope+S_CRC,crc(~0u,b+v->tope,S_CRC)); return d_w(v,b,v->bs,(s64)v->sbl->n*v->bs); }
static int por_n(const void *a, const void *b){ u64 x=(*(bl*const*)a)->n, y=(*(bl*const*)b)->n; return x<y?-1:x>y; }
static int pon(flyvol *v)      /* sin el cerrojo: trabaja sobre la copia */
{
	int e=barrera(v), bs=v->bs, n=v->vn, dia=v->jcap>0; if(e) return e;
	if(!v->endisco){ u8 *s=v->sb0+v->tope; if(dia){ if((e=jcabeza(v,0,v->jseq,0))) return e; p4(s+S_INCOMPAT,g4(s+S_INCOMPAT)|I_RECUPERA); } else p2(s+S_ESTADO,g2(s+S_ESTADO)&~1); if((e=sb_directo(v,v->sb0))||(e=barrera(v))) return e; v->endisco=1; }
	int cabe=dia&&n<=v->jcap; if(cabe){ if((e=jescribe(v,v->vq,v->vb,n))) return e; }
	else if(dia){ u8 *s=v->sb0+v->tope; if((e=jcabeza(v,0,v->jseq,0))) return e; p2(s+S_ESTADO,g2(s+S_ESTADO)|2); if((e=sb_directo(v,v->sb0))||(e=barrera(v))) return e; }      /* no cabe: si hay un corte, que e2fsck lo repase todo */
	int k0=-1; for(int i=0;i<n&&!e;){ if(v->vq[i]==v->sbl->n&&!cabe){ k0=i++; continue; } int j=i+1; while(j<n&&v->vq[j]==v->vq[j-1]+1&&j-i<(1<<20)/bs&&(cabe||v->vq[j]!=v->sbl->n)) j++; e=d_w(v,v->vb+(size_t)i*bs,(s64)(j-i)*bs,(s64)v->vq[i]*bs); i=j; }
	if(!e) e=barrera(v); if(!e&&k0>=0){ e=d_w(v,v->vb+(size_t)k0*bs,bs,(s64)v->vq[k0]*bs); if(!e) e=barrera(v); } return e;
}
/* Con el cerrojo cogido: junta lo pendiente, lo suelta mientras se escribe y lo vuelve a coger. */
static int suelta(flyvol *v)
{
	while(v->volando) pthread_cond_wait(&v->cc,&v->m); if(v->fallo) return v->fallo; int e=fichas(v); if(e) return v->fallo=e; if(!v->ns&&!v->npl) return 0; sumas(v); if(v->fallo) return v->fallo;
	bl **x=malloc((v->ns+1)*sizeof *x); v->vq=malloc((v->ns+1)*sizeof *v->vq); v->vb=NULL; if(!x||!v->vq||posix_memalign((void**)&v->vb,4096,(size_t)(v->ns+1)*v->bs)){ free(x); free(v->vq); return ENOMEM; }
	int n=0, hs=0; if(v->ns) sucia(v,v->sbl); for(int i=0;i<NT;i++) for(bl *b=v->t[i];b;b=b->sig) if(b->suc) x[n++]=b; qsort(x,n,sizeof *x,por_n);
	for(int i=0;i<n;i++){ v->vq[i]=x[i]->n; memcpy(v->vb+(size_t)i*v->bs,x[i]->d,v->bs); x[i]->suc=0; x[i]->vue=1; if(x[i]==v->sbl) hs=i+1; } v->ns=0; v->vn=n; v->vl=v->npl; v->volando=1; free(x);
	pthread_mutex_unlock(&v->m); e=n?pon(v):0; if(!e&&hs) memcpy(v->sb0,v->vb+(size_t)(hs-1)*v->bs,v->bs); pthread_mutex_lock(&v->m);
	for(int i=0;i<n;i++){ bl *b=hay(v,v->vq[i]); if(b) b->vue=0; } if(e) v->fallo=e; else { for(int i=0;i<v->vl;i++){ en_grupos(v,v->pl[i].p,v->pl[i].n,f_ov,NULL); v->pend-=v->pl[i].n; } if(v->npl>v->vl) memmove(v->pl,v->pl+v->vl,(v->npl-v->vl)*sizeof *v->pl); v->npl-=v->vl; }
	v->vl=0; free(v->vq); free(v->vb); v->volando=0; pthread_cond_broadcast(&v->cc); return e;
}
static time_t ahora_m(void){ struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec; }
#define L(v) pthread_mutex_lock(&(v)->m)
static int por_uso(const void *a, const void *b){ u32 x=*(const u32*)a, y=*(const u32*)b; return x<y?-1:x>y; }
static int ocupada(nodo *d){ if(d->vuelo) return 1; for(int i=0;i<d->n;i++) if(d->t[i].k==V_||d->t[i].k==D_) return 1; return 0; }
static void asienta_n(flyvol *v, nodo *d);
static void recorta(flyvol *v)      /* que lo guardado en memoria no crezca sin fin */
{
	if(v->nn>NN){ u32 *u=malloc(v->nn*sizeof *u); if(!u) return; int n=0; for(int i=0;i<NN;i++) for(nodo *d=v->nd[i];d;d=d->sig) u[n++]=d->uso; qsort(u,n,sizeof *u,por_uso); u32 c=u[n/2]; free(u); for(int i=0;i<NN;i++) for(nodo *d=v->nd[i],*s;d;d=s){ s=d->sig; if(d->uso>c||ocupada(d)||d==v->jn) continue; asienta_n(v,d); if(codifica(v,d)) continue; quita_n(v,d->ino); } }
	int max=CACHE/v->bs; if(v->nb>max&&!v->rec){ u32 *u=malloc(v->nb*sizeof *u); if(!u) return; int n=0; for(int i=0;i<NT;i++) for(bl *b=v->t[i];b;b=b->sig) u[n++]=b->uso; qsort(u,n,sizeof *u,por_uso); u32 c=u[n/2]; free(u); for(int i=0;i<NT;i++) for(bl **p=&v->t[i];*p;){ bl *b=*p; if(b->uso>c||b->suc||b->vue||b->fijo||b==v->sbl){ p=&b->sig; continue; } *p=b->sig; free(b->d); free(b); v->nb--; } }
}
static void U(flyvol *v){ recorta(v); if(v->rw&&!v->volando&&v->ns>(v->jcap?v->jcap/2:2048)) suelta(v); pthread_mutex_unlock(&v->m); }
/* Antes de cualquier cambio. «n»: bloques que puede necesitar; si faltan y hay liberados esperando, se vacía primero. */
static int empieza(flyvol *v, u64 n){ if(!v->rw) return EROFS; if(v->fallo) return EIO; v->cambio=ahora_m(); while(v->jcap&&v->ns>v->jcap*3/4&&v->volando) pthread_cond_wait(&v->cc,&v->m); if(quedan(v)<n&&v->npl){ int e=suelta(v); if(e) return EIO; }
	if(!v->marcado){ v->marcado=1; u8 *s=v->sb; if(v->jcap) p4(s+S_INCOMPAT,g4(s+S_INCOMPAT)|I_RECUPERA); else p2(s+S_ESTADO,g2(s+S_ESTADO)&~1); } return 0; }
static int reposo(flyvol *v){ return ahora_m()-v->cambio>5; }
static int sucios(flyvol *v){ for(int i=0;i<NN;i++) for(nodo *d=v->nd[i];d;d=d->sig) if(d->suc) return 1; return 0; }
static void suelta_R(flyvol *v, nodo *d);
static int sinc(flyvol *v, int final)
{
	if(!v->rw||!v->marcado) return v->fallo?EIO:0; if(final) for(int i=0;i<NN;i++) for(nodo *d=v->nd[i];d;d=d->sig){ v->vuelo-=d->vuelo; d->vuelo=0; asienta_n(v,d); }
	else if(reposo(v)) for(int i=0;i<NN;i++) for(nodo *d=v->nd[i];d;d=d->sig) suelta_R(v,d);
	int e=suelta(v); if(e) return EIO; if(v->vuelo||!(final||reposo(v))) return 0; e=suelta(v); while(v->volando) pthread_cond_wait(&v->cc,&v->m); if(e||v->fallo) return EIO; if(v->ns||v->npl||v->vuelo||sucios(v)) return 0;
	u8 *s=v->sb; if(v->jcap){ if(v->endisco&&((e=jcabeza(v,0,v->jseq,1))||(e=barrera(v)))) return v->fallo=EIO; p4(s+S_INCOMPAT,g4(s+S_INCOMPAT)&~I_RECUPERA); } else p2(s+S_ESTADO,g2(s+S_ESTADO)|1);
	if(v->endisco){ if((e=sb_directo(v,v->sbl->d))||(e=barrera(v))) return v->fallo=EIO; memcpy(v->sb0,v->sbl->d,v->bs); } v->marcado=v->endisco=0; return 0;
}
static void *reloj_(void *x){ flyvol *v=x; struct timespec s={1,0}, a, b; L(v); while(!v->para){ pthread_cond_timedwait_relative_np(&v->avisa,&v->m,&s); if(v->para) break; if(!v->marcado) continue; clock_gettime(CLOCK_MONOTONIC,&a); if(reposo(v)) sinc(v,0); else suelta(v); clock_gettime(CLOCK_MONOTONIC,&b); s.tv_sec=(b.tv_sec-a.tv_sec)*1000+(b.tv_nsec-a.tv_nsec)/1000000>200?2:1; } pthread_mutex_unlock(&v->m); return NULL; }
/* --- datos de ficheros: van directos, sin pasar por la memoria del motor --- */
static int datos(flyvol *v, int esc, void *b, s64 n, s64 o)
{ s64 A=v->k.sector>512?v->k.sector:512; if(!((n|o)&(A-1))) return esc?d_w(v,b,n,o):d_r(v,b,n,o); s64 i=o&~(A-1), t=((o+n+A-1)&~(A-1))-i; u8 *q; if(posix_memalign((void**)&q,4096,t)) return ENOMEM; int e=d_r(v,q,t,i); if(!e){ if(esc){ memcpy(q+(o-i),b,n); e=d_w(v,q,t,i); } else memcpy(b,q+(o-i),n); } free(q); return e; }
static int ceros(flyvol *v, s64 n, s64 o){ static u8 z[65536] __attribute__((aligned(4096))); int e=0; while(n>0&&!e){ s64 l=n>65536?65536:n; e=datos(v,1,z,l,o); n-=l; o+=l; } return e; }
static void sello(flyvol *v, u8 *r, int o, int ox, const struct timespec *t){ p4(r+o,(u32)t->tv_sec); if(extra(v,r,ox)) p4(r+ox,(u32)t->tv_nsec<<2|((u32)(((s64)t->tv_sec-(int32_t)t->tv_sec)>>32)&3)); }
static struct timespec hora(flyvol *v, const u8 *r, int o, int ox){ struct timespec t={(int32_t)g4(r+o),0}; if(extra(v,r,ox)){ u32 x=g4(r+ox); t.tv_sec+=(time_t)((s64)(x&3)<<32); t.tv_nsec=x>>2; if(t.tv_nsec>999999999) t.tv_nsec=0; } return t; }
static struct timespec ya(void){ struct timespec t; clock_gettime(CLOCK_REALTIME,&t); return t; }
static void tocado(flyvol *v, nodo *d, int m){ struct timespec t=ya(); if(m) sello(v,d->r,F_MTIME,F_MTIMEX,&t); sello(v,d->r,F_CTIME,F_CTIMEX,&t); d->suc=1; }
static void quita_t(nodo *d, int i, int n){ memmove(d->t+i,d->t+i+n,(d->n-i-n)*sizeof *d->t); d->n-=n; }
static void suelta_R(flyvol *v, nodo *d){ for(int i=d->n-1;i>=0;i--) if(d->t[i].k==R_){ suelta_r(v,d->t[i].p,d->t[i].n,1); quita_t(d,i,1); } }
static void asienta_n(flyvol *v, nodo *d)
{ if(d->vuelo||d==v->jn) return; for(int i=d->n-1;i>=0;i--){ tr *t=&d->t[i]; if(t->k==R_||t->k==D_){ suelta_r(v,t->p,t->n,1); quita_t(d,i,1); } else if(t->k==V_) t->k=U_; } if(d->n) une(d,1,d->n-1); }
static int pide(flyvol *v, u64 meta, u32 n, int margen, u64 *p, u32 *l)      /* reserva; si no hay, primero se quita lo reservado de más */
{ int e=reserva(v,meta,n,margen,p,l); if(e!=ENOSPC) return e; for(int i=0;i<NN;i++) for(nodo *d=v->nd[i];d;d=d->sig) suelta_R(v,d); return reserva(v,meta,n,margen,p,l); }
static int mapea(flyvol *v, nodo *d, s64 off, s64 fin, fv_extent *e, int max, int *n)
{ *n=0; while(off<fin){ u32 l=(u32)(off/v->bs); int i=sitio(d,l); s64 z=fin, p=-1; if(i<d->n){ tr *t=&d->t[i]; if(t->l>l) z=(s64)t->l*v->bs; else { z=((s64)t->l+t->n)*v->bs; if(t->k==W||t->k==D_) p=(s64)t->p*v->bs+(off-(s64)t->l*v->bs); } } if(z>fin) z=fin;
	fv_extent *u=*n?&e[*n-1]:NULL; if(u&&((p<0&&u->physical<0)||(p>=0&&u->physical>=0&&u->physical+u->length==p))) u->length+=z-off; else { if(*n==max) break; e[*n].logical=off; e[*n].physical=p; e[(*n)++].length=z-off; } off=z; } return 0; }
static s64 maximo(flyvol *v, nodo *d){ s64 p=v->bs/4, m=por_tramos(d)?0xfffffffeLL*v->bs:(12+p+p*p+p*p*p)*v->bs; if(!por_tramos(d)&&m>0xffffffffLL*512-(8<<20)) m=0xffffffffLL*512-(8<<20); return m; }
/* Da sitio a [a,z) en bloques. «limpia»: los bloques nuevos que [off,fin) no cubre enteros se ponen a cero en el disco. */
static int prepara(flyvol *v, nodo *d, u32 a, u32 z, s64 off, s64 fin, int limpia)
{
	int e=0; while(a<z&&!e){ int i=sitio(d,a); u32 b=z; int nuevo=1; if(i<d->n&&d->t[i].l<=a){ tr *t=&d->t[i]; if(b>t->l+t->n) b=t->l+t->n; if(t->k==W||t->k==D_||t->k==V_) nuevo=0; else { int k=t->k; if(parte(d,a)<0||(i=parte(d,b))<0) return ENOMEM; i=sitio(d,a); d->t[i].k=k==R_?D_:V_; } }
		else { u32 q, tope=i<d->n?d->t[i].l:0xffffffffu, mas=0; if(b>tope) b=tope; if(i==d->n&&limpia>=0){ s64 x=d->tam/2/v->bs; if(x>(64<<20)/v->bs) x=(64<<20)/v->bs; if((u64)x<=quedan(v)/8) mas=(u32)x; } if(mas>tope-b) mas=tope-b;
			u64 p, meta=i?d->t[i-1].p+d->t[i-1].n:v->cur?v->cur:g_ini(v,(d->ino-1)/v->ipg); if((e=pide(v,meta,b-a+mas,32,&p,&q))) break; if(!i) v->cur=p+q; if(q>b-a){ if((e=mete(d,i,(tr){p+(b-a),b,q-(b-a),R_}))){ suelta_r(v,p,q,1); break; } q=b-a; } b=a+q; if((e=mete(d,i,(tr){p,a,q,D_}))){ suelta_r(v,p,q,1); break; } }
		if(nuevo&&limpia>0){ s64 bs=v->bs; for(u32 x=a;x<b&&!e;){ if((s64)x*bs>=off&&((s64)x+1)*bs<=fin){ s64 y=fin/bs; x=y<b?(u32)y:b; continue; } u32 y=x+1; while(y<b&&!((s64)y*bs>=off&&((s64)y+1)*bs<=fin)) y++; int j=sitio(d,x); e=ceros(v,(s64)(y-x)*bs,(s64)(d->t[j].p+(x-d->t[j].l))*bs); x=y; } }
		if(nuevo) une(d,i,i+2); a=b; }
	if(!e) e=asegura(v,d); return e;
}
static int constan(flyvol *v, nodo *d, u32 a, u32 z)      /* los datos de [a,z) ya están en el disco */
{ int i=parte(d,a), j=i<0?-1:parte(d,z); if(j<0) return ENOMEM; for(int k=i;k<j;k++){ tr *t=&d->t[k]; if(t->k==D_) fija(v,t->p,t->n); if(t->k==D_||t->k==V_){ t->k=W; d->tsuc=1; } } une(d,i,j+1); return asegura(v,d); }
static void grande(flyvol *v, nodo *d){ if(d->tam>0x7fffffff&&!(v->ro&R_GRANDE)){ v->ro|=R_GRANDE; p4(v->sb+S_ROCOMPAT,v->ro); sucia(v,v->sbl); } }
/* --- carpetas --- */
#define LARGO(n) (((n)+11)&~3u)
#define XB 0x0fffffffu
static int nlen(flyvol *v, const u8 *x){ return v->incompat&I_TIPO?x[6]:g2(x+6); }
static u32 fin_d(flyvol *v){ return v->crcs?v->bs-12:v->bs; }
static int cta(flyvol *v, const u8 *b){ (void)v; return g2(b+4)==12?32:8; }      /* dónde empieza el índice en un bloque de índice */
static void cola(flyvol *v, nodo *d, bl *b){ sucia(v,b); b->visto=1; if(v->crcs){ u8 *t=b->d+v->bs-12; p4(t,0); p2(t+4,12); t[6]=0; t[7]=0xDE; p4(t+8,crc(sem(v,d),b->d,v->bs-12)); } }
static u32 crc_x(flyvol *v, nodo *d, const u8 *b, int c){ u32 m=g2(b+c), n=g2(b+c+2); u8 z[4]={0}; if(c+m*8+8>v->bs||n>m) return 0; return crc(crc(crc(sem(v,d),b,c+n*8),b+c+m*8,4),z,4); }
static void cola_x(flyvol *v, nodo *d, bl *b){ sucia(v,b); b->visto=1; if(v->crcs){ int c=cta(v,b->d); u32 x=crc_x(v,d,b->d,c); p4(b->d+c+g2(b->d+c)*8+4,x); } }
static int con_indice(flyvol *v, nodo *d){ return (v->compat&C_DIRINDEX)&&(g4(d->r+F_BAND)&B_INDICE); }
static bl *bloque_d(flyvol *v, nodo *d, u32 l, int *e)      /* bloque l de la carpeta, comprobado */
{
	int i=sitio(d,l); if(i>=d->n||d->t[i].l>l||d->t[i].k!=W){ *e=i<d->n&&d->t[i].l<=l?EIO:ENOENT; return NULL; } bl *b=lee(v,d->t[i].p+(l-d->t[i].l)); if(!b){ *e=EIO; return NULL; } if(b->visto) return b;
	u8 *x=b->d; for(u32 o=0;o<v->bs;){ if(o+12>v->bs) goto mal; u32 r=g2(x+o+4), n=nlen(v,x+o); if(r<12||(r&3)||o+r>v->bs||(g4(x+o)&&LARGO(n)>r)) goto mal; o+=r; }
	if(v->crcs){ int ix=g4(d->r+F_BAND)&B_INDICE&&((l==0)||(!g4(x)&&g2(x+4)==v->bs)); if(ix){ int c=cta(v,x); u32 lim=g2(x+c); if(c+lim*8+8>v->bs||g2(x+c+2)>lim||crc_x(v,d,x,c)!=g4(x+c+lim*8+4)) goto mal; } else { u8 *t=x+v->bs-12; if(g2(t+4)!=12||t[7]!=0xDE||g4(t)||crc(sem(v,d),x,v->bs-12)!=g4(t+8)) goto mal; } }
	b->visto=1; return b;
mal:	*e=EIO; return NULL;
}
static int crece_d(flyvol *v, nodo *d, u32 *l, bl **b)
{ u64 p; u32 n; int e; *l=(u32)(d->tam/v->bs); if(d->tam+v->bs>maximo(v,d)||((s64)d->tam+v->bs>0x7fffffff&&!(v->incompat&I_GRANDIR))) return ENOSPC; if((e=pide(v,d->n?d->t[d->n-1].p+d->t[d->n-1].n:g_ini(v,(d->ino-1)/v->ipg),1,0,&p,&n))) return e; if((e=anade(d,*l,1,p,W))){ suelta_r(v,p,1,1); return e; } if((e=asegura(v,d))){ tr *t=&d->t[d->n-1]; if(!--t->n) d->n--; suelta_r(v,p,1,1); return e; } fija(v,p,1); d->tam+=v->bs; d->suc=d->tsuc=1; return (*b=cero_b(v,p))?0:ENOMEM; }
static void ent(flyvol *v, u8 *x, u32 ino, u32 rec, const char *n, int l, int modo_){ static const u8 T[16]={0,5,3,0,2,0,4,0,1,0,7,0,6,0,0,0}; p4(x,ino); p2(x+4,rec); p2(x+6,l); if(v->incompat&I_TIPO) x[7]=T[modo_>>12&15]; memcpy(x+8,n,l); }
typedef struct { bl *b; u8 *e; int i; } marco;
static int picadillo(flyvol *v, const u8 *raiz, const char *n, int l, u32 *h)
{ u32 s[4]; for(int i=0;i<4;i++) s[i]=g4(v->sb+S_SEMILLA+4*i); int k=raiz[28]; if(k<3&&(g4(v->sb+S_BANDERAS)&2)) k+=3; return ext2_htree_hash(n,l,s,k,h,NULL); }
/* Baja por el índice hasta la hoja que toca. */
static int baja(flyvol *v, nodo *d, u32 h, marco *m, int *nv, u32 *hoja)
{
	int e=0; bl *b=bloque_d(v,d,0,&e); if(!b) return e; u8 *r=b->d; if(r[28]>5||r[29]!=8||r[30]>2||g2(r+4)!=12) return EIO; int niv=r[30]; *nv=niv+1; u8 *x=r+32;
	for(int k=0;;k++){ u32 lim=g2(x), n=g2(x+2); if(!n||n>lim||x+lim*8>b->d+v->bs) return EIO; u32 a=1, z=n; while(a<z){ u32 q=(a+z)/2; if(g4(x+8*q)<=h) a=q+1; else z=q; } m[k].b=b; m[k].e=x; m[k].i=a-1; u32 l=g4(x+8*(a-1)+4)&XB; if(!l||(s64)l*v->bs>=d->tam) return EIO; if(k==niv){ *hoja=l; return 0; } if(!(b=bloque_d(v,d,l,&e))) return e; x=b->d+8; if(g4(b->d)||g2(b->d+4)!=v->bs) return EIO; }
}
static int siguiente(flyvol *v, nodo *d, marco *m, int nv, u32 h, u32 *hoja)      /* ¿sigue en la hoja de al lado? (nombres con el mismo número) */
{ int k=nv-1, e=0; while(k>=0&&m[k].i+1>=(int)g2(m[k].e+2)) k--; if(k<0) return 0; u32 s=g4(m[k].e+8*(m[k].i+1)); if(!(s&1)||(s&~1u)!=h) return 0; m[k].i++; u32 l=g4(m[k].e+8*m[k].i+4)&XB; while(++k<nv){ bl *b=bloque_d(v,d,l,&e); if(!b) return 0; m[k].b=b; m[k].e=b->d+8; m[k].i=0; l=g4(b->d+12)&XB; } *hoja=l; return 1; }
typedef struct { bl *b; int o, ant; u32 ino; } donde;
static int en_bloque(flyvol *v, bl *b, const char *n, int l, donde *w)
{ u32 f=v->bs; int ant=-1; for(u32 o=0;o+8<=f;){ u8 *x=b->d+o; u32 r=g2(x+4); if(r<8) break; if(g4(x)&&nlen(v,x)==l&&!memcmp(x+8,n,l)){ w->b=b; w->o=o; w->ant=ant; w->ino=g4(x); return 1; } ant=o; o+=r; } return 0; }
static int busca1(flyvol *v, nodo *d, const char *n, int l, donde *w)
{
	int e=0; bl *b; if(con_indice(v,d)&&!(n[0]=='.'&&(l==1||(l==2&&n[1]=='.')))){ if(!(b=bloque_d(v,d,0,&e))) return e; u32 h, hoja; marco m[4]; int nv; if(!picadillo(v,b->d,n,l,&h)&&!baja(v,d,h,m,&nv,&hoja)){ do { if(!(b=bloque_d(v,d,hoja,&e))){ if(v->rw) return e; break; } if(en_bloque(v,b,n,l,w)) return 0; } while(siguiente(v,d,m,nv,h,&hoja)); if(v->rw) return ENOENT; } e=0; }      /* solo lectura: quizá se está rescatando un disco con el índice mal; se mira entera */
	for(u32 i=0;i<d->tam/v->bs;i++){ if(!(b=bloque_d(v,d,i,&e))){ if(e==ENOENT) continue; return e; } if(en_bloque(v,b,n,l,w)) return 0; } return ENOENT;
}
static int forma(const char *n, int nfd, char *s)      /* misma palabra con los acentos juntos o separados; 0 si no cambia */
{
#ifdef __APPLE__
	int r=0, na=0; for(const char *p=n;*p;p++) na|=*p&0x80; if(!na) return 0; CFMutableStringRef m=CFStringCreateMutable(NULL,0); CFStringAppendCString(m,n,kCFStringEncodingUTF8); if(CFStringGetLength(m)){ CFStringNormalize(m,nfd?kCFStringNormalizationFormD:kCFStringNormalizationFormC); r=CFStringGetCString(m,s,1024,kCFStringEncodingUTF8)&&strcmp(s,n); } CFRelease(m); return r;
#else
	(void)n; (void)nfd; (void)s; return 0;
#endif
}
static int busca(flyvol *v, nodo *d, const char *n, donde *w)      /* tal cual; si no está, con los acentos de la otra manera */
{ if(!es_dir(d)) return ENOTDIR; int e=carga(v,d); if(e) return e; size_t l=strlen(n); if(!l) return ENOENT; if(l>1023) return ENAMETOOLONG; e=l<256?busca1(v,d,n,(int)l,w):ENOENT; char s[1024]; for(int k=0;k<2&&e==ENOENT;k++) if(forma(n,k,s)&&strlen(s)<256) e=busca1(v,d,s,(int)strlen(s),w); return e; }
static int cabe_en(flyvol *v, nodo *d, bl *b, u32 ino, const char *n, int l, int md)
{ u32 q=LARGO(l), f=fin_d(v); for(u32 o=0;o+12<=f;){ u8 *x=b->d+o; u32 r=g2(x+4), us=g4(x)?LARGO(nlen(v,x)):0; if(r<12) return EIO; if(r-us>=q){ if(us){ p2(x+4,us); x+=us; r-=us; } ent(v,x,ino,r,n,l,md); cola(v,d,b); return 0; } o+=r; } return ENOSPC; }
typedef struct { u32 h; u16 o, l; } hs; static int por_h(const void *a, const void *b){ const hs *x=a,*y=b; return x->h<y->h?-1:x->h>y->h?1:(int)x->o-y->o; }
static void empaca(flyvol *v, nodo *d, bl *b, const u8 *or, const hs *h, int n){ u32 o=0, f=fin_d(v); memset(b->d,0,v->bs); if(!n) p2(b->d+4,f); for(int i=0;i<n;i++){ u32 r=i==n-1?f-o:h[i].l; memcpy(b->d+o,or+h[i].o,h[i].l); p2(b->d+o+4,r); o+=r; } cola(v,d,b); }
static u32 limite(flyvol *v, int c){ return (v->bs-c-(v->crcs?8:0))/8; }
static void mete_x(flyvol *v, nodo *d, marco *m, u32 h, u32 bloque){ u32 n=g2(m->e+2); u8 *x=m->e+8*(m->i+1); memmove(x+8,x,(n-m->i-1)*8); p4(x,h); p4(x+4,bloque); p2(m->e+2,n+1); cola_x(v,d,m->b); }
static bl *nodo_x(flyvol *v, nodo *d, u32 *l, int *e){ bl *b; if((*e=crece_d(v,d,l,&b))) return NULL; p2(b->d+4,v->bs); p2(b->d+8,limite(v,8)); return b; }
static int con_ix(flyvol *v, nodo *d, u32 ino, const char *n, int l, int md)
{
	int e=0; for(int vez=0;vez<16;vez++){ bl *r=bloque_d(v,d,0,&e); if(!r) return e; u32 h, hoja, nl; marco m[4]; int nv; if(picadillo(v,r->d,n,l,&h)) return EIO; if((e=baja(v,d,h,m,&nv,&hoja))) return e; bl *b=bloque_d(v,d,hoja,&e), *q; if(!b) return e; if((e=cabe_en(v,d,b,ino,n,l,md))!=ENOSPC) return e;
		marco *u=&m[nv-1]; if(g2(u->e+2)>=g2(u->e)){      /* no cabe otra línea en el índice: partirlo o añadir un piso */
			int k=nv-2; while(k>=0&&g2(m[k].e+2)>=g2(m[k].e)) k--; 
			if(k<0){ if(nv-1>=((v->incompat&I_GRANDIR)?2:1)) return ENOSPC; if(!(q=nodo_x(v,d,&nl,&e))) return e; u32 c=g2(m[0].e+2); memcpy(q->d+16,m[0].e+8,(c-1)*8); memcpy(q->d+12,m[0].e+4,4); p2(q->d+10,c); cola_x(v,d,q); p2(m[0].e+2,1); p4(m[0].e+4,nl); m[0].b->d[30]++; cola_x(v,d,m[0].b); }
			else { u8 *x=m[k+1].e; u32 c=g2(x+2), a=c/2; if(!(q=nodo_x(v,d,&nl,&e))) return e; u32 hh=g4(x+8*a); memcpy(q->d+12,x+8*a+4,4); memcpy(q->d+16,x+8*(a+1),(c-a-1)*8); p2(q->d+10,c-a); cola_x(v,d,q); p2(x+2,a); cola_x(v,d,m[k+1].b); mete_x(v,d,&m[k],hh,nl); }
			continue; }
		hs *t=malloc((v->bs/12+1)*sizeof *t); u8 *c=malloc(v->bs); if(!t||!c){ free(t); free(c); return ENOMEM; } memcpy(c,b->d,v->bs); int k=0; u32 tot=0; for(u32 o=0;o+12<=fin_d(v);){ u8 *x=c+o; u32 rl=g2(x+4); if(g4(x)){ int ln=nlen(v,x); picadillo(v,r->d,(char*)x+8,ln,&t[k].h); t[k].o=o; t[k].l=LARGO(ln); tot+=t[k++].l; } o+=rl; }
		if(k<2){ free(t); free(c); return EIO; } qsort(t,k,sizeof *t,por_h); int a=0; u32 s=0; while(a<k-1&&s+t[a].l<=tot/2) s+=t[a++].l; if(!a) a=1; e=crece_d(v,d,&nl,&q); if(!e){ u32 hh=t[a].h; if(hh==t[a-1].h) hh|=1; empaca(v,d,b,c,t,a); empaca(v,d,q,c,t+a,k-a); mete_x(v,d,u,hh,nl); } free(t); free(c); if(e) return e; }
	return ENOSPC;
}
static int pon_ent(flyvol *v, nodo *d, u32 ino, const char *n, int l, int md)
{
	int e=0; bl *b; if(con_indice(v,d)){ e=con_ix(v,d,ino,n,l,md); if(!e) tocado(v,d,1); return e; } u32 nb=(u32)(d->tam/v->bs), i;
	for(i=d->pista;i<nb;i++){ if(!(b=bloque_d(v,d,i,&e))) return e==ENOENT?EIO:e; e=cabe_en(v,d,b,ino,n,l,md); if(!e){ if(l<=12) d->pista=i; tocado(v,d,1); return 0; } if(e!=ENOSPC) return e; }
	u32 nl; if(nb==1&&(v->compat&C_DIRINDEX)){      /* se llena el primer bloque: a partir de aquí, con índice */
		bl *r=bloque_d(v,d,0,&e); if(!r) return e; u8 *x=r->d; if(g2(x+4)==12&&nlen(v,x)==1&&nlen(v,x+12)==2&&!memcmp(x+20,"..",2)){ if((e=crece_d(v,d,&nl,&b))) return e; hs *t=malloc((v->bs/12+1)*sizeof *t); if(!t) return ENOMEM; int k=0; for(u32 o=12+g2(x+16);o+12<=fin_d(v);){ u32 rl=g2(x+o+4); if(g4(x+o)){ t[k].o=o; t[k++].l=LARGO(nlen(v,x+o)); } o+=rl; } empaca(v,d,b,x,t,k); free(t);
			memset(x+24,0,v->bs-24); p2(x+16,v->bs-12); int hv=v->sb[S_HASHV]; x[28]=hv<3?hv:1; x[29]=8; p2(x+32,limite(v,32)); p2(x+34,1); p4(x+36,nl); p4(d->r+F_BAND,g4(d->r+F_BAND)|B_INDICE); cola_x(v,d,r); e=con_ix(v,d,ino,n,l,md); if(!e) tocado(v,d,1); return e; } }
	if((e=crece_d(v,d,&nl,&b))) return e; p2(b->d+4,fin_d(v)); e=cabe_en(v,d,b,ino,n,l,md); d->pista=nl; tocado(v,d,1); return e;
}
static void quita_ent(flyvol *v, nodo *d, donde *w){ u8 *x=w->b->d+w->o; if(w->ant>=0){ u8 *y=w->b->d+w->ant; p2(y+4,g2(y+4)+g2(x+4)); } p4(x,0); d->pista=0; cola(v,d,w->b); tocado(v,d,1); }
static void cambia_ent(flyvol *v, nodo *d, bl *b, int o, u32 ino, int md){ u8 *x=b->d+o; static const u8 T[16]={0,5,3,0,2,0,4,0,1,0,7,0,6}; p4(x,ino); if(v->incompat&I_TIPO) x[7]=T[md>>12&15]; if(con_indice(v,d)&&b==hay(v,d->t[0].p)) cola_x(v,d,b); else cola(v,d,b); }
static int vacia(flyvol *v, nodo *d){ int e=carga(v,d); if(e) return e; for(u32 i=0;i<d->tam/v->bs;i++){ bl *b=bloque_d(v,d,i,&e); if(!b){ if(e==ENOENT) continue; return e; } for(u32 o=0;o+8<=v->bs;){ u8 *x=b->d+o; int l=nlen(v,x); if(g4(x)&&!(l==1&&x[8]=='.')&&!(l==2&&x[8]=='.'&&x[9]=='.')) return ENOTEMPTY; o+=g2(x+4); } } return 0; }
/* --- nacer y morir --- */
static u32 primera(flyvol *v){ return g4(v->sb+S_REV)?g4(v->sb+84):11; }
static void dirs(flyvol *v, u32 g, int n){ bl *q; u8 *d=ficha_g(v,g,&q); if(!d) return; g_pon(v,d,16,48,g_num(v,d,16,48)+n); sucia(v,q); toca_g(v,g); }
static nodo *nace(flyvol *v, nodo *pa, int md, int *e)
{
	u32 g0=(pa->ino-1)/v->ipg; if(S_ISDIR(md)) for(u32 k=0;k<v->ng;k++){ u32 g=(g0+k)%v->ng; u8 *d=ficha_g(v,g,NULL); if(d&&g_num(v,d,14,46)>v->ipg/8&&g_num(v,d,12,44)>v->bpg/16){ g0=g; break; } }
	for(u32 k=0;k<v->ng;k++){ u32 g=(g0+k)%v->ng; bl *q; u8 *d=ficha_g(v,g,&q); if(!d){ *e=EIO; return NULL; } u32 l=g_num(v,d,14,46); if(!l) continue; bl *b=mapa_g(v,g,1); if(!b){ *e=EIO; return NULL; } u32 i=sigue(b->d,NULL,g?0:primera(v)-1,v->ipg,0); if(i>=v->ipg) continue; u32 ino=g*v->ipg+i+1;
		if(v->ro&(R_CRC|R_GDTCRC)){ u32 us=v->ipg-g_num(v,d,28,50); if(g2(d+18)&GR_ISIN) us=0; u32 por=v->bs/v->isz; u64 t=g_dir(v,d,8); for(u32 j=us;j<=i;j++){ bl *y=j%por?lee(v,t+j/por):cero_b(v,t+j/por); if(!y){ *e=EIO; return NULL; } memset(y->d+(j%por)*v->isz,0,v->isz); sucia(v,y); } if(i+1>us) g_pon(v,d,28,50,v->ipg-i-1);      /* la tabla puede no estar hecha: a cero solo hasta donde se usa */
			if(g2(d+18)&GR_BSIN){ bl *m=mapa_g(v,g,0); if(!m){ *e=EIO; return NULL; } sucia(v,m); v->g[g].bs=1; } p2(d+18,g2(d+18)&~(GR_ISIN|GR_BSIN)); }
		marca_bits(b->d,i,i+1); sucia(v,b); b->visto=1; g_pon(v,d,14,46,l-1); sucia(v,q); v->g[g].is=1; toca_g(v,g); p4(v->sb+S_ILIBRES,g4(v->sb+S_ILIBRES)-1); sucia(v,v->sbl); if(S_ISDIR(md)) dirs(v,g,1);
		quita_n(v,ino); nodo *n=pon_n(v,ino); if(!n){ *e=ENOMEM; return NULL; } u8 *r=n->r; struct timespec t=ya(); p2(r,md); memcpy(r+F_UID,pa->r+F_UID,2); memcpy(r+F_GID,pa->r+F_GID,2); memcpy(r+F_UIDH,pa->r+F_UIDH,4); p2(r+F_ENLACES,1); if(v->isz>128){ u32 x=g2(v->sb+S_EXTRA); if(x<32||x>v->isz-128) x=32; p2(r+F_EXTRA,x); }
		sello(v,r,F_ATIME,F_ATIMEX,&t); sello(v,r,F_CTIME,F_CTIMEX,&t); sello(v,r,F_MTIME,F_MTIMEX,&t); if(extra(v,r,F_BTIME)) sello(v,r,F_BTIME,F_BTIMEX,&t); p4(r+F_GEN,v->gen=v->gen*1664525u+1013904223u); if((v->incompat&I_TRAMOS)&&!S_ISLNK(md)) p4(r+F_BAND,B_TRAMOS); n->cargado=n->suc=n->tsuc=1; return n; }
	*e=ENOSPC; return NULL;
}
static void sin_acl(flyvol *v, nodo *d)
{ u64 p=acl(v,d); if(!p||!dentro(v,p,1)) return; bl *b=lee(v,p); if(!b||g4(b->d)!=0xEA020000) return; u32 n=g4(b->d+4); if(n>1){ p4(b->d+4,n-1); if(v->crcs){ u8 q[8]; p4(q,(u32)p); p4(q+4,p>>32); p4(b->d+16,0); p4(b->d+16,crc(crc(v->semilla,q,8),b->d,v->bs)); } sucia(v,b); } else { quita_b(v,p); libera(v,p,1); } p4(d->r+F_ACL,0); p2(d->r+F_ACLH,0); }
static int mata(flyvol *v, nodo *d)      /* sin ningún nombre: se devuelve todo */
{
	int e=0; if(es_fic(d)||es_dir(d)||(modo(d)==S_IFLNK&&!corto(v,d))) if((e=carga(v,d))) return e; int ctl=!es_fic(d);
	for(int i=0;i<d->n;i++){ tr *t=&d->t[i]; if(t->k>=D_) suelta_r(v,t->p,t->n,t->k==R_); else { if(ctl) for(u32 j=0;j<t->n;j++) quita_b(v,t->p+j); libera(v,t->p,t->n); } } d->n=0;
	for(int i=0;i<d->na;i++) if(d->a[i].k==SUELTO) suelta_r(v,d->a[i].b,1,1); else { quita_b(v,d->a[i].b); libera(v,d->a[i].b,1); } d->na=0; sin_acl(v,d);
	u32 g=(d->ino-1)/v->ipg, i=(d->ino-1)%v->ipg, o; bl *q, *b=mapa_g(v,g,1); u8 *x=ficha_g(v,g,&q); if(!b||!x) return EIO; borra_bits(b->d,i,i+1); sucia(v,b); g_pon(v,x,14,46,g_num(v,x,14,46)+1); sucia(v,q); v->g[g].is=1; toca_g(v,g); p4(v->sb+S_ILIBRES,g4(v->sb+S_ILIBRES)+1); sucia(v,v->sbl); if(es_dir(d)) dirs(v,g,-1);
	u8 *r=d->r; u32 ex=v->isz>128?g2(r+F_EXTRA):0, gen=g4(r+F_GEN); memset(r,0,v->isz); if(v->isz>128) p2(r+F_EXTRA,ex); p4(r+F_GEN,gen); p4(r+F_DTIME,(u32)time(NULL)); if(v->crcs){ u32 c=crc_f(v,d,r); p2(r+F_CRC,c); if(extra(v,r,F_EXTRA)) p2(r+F_CRCH,c>>16); } if(!(b=tabla(v,d->ino,&o))) return EIO; memcpy(b->d+o,r,v->isz); sucia(v,b); quita_n(v,d->ino); return 0;
}
static u32 enl(nodo *d){ return g2(d->r+F_ENLACES); }
static void enlaces(flyvol *v, nodo *d, int n){ u32 x=enl(d); if(es_dir(d)&&x==1) return; x+=n; if(es_dir(d)&&x>64999) x=1; p2(d->r+F_ENLACES,x); tocado(v,d,0); (void)v; }
static int baja_enl(flyvol *v, nodo *d){ if(enl(d)<=1) return mata(v,d); enlaces(v,d,-1); return 0; }
/* --- abrir --- */
#define SI_INC (I_TIPO|I_RECUPERA|I_METABG|I_TRAMOS|I_64|I_FLEX|I_SEMILLA|I_GRANDIR)
#define SI_RO (R_SPARSE|R_GRANDE|8|R_GDTCRC|R_DNLINK|0x40|R_CRC)
static void suelta_todo(flyvol *v){ for(int i=0;i<NT;i++) for(bl *b=v->t[i],*s;b;b=s){ s=b->sig; free(b->d); free(b); } for(int i=0;i<NN;i++) while(v->nd[i]) quita_n(v,v->nd[i]->ino); if(v->g) for(u32 g=0;g<v->ng;g++) free(v->g[g].ov); free(v->g); free(v->gl); free(v->pl); free(v->jsb); free(v->sb0); if(v->fd>=0) close(v->fd); pthread_mutex_destroy(&v->m); pthread_cond_destroy(&v->cc); pthread_cond_destroy(&v->avisa); free(v); }
static int pon_sb(flyvol *v){ if(!(v->sbl=lee(v,v->bs==1024?1:0))) return EIO; v->sb=v->sbl->d+v->tope; v->compat=g4(v->sb+S_COMPAT); v->incompat=g4(v->sb+S_INCOMPAT); v->ro=g4(v->sb+S_ROCOMPAT); return 0; }
static int diario(flyvol *v, int *pend)
{
	int e=0; *pend=0; u32 ji=g4(v->sb+S_JINO); if(!ji) return ENOTSUP; if(!(v->jn=coge(v,ji,&e))||(e=carga(v,v->jn))) return e?e:EIO; if(!(v->jsb=malloc(v->bs))) return ENOMEM; if((e=jio(v,0,v->jsb,0,1))) return e; u8 *j=v->jsb; u32 t=G4(j+4);
	if(G4(j)!=JM||(t!=3&&t!=4)||G4(j+J_BS)!=v->bs) return EIO; if(t==3){ P4(j+4,4); memset(j+J_COMPAT,0,1024-J_COMPAT); memcpy(j+J_UUID,v->sb+S_UUID,16); P4(j+64,1); } v->jcomp0=G4(j+J_COMPAT); v->jinc0=G4(j+J_INC); if((v->jinc0&~63u)||G4(j+J_RO)) return ENOTSUP; if((v->jinc0&(JI_V2|JI_V3))&&jsuma(j)!=G4(j+J_CRC)) return EIO;
	v->jpri=G4(j+J_PRI); v->jfin=G4(j+J_MAX); if(!v->jpri||v->jfin<=v->jpri+64||(s64)v->jfin*v->bs>v->jn->tam) return EIO; u32 m=(v->jfin-v->jpri)/2, por=(v->bs-32)/16; v->jcap=m/(por+1)*por-2; if(v->jcap>8192) v->jcap=8192; if(v->jcap<16) return ENOTSUP; v->jpos=v->jpri; v->jseq=G4(j+J_NSEQ); if(!v->jseq) v->jseq=1; *pend=G4(j+J_INI)!=0; if(*pend&&(v->jinc0&JI_RAP)) return EROFS; return 0;
}
static nodo *crudo(flyvol *v, u32 ino){ u32 o; bl *b=tabla(v,ino,&o); if(!b) return NULL; nodo *d=pon_n(v,ino); if(!d) return NULL; memcpy(d->r,b->d+o,v->isz); d->tam=g4(d->r+F_TAM); if(es_fic(d)) d->tam|=(s64)((u64)g4(d->r+F_TAMH)<<32); return d; }
static int recorta_n(flyvol *v, nodo *d, s64 size);
static int huerfanos(flyvol *v)      /* ficheros que Linux dejó a medio borrar o a medio recortar */
{ u32 i; int n=0, e=0; while((i=g4(v->sb+S_HUERF))&&!e){ if(i<primera(v)||(i-1)/v->ipg>=v->ng||n++>1000000) return EROFS; nodo *d=tengo(v,i); if(d) return EROFS; if(!(d=crudo(v,i))) return EIO; u32 s=g4(d->r+F_DTIME); if((e=empieza(v,0))) return e; p4(v->sb+S_HUERF,s); sucia(v,v->sbl); p4(d->r+F_DTIME,0); d->suc=1; if(!enl(d)) e=mata(v,d); else if(es_fic(d)&&!(e=carga(v,d))) e=recorta_n(v,d,d->tam); if(!e&&v->ns>(v->jcap?v->jcap/2:2048)) e=suelta(v); } return e; }
int fv_open_disk(const fv_disk *k, int rw, flyvol **out)
{
	pthread_once(&una,tablas); flyvol *v=calloc(1,sizeof *v); if(!v) return ENOMEM; v->k=*k; v->fd=-1; v->rw=0; v->gen=(u32)time(NULL)*2654435761u; pthread_mutex_init(&v->m,NULL); pthread_cond_init(&v->cc,NULL); pthread_cond_init(&v->avisa,NULL); int e=0, pend=0; u8 *s; if(posix_memalign((void**)&s,4096,4096)){ suelta_todo(v); return ENOMEM; }
	#define MAL(x) do { e=(x); goto fin; } while(0)
	if((e=d_r(v,s,4096,0))) goto fin; memmove(s,s+1024,1024); if(g2(s+S_MAGIA)!=0xEF53||g4(s+S_LOGB)>2) MAL(ENOTSUP); u32 rev=g4(s+S_REV); v->bs=1024u<<g4(s+S_LOGB); v->tope=v->bs==1024?0:1024; if(k->sector>v->bs) MAL(ENOTSUP); v->incompat=g4(s+S_INCOMPAT); v->ro=g4(s+S_ROCOMPAT); v->compat=g4(s+S_COMPAT); if(!rev) v->incompat=v->ro=v->compat=0;
	if(v->incompat&~(u32)(SI_INC|I_MMP|0x400|0x8000)) MAL(ENOTSUP); if(rw&&((v->incompat&~(u32)SI_INC)||(v->ro&~(u32)SI_RO))) MAL(EROFS); v->bloques=g4(s+S_BLOQUES)|((v->incompat&I_64)?(u64)g4(s+S_BLOQUESH)<<32:0); v->isz=rev?g2(s+S_TINODO):128; v->pri=g4(s+S_PRIMERO); v->bpg=g4(s+S_BPG); v->ipg=g4(s+S_IPG); v->dsz=(v->incompat&I_64)?g2(s+S_TGRUPO):32; v->crcs=(v->ro&R_CRC)!=0;
	if(v->isz<128||v->isz>v->bs||(v->isz&(v->isz-1))||!v->bpg||v->bpg>v->bs*8||(v->bpg&7)||!v->ipg||v->ipg>v->bs*8||(v->ipg&7)||v->dsz<32||v->dsz>1024||(v->dsz&(v->dsz-1))||v->pri!=(v->bs==1024)||v->bloques<=v->pri||v->bloques>(u64)k->size/v->bs) MAL(EIO); if(v->crcs&&crc(~0u,s,S_CRC)!=g4(s+S_CRC)) MAL(EIO);
	{ u64 g=(v->bloques-v->pri+v->bpg-1)/v->bpg; if(g>(64u<<20)||g*v->ipg!=g4(s+S_INODOS)) MAL(EIO); v->ng=(u32)g; } v->semilla=(v->incompat&I_SEMILLA)?g4(s+S_SEMCRC):crc(~0u,s+S_UUID,16); v->g=calloc(v->ng,sizeof *v->g); v->gl=malloc(v->ng*sizeof *v->gl); if(!v->g||!v->gl) MAL(ENOMEM); if((e=pon_sb(v))) goto fin; int est=g2(v->sb+S_ESTADO); v->sucio0=!(est&1)||(est&2);
	if(v->compat&C_DIARIO){ e=diario(v,&pend); if(e&&!rw&&e!=ENOMEM){ v->sucio0|=(v->incompat&I_RECUPERA)!=0; e=0; pend=0; } if(e) goto fin; if(pend) v->sucio0=1; else if((v->incompat&I_RECUPERA)&&rw) pend=0; } else if(v->incompat&I_RECUPERA) MAL(EIO);
	if(pend){ int n; v->rw=rw; if((e=jrepasa(v,rw?ap_disco:ap_mem,&n))) goto fin; if(rw){ if((e=barrera(v))||(e=jcabeza(v,0,v->jseq,1))||(e=barrera(v))) goto fin; } else v->rec=1;
		nodo *j=v->jn; for(int i=0;i<NT;i++) for(bl **p=&v->t[i];*p;){ bl *b=*p; if(b->fijo){ p=&b->sig; continue; } *p=b->sig; free(b->d); free(b); v->nb--; } if((e=pon_sb(v))) goto fin; v->jn=j; if(rw) est=g2(v->sb+S_ESTADO); }
	if(rw){ if(!(est&1)||(est&2)) MAL(EROFS); v->rw=1; v->sucio0=0; if(!(v->sb0=malloc(v->bs))) MAL(ENOMEM); p4(v->sb+S_INCOMPAT,g4(v->sb+S_INCOMPAT)&~I_RECUPERA); if(!rev) v->incompat=0; memcpy(v->sb0,v->sbl->d,v->bs); if(pend&&((e=sb_directo(v,v->sb0))||(e=barrera(v)))) goto fin; if((e=huerfanos(v))) goto fin; }
	{ nodo *r=coge(v,2,&e); if(!r||!es_dir(r)) MAL(e?e:EIO); }
fin:	free(s); if(e){ v->fd=-1; suelta_todo(v); return e; } *out=v; return 0;
}
int fv_open(const char *path, int rw, flyvol **out)
{
	int f=open(path,rw?O_RDWR:O_RDONLY); if(f<0) return errno; struct stat s; if(fstat(f,&s)){ int e=errno; close(f); return e; } fv_disk k={(void*)(intptr_t)f,s.st_size,512,arch_r,arch_w,arch_s};
#ifdef DKIOCGETBLOCKCOUNT
	if(!S_ISREG(s.st_mode)){ uint64_t n=0; uint32_t b=0; if(ioctl(f,DKIOCGETBLOCKCOUNT,&n)||ioctl(f,DKIOCGETBLOCKSIZE,&b)){ int e=errno; close(f); return e; } k.size=n*b; k.sector=b; }
#endif
	int e=fv_open_disk(&k,rw,out); if(e) close(f); else (*out)->fd=f; return e;
}
const int fv_necesita_agrupar=0;
int fv_agrupa(flyvol *v){ if(!v->rw||v->hilo) return 0; int e=pthread_create(&v->h,NULL,reloj_,v); if(!e) v->hilo=1; return e; }
int fv_close(flyvol *v){ if(v->hilo){ L(v); v->para=1; pthread_cond_signal(&v->avisa); pthread_mutex_unlock(&v->m); pthread_join(v->h,NULL); } L(v); int e=sinc(v,1); pthread_mutex_unlock(&v->m); suelta_todo(v); return e; }
uint64_t fv_root(flyvol *v){ (void)v; return 2; }
/* La raíz de ext es la 2; los frentes la llaman FV_ROOT (5, la de NTFS). La 5 de ext está reservada y nunca se ve. */
#define DE(i) ((i)==FV_ROOT?2u:(u32)(i))
#define A_(i) ((i)==2?(uint64_t)FV_ROOT:(uint64_t)(i))
static nodo *cg(flyvol *v, uint64_t i, int *e){ if(i>0xffffffffu){ *e=ESTALE; return NULL; } return coge(v,DE(i),e); }
int fv_statfs(flyvol *v, fv_info *i){ L(v); memset(i,0,sizeof *i); i->bsize=v->bs; i->blocks=v->bloques-v->pri; i->bfree=quedan(v)+v->pend; memcpy(i->name,v->sb+S_NOMBRE,16); i->readonly=!v->rw; i->dirty=v->sucio0||v->marcado; pthread_mutex_unlock(&v->m); return 0; }
int fv_getattr(flyvol *v, uint64_t ino, fv_attr *a)
{ int e=0; L(v); nodo *d=cg(v,ino,&e); if(d){ memset(a,0,sizeof *a); a->ino=ino; a->size=d->tam; a->dir=es_dir(d); a->nlink=enl(d); a->tipo=modo(d); if(d->cargado){ for(int i=0;i<d->n;i++) if(d->t[i].k!=R_) a->alloc+=(u64)d->t[i].n*v->bs; } else { u64 b=g4(d->r+F_BLOQ)|((v->ro&8)?(u64)g2(d->r+F_BLOQH)<<32:0); a->alloc=b*(g4(d->r+F_BAND)&B_ENORME?v->bs:512); }
	a->mtime=hora(v,d->r,F_MTIME,F_MTIMEX); a->ctime=hora(v,d->r,F_CTIME,F_CTIMEX); a->atime=hora(v,d->r,F_ATIME,F_ATIMEX); a->btime=extra(v,d->r,F_BTIME)?hora(v,d->r,F_BTIME,F_BTIMEX):a->mtime; } U(v); return e; }
int fv_lookup(flyvol *v, uint64_t dir, const char *name, uint64_t *ino){ int e=0; donde w; L(v); nodo *d=cg(v,dir,&e); if(d&&!(e=busca(v,d,name,&w))) *ino=A_(w.ino); U(v); return e; }
int fv_nombre(flyvol *v, uint64_t dir, uint64_t ino, const char *name, char *s, size_t t){ int e=0; donde w; L(v); nodo *d=cg(v,dir,&e); if(d&&!(e=busca(v,d,name,&w))){ int l=nlen(v,w.b->d+w.o); if(w.ino!=DE(ino)) e=ENOENT; else if((size_t)l>=t) e=ENAMETOOLONG; else { memcpy(s,w.b->d+w.o+8,l); s[l]=0; } } U(v); return e; }
/* «Cookie»: byte de la carpeta donde sigue. Se relee el bloque desde el principio, por si lo que había ahí se fundió con lo anterior. */
int fv_readdir(flyvol *v, uint64_t dir, uint64_t cookie, fv_dircb cb, void *ctx, int *eof)
{
	int e=0; *eof=0; L(v); nodo *d=cg(v,dir,&e); if(d&&!es_dir(d)) e=ENOTDIR; if(!e) e=carga(v,d); char s[256];
	for(u64 l=cookie/v->bs;!e;l++){ if((s64)(l*v->bs)>=d->tam){ *eof=1; break; } bl *b=bloque_d(v,d,(u32)l,&e); if(!b){ if(e==ENOENT){ e=0; continue; } break; } for(u32 o=0;o+8<=v->bs;){ u8 *x=b->d+o; u32 r=g2(x+4), i=g4(x); int n=nlen(v,x); u64 p=l*v->bs+o; o+=r; if(p<cookie||!i||n>255||(n==1&&x[8]=='.')||(n==2&&x[8]=='.'&&x[9]=='.')) continue; if(i==11&&n==10&&!memcmp(x+8,"lost+found",10)&&dir==FV_ROOT) continue; memcpy(s,x+8,n); s[n]=0;
			int k=x[7]==2; if(!(v->incompat&I_TIPO)){ int q=0; nodo *h=coge(v,i,&q); k=h&&es_dir(h); } if(cb(ctx,A_(i),s,k,l*v->bs+o)) goto ya_; } }
ya_:	U(v); return e;
}
int fv_extents(flyvol *v, uint64_t ino, int64_t off, int64_t len, fv_extent *x, int max, int *n){ int e=0; *n=0; L(v); nodo *d=cg(v,ino,&e); if(d&&!es_fic(d)) e=es_dir(d)?EISDIR:EINVAL; if(!e) e=carga(v,d); if(!e) e=mapea(v,d,off,off+len,x,max,n); U(v); return e; }
int64_t fv_read(flyvol *v, uint64_t ino, int64_t off, void *buf, size_t len)
{
	fv_extent x[64]; int n; s64 h=0; while(h<(s64)len){ int e=0; L(v); nodo *d=cg(v,ino,&e); if(d&&!es_fic(d)) e=es_dir(d)?EISDIR:EINVAL; if(!e) e=carga(v,d); if(e){ U(v); return -e; } if(off+h>=d->tam){ U(v); break; } if((s64)len>d->tam-off) len=d->tam-off; mapea(v,d,off+h,off+len,x,64,&n); U(v); if(!n) break;
		for(int i=0;i<n;i++){ u8 *p=(u8*)buf+(x[i].logical-off); if(x[i].physical<0) memset(p,0,x[i].length); else if((e=datos(v,0,p,x[i].length,x[i].physical))) return -e; h+=x[i].length; } }
	return h;
}
int64_t fv_read_motor(flyvol *v, uint64_t ino, int64_t off, void *buf, size_t len){ return fv_read(v,ino,off,buf,len); }
/* Repite la operación una vez si falta sitio y hay algo liberado que aún no se puede usar. Entre medias se suelta el cerrojo. */
#define CON_SITIO(q,...) do { for(int vez_=0;;vez_++){ e=empieza(v,(q)); if(!e){ __VA_ARGS__; } if(e!=ENOSPC||vez_||!v->npl||suelta(v)) break; } } while(0)
static nodo *fic(flyvol *v, uint64_t ino, int *e){ nodo *d=cg(v,ino,e); if(!d) return NULL; if(!es_fic(d)){ *e=es_dir(d)?EISDIR:EINVAL; return NULL; } if(g4(d->r+F_BAND)&B_INMUTABLE){ *e=EPERM; return NULL; } return (*e=carga(v,d))?NULL:d; }
static int mapw_(flyvol *v, uint64_t ino, s64 off, s64 len, fv_extent *x, int max, int *n, int cuenta)
{
	int e=0; *n=0; nodo *d=fic(v,ino,&e); if(!d) return e; if(off<0||len<0||off+len>maximo(v,d)) return EFBIG; s64 pag=(off+len+4095)&~4095LL, bs=v->bs; if((e=prepara(v,d,(u32)(off/bs),(u32)((pag+bs-1)/bs),off,off+len,1))){ if(e!=ENOSPC) return e; mapea(v,d,off,pag,x,max,n); int k=0; while(k<*n&&x[k].physical>=0) k++; /* V sale como hueco */ *n=0; return ENOSPC; }
	for(s64 o=off;o<pag&&*n<max;){ int i=sitio(d,(u32)(o/bs)); if(i>=d->n||d->t[i].l>o/bs) return EIO; tr *t=&d->t[i]; s64 z=((s64)t->l+t->n)*bs, p=(s64)t->p*bs+(o-(s64)t->l*bs); if(z>pag) z=pag; if(*n&&x[*n-1].physical+x[*n-1].length==p) x[*n-1].length+=z-o; else { x[*n].logical=o; x[*n].physical=p; x[(*n)++].length=z-o; } o=z; }
	if(cuenta){ d->vuelo++; v->vuelo++; } return 0;
}
int fv_mapw(flyvol *v, uint64_t ino, int64_t off, int64_t len, fv_extent *x, int max, int *n, int cuenta){ int e; *n=0; L(v); CON_SITIO((u64)len/v->bs+64,e=mapw_(v,ino,off,len,x,max,n,cuenta)); U(v); return e; }
int fv_finw(flyvol *v, uint64_t ino, int64_t off, int64_t len, int bien, int cuenta)
{
	int e=0; L(v); nodo *d=cg(v,ino,&e); if(d&&cuenta&&d->vuelo>0){ d->vuelo--; v->vuelo--; } if(!d||!bien||len<=0){ U(v); return bien?e:0; }
	if(!(e=empieza(v,0))&&(d=fic(v,ino,&e))){ if(off+len>d->tam){ d->tam=off+len; grande(v,d); } e=constan(v,d,(u32)(off/v->bs),(u32)((off+len+v->bs-1)/v->bs)); tocado(v,d,1); } U(v); return e;
}
int fv_asienta(flyvol *v, uint64_t ino){ L(v); nodo *d=ino>0xffffffffu?NULL:tengo(v,DE(ino)); if(d) asienta_n(v,d); U(v); return 0; }
static int escribe(flyvol *v, uint64_t ino, s64 off, const void *buf, s64 len)
{
	int e=0; nodo *d=fic(v,ino,&e); if(!d) return e; s64 bs=v->bs, fin=off+len, a=off/bs*bs, z=(fin+bs-1)/bs*bs; if(off<0||fin>maximo(v,d)) return EFBIG; u8 *q=NULL; const u8 *w=buf; fv_extent x[2]; int n;
	if(a!=off||z!=fin){ if(posix_memalign((void**)&q,4096,z-a)) return ENOMEM; for(int k=0;k<2&&!e;k++){ s64 o=k?z-bs:a; if(k?(fin==z||z-bs==a):(a==off&&!(fin!=z&&z-bs==a))) continue; mapea(v,d,o,o+bs,x,2,&n); if(x[0].physical<0||o>=d->tam) memset(q+(o-a),0,bs); else e=datos(v,0,q+(o-a),bs,x[0].physical); } if(e){ free(q); return e; } memcpy(q+(off-a),buf,len); w=q; }
	u32 A=(u32)(a/bs), Z=(u32)(z/bs); e=prepara(v,d,A,Z,off,fin,0); for(s64 o=a;o<z&&!e;){ int i=sitio(d,(u32)(o/bs)); tr *t=&d->t[i]; s64 y=((s64)t->l+t->n)*bs; if(y>z) y=z; e=datos(v,1,(void*)(w+(o-a)),y-o,(s64)t->p*bs+(o-(s64)t->l*bs)); o=y; }
	free(q); if(!e){ if(fin>d->tam){ d->tam=fin; grande(v,d); } e=constan(v,d,A,Z); tocado(v,d,1); } return e;
}
int64_t fv_write(flyvol *v, uint64_t ino, int64_t off, const void *buf, size_t len)
{ if(!v->rw) return -EROFS; s64 h=0; int e=0; while(h<(s64)len){ s64 l=(s64)len-h; if(l>(4<<20)) l=(4<<20)-(off+h)%v->bs; L(v); CON_SITIO((u64)l/v->bs+64,e=escribe(v,ino,off+h,(const u8*)buf+h,l)); U(v); if(e) break; h+=l; } return h?h:-e; }
int64_t fv_write_directo(flyvol *v, uint64_t ino, int64_t off, const void *buf, size_t len){ return fv_write(v,ino,off,buf,len); }
static int recorta_n(flyvol *v, nodo *d, s64 size)
{
	s64 bs=v->bs, pag=(size+4095)&~4095LL; u32 a=(u32)((size+bs-1)/bs), z=(u32)(pag/bs); if(z<a) z=a; int e=0, i;
	if(size%bs){ i=sitio(d,(u32)(size/bs)); if(i<d->n&&d->t[i].l<=size/bs&&(d->t[i].k==W||d->t[i].k==D_)) if((e=ceros(v,bs-size%bs,(s64)(d->t[i].p-d->t[i].l)*bs+size))) return e; }
	if((i=parte(d,z))<0) return ENOMEM; for(int k=i;k<d->n;k++){ tr *t=&d->t[k]; if(t->k>=D_) suelta_r(v,t->p,t->n,t->k==R_); else libera(v,t->p,t->n); } d->n=i;
	if((i=parte(d,a))<0) return ENOMEM; for(int k=i;k<d->n&&!e;k++){ tr *t=&d->t[k]; if(t->k==R_) continue; if((e=ceros(v,(s64)t->n*bs,(s64)t->p*bs))) break; if(t->k!=D_){ afloja(v,t->p,t->n); t->k=D_; } }
	if(d->n) une(d,i,d->n-1); d->tsuc=d->suc=1; d->tam=size; if(!e) e=asegura(v,d); return e;
}
int fv_truncate(flyvol *v, uint64_t ino, int64_t size)
{ int e=0; L(v); if(!(e=empieza(v,0))){ nodo *d=fic(v,ino,&e); if(d){ if(size<0||size>maximo(v,d)) e=EFBIG; else if(size<d->tam) e=recorta_n(v,d,size); else if(size>d->tam){ d->tam=size; grande(v,d); } if(!e) tocado(v,d,1); } } U(v); return e; }
int fv_alloc(flyvol *v, uint64_t ino, int64_t size)
{
	int e=0; s64 o=0; while(o<size&&!e){ s64 l=size-o; if(l>(64<<20)) l=64<<20; L(v); CON_SITIO((u64)l/v->bs+64,nodo *d=fic(v,ino,&e); if(d){ u32 a=(u32)(o/v->bs), z=(u32)((o+l+v->bs-1)/v->bs); if(size>maximo(v,d)) e=EFBIG; else { int x=por_tramos(d); e=prepara(v,d,a,z,0,0,x?-1:1); int i=e?-1:parte(d,a), j=i<0?-1:parte(d,z); if(!e&&j<0) e=ENOMEM; for(int k=i;k<j&&!e;k++) if(d->t[k].k==D_){ fija(v,d->t[k].p,d->t[k].n); d->t[k].k=x?U_:W; } if(!e){ une(d,i,j); if(o+l>d->tam){ d->tam=o+l; grande(v,d); } d->tsuc=1; tocado(v,d,1); e=asegura(v,d); } } }); U(v); o+=l; } return e;
}
int fv_commit(flyvol *v, uint64_t ino, int64_t valido){ (void)v; (void)ino; (void)valido; return ENOTSUP; }
/* --- nombres --- */
static int nombre_ok(const char *n, char *s){ if(!*n||!strcmp(n,".")||!strcmp(n,"..")||strchr(n,'/')) return EINVAL; if(strlen(n)>1023) return ENAMETOOLONG; if(!forma(n,0,s)) strcpy(s,n); return strlen(s)>255?ENAMETOOLONG:0; }
static int crea_(flyvol *v, uint64_t dir, const char *s, int md, const char *a, uint64_t *ino)
{
	int e=0; donde w; nodo *d=cg(v,dir,&e); if(!d) return e; e=busca(v,d,s,&w); if(!e) return EEXIST; if(e!=ENOENT) return e; if(g4(d->r+F_BAND)&B_INMUTABLE) return EPERM; int isd=S_ISDIR(md); if(isd&&enl(d)>=65000&&!(v->ro&R_DNLINK)) return EMLINK; e=0; nodo *n=nace(v,d,md,&e); if(!n) return e;
	if(isd||(a&&strlen(a)>=60)){ u32 l; bl *b; if(!isd&&(v->incompat&I_TRAMOS)) p4(n->r+F_BAND,B_TRAMOS); e=crece_d(v,n,&l,&b); if(!e&&isd){ ent(v,b->d,n->ino,12,".",1,S_IFDIR); ent(v,b->d+12,d->ino,fin_d(v)-12,"..",2,S_IFDIR); cola(v,n,b); p2(n->r+F_ENLACES,2); } else if(!e){ memcpy(b->d,a,strlen(a)); sucia(v,b); n->tam=strlen(a); } }
	else if(a){ memcpy(n->r+F_MAPA,a,strlen(a)); n->tam=strlen(a); n->cargado=n->tsuc=0; }
	if(!e) e=pon_ent(v,d,n->ino,s,(int)strlen(s),md); if(e){ mata(v,n); return e; } if(isd) enlaces(v,d,1); *ino=A_(n->ino); return 0;
}
int fv_create(flyvol *v, uint64_t dir, const char *name, int isdir, uint64_t *ino){ char s[1024]; int e=nombre_ok(name,s); if(e) return e; L(v); CON_SITIO(16,e=crea_(v,dir,s,isdir?S_IFDIR|0755:S_IFREG|0644,NULL,ino)); U(v); return e; }
int fv_symlink(flyvol *v, uint64_t dir, const char *name, const char *destino, uint64_t *ino){ char s[1024]; int e=nombre_ok(name,s); if(e) return e; if(!*destino) return ENOENT; if(strlen(destino)>=v->bs) return ENAMETOOLONG; L(v); CON_SITIO(16,e=crea_(v,dir,s,S_IFLNK|0777,destino,ino)); U(v); return e; }
int fv_readlink(flyvol *v, uint64_t ino, char *s, size_t t)
{ int e=0; L(v); nodo *d=cg(v,ino,&e); if(d){ if(modo(d)!=S_IFLNK) e=EINVAL; else if((u64)d->tam>=t||d->tam>=v->bs) e=ENAMETOOLONG; else if(corto(v,d)) memcpy(s,d->r+F_MAPA,d->tam); else if(!(e=carga(v,d))){ bl *b=d->n&&!d->t[0].l?lee(v,d->t[0].p):NULL; if(!b) e=EIO; else memcpy(s,b->d,d->tam); } if(!e) s[d->tam]=0; } U(v); return e; }
int fv_link(flyvol *v, uint64_t ino, uint64_t dir, const char *name)
{ char s[1024]; int e=nombre_ok(name,s); if(e) return e; L(v); CON_SITIO(16,{ donde w; nodo *n=cg(v,ino,&e), *d=n?cg(v,dir,&e):NULL; if(d){ if(es_dir(n)) e=EPERM; else if(enl(n)>=65000) e=EMLINK; else { e=busca(v,d,s,&w); if(!e) e=EEXIST; else if(e==ENOENT) e=pon_ent(v,d,n->ino,s,(int)strlen(s),modo(n)); if(!e) enlaces(v,n,1); } } }); U(v); return e; }
static int quita_(flyvol *v, uint64_t dir, const char *name)
{ int e=0; donde w; nodo *d=cg(v,dir,&e); if(!d||(e=busca(v,d,name,&w))) return e; if(w.ino<primera(v)) return EPERM; nodo *n=coge(v,w.ino,&e); if(!n) return e; if(g4(n->r+F_BAND)&(B_INMUTABLE|0x20)) return EPERM; if(es_dir(n)){ if((e=vacia(v,n))) return e; if((e=busca(v,d,name,&w))) return e; quita_ent(v,d,&w); e=mata(v,n); enlaces(v,d,-1); return e; } if(enl(n)<=1&&(es_fic(n)||(modo(n)==S_IFLNK&&!corto(v,n)))&&(e=carga(v,n))) return e; quita_ent(v,d,&w); return baja_enl(v,n); }
int fv_remove(flyvol *v, uint64_t dir, const char *name){ int e; L(v); if(!(e=empieza(v,0))) e=quita_(v,dir,name); U(v); return e; }
static void aparte(const char *n, uint64_t ino, char *s, size_t t){ size_t l=strlen(n); if(l>180){ l=180; while(l&&(n[l]&0xC0)==0x80) l--; } snprintf(s,t,"%.*s.flyfuse-%llx",(int)l,n,(unsigned long long)ino); }
/* El cambio entero entra en la misma transacción: tras un corte está todo o no está nada. */
static int mueve(flyvol *v, uint64_t dir, const char *name, uint64_t nd, const char *nn, char *ap)
{
	int e=0; donde w, x; if(ap) *ap=0; nodo *a=cg(v,dir,&e), *b=a?cg(v,nd,&e):NULL; if(!b||(e=busca(v,a,name,&w))) return e; if(!es_dir(b)) return ENOTDIR; if(w.ino<primera(v)) return EPERM; nodo *s=coge(v,w.ino,&e), *o=NULL; if(!s) return e; int sd=es_dir(s), ln=(int)strlen(nn), md=modo(s); e=busca(v,b,nn,&x); if(e&&e!=ENOENT) return e; int hay_=!e; e=0;
	if(sd&&a!=b) for(u32 i=b->ino;i!=2;){ if(i==s->ino) return EINVAL; nodo *q=coge(v,i,&e); donde y; if(!q||(e=carga(v,q))||(e=busca1(v,q,"..",2,&y))) return e?e:EIO; if(y.ino==i) return EIO; i=y.ino; }
	if(hay_&&x.ino==s->ino){ if(a!=b||x.b!=w.b||x.o!=w.o) return 0; u8 *y=x.b->d+x.o; if(nlen(v,y)==ln&&!memcmp(y+8,nn,ln)) return 0; hay_=0; }      /* el mismo, o solo cambian los acentos */
	if(sd&&a!=b&&enl(b)>=65000&&!(v->ro&R_DNLINK)&&!hay_) return EMLINK;
	if(hay_){ if(x.ino<primera(v)) return EPERM; if(!(o=coge(v,x.ino,&e))) return e; int od=es_dir(o); if(od&&!sd) return EISDIR; if(!od&&sd) return ENOTDIR; if(od&&(e=vacia(v,o))) return e; if(!od&&enl(o)<=1&&(es_fic(o)||!corto(v,o))&&modo(o)!=S_IFCHR&&(e=carga(v,o))&&e!=EINVAL) return e; e=0;
		if(!od&&ap){ aparte(nn,A_(o->ino),ap,256); if((e=pon_ent(v,b,o->ino,ap,(int)strlen(ap),modo(o)))){ *ap=0; return e; } if((e=busca(v,b,nn,&x))) return e; }
		cambia_ent(v,b,x.b,x.o,s->ino,md); tocado(v,b,1); if(od){ e=mata(v,o); enlaces(v,b,-1); } else if(!ap) e=baja_enl(v,o); else tocado(v,o,0); if(e) return e; }
	else if((e=pon_ent(v,b,s->ino,nn,ln,md))) return e;
	donde y; if((e=busca(v,a,name,&y))) return e;      /* el sitio pudo cambiar al crecer la carpeta */
	{ int l=(int)strlen(name); u8 *q=y.b->d+y.o; if(y.ino!=s->ino||(a==b&&nlen(v,q)==ln&&!memcmp(q+8,nn,ln)&&strcmp(name,nn))){ char t[1024]; e=ENOENT; for(int k=0;k<2&&e;k++) if(forma(name,k,t)&&strcmp(t,nn)) e=busca1(v,a,t,(int)strlen(t),&y); if(e) return EIO; } (void)l; }
	quita_ent(v,a,&y); if(sd&&a!=b){ donde p; if((e=carga(v,s))||(e=busca1(v,s,"..",2,&p))) return e; cambia_ent(v,s,p.b,p.o,b->ino,S_IFDIR); enlaces(v,a,-1); enlaces(v,b,1); } tocado(v,s,0); return 0;
}
int fv_rename(flyvol *v, uint64_t dir, const char *name, uint64_t nd, const char *nn, char *ap){ char s[1024]; int e=nombre_ok(nn,s); if(e) return e; L(v); CON_SITIO(16,e=mueve(v,dir,name,nd,s,ap)); U(v); return e; }
int fv_settimes(flyvol *v, uint64_t ino, const struct timespec *m, const struct timespec *b, const struct timespec *a)
{ int e; L(v); if(!(e=empieza(v,0))){ nodo *d=cg(v,ino,&e); if(d){ if(m) sello(v,d->r,F_MTIME,F_MTIMEX,m); if(a) sello(v,d->r,F_ATIME,F_ATIMEX,a); if(b&&extra(v,d->r,F_BTIME)) sello(v,d->r,F_BTIME,F_BTIMEX,b); tocado(v,d,0); } } U(v); return e; }
/* --- sacar --- */
int fv_sync(flyvol *v){ L(v); int e=!v->rw?0:v->marcado&&!reposo(v)?suelta(v):sinc(v,0); if(v->fallo) e=EIO; U(v); return e; }
int fv_reposo(flyvol *v){ L(v); int e=sinc(v,1); U(v); return e; }
int fv_entrega(flyvol *v){ L(v); int e=!v->rw||!v->marcado?0:reposo(v)?-1:suelta(v); U(v); return e; }
void fv_get_counters(flyvol *v, fv_counters *c, int reset){ *c=v->cnt; if(reset) memset(&v->cnt,0,sizeof v->cnt); }
