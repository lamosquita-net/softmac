/* SPDX-License-Identifier: GPL-2.0-or-later */
/* FlyFUSE - frente NFSv3 local, mínimo. Solo escucha en 127.0.0.1. PROTOTIPO: solo para imágenes de prueba.
 * Un hilo por conexión. Uso: flynfs imagen [-w]  → imprime el puerto y sirve hasta recibir SIGTERM/SIGINT. */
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
#include <unistd.h>
#include "flyvol.h"
#define MAXIO (1<<20)
#define TAM (MAXIO+65536)
static flyvol *V; static int RW,RAPIDO; /* RAPIDO: un vaciado cada 2 s en vez de uno por fichero */
static void *latido(void*x){ for(;;){ sleep(2); fv_sync(V);} return x; }
static uint64_t VERF; static uint32_t UID,GID; static uint64_t ops[22];
typedef struct { unsigned char *p,*fin; int mal; } B;
static uint32_t g32(B*b){ if(b->fin-b->p<4){b->mal=1;return 0;} uint32_t x; memcpy(&x,b->p,4); b->p+=4; return ntohl(x); }
static uint64_t g64(B*b){ uint64_t h=g32(b); return h<<32|g32(b); }
static unsigned char *gop(B*b,uint32_t*n){ *n=g32(b); uint32_t r=(*n+3)&~3u; if(b->mal||*n>TAM||(size_t)(b->fin-b->p)<r){b->mal=1;*n=0;return b->p;} unsigned char*x=b->p; b->p+=r; return x; }
static void p32(B*b,uint32_t x){ if(b->fin-b->p<4){b->mal=1;return;} x=htonl(x); memcpy(b->p,&x,4); b->p+=4; }
static void p64(B*b,uint64_t x){ p32(b,x>>32); p32(b,(uint32_t)x); }
static void pop(B*b,const void*d,uint32_t n){ p32(b,n); uint32_t r=(n+3)&~3u; if((size_t)(b->fin-b->p)<r){b->mal=1;return;} memset(b->p+(r?r-4:0),0,r?4:0); memmove(b->p,d,n); if(r>n)memset(b->p+n,0,r-n); b->p+=r; }
static void pfh(B*b,uint64_t ino){ uint64_t f[2]={0x464c59465553ULL,ino}; pop(b,f,16); }
static uint64_t gfh(B*b){ uint32_t n; uint64_t f[2]={0,0}; unsigned char*x=gop(b,&n); if(n==16) memcpy(f,x,16); if(f[0]!=0x464c59465553ULL){b->mal=1;return 0;} return f[1]; }
static void gname(B*b,char*s){ uint32_t n; unsigned char*x=gop(b,&n); if(n>1023||memchr(x,'/',n)||memchr(x,0,n)){b->mal=1;n=0;} memcpy(s,x,n); s[n]=0; }
static uint32_t st(int e){ switch(e){ case 0:return 0; case EPERM:return 1; case ENOENT:return 2; case EIO:return 5; case EACCES:return 13; case EEXIST:return 17; case ENOTDIR:return 20; case EISDIR:return 21; case EINVAL:return 22; case EFBIG:return 27; case ENOSPC:return 28; case EROFS:return 30; case ENAMETOOLONG:return 63; case ENOTEMPTY:return 66; case ESTALE:return 70; case ENOTSUP:case EOPNOTSUPP:return 10004; default:return 5; } }
static void ptime(B*b,struct timespec t){ p32(b,(uint32_t)t.tv_sec); p32(b,(uint32_t)t.tv_nsec); }
static void pattr(B*b,fv_attr*a){ p32(b,a->dir?2:1); p32(b,a->dir?0755:0644); p32(b,a->nlink); p32(b,UID); p32(b,GID); p64(b,a->size); p64(b,a->alloc); p64(b,0); p64(b,7); p64(b,a->ino); ptime(b,a->atime); ptime(b,a->mtime); ptime(b,a->ctime); }
static void post(B*b,uint64_t ino){ fv_attr a; if(ino&&!fv_getattr(V,ino,&a)){ p32(b,1); pattr(b,&a);} else p32(b,0); }
static void wcc(B*b,uint64_t ino){ p32(b,0); post(b,ino); }
static void sattr(B*b,int*hay,uint64_t*size){ *hay=0; if(g32(b))g32(b); if(g32(b))g32(b); if(g32(b))g32(b); if(g32(b)){*hay=1;*size=g64(b);} if(g32(b)==2){g32(b);g32(b);} if(g32(b)==2){g32(b);g32(b);} }
struct rd { B*o; unsigned char*lim; int plus; };
static int emit(void*x,uint64_t ino,const char*n,int dir,uint64_t next){ (void)dir; struct rd*r=x; size_t l=strlen(n); if(r->o->p+l+(r->plus?160:40)>r->lim) return 1; p32(r->o,1); p64(r->o,ino); pop(r->o,n,(uint32_t)l); p64(r->o,next); if(r->plus) p32(r->o,0),p32(r->o,1),pfh(r->o,ino); return 0; }
static void nfs(uint32_t pr,B*i,B*o){
	char n[1024],m[1024]; uint64_t f,g,ino=0; int e; fv_attr a; if(pr<22) __sync_add_and_fetch(&ops[pr],1);
	if(pr==0) return;
	f=gfh(i); if(i->mal){ p32(o,10001); p32(o,0); if(pr==2||(pr>=7&&pr<=15)||pr==21) p32(o,0); return; }
	switch(pr){
	case 1: e=fv_getattr(V,f,&a); p32(o,st(e)); if(!e) pattr(o,&a); break;
	case 2: { int h; uint64_t s; sattr(i,&h,&s); e=h?fv_truncate(V,f,s):0; p32(o,st(e)); wcc(o,f); break; }
	case 3: gname(i,n); if(!strcmp(n,".")||!strcmp(n,"..")){ ino=f==FV_ROOT?f:0; e=ino?0:!strcmp(n,".")?(ino=f,0):ENOENT; } else e=fv_lookup(V,f,n,&ino); p32(o,st(e)); if(!e){ pfh(o,ino); post(o,ino);} post(o,f); break;
	case 4: { uint32_t q=g32(i); p32(o,0); post(o,f); p32(o,RW?q:q&~0x1cu); break; }
	case 5: p32(o,22); post(o,f); break;
	case 6: { uint64_t off=g64(i); uint32_t c=g32(i); if(c>MAXIO)c=MAXIO; unsigned char*ini=o->p; p32(o,0); post(o,f); unsigned char*cab=o->p; unsigned char*dat=cab+12;
		int64_t r=fv_read(V,f,off,dat,c); if(r<0){ o->p=ini; p32(o,st((int)-r)); post(o,f); break; }
		e=fv_getattr(V,f,&a); p32(o,(uint32_t)r); p32(o,e||off+r>=a.size); p32(o,(uint32_t)r); o->p+=r; while(r&3){*o->p++=0;r++;} break; }
	case 7: { uint64_t off=g64(i); g32(i); g32(i); uint32_t l; unsigned char*d=gop(i,&l); int64_t r=i->mal?-EINVAL:fv_write(V,f,off,d,l); p32(o,r<0?st((int)-r):0); wcc(o,f); if(r>=0){ p32(o,(uint32_t)r); p32(o,0); p64(o,VERF);} break; }
	case 8: case 9: { gname(i,n); int h=0; uint64_t s=0; if(pr==8){ uint32_t how=g32(i); if(how<2) sattr(i,&h,&s); e=fv_create(V,f,n,0,&ino); if(e==EEXIST&&how!=1) e=fv_lookup(V,f,n,&ino); if(!e&&h) e=fv_truncate(V,ino,s);} else e=fv_create(V,f,n,1,&ino);
		p32(o,st(e)); if(!e){ p32(o,1); pfh(o,ino); post(o,ino);} wcc(o,f); break; }
	case 10: case 11: case 15: p32(o,10004); if(pr==15) post(o,0); wcc(o,f); break;
	case 12: case 13: gname(i,n); e=fv_remove(V,f,n); p32(o,st(e)); wcc(o,f); break;
	case 14: gname(i,n); g=gfh(i); gname(i,m); e=i->mal?EINVAL:fv_rename(V,f,n,g,m); p32(o,st(e)); wcc(o,f); wcc(o,g); break;
	case 16: case 17: { uint64_t ck=g64(i); g64(i); uint32_t c=g32(i); if(pr==17) c=g32(i); if(c>65536)c=65536; unsigned char*ini=o->p; p32(o,0); post(o,f); p64(o,VERF); struct rd r={o,ini+c-16,pr==17}; int eof; e=fv_readdir(V,f,ck,emit,&r,&eof); if(e){ o->p=ini; p32(o,st(e)); post(o,f);} else { p32(o,0); p32(o,eof);} break; }
	case 18: { fv_info s; fv_statfs(V,&s); p32(o,0); post(o,f); p64(o,s.blocks*s.bsize); p64(o,s.bfree*s.bsize); p64(o,s.bfree*s.bsize); p64(o,1u<<30); p64(o,1u<<30); p64(o,1u<<30); p32(o,0); break; }
	case 19: p32(o,0); post(o,f); p32(o,MAXIO);p32(o,MAXIO);p32(o,4096);p32(o,MAXIO);p32(o,MAXIO);p32(o,4096);p32(o,65536); p64(o,(1ULL<<44)-1); p32(o,0);p32(o,100); p32(o,0x18); break;
	case 20: p32(o,0); post(o,f); p32(o,1024);p32(o,255);p32(o,1);p32(o,1);p32(o,1);p32(o,1); break;
	case 21: e=RAPIDO?0:fv_sync(V); p32(o,st(e)); wcc(o,f); if(!e) p64(o,VERF); break; }
}
static int leer(int s,void*b,size_t n){ char*p=b; while(n){ ssize_t r=read(s,p,n); if(r<=0) return -1; p+=r;n-=r;} return 0; }
static void *conex(void*x){ int s=(int)(intptr_t)x; unsigned char*in=malloc(TAM),*out=malloc(TAM);
	for(;;){ size_t n=0; uint32_t h; do{ if(leer(s,&h,4)) goto fin; h=ntohl(h); size_t l=h&0x7fffffff; if(n+l>TAM||leer(s,in+n,l)) goto fin; n+=l; } while(!(h>>31));
		B i={in,in+n,0},o={out+4,out+TAM,0}; uint32_t xid=g32(&i); if(g32(&i)) continue; g32(&i); uint32_t prog=g32(&i),ver=g32(&i),pr=g32(&i),k; g32(&i); gop(&i,&k); g32(&i); gop(&i,&k); (void)ver;
		p32(&o,xid);p32(&o,1);p32(&o,0);p32(&o,0);p32(&o,0);
		if(prog==100003){ p32(&o,0); nfs(pr,&i,&o);} else if(prog==100005){ p32(&o,0); if(pr==1){ p32(&o,0); pfh(&o,FV_ROOT); p32(&o,1); p32(&o,1);} } else p32(&o,1);
		uint32_t l=(uint32_t)(o.p-out-4); h=htonl(l|0x80000000u); memcpy(out,&h,4); unsigned char*p=out; size_t q=l+4; while(q){ ssize_t w=write(s,p,q); if(w<=0) goto fin; p+=w;q-=w; } }
fin: close(s); free(in); free(out); return NULL; }
int main(int c,char**a){ if(c<2) return 2; RW=c>2&&!strcmp(a[2],"-w"); RAPIDO=RW&&getenv("FV_RAPIDO"); int e=fv_open(a[1],RW,&V); if(e){ fprintf(stderr,"no se abre%s: %s\n",RW?" para escribir":"",strerror(e)); return 1; }
	UID=getuid();GID=getgid(); arc4random_buf(&VERF,8); signal(SIGPIPE,SIG_IGN); sigset_t ss; sigemptyset(&ss); sigaddset(&ss,SIGTERM); sigaddset(&ss,SIGINT); pthread_sigmask(SIG_BLOCK,&ss,NULL);
	int s=socket(AF_INET,SOCK_STREAM,0); struct sockaddr_in d={.sin_family=AF_INET,.sin_addr.s_addr=htonl(INADDR_LOOPBACK)}; socklen_t l=sizeof d; if(bind(s,(void*)&d,l)||listen(s,8)) return 1; getsockname(s,(void*)&d,&l); printf("%d\n",ntohs(d.sin_port)); fflush(stdout);
	extern void *aceptar(void*); pthread_t t; if(RAPIDO) pthread_create(&t,NULL,latido,NULL); pthread_create(&t,NULL,aceptar,(void*)(intptr_t)s); int sig; sigwait(&ss,&sig);
	fv_counters k; fv_get_counters(V,&k,0); fprintf(stderr,"NFS: getattr %llu lookup %llu access %llu read %llu write %llu create %llu readdir %llu+%llu commit %llu | disco: %llu lecturas %llu escrituras\n",ops[1],ops[3],ops[4],ops[6],ops[7],ops[8],ops[16],ops[17],ops[21],k.reads,k.writes);
	e=fv_close(V); fprintf(stderr,"cierre: %d\n",e); return e; }
void *aceptar(void*x){ int s=(int)(intptr_t)x; for(;;){ int f=accept(s,NULL,NULL); if(f<0) return NULL; int u=1; setsockopt(f,IPPROTO_TCP,TCP_NODELAY,&u,sizeof u); u=4<<20; setsockopt(f,SOL_SOCKET,SO_SNDBUF,&u,sizeof u); setsockopt(f,SOL_SOCKET,SO_RCVBUF,&u,sizeof u); pthread_t t; pthread_create(&t,NULL,conex,(void*)(intptr_t)f); pthread_detach(t);} }
