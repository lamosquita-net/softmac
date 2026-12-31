/* FlyFUSE - frente NFSv3 local, mínimo. Solo escucha en 127.0.0.1. PROTOTIPO: solo para imágenes de prueba.
 * Uso: flynfs imagen [-w]  → imprime el puerto y sirve hasta recibir SIGTERM/SIGINT. */
#include <arpa/inet.h>
#include <errno.h>
#include <netinet/tcp.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/uio.h>
#include <time.h>
#include <unistd.h>
#include "flyvol.h"
#include "flyio.h"
#include <fcntl.h>
#include <sys/disk.h>
#include <sys/param.h>
#include <sys/mount.h>
#include <grp.h>
#include <DiskArbitration/DiskArbitration.h>
#include <sys/file.h>
#include <os/log.h>
#include <stdatomic.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#define MAXIO (1<<20)
#define TAM (MAXIO+65536)
/* En el registro de macOS (process == "flynfs"): los accesos de 2 s o más y, al acabar, el resumen. Solo sitios y tamaños, nunca nombres. */
static void lento(int wr,off_t o,size_t n,double s,int pw,off_t po,size_t pn){ os_log(OS_LOG_DEFAULT,"FlyFUSE: %{public}s lenta: %.1f s, %zu bytes en %lld; antes, %{public}s de %zu bytes en %lld",wr?"escritura":"lectura",s,n,(long long)o,pw?"escritura":"lectura",pn,(long long)po); }
static int AGRUPADO;      /* el motor tiene su propio reloj y su diario: no hace falta latido() */
static flyvol *V; static int RW,RAPIDO; /* RAPIDO: un vaciado cada 2 s en vez de uno por fichero. La escritura se da por guardada y el cliente se ahorra el COMMIT */
static struct flyio *FIO; static int CERROJO=-1; static pthread_rwlock_t vivo=PTHREAD_RWLOCK_INITIALIZER; /* al terminar se coge para siempre: nadie toca el volumen mientras se cierra */
static void *latido(void*x){ for(;;){ sleep(2); pthread_rwlock_rdlock(&vivo); if(!FIO||fv_entrega(V)<0) fv_sync(V); else flyio_sync(FIO); pthread_rwlock_unlock(&vivo); } return x; }
static int GIRA=100; /* µs */
static uint64_t LLAVE=0x464c59465553ULL, VERF; static const char *PUNTO; static _Atomic int dado, corte, visto; static void ya(int x){ (void)x; visto=1; corte=1; } static void una(int x){ (void)x; dado=0; } static uint32_t UID,GID;
/* Acabar: cualquier hilo o señal escribe en este tubo y main cierra el volumen. Con sigwait, la señal podía caer en un hilo del sistema y matar el proceso sin cerrar. */
static int FIN[2]; static void acaba(int x){ int e=errno; (void)x; char c=1; (void)!write(FIN[1],&c,1); errno=e; }
 static uint64_t ops[22],tie[22];
typedef struct { unsigned char *p,*fin; int mal; } B;
static uint32_t g32(B*b){ if(b->fin-b->p<4){b->mal=1;return 0;} uint32_t x; memcpy(&x,b->p,4); b->p+=4; return ntohl(x); }
static uint64_t g64(B*b){ uint64_t h=g32(b); return h<<32|g32(b); }
static unsigned char *gop(B*b,uint32_t*n){ *n=g32(b); uint32_t r=(*n+3)&~3u; if(b->mal||*n>TAM||(size_t)(b->fin-b->p)<r){b->mal=1;*n=0;return b->p;} unsigned char*x=b->p; b->p+=r; return x; }
static void p32(B*b,uint32_t x){ if(b->fin-b->p<4){b->mal=1;return;} x=htonl(x); memcpy(b->p,&x,4); b->p+=4; }
static void p64(B*b,uint64_t x){ p32(b,x>>32); p32(b,(uint32_t)x); }
static void pop(B*b,const void*d,uint32_t n){ p32(b,n); uint32_t r=(n+3)&~3u; if((size_t)(b->fin-b->p)<r){b->mal=1;return;} memset(b->p+(r?r-4:0),0,r?4:0); memmove(b->p,d,n); if(r>n)memset(b->p+n,0,r-n); b->p+=r; }
static void pfh(B*b,uint64_t ino){ uint64_t f[2]={LLAVE,ino}; pop(b,f,16); }
static uint64_t gfh(B*b){ uint32_t n; uint64_t f[2]={0,0}; unsigned char*x=gop(b,&n); if(n==16) memcpy(f,x,16); if(f[0]!=LLAVE){b->mal=1;return 0;} return f[1]; }
static void gname(B*b,char*s){ uint32_t n; unsigned char*x=gop(b,&n); if(n>1023||memchr(x,'/',n)||memchr(x,0,n)){b->mal=1;n=0;} memcpy(s,x,n); s[n]=0; }
static uint32_t st(int e){ switch(e){ case 0:return 0; case EPERM:return 1; case ENOENT:return 2; case EIO:return 5; case EACCES:return 13; case EEXIST:return 17; case ENOTDIR:return 20; case EISDIR:return 21; case EINVAL:return 22; case EFBIG:return 27; case ENOSPC:return 28; case EROFS:return 30; case ENAMETOOLONG:return 63; case ENOTEMPTY:return 66; case ESTALE:return 70; case ENOTSUP:case EOPNOTSUPP:return 10004; default:return 5; } }
static void ptime(B*b,struct timespec t){ p32(b,(uint32_t)t.tv_sec); p32(b,(uint32_t)t.tv_nsec); }
/* Como FAT y exFAT en macOS: el disco es de todos los usuarios del Mac. Los comprimidos y cifrados de NTFS, solo para leer. */
static void pattr(B*b,fv_attr*a){ int l=a->tipo==S_IFLNK; p32(b,a->dir?2:l?5:1); p32(b,a->dir||l?0777:a->motor==2?0444:0666); p32(b,a->nlink); p32(b,UID); p32(b,GID); p64(b,a->size); p64(b,a->alloc); p64(b,0); p64(b,7); p64(b,a->ino); ptime(b,a->atime); ptime(b,a->mtime); ptime(b,a->ctime); }
/* Icono del disco en el Finder. Por NFS macOS pone el de un disco de red, salvo que la raíz tenga icono propio: un «.VolumeIcon.icns» y, en «._.», la
 * marca que lo dice. Los dos se inventan aquí: en el disco no se escribe nada y no salen al listar. Si el disco trae los suyos, valen esos. */
#define VICO 0xF1F0000000000001ULL
#define VDOS 0xF1F0000000000002ULL
static unsigned char *ICO; static int64_t nico; static struct timespec tico;
static const unsigned char DOS[82]={0,5,0x16,7, 0,2,0,0, 'M','a','c',' ','O','S',' ','X',' ',' ',' ',' ',' ',' ',' ',' ', 0,2, 0,0,0,9,0,0,0,50,0,0,0,32, 0,0,0,2,0,0,0,82,0,0,0,0, 0,0,0,0,0,0,0,0,4};
static void icono(const char *f){ struct stat z; int d=open(f,O_RDONLY); if(d<0) return; if(!fstat(d,&z)&&z.st_size>0&&z.st_size<(8<<20)&&(ICO=malloc(z.st_size))&&read(d,ICO,z.st_size)==z.st_size) nico=z.st_size; close(d); clock_gettime(CLOCK_REALTIME,&tico); }
static int virt(uint64_t f){ return nico&&(f==VICO||f==VDOS); }
static int ga(uint64_t f,fv_attr*a){ if(!virt(f)) return fv_getattr(V,f,a); memset(a,0,sizeof *a); a->ino=f; a->tipo=S_IFREG; a->nlink=1; a->size=f==VICO?nico:sizeof DOS; a->alloc=(a->size+4095)&~4095ULL; a->atime=a->mtime=a->ctime=tico; return 0; }
static int busca(uint64_t d,const char*n,uint64_t*o){ int e=fv_lookup(V,d,n,o); if(e==ENOENT&&nico&&d==FV_ROOT){ if(!strcmp(n,".VolumeIcon.icns")){ *o=VICO; return 0; } if(!strcmp(n,"._.")){ *o=VDOS; return 0; } } return e; }
static void post(B*b,uint64_t ino){ fv_attr a; if(ino&&!ga(ino,&a)){ p32(b,1); pattr(b,&a);} else p32(b,0); }
/* Cómo estaba antes del cambio. Sin esto el cliente cree que lo cambió otro, y tira lo que tenía en memoria (datos y nombres). */
typedef struct { int hay; fv_attr a; } antes_t;
static antes_t antes(uint64_t ino){ antes_t x; x.hay=!ga(ino,&x.a); return x; }
static void wcc(B*b,uint64_t ino,const antes_t*x){ p32(b,x->hay); if(x->hay){ p64(b,x->a.size); ptime(b,x->a.mtime); ptime(b,x->a.ctime); } post(b,ino); }
/* Lo que se pide cambiar. Permisos y dueño se leen y se dejan pasar. Fechas: 0 no tocar, 1 ahora, 2 la que se da ([0] acceso, [1] cambio). */
typedef struct { int hay, q[2]; uint64_t size; struct timespec t[2]; } sat;
static void sattr(B*b,sat*a){ memset(a,0,sizeof *a); for(int k=0;k<3;k++) if(g32(b)) g32(b); if(g32(b)){ a->hay=1; a->size=g64(b); } for(int k=0;k<2;k++) if((a->q[k]=(int)g32(b))==2){ a->t[k].tv_sec=g32(b); a->t[k].tv_nsec=g32(b); if(a->t[k].tv_nsec>999999999) b->mal=1; } else if(a->q[k]==1) clock_gettime(CLOCK_REALTIME,&a->t[k]); }
static int aplica(uint64_t f,sat*a){ int e=a->hay?fv_truncate(V,f,a->size):0; if(!e&&(a->q[0]||a->q[1])) e=RW?fv_settimes(V,f,a->q[1]?&a->t[1]:NULL,NULL,a->q[0]?&a->t[0]:NULL):EROFS; return e; }
struct rd { B*o; unsigned char*lim; int plus; };
static int emit(void*x,uint64_t ino,const char*n,int dir,uint64_t next){ (void)dir; struct rd*r=x; size_t l=strlen(n); if(r->o->p+l+(r->plus?160:40)>r->lim) return 1; p32(r->o,1); p64(r->o,ino); pop(r->o,n,(uint32_t)l); p64(r->o,next); if(r->plus) p32(r->o,0),p32(r->o,1),pfh(r->o,ino); return 0; }
static void nfs(uint32_t pr,B*i,B*o){
	char n[1024],m[1024]; uint64_t f,g,ino=0; int e; fv_attr a; if(pr<22) __sync_add_and_fetch(&ops[pr],1);
	if(pr==0) return;
	f=gfh(i); if(i->mal){ p32(o,10001); p32(o,0); if(pr==2||(pr>=7&&pr<=15)||pr==21) p32(o,0); return; }
	antes_t x={0},y={0}; if(pr==2||(pr>=7&&pr<=9)||(pr>=12&&pr<=14)||pr==21) x=antes(f);
	if(virt(f)&&pr!=1&&pr!=18&&pr!=19&&pr!=20){ int w=pr==2||(pr>=7&&pr<=15)||pr==21; if(pr==4){ uint32_t q=g32(i); p32(o,0); post(o,f); p32(o,q&1); } else if(pr==6){ uint64_t off=g64(i); uint32_t c=g32(i); ga(f,&a); if(off>a.size) off=a.size; if(c>a.size-off) c=(uint32_t)(a.size-off); if(c>MAXIO) c=MAXIO;
			p32(o,0); post(o,f); p32(o,c); p32(o,off+c>=a.size); pop(o,(f==VICO?ICO:DOS)+off,c); } else { p32(o,st(EACCES)); if(w) wcc(o,f,&x); else post(o,f); if(pr==14) wcc(o,f,&x); } return; }
	switch(pr){
	case 1: e=ga(f,&a); p32(o,st(e)); if(!e) pattr(o,&a); break;
	case 2: { sat s; sattr(i,&s); e=i->mal?EINVAL:aplica(f,&s); p32(o,st(e)); wcc(o,f,&x); break; }
	case 3: gname(i,n); if(!strcmp(n,".")||!strcmp(n,"..")){ ino=f==FV_ROOT?f:0; e=ino?0:!strcmp(n,".")?(ino=f,0):ENOENT; } else e=busca(f,n,&ino); p32(o,st(e)); if(!e){ pfh(o,ino); post(o,ino);} post(o,f); break;
	case 4: { uint32_t q=g32(i); p32(o,0); post(o,f); fv_attr a; int solo=!virt(f)&&!ga(f,&a)&&!a.dir&&a.motor==2; p32(o,!RW?q&~0x1cu:solo?q&~0xcu:q); break; }
	case 5: { char l[4200]; e=fv_readlink(V,f,l,sizeof l); p32(o,st(e)); post(o,f); if(!e) pop(o,l,(uint32_t)strlen(l)); break; }
	case 6: { uint64_t off=g64(i); uint32_t c=g32(i); if(c>MAXIO)c=MAXIO; unsigned char*ini=o->p; p32(o,0); post(o,f); unsigned char*cab=o->p; unsigned char*dat=cab+12;
		int64_t r=fv_read(V,f,off,dat,c); if(r<0){ o->p=ini; p32(o,st((int)-r)); post(o,f); break; }
		e=ga(f,&a); p32(o,(uint32_t)r); p32(o,e||off+r>=a.size); p32(o,(uint32_t)r); o->p+=r; while(r&3){*o->p++=0;r++;} break; }
	case 7: { uint64_t off=g64(i); g32(i); g32(i); uint32_t l; unsigned char*d=gop(i,&l); int64_t r=i->mal?-EINVAL:fv_write(V,f,off,d,l); p32(o,r<0?st((int)-r):0); wcc(o,f,&x); if(r>=0){ p32(o,(uint32_t)r); p32(o,RAPIDO?2:0); p64(o,VERF);} break; }
	case 8: case 9: { gname(i,n); sat s={0}; if(pr==8){ uint32_t how=g32(i); if(how<2) sattr(i,&s); e=fv_create(V,f,n,0,&ino); if(e==EEXIST&&how!=1) e=fv_lookup(V,f,n,&ino); if(!e) e=aplica(ino,&s);} else e=fv_create(V,f,n,1,&ino);
		p32(o,st(e)); if(!e){ p32(o,1); pfh(o,ino); post(o,ino);} wcc(o,f,&x); break; }
	case 10: { gname(i,n); sat s; sattr(i,&s); uint32_t l; char d[4200]; unsigned char*q=gop(i,&l); if(l>=sizeof d) i->mal=1,l=0; memcpy(d,q,l); d[l]=0; e=i->mal?EINVAL:fv_symlink(V,f,n,d,&ino); p32(o,st(e)); if(!e){ p32(o,1); pfh(o,ino); post(o,ino);} wcc(o,f,&x); break; }
	case 11: p32(o,10004); wcc(o,f,&x); break;
	case 15: g=gfh(i); gname(i,n); if(!i->mal) y=antes(g); e=i->mal?EINVAL:fv_link(V,f,g,n); p32(o,st(e)); post(o,f); wcc(o,g,&y); break;
	case 12: case 13: gname(i,n); e=fv_remove(V,f,n); p32(o,st(e)); wcc(o,f,&x); break;
	case 14: gname(i,n); g=gfh(i); gname(i,m); if(!i->mal) y=antes(g); e=i->mal?EINVAL:fv_rename(V,f,n,g,m,NULL); p32(o,st(e)); wcc(o,f,&x); wcc(o,g,&y); break;
	case 16: case 17: { uint64_t ck=g64(i); g64(i); uint32_t c=g32(i); if(pr==17) c=g32(i); if(c>65536)c=65536; unsigned char*ini=o->p; p32(o,0); post(o,f); p64(o,VERF); struct rd r={o,ini+c-16,pr==17}; int eof; e=fv_readdir(V,f,ck,emit,&r,&eof); if(e){ o->p=ini; p32(o,st(e)); post(o,f);} else { p32(o,0); p32(o,eof);} break; }
	case 18: { fv_info s; fv_statfs(V,&s); p32(o,0); post(o,f); p64(o,s.blocks*s.bsize); p64(o,s.bfree*s.bsize); p64(o,s.bfree*s.bsize); p64(o,1u<<30); p64(o,1u<<30); p64(o,1u<<30); p32(o,0); break; }
	case 19: p32(o,0); post(o,f); p32(o,MAXIO);p32(o,MAXIO);p32(o,4096);p32(o,MAXIO);p32(o,MAXIO);p32(o,4096);p32(o,65536); p64(o,(1ULL<<44)-1); p32(o,0);p32(o,100); p32(o,0x1b); break;
	case 20: p32(o,0); post(o,f); p32(o,1024);p32(o,255);p32(o,1);p32(o,1);p32(o,1);p32(o,1); break;
	case 21: e=RAPIDO?0:fv_sync(V); p32(o,st(e)); wcc(o,f,&x); if(!e) p64(o,VERF); break; }
}
/* Espera activa: entre una petición y la siguiente pasan unas decenas de µs, menos de lo que cuesta dormir el hilo y despertarlo. */
static void acecha(int s){ char x; uint64_t t=clock_gettime_nsec_np(CLOCK_UPTIME_RAW)+(uint64_t)GIRA*1000; do { ssize_t r=recv(s,&x,1,MSG_PEEK|MSG_DONTWAIT); if(r>=0||errno!=EAGAIN) return; } while(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)<t); }
static int leer(int s,void*b,size_t n){ char*p=b; while(n){ ssize_t r=read(s,p,n); if(r<=0) return -1; p+=r;n-=r;} return 0; }
/* Cada conexión: quien recibe atiende lo pequeño en el acto. Las lecturas grandes van a NLEE hilos y las escrituras grandes a
 * uno solo, en su orden (fuera de orden dejarían huecos); así se recibe, se trabaja y se contesta a la vez. */
#define NLEE 4
typedef struct ped { struct ped *sig; size_t n; unsigned char *in; } ped;
typedef struct { ped *a,*z; int n; pthread_cond_t c; } cola;
typedef struct { int s, fin, mal; pthread_mutex_t m, w; pthread_cond_t hueco; cola l, e; ped *libres; } con;
static void despide(void);
static void atiende(con*c,unsigned char*in,size_t n,unsigned char*out){
	B i={in,in+n,0},o={out+4,out+TAM,0}; uint32_t xid=g32(&i); if(g32(&i)) return; g32(&i); uint32_t prog=g32(&i),ver=g32(&i),pr=g32(&i),k,h; g32(&i); gop(&i,&k); g32(&i); gop(&i,&k); (void)ver;
	p32(&o,xid);p32(&o,1);p32(&o,0);p32(&o,0);p32(&o,0);
	if(prog==100003){ p32(&o,0); uint64_t t=clock_gettime_nsec_np(CLOCK_UPTIME_RAW); pthread_rwlock_rdlock(&vivo); nfs(pr,&i,&o); pthread_rwlock_unlock(&vivo); if(pr<22) __sync_add_and_fetch(&tie[pr],clock_gettime_nsec_np(CLOCK_UPTIME_RAW)-t); } else if(prog==100005){ p32(&o,0); if(pr==1){ if(PUNTO&&dado++) p32(&o,13); else { p32(&o,0); pfh(&o,FV_ROOT); p32(&o,1); p32(&o,1); } } else if(pr==3&&PUNTO) despide(); } else p32(&o,1);
	uint32_t l=(uint32_t)(o.p-out-4); h=htonl(l|0x80000000u); memcpy(out,&h,4); unsigned char*p=out; size_t q=l+4;
	pthread_mutex_lock(&c->w); while(q && !c->mal){ ssize_t w=write(c->s,p,q); if(w<=0){ if(w<0&&errno==EINTR) continue; c->mal=1; shutdown(c->s,SHUT_RDWR); break; } p+=w;q-=w; } pthread_mutex_unlock(&c->w); }
/* 1: lectura grande; 2: escritura; 0: lo demás. Solo mira la cabecera. */
static int clase(unsigned char*in,size_t n){ B i={in,in+n,0}; uint32_t k; g32(&i); if(g32(&i)) return 0; g32(&i); uint32_t prog=g32(&i); g32(&i); uint32_t pr=g32(&i); g32(&i); gop(&i,&k); g32(&i); gop(&i,&k); if(prog!=100003) return 0; if(pr==7) return 2; if(pr!=6) return 0; gfh(&i); g64(&i); return g32(&i)>=32768 && !i.mal; }
struct ar { con*c; cola*q; };
static void *obrero(void*x){ struct ar a=*(struct ar*)x; free(x); con*c=a.c; unsigned char*out=malloc(TAM); pthread_mutex_lock(&c->m);
	for(;;){ ped*p=a.q->a; if(!p){ if(c->fin) break; pthread_cond_wait(&a.q->c,&c->m); continue; } if(!(a.q->a=p->sig)) a.q->z=NULL; pthread_mutex_unlock(&c->m);
		if(out) atiende(c,p->in,p->n,out); pthread_mutex_lock(&c->m); a.q->n--; p->sig=c->libres; c->libres=p; pthread_cond_signal(&c->hueco); }
	pthread_mutex_unlock(&c->m); free(out); return NULL; }
static void *conex(void*x){ con*c=calloc(1,sizeof *c); c->s=(int)(intptr_t)x; unsigned char*out=malloc(TAM); pthread_t t[NLEE+1]; int nt=0; pthread_mutex_init(&c->m,NULL); pthread_mutex_init(&c->w,NULL); pthread_cond_init(&c->hueco,NULL); pthread_cond_init(&c->l.c,NULL); pthread_cond_init(&c->e.c,NULL);
	for(int k=0;k<32;k++){ ped*p=malloc(sizeof *p); p->in=malloc(TAM); p->sig=c->libres; c->libres=p; }
	for(int k=0;k<=NLEE;k++){ struct ar*a=malloc(sizeof *a); a->c=c; a->q=k<NLEE?&c->l:&c->e; if(!pthread_create(&t[nt],NULL,obrero,a)) nt++; else free(a); } int hilos=nt==NLEE+1;
	for(;;){ pthread_mutex_lock(&c->m); while(!c->libres) pthread_cond_wait(&c->hueco,&c->m); ped*p=c->libres; c->libres=p->sig; pthread_mutex_unlock(&c->m);
		size_t n=0; uint32_t h; int mal=0; acecha(c->s); do{ if(leer(c->s,&h,4)){ mal=1; break; } h=ntohl(h); size_t l=h&0x7fffffff; if(n+l>TAM||leer(c->s,p->in+n,l)){ mal=1; break; } n+=l; } while(!(h>>31));
		int k=mal||!hilos?0:clase(p->in,n); pthread_mutex_lock(&c->m); if(k==2 && n<32768 && !c->e.n) k=0;      /* pequeña y sin otras delante: en el acto */
		if(k){ cola*q=k==1?&c->l:&c->e; p->n=n; p->sig=NULL; if(q->z) q->z->sig=p; else q->a=p; q->z=p; q->n++; pthread_cond_signal(&q->c); pthread_mutex_unlock(&c->m); continue; }
		pthread_mutex_unlock(&c->m); if(!mal) atiende(c,p->in,n,out); pthread_mutex_lock(&c->m); p->sig=c->libres; c->libres=p; pthread_mutex_unlock(&c->m); if(mal) break; }
	pthread_mutex_lock(&c->m); c->fin=1; pthread_cond_broadcast(&c->l.c); pthread_cond_broadcast(&c->e.c); pthread_mutex_unlock(&c->m); for(int k=0;k<nt;k++) pthread_join(t[k],NULL);
	close(c->s); corte=1; while(c->libres){ ped*p=c->libres; c->libres=p->sig; free(p->in); free(p); } free(out); free(c); return NULL; }
/* El NFS de macOS trocea a 64 KB como mucho: flyio (la capa del G5) junta los trozos, lee por adelantado y escribe en segundo plano. */
static int64_t io_r(void*x,void*b,int64_t n,int64_t o){ return flyio_pread(x,b,n,o); }
static int64_t io_w(void*x,const void*b,int64_t n,int64_t o){ return flyio_pwrite(x,b,n,o); }
static int io_s(void*x){ return flyio_sync(x); }
static int abre(const char*p,int rw){
	/* Siempre por /dev/rdiskN. Por /dev/diskN macOS guarda lo escrito en su memoria y lo lleva al disco cuando y en el orden que quiere: el diario no
	 * protegería de un tirón (0.4), y quien lo tenga abierto a la vez vería copias viejas. */
	char crudo[64]; if(!strncmp(p,"/dev/disk",9)&&strlen(p)<40){ snprintf(crudo,sizeof crudo,"/dev/r%s",p+5); p=crudo; }
	if(getenv("FV_SINFLYIO")) return fv_open(p,rw,&V);
	/* Cerrojo: nunca dos puentes con el mismo disco. Se suelta al acabar el proceso, después de cerrar el volumen. */
	int f=open(p,O_RDONLY); struct stat z; if(f>=0){ int n=0, e; while((e=flock(f,LOCK_EX|LOCK_NB)?errno:0)==EWOULDBLOCK&&n++<80) usleep(100000);      /* el de antes puede estar aún cerrando: hasta 8 s */
		if(e){ close(f); return e==EWOULDBLOCK?EBUSY:e; } } if(f<0||fstat(f,&z)) return errno; int64_t t=z.st_size; uint32_t bs=512; if(!S_ISREG(z.st_mode)){ uint64_t n=0; if(ioctl(f,DKIOCGETBLOCKSIZE,&bs)||ioctl(f,DKIOCGETBLOCKCOUNT,&n)){ int e=errno; close(f); return e; } t=(int64_t)n*bs; }
	flyio_slow=lento; CERROJO=f; if(!(FIO=flyio_open(p,rw,t,256))) return errno;      /* 64 MB */
	fv_disk k={FIO,t,bs,io_r,io_w,io_s}; int e=fv_open_disk(&k,rw,&V); if(e){ flyio_close(FIO); FIO=NULL; return e; }
	/* Hasta la 0.4.5 faltaba esto: NTFS se montaba SIN el diario y uno de cada cuatro cortes dejaba el volumen para chkdsk */
	if(rw&&fv_necesita_agrupar){ int z=fv_agrupa(V); AGRUPADO=!z; if(z) os_log(OS_LOG_DEFAULT,"FlyFUSE: sin diario (%d)",z); } return 0; }
/* Mira la tabla de volúmenes sin preguntar a ninguno: cada segundo, y muy seguido durante un segundo cuando macOS corta la conexión, que es lo que
 * hace al desmontar; así el disco queda libre enseguida para expulsarlo. Quien monta avisa con SIGUSR1 de que ya está
 * montado. Si no avisa: 5 s sin peticiones, o un minuto sin ninguna. */
static int montado(void){ struct statfs *m; int n=getmntinfo_r_np(&m,MNT_NOWAIT), hay=0; if(n<=0) return 1; for(int k=0;k<n;k++) hay|=!strcmp(m[k].f_mntonname,PUNTO)&&!strcmp(m[k].f_fstypename,"nfs"); free(m); return hay; }
/* macOS no sabe que el volumen NFS sale de ese disco. Nos apuntamos en el gestor de discos: si alguien
 * pide expulsarlo, se desmonta, se cierra y solo entonces se le da paso. Si hay ficheros abiertos, se contesta «ocupado».
 * No se reserva el disco (DADiskClaim): en Mojave deja parado al gestor 10 s. Borrarlo montado ya lo impide que esté abierto. */
static char DISCO[64]; static _Atomic int pidiendo, despedida; static dispatch_semaphore_t cerrado;
/* macOS se despide (MOUNTPROC_UMNT) dentro del propio desmontaje, y no lo da por acabado hasta que contestamos: se cierra el disco antes de contestar, y
 * quien lo pida a continuación para borrarlo o expulsarlo lo encuentra libre. Mientras se desmonta, el volumen ya no sale en la tabla; si sale, la
 * despedida no es de macOS y no se hace caso. */
static void despide(void){ if(!visto||montado()) return; despedida=1; acaba(0); if(!dispatch_semaphore_wait(cerrado,dispatch_time(DISPATCH_TIME_NOW,30000000000LL))) dispatch_semaphore_signal(cerrado); }
static DADissenterRef suelta(void){ static int ya_; if(ya_) return NULL;      /* por si preguntan más de una vez */
	pidiendo=1; int no=0; for(int k=0;k<20&&(no=montado()&&unmount(PUNTO,0))&&errno==EBUSY;k++) usleep(100000);      /* puede ser el sistema, que lo está mirando un instante */
	if(no){ pidiendo=0; return DADissenterCreate(NULL,kDAReturnBusy,NULL); } acaba(0); if(dispatch_semaphore_wait(cerrado,dispatch_time(DISPATCH_TIME_NOW,30000000000LL))) return DADissenterCreate(NULL,kDAReturnBusy,NULL); dispatch_semaphore_signal(cerrado);
	ya_=1; const char *q=getenv("FLY_PAUSA"); if(q) usleep(atoi(q)*1000); return NULL; }
static DADissenterRef expulsan(DADiskRef d, void*x){ (void)x; const char *n=DADiskGetBSDName(d); size_t l=n?strlen(n):0; return l&&!strncmp(n,DISCO,l)&&(!DISCO[l]||DISCO[l]=='s')?suelta():NULL; }
static void apunta(void){ if(!*DISCO) return; DASessionRef ses=DASessionCreate(NULL); if(!ses) return; DASessionSetDispatchQueue(ses,dispatch_queue_create("flyfuse.discos",NULL)); DARegisterDiskEjectApprovalCallback(ses,NULL,expulsan,NULL); }
static void *mientras(void*x){ uint64_t antes=0, cambio=clock_gettime_nsec_np(CLOCK_UPTIME_RAW), ini=cambio, rapido=0; int ap=0; for(;;){ uint64_t t=clock_gettime_nsec_np(CLOCK_UPTIME_RAW); if(atomic_exchange(&corte,0)) rapido=t+1000000000ULL;
	if(montado()) visto=1; if(visto&&!ap){ ap=1; apunta(); } if(!montado()) { uint64_t n=0; for(int k=0;k<22;k++) n+=ops[k]; if(n!=antes){ antes=n; cambio=t; } if(visto||(n&&t-cambio>5000000000ULL)||t-ini>60000000000ULL){ acaba(0); return x; } }
	if(!visto||t<rapido) usleep(20000); else for(int k=0;k<50&&!corte;k++) usleep(20000); } }
int main(int c,char**a){ if(c<2||pipe(FIN)) return 2; if(getenv("FV_GIRA")) GIRA=atoi(getenv("FV_GIRA")); RW=c>2&&!strcmp(a[2],"-w"); RAPIDO=RW&&getenv("FV_RAPIDO"); int e=abre(a[1],RW); if(e){ fprintf(stderr,"no se abre%s: %s\n",RW?" para escribir":"",strerror(e)); return 1; }
	/* FLY_PUNTO: lo ha lanzado mount_flyfuse_X. Se acaba solo cuando ese volumen se desmonta. La llave de los ficheros es al azar y NO se da por la red:
	 * va por la tubería a quien monta, que se la pasa al núcleo. Hasta la 1.0 se daba al primero que la pidiera, y otro usuario del Mac podía adelantarse.
	 * SIGUSR2 (solo si hay que recurrir a mount_nfs, que la pide): se da una vez. Con el disco ya abierto, deja de ser root. */
	if((PUNTO=getenv("FLY_PUNTO"))){ signal(SIGUSR1,ya); dado=1; signal(SIGUSR2,una); const char *ic=getenv("FLY_ICONO"); if(ic) icono(ic); arc4random_buf(&LLAVE,8); setsid(); if(chdir("/")) return 1; const char *u=getenv("FLY_UID"), *g=getenv("FLY_GID"); if(!getuid()&&u&&g&&atoi(u)&&(setgroups(0,NULL)||setgid(atoi(g))||setuid(atoi(u)))) return 1; }
	UID=getuid();GID=getgid(); arc4random_buf(&VERF,8); signal(SIGPIPE,SIG_IGN); struct sigaction sa={.sa_handler=acaba,.sa_flags=SA_RESTART}; sigaction(SIGTERM,&sa,NULL); sigaction(SIGINT,&sa,NULL);
	int s=socket(AF_INET,SOCK_STREAM,0); struct sockaddr_in d={.sin_family=AF_INET,.sin_addr.s_addr=htonl(INADDR_LOOPBACK)}; socklen_t l=sizeof d; if(bind(s,(void*)&d,l)||listen(s,8)) return 1; getsockname(s,(void*)&d,&l); printf("%d",ntohs(d.sin_port)); if(PUNTO) printf(" %016llx",LLAVE); puts(""); fflush(stdout);
	extern void *aceptar(void*); pthread_t t; cerrado=dispatch_semaphore_create(0); if(!strncmp(a[1],"/dev/disk",9)) strlcpy(DISCO,a[1]+5,sizeof DISCO); if(PUNTO) pthread_create(&t,NULL,mientras,NULL); if(RAPIDO&&!AGRUPADO) pthread_create(&t,NULL,latido,NULL); pthread_create(&t,NULL,aceptar,(void*)(intptr_t)s); char fin; while(read(FIN[0],&fin,1)<0&&errno==EINTR); pthread_rwlock_wrlock(&vivo);
	fv_counters k; fv_get_counters(V,&k,0); fprintf(stderr,"NFS: getattr %llu lookup %llu access %llu read %llu write %llu create %llu readdir %llu+%llu commit %llu | disco: %llu lecturas %llu escrituras\n",ops[1],ops[3],ops[4],ops[6],ops[7],ops[8],ops[16],ops[17],ops[21],k.reads,k.writes);
	fprintf(stderr,"µs por petición:"); for(int j=0;j<22;j++) if(ops[j]) fprintf(stderr," %d:%.0f",j,tie[j]/1e3/ops[j]); fputs("\n",stderr);
	e=fv_close(V); if(FIO && flyio_close(FIO) && !e) e=errno?errno:EIO; fprintf(stderr,"cierre: %d\n",e); close(CERROJO); { struct flyio_stats *z=&flyio_stats; os_log(OS_LOG_DEFAULT,"FlyFUSE: cierre %d; escrito %.1f MB en %.1f s, %lu veces con %lu saltos; leído %.1f MB en %.1f s, %lu veces; la más lenta, %.1f s",e,z->bytes[1]/1e6,z->secs[1],z->count[1],z->jumps,z->bytes[0]/1e6,z->secs[0],z->count[0],z->worst); } if(cerrado) dispatch_semaphore_signal(cerrado); if(pidiendo) sleep(5); else if(despedida) usleep(300000);      /* que salga la respuesta */
	return e; }
void *aceptar(void*x){ int s=(int)(intptr_t)x; for(;;){ int f=accept(s,NULL,NULL); if(f<0) return NULL; int u=1; setsockopt(f,IPPROTO_TCP,TCP_NODELAY,&u,sizeof u); u=4<<20; setsockopt(f,SOL_SOCKET,SO_SNDBUF,&u,sizeof u); setsockopt(f,SOL_SOCKET,SO_RCVBUF,&u,sizeof u); pthread_t t; pthread_create(&t,NULL,conex,(void*)(intptr_t)f); pthread_detach(t);} }
