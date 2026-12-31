/* FlyFUSE: lo que macOS y la Utilidad de Discos llaman para un formato (GPL 2 o posterior). Un solo programa con varios nombres:
 *   flyfuse_X.util -p disco …          ¿es nuestro? Solo dice que sí si el formato está activado en el panel. -k: identificador
 *   newfs_flyfuse_X [-2|-3|-4] [-v nombre] disco      formatear
 *   fsck_flyfuse_X -n|-y disco                        verificar | reparar
 *   mount_flyfuse_X [-o opciones] disco carpeta       montar: FSKit desde macOS 15.4; antes, el puente NFS local
 * X es ntfs o ext (compilar con -DFLYEXT). Las herramientas (mkntfs, ntfsfix, ntfsresize | mke2fs, e2fsck) van en la misma carpeta. */
#include <errno.h>
#include <fcntl.h>
#include <mach-o/dyld.h>
#include <arpa/inet.h>
#include <nfs/rpcv2.h>
#include <nfs/nfsproto.h>
#include <nfs/nfs.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/disk.h>
#include <sys/file.h>
#include <sys/ioctl.h>
#include <sys/loadable_fs.h>
#include <sys/mount.h>
#include <sys/param.h>
#include <sys/stat.h>
#include <os/log.h>
#include <pwd.h>
#include <grp.h>
#include <sys/sysctl.h>
#include <sys/wait.h>
#include <unistd.h>
#ifdef FLYEXT
#define X "ext"
#else
#define X "ntfs"
#include "flyvol.h"
#endif
#ifndef FSUC_GETUUID
#define FSUC_GETUUID 'k'
#endif
extern char **environ;
static char aqui[PATH_MAX];      /* carpeta de este programa */
static const char *ajustes(void){ const char *t=getenv("FLYFUSE_AJUSTES"); return t&&getuid()==geteuid()&&geteuid()?t:"/Library/Application Support/FlyFUSE/ajustes.txt"; }      /* la variable, solo para pruebas y nunca como root */
/* «ntfs activo si». Sin fichero o sin la línea vale lo que se diga aquí: apagado, para no quitarle discos a nadie sin querer. */
static int ajuste(const char *que, int si){ FILE *f=fopen(ajustes(),"r"); if(!f) return si; char l[200], a[20], b[20], c[20]; while(fgets(l,sizeof l,f)) if(sscanf(l,"%19s %19s %19s",a,b,c)==3&&!strcasecmp(a,X)&&!strcasecmp(b,que)) si=!strcasecmp(c,"si"); fclose(f); return si; }
static int corre_(char **v, int mudo){ pid_t p; int r, s; posix_spawn_file_actions_t f; posix_spawn_file_actions_init(&f); if(mudo) posix_spawn_file_actions_addopen(&f,1,"/dev/null",O_WRONLY,0); fflush(stdout); if((r=posix_spawn(&p,v[0],&f,NULL,v,environ))){ fprintf(stderr,"FlyFUSE: no se puede lanzar %s: %s\n",v[0],strerror(r)); return 127; } while(waitpid(p,&s,0)<0) if(errno!=EINTR) return 127; return WIFEXITED(s)?WEXITSTATUS(s):128; }
static int corre(char **v){ return corre_(v,0); }
static char *junto(const char *n){ char *p; asprintf(&p,"%s/%s",aqui,n); return p; }
/* Siempre el disco por bloques: las herramientas no escriben en sectores enteros */
static char *disco(const char *d){ char *p; if(!strncmp(d,"/dev/rdisk",10)) asprintf(&p,"/dev/%s",d+6); else if(!strncmp(d,"/dev/",5)||*d=='/') p=strdup(d); else asprintf(&p,"/dev/%s",d); return p; }
/* Todo lo nuestro va por /dev/rdiskN: por /dev/diskN hay copias en la memoria de macOS que pueden ser viejas, y lo escrito llega al disco sin orden */
static char *crudo(const char *d){ char *b; struct stat s; return !strncmp(d,"/dev/disk",9)&&asprintf(&b,"/dev/r%s",d+5)>0&&!stat(b,&s)?b:strdup(d); }
/* Montado por quien sea, o abierto por nuestro puente (que tiene el cerrojo mientras no ha terminado de cerrar) */
static int montado(const char *d)
{
	struct statfs *m; int n=getmntinfo(&m,MNT_NOWAIT); size_t l=strlen(d); for(int i=0;i<n;i++) if(!strncmp(m[i].f_mntfromname,d,l)&&(!m[i].f_mntfromname[l]||m[i].f_mntfromname[l]=='/')) return 1;
	int f=open(crudo(d),O_RDONLY); if(f<0) return 0; for(n=0;n<50&&flock(f,LOCK_EX|LOCK_NB)&&errno==EWOULDBLOCK;n++) usleep(100000); close(f); return n==50;
}
static int lee(int f, void *b, off_t o, size_t n){ static unsigned char t[8192] __attribute__((aligned(4096))); if(pread(f,t,8192,0)!=8192||o+n>8192) return -1; memcpy(b,t+o,n); return 0; }

static int sonda(const char *d, int id)
{
	int f=open(crudo(d),O_RDONLY); if(f<0) return FSUR_IO_FAIL; unsigned char s[1024]; int r=FSUR_UNRECOGNIZED;
#ifdef FLYEXT
	if(!lee(f,s,1024,1024)&&s[56]==0x53&&s[57]==0xEF){ char n[17]={0}; memcpy(n,s+120,16); r=FSUR_RECOGNIZED;
		if(id){ const unsigned char *u=s+104; printf("%02X%02X%02X%02X-%02X%02X-%02X%02X-%02X%02X-%02X%02X%02X%02X%02X%02X",u[0],u[1],u[2],u[3],u[4],u[5],u[6],u[7],u[8],u[9],u[10],u[11],u[12],u[13],u[14],u[15]); r=FSUR_IO_SUCCESS; } else printf("%s",*n?n:"ext"); }
	close(f);
#else
	int si=!lee(f,s,0,512)&&!memcmp(s+3,"NTFS    ",8); close(f);
	if(si&&id){ const unsigned char *u=s+0x48; printf("%02X%02X%02X%02X-%02X%02X-%02X%02X-0000-000000000000",u[0],u[1],u[2],u[3],u[4],u[5],u[6],u[7]); r=FSUR_IO_SUCCESS; }
	else if(si){ char *v[]={junto("ntfslabel"),"-n","-f","-q",(char*)d,NULL}; fflush(stdout); int p[2]; char n[1024]=""; pid_t h; if(!pipe(p)&&!(h=fork())){ dup2(p[1],1); int q=open("/dev/null",O_WRONLY); dup2(q,2); close(p[0]); execv(v[0],v); _exit(1); } close(p[1]); ssize_t k, t=0; while((k=read(p[0],n+t,sizeof n-1-t))>0) t+=k; n[t]=0; n[strcspn(n,"\n")]=0; int e; waitpid(h,&e,0); printf("%s",*n&&!e?n:"NTFS"); r=FSUR_RECOGNIZED; }
#endif
	return r;
}
/* ¿Nadie más tiene abierto el disco por bloques? Si alguien lo tiene, macOS sigue enseñando copias viejas de lo que se escribe por /dev/rdiskN; al cerrarlo
 * el último, las tira todas. Se comprueba cambiando un momento el primer sector y mirando si por el otro lado se ve el cambio; luego se deja como estaba. */
static int sector(const char *d, unsigned char *b, int w){ int f=open(d,w?O_WRONLY:O_RDONLY); if(f<0) return 0; ssize_t n=w?pwrite(f,b,4096,0):pread(f,b,4096,0); return !close(f)&&n==4096; }
static int nadie(const char *d, const char *r, int seg)
{
	static unsigned char o[4096] __attribute__((aligned(4096))), a[4096] __attribute__((aligned(4096))), b[4096] __attribute__((aligned(4096))); if(!sector(r,o,0)) return 0;
	for(int i=0;i<seg*5;i++){ if(i) usleep(200000); if(!sector(d,b,0)) return 0; memcpy(a,o,4096); arc4random_buf(a,512); int si=sector(r,a,1)&&sector(d,b,0)&&!memcmp(a,b,4096); if(!sector(r,o,1)) return 0; if(sector(d,b,0)&&si&&!memcmp(o,b,4096)) return 1; }
	return 0;
}
/* Tamaño del disco en bytes, tamaño de sector y dónde empieza la partición dentro del disco entero (en sectores; 0 si no se sabe o es una imagen suelta) */
#define BASE _IOR('d',73,uint64_t)      /* DKIOCGETBASE: Apple no la publica en sys/disk.h, pero su newfs_msdos vive de ella */
static uint64_t medida(const char *d, uint64_t *base)
{
	uint32_t s=512; uint64_t n=0, b=0; struct stat st; *base=0; int f=open(crudo(d),O_RDONLY); if(f<0) return 0;
	if(!fstat(f,&st)&&S_ISREG(st.st_mode)) n=st.st_size; else if(!ioctl(f,DKIOCGETBLOCKSIZE,&s)&&s&&!ioctl(f,DKIOCGETBLOCKCOUNT,&n)){ n*=s; if(!ioctl(f,BASE,&b)) *base=b/s; }
	close(f); return n;
}
static int formatea(int c, char **a)
{
	const char *n="", *t="4"; int o; while((o=getopt(c,a,"v:234F"))!=-1) if(o=='v') n=optarg; else if(o>='2'&&o<='4') t=o=='2'?"2":o=='3'?"3":"4"; else if(o!='F'){ fprintf(stderr,"uso: %s [-2|-3|-4] [-v nombre] disco\n",a[0]); return 1; }
	if(optind!=c-1){ fprintf(stderr,"falta el disco\n"); return 1; } char *d=disco(a[optind]); if(montado(d)){ fprintf(stderr,"%s está montado\n",d); return 1; }
	uint64_t ini, tam=medida(d,&ini);
#ifdef FLYEXT
	char k[8], e[17]; snprintf(k,8,"ext%s",t); strlcpy(e,n,sizeof e); size_t l=strlen(e); while(l&&(n[l]&0xC0)==0x80) e[--l]=0;      /* 16 bytes, sin partir una letra */
	char *v[]={junto("mke2fs"),"-F","-q","-t",k,"-E",*t=='4'?"nodiscard,lazy_itable_init=1":"nodiscard","-L",e,NULL,NULL,NULL,NULL,NULL,NULL}; int j=9;
	if(*t=='4'){ v[j++]="-O"; v[j++]="^orphan_file,^metadata_csum_seed"; }      /* esas dos no las abre un Linux de antes de 2022 */
	/* El diario se escribe entero a cero: de serie, 128-256 MB en un USB de 16 a 128 GB, casi un minuto. Con 64 MB protege igual */
	if(*t!='2'&&tam>16ull<<30&&tam<=128ull<<30){ v[j++]="-J"; v[j++]="size=64"; } v[j]=d;
#else
	/* Dónde empieza y la «geometría» solo las usa Windows para arrancar desde el disco. mkntfs no sabe averiguarlas en macOS y lo avisaba (0.4.1): 63 y 255 son las que pone Windows */
	(void)t; (void)tam; char p[24]; snprintf(p,sizeof p,"%llu",(unsigned long long)(ini>>32?0:ini)); char *v[]={junto("mkntfs"),"-F","-Q","-q","-p",p,"-S","63","-H","255","-L",(char*)n,d,NULL};
#endif
	printf("Formateando en %s\n",X); fflush(stdout);
	/* Por /dev/diskN macOS lo parte en trozos de 4 KB y un USB tarda media hora: se escribe por /dev/rdiskN. Nuestro mke2fs lo sabe usar; nuestro mkntfs
	 * lo abre él, por flyio, si no se le dice FLY_LENTO */
	char *b; if(!strncmp(d,"/dev/disk",9)&&asprintf(&b,"/dev/r%s",d+5)>0&&nadie(d,b,3)){ int i=0, r;
#ifdef FLYEXT
		while(v[i]!=d) i++; v[i]=b;
#endif
		if((r=corre(v))) return 1; if(nadie(d,b,10)) return 0; if(v[i]==b) v[i]=d; }
	setenv("FLY_LENTO","1",1);
	return corre(v)?1:0;
}
#ifndef FLYEXT
static int DF; static uint32_t SEC=512;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ int64_t h=0; while(h<n){ ssize_t r=pread(DF,(char*)b+h,n-h,o+h); if(r<0&&errno==EINTR) continue; if(r<=0) return r<0?-1:h; h+=r; } return h; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ int64_t h=0; while(h<n){ ssize_t r=pwrite(DF,(const char*)b+h,n-h,o+h); if(r<0&&errno==EINTR) continue; if(r<=0) return -1; h+=r; } return h; }
static int vac(void*c){ if(!ioctl(DF,DKIOCSYNCHRONIZECACHE,NULL)) return 0; struct stat s; return fstat(DF,&s)||(S_ISREG(s.st_mode)&&fcntl(DF,F_FULLFSYNC)&&fsync(DF))?-1:0; }      /* por /dev/rdiskN no queda nada en macOS; falta la memoria del disco, y muchos USB no saben vaciarla */
#endif
/* 0: bien o arreglado; 8: hay que reparar, o no se puede */
static int revisa(int c, char **a)
{
	int y=0,q=0,o; while((o=getopt(c,a,"nyfpq"))!=-1) if(o=='q') q=1; else if(o=='y'||o=='p') y=1; else if(o=='?') return 8; if(optind!=c-1) return 8; char *d=disco(a[optind]);
	if(y&&montado(d)){ fprintf(stderr,"%s está montado: no se puede reparar\n",d); return 8; }
#ifdef FLYEXT
	/* -q: lo pregunta el gestor de discos antes de montar, y hay que contestar en el acto (revisarlo entero hacía desistir a la Utilidad de Discos: 0.4).
	 * Con diario, un corte lo recupera el propio montaje; solo se manda reparar si está marcado con errores, o si es ext2 y no se cerró bien */
	if(q){ unsigned char s[1024]; int f=open(crudo(d),O_RDONLY), e=f<0||lee(f,s,1024,1024); if(f>=0) close(f); return e||(s[58]&2)||(!(s[92]&4)&&!(s[58]&1))?8:0; }
	d=crudo(d);      /* además, mucho más rápido: ver formatea() */
	char *v[]={junto("e2fsck"),"-f",y?"-y":"-n",d,NULL}; int r=corre(v); if(r==0||(y&&r==1)) return 0; if(!y&&r==4) printf("Hay errores: usa «Reparar»\n"); return 8;
#else
	struct stat st; if((DF=open(crudo(d),y?O_RDWR:O_RDONLY))<0||fstat(DF,&st)){ perror(d); return 8; } uint64_t nb=0; int64_t t=st.st_size; if(!S_ISREG(st.st_mode)){ if(ioctl(DF,DKIOCGETBLOCKSIZE,&SEC)||ioctl(DF,DKIOCGETBLOCKCOUNT,&nb)){ perror(d); return 8; } t=nb*SEC; }
	fv_disk k={NULL,t,SEC,rd,wr,vac}; flyvol *v; fv_info i; int e=fv_open_disk(&k,0,&v), h=0; if(!e){ fv_statfs(v,&i); e=fv_close(v); }
	if(q){ if(e||!i.dirty){ close(DF); return e?8:0; } e=!fv_propio()&&fv_ajeno(&k); close(DF); return e?0:8; }      /* a medias por Windows: no hay nada que podamos reparar; se montará solo para leer */
	char *mira[]={junto("ntfsresize"),"-i","-f","-P",d,NULL};
	if(e){ printf("No se puede leer el volumen (%s)\n",strerror(e)); if(!y) return 8; }
	if(!y){ close(DF); int r=corre_(mira,1); if(r) printf("El volumen tiene errores\n"); if(i.dirty) printf("El volumen no se cerró bien\n"); if(r||i.dirty) printf("Usa «Reparar»\n"); else printf("El volumen está bien\n"); return r||i.dirty?8:0; }
	if(!e&&!i.dirty){ close(DF); if(!corre_(mira,1)){ printf("El volumen está bien: no hay nada que reparar\n"); return 0; } printf("Hay errores que solo sabe arreglar Windows: chkdsk /f\n"); return 8; }
	if(!e){ if((e=fv_recupera(&k,&h))){ printf("No se ha podido aplicar el diario de FlyFUSE (%s)\n",strerror(e)); return 8; } if(h) printf("Aplicado el diario de FlyFUSE: recuperado lo último que se escribió\n"); }
	/* Sin nuestro diario, puede que Windows dejara algo a medias en el suyo: ntfsfix lo vaciaría y se perdería */
	if(!e&&!h&&(e=fv_ajeno(&k))){ printf(e==EBUSY?"Windows está en hibernación o con «inicio rápido» en este disco. Ábrelo en Windows y apágalo del todo\n":"Windows dejó cambios sin terminar. Hay que pasar chkdsk /f en Windows\n"); return 8; }
	close(DF); char *arr[]={junto("ntfsfix"),d,NULL}, *lim[]={arr[0],"-d",d,NULL};
	if(corre_(arr,1)){ printf("Hay que pasar chkdsk /f en Windows\n"); return 8; }
	if(corre_(mira,1)){ printf("Quedan errores: hay que pasar chkdsk /f en Windows. El volumen sigue marcado\n"); return 8; }      /* la marca solo se quita si la comprobación sale limpia */
	if(corre_(lim,1)) return 8; printf("Reparado\n"); return 0;
#endif
}
/* Monta el puente como hace mount_nfs, pero declarando de dónde viene (NFS_MATTR_MNTFROM): macOS toma como nombre del volumen lo que hay tras la última
 * barra, así que se declara «disk4s1@FlyFUSE:/Nombre». No puede empezar por /dev/: el gestor de discos buscaría un disco que se llamase así, con nombre y
 * todo, y el Finder no podría expulsarlo (0.4). Con «/dev/disk4s1» a secas expulsa bien, pero el volumen se llama «disk4s1». Los atributos van en orden. */
#ifndef FV_ROOT
#define FV_ROOT 5u      /* la de flyvol.h, igual en los dos motores */
#endif
static uint32_t xb[1024]; static int xn;
static void x32(uint32_t v){ if(xn<1024) xb[xn++]=htonl(v); }
static void xs(const char *t){ uint32_t l=(uint32_t)strlen(t); x32(l); if(xn+(l+3)/4<=1024){ memcpy(xb+xn,t,l); xn+=(l+3)/4; } }
static int monta_nfs(const char *d, const char *pto, int pu, uint64_t llave, int fl)
{
	uint32_t m[NFS_MATTR_BITMAP_LEN]={0}; static const int at[]={NFS_MATTR_FLAGS,NFS_MATTR_NFS_VERSION,NFS_MATTR_READ_SIZE,NFS_MATTR_WRITE_SIZE,NFS_MATTR_READAHEAD,NFS_MATTR_LOCK_MODE,NFS_MATTR_SOCKET_TYPE,NFS_MATTR_NFS_PORT,NFS_MATTR_MOUNT_PORT,NFS_MATTR_REQUEST_TIMEOUT,NFS_MATTR_DEAD_TIMEOUT,NFS_MATTR_FH,NFS_MATTR_FS_LOCATIONS,NFS_MATTR_MNTFLAGS,NFS_MATTR_MNTFROM};
	for(size_t i=0;i<sizeof at/sizeof *at;i++) m[at[i]/32]|=1u<<(at[i]%32);
	xn=0; memset(xb,0,sizeof xb); x32(NFS_ARGSVERSION_XDR); x32(0); x32(NFS_XDRARGS_VERSION_0); x32(NFS_MATTR_BITMAP_LEN); for(int i=0;i<NFS_MATTR_BITMAP_LEN;i++) x32(m[i]); int al=xn; x32(0);
	uint32_t si=1u<<NFS_MFLAG_INTR|1u<<NFS_MFLAG_RDIRPLUS|1u<<NFS_MFLAG_CALLUMNT; x32(1); x32(si|1u<<NFS_MFLAG_SOFT|1u<<NFS_MFLAG_RESVPORT); x32(1); x32(si);
	x32(3); x32(1<<20); x32(1<<20); x32(16); x32(NFS_LOCK_MODE_LOCAL); xs("tcp"); x32(pu); x32(pu); x32(5); x32(0); x32(45); x32(0);
	uint64_t fh[2]={llave,FV_ROOT}; x32(16); memcpy(xb+xn,fh,16); xn+=4;      /* la raíz, tal como la escribe flynfs: así el núcleo no la pide por la red, donde podría pedirla otro */
	x32(1); x32(1); xs("127.0.0.1"); x32(1); xs("127.0.0.1"); x32(0); x32(0); x32(0);      /* un sitio, un servidor con una dirección, la raíz */
	x32(fl); char de[PATH_MAX+80]; const char *q=strrchr(d,'/'); snprintf(de,sizeof de,"%s@FlyFUSE:%s",q?q+1:d,strrchr(pto,'/')); xs(de); xb[al]=htonl((xn-al-1)*4); xb[1]=htonl(xn*4); return xn<1024&&!mount("nfs",pto,fl,xb)?0:errno?errno:E2BIG;
}
/* Las extensiones se activan por usuario, y FSKit abre el disco con los permisos de quien monta. Un disco de verdad es de root, así que con el usuario no
 * se abría (0.4.8 y 0.4.9; con imágenes no se ve, porque son suyas). Se le presta esa partición lo que tarda en montar, y se le quita: el módulo ya la tiene
 * abierta. Quien llama sigue siendo root, por si hay que ir por NFS. 0: montado */
static int por_fskit(const char *d, const char *m, const char *ops)
{
	char r[64], *v[]={"/sbin/mount","-F","-t","fly" X,"-o",(char*)ops,(char*)d,(char*)m,NULL}; struct stat s, b, c, p; int e=1, pr=0; if(geteuid()||stat("/dev/console",&s)||!s.st_uid) return corre(v);
	if(strncmp(d,"/dev/disk",9)||strlen(d)>40||lstat(d,&b)||!S_ISBLK(b.st_mode)) return 1; snprintf(r,sizeof r,"/dev/r%s",d+5); if(lstat(r,&c)||!S_ISCHR(c.st_mode)) return 1;
	/* macOS exige además que quien monta sea el dueño de la carpeta, y la de /Volumes la crea root (0.4.10). Se queda con el usuario, como en NFS */
	if(!strncmp(m,"/Volumes/",9)&&!strchr(m+9,'/')&&!lstat(m,&p)&&S_ISDIR(p.st_mode)&&!p.st_uid) pr=!lchown(m,s.st_uid,p.st_gid);
	signal(SIGTERM,SIG_IGN); signal(SIGINT,SIG_IGN); signal(SIGHUP,SIG_IGN);      /* que nada lo corte sin devolver el permiso */
	if(!lchown(d,s.st_uid,b.st_gid)&&!lchown(r,s.st_uid,c.st_gid)){ pid_t h=fork(); if(!h){ signal(SIGTERM,SIG_DFL); signal(SIGINT,SIG_DFL); signal(SIGHUP,SIG_DFL); struct passwd *w=getpwuid(s.st_uid); if(!w||initgroups(w->pw_name,w->pw_gid)||setgid(w->pw_gid)||setuid(s.st_uid)) _exit(1); execv(v[0],v); _exit(1); }
		int z=0; if(h>0){ while(waitpid(h,&z,0)<0&&errno==EINTR); e=!WIFEXITED(z)||WEXITSTATUS(z); } }
	if(lchown(d,b.st_uid,b.st_gid)|lchown(r,c.st_uid,c.st_gid)) os_log(OS_LOG_DEFAULT,"FlyFUSE: no se ha podido devolver el permiso de %{public}s",d);
	signal(SIGTERM,SIG_DFL); signal(SIGINT,SIG_DFL); signal(SIGHUP,SIG_DFL);
	if(e){ if(pr) lchown(m,p.st_uid,p.st_gid); usleep(700000); }      /* que el módulo acabe de soltar el disco antes de abrirlo por NFS: nunca dos a la vez */
	return e;
}
#define MODULOS "/Applications/FlyFUSE.app/Contents/Extensions"
static int monta(int c, char **a)
{
	int o, ro=0; char op[512]=""; while((o=getopt(c,a,"o:rw"))!=-1) if(o=='o'){ char *t=strdup(optarg), *p; while((p=strsep(&t,","))){ if(!strcmp(p,"ro")||!strcmp(p,"rdonly")) ro=1; else if(!strcmp(p,"nobrowse")||!strcmp(p,"nosuid")||!strcmp(p,"nodev")||!strcmp(p,"noowners")){ strlcat(op,",",sizeof op); strlcat(op,p,sizeof op); } } } else if(o=='r') ro=1; else if(o=='?') return 64;
	if(optind!=c-2) return 64; char *d=disco(a[optind]), *m=a[optind+1]; if(!ajuste("escritura",1)) ro=1;
	if(!strstr(op,"noowners")) strlcat(op,",noowners",sizeof op);      /* siempre, como FAT y exFAT: lo que monta un usuario lo usan entero los demás */
	char ops[600]; snprintf(ops,sizeof ops,"%s%s",ro?"rdonly":"nosuid",op);
	int ma=0, mi=0; char ver[32]=""; size_t l=sizeof ver; sysctlbyname("kern.osproductversion",ver,&l,NULL,0); sscanf(ver,"%d.%d",&ma,&mi);
	/* FSKit solo si están nuestros módulos, que van en su aplicación. Sin ella, el puente NFS, igual que en los sistemas de antes: hasta la 0.4.4, sin ella no se montaba nada. */
	if((ma>15||(ma==15&&mi>=4))&&!access(MODULOS,F_OK)&&!(geteuid()&&getenv("FLYFUSE_NFS"))){      /* la variable, solo para pruebas y nunca como root */
		if(!por_fskit(d,m,ops)){ os_log(OS_LOG_DEFAULT,"FlyFUSE: montado por FSKit"); return 0; }
		os_log(OS_LOG_DEFAULT,"FlyFUSE: FSKit no ha podido (o el módulo no está activado en Ajustes); se monta por NFS"); fprintf(stderr,"FlyFUSE: el módulo no está activado en Ajustes o no ha podido; se monta por NFS\n"); }
	/* El puente NFS, que solo escucha dentro de este Mac. Escribe su puerto cuando ya tiene el disco abierto. */
	char pto[PATH_MAX], u[16], g[16]; if(!realpath(m,pto)){ perror(m); return 1; } struct stat s; if(stat("/dev/console",&s)) return 1; snprintf(u,16,"%u",s.st_uid); snprintf(g,16,"%u",s.st_gid);
	setenv("FLY_PUNTO",pto,1); setenv("FLY_UID",u,1); setenv("FLY_GID",g,1); setenv("FV_RAPIDO","1",1); setenv("FLY_ICONO",junto("FlyFUSE.icns"),1); int e=1, pu=0; pid_t h=0; uint64_t llave=0;
	for(int v=0;v<2&&!pu;v++){ if(!v&&ro) continue; int t[2]; if(pipe(t)) return 1; h=fork(); if(!h){ int n=open("/dev/null",O_RDWR); dup2(n,0); dup2(t[1],1); dup2(n,2); for(int i=3;i<64;i++) close(i); char *w[]={junto("flynfs"),d,v?NULL:"-w",NULL}; execv(w[0],w); _exit(1); }      /* si no se deja escribir (sucio, hibernado), solo para leer */
		close(t[1]); char b[40]=""; int k=0; ssize_t z; while(h>0&&k<39&&!strchr(b,'\n')&&(z=read(t[0],b+k,39-k))>0) k+=z; close(t[0]); if(sscanf(b,"%d %llx",&pu,&llave)!=2) pu=0; if(!pu) waitpid(h,NULL,0); else if(v) ro=1; }
	if(!pu){ fprintf(stderr,"FlyFUSE: no se puede abrir %s\n",d); return 1; }
	if(!geteuid()&&s.st_uid){      /* lo monta quien está delante, para que pueda expulsarlo; un vigilante queda para quitar la carpeta de /Volumes */
		if(!strncmp(pto,"/Volumes/",9)&&!fork()){ setsid(); int n=open("/dev/null",O_RDWR); for(int i=0;i<3;i++) dup2(n,i); for(int i=3;i<64;i++) close(i); while(!kill(h,0)) sleep(1); rmdir(pto); _exit(0); }
		struct stat q; if(!stat(pto,&q)&&q.st_uid!=s.st_uid) chown(pto,s.st_uid,s.st_gid); if(setgid(s.st_gid)||setuid(s.st_uid)) return 1; }
	int fl=MNT_NOSUID|MNT_NODEV|(ro?MNT_RDONLY:0)|(strstr(op,"nobrowse")?MNT_DONTBROWSE:0)|(strstr(op,"noowners")?MNT_IGNORE_OWNERSHIP:0); errno=0; if(!(e=monta_nfs(d,pto,pu,llave,fl))){ kill(h,SIGUSR1); return 0; }
	fprintf(stderr,"FlyFUSE: mount: %s; se prueba con mount_nfs\n",strerror(e)); kill(h,SIGUSR2); usleep(50000);
	char nf[700]; snprintf(nf,sizeof nf,"vers=3,tcp,port=%d,mountport=%d,hard,intr,timeo=50,deadtimeout=45,nolocks,locallocks,rsize=1048576,wsize=1048576,readahead=16,rdirplus,noresvport,nosuid,nodev%s%s",pu,pu,ro?",rdonly":"",op);
	char *w[]={"/sbin/mount_nfs","-o",nf,"127.0.0.1:/",pto,NULL}; e=corre(w); kill(h,e?SIGTERM:SIGUSR1); return e;
}
int main(int c, char **a)
{
	char p[PATH_MAX]; uint32_t n=sizeof p; if(_NSGetExecutablePath(p,&n)||!realpath(p,aqui)) return 1; *strrchr(aqui,'/')=0; const char *q=strrchr(a[0],'/'); q=q?q+1:a[0];
	if(!strncmp(q,"newfs_",6)) return formatea(c,a); if(!strncmp(q,"fsck_",5)) return revisa(c,a); if(!strncmp(q,"mount_",6)) return monta(c,a);
	if(c<3||a[1][0]!='-') return FSUR_INVAL; char *d=disco(a[2]);
	if(a[1][1]==FSUC_PROBE) return ajuste("activo",0)?sonda(d,0):FSUR_UNRECOGNIZED; if(a[1][1]==FSUC_GETUUID) return sonda(d,1); return FSUR_INVAL;
}
