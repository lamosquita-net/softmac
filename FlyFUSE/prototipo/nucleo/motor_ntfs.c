/* SPDX-License-Identifier: GPL-2.0-or-later */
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
#include "inode.h"
#include "attrib.h"
#include "dir.h"
#include "runlist.h"
#include "unistr.h"
#include "ntfstime.h"
#include "logging.h"
#include "flyvol.h"
#define NCACHE 64
typedef struct { uint64_t ino; ntfs_inode *ni; ntfs_attr *na; uint64_t uso; int mapped, sucio; } abierto;
struct flyvol { ntfs_volume *vol; int fd, rw, dirty, error; /* error: algún cierre falló; se devuelve en el siguiente fv_sync */ pthread_mutex_t m; abierto c[NCACHE]; uint64_t reloj; };
static struct ntfs_device_operations ops; static struct ntfs_device_operations *orig; static fv_counters cnt;
/* Capa de disco: todo lo que sale hacia el dispositivo va en bloques enteros de 4 KB, que es lo que exige /dev/rdiskN.
 * Los metadatos (trozos pequeños) se guardan en memoria con escritura inmediata: el orden de escritura no cambia. */
#define BL 4096
#define NB 4096                                      /* 16 MB */
static unsigned char *cm; static s64 cq[NB]; static pthread_mutex_t CM=PTHREAD_MUTEX_INITIALIZER;
static void cache_vacia(void){ if(!cm) cm=valloc((size_t)NB*BL); for(int i=0;i<NB;i++) cq[i]=-1; }
static void cache_olvida(s64 o,s64 n){ pthread_mutex_lock(&CM); for(s64 b=o/BL;b<=(o+n-1)/BL;b++) if(cq[b%NB]==b) cq[b%NB]=-1; pthread_mutex_unlock(&CM); }
static s64 d_r(struct ntfs_device *d, void *b, s64 n, s64 o){ __sync_add_and_fetch(&cnt.reads,1); __sync_add_and_fetch(&cnt.rbytes,n); if((n|o)&(BL-1))__sync_add_and_fetch(&cnt.unaligned,1); return orig->pread(d,b,n,o); }
static s64 d_w(struct ntfs_device *d, const void *b, s64 n, s64 o){ __sync_add_and_fetch(&cnt.writes,1); __sync_add_and_fetch(&cnt.wbytes,n); if((n|o)&(BL-1))__sync_add_and_fetch(&cnt.unaligned,1); return orig->pwrite(d,b,n,o); }
static unsigned char *bloque(struct ntfs_device *d, s64 b){ int i=b%NB; unsigned char *p=cm+(size_t)i*BL; if(cq[i]!=b){ cq[i]=-1; if(d_r(d,p,BL,b*BL)!=BL) return NULL; cq[i]=b; } return p; }
static s64 w_pread(struct ntfs_device *d, void *b, s64 n, s64 o)
{
	if(n<=0) return 0; if(!((n|o)&(BL-1)) && n>=65536) return d_r(d,b,n,o);
	s64 h=0; pthread_mutex_lock(&CM);
	while(h<n){ s64 q=(o+h)/BL, x=(o+h)%BL, l=BL-x; if(l>n-h) l=n-h; unsigned char *p=bloque(d,q);
		if(!p){ s64 r=d_r(d,(char*)b+h,n-h,o+h); pthread_mutex_unlock(&CM); return r<0?r:h+r; }  /* cola del disco: no llega a 4 KB */
		memcpy((char*)b+h,p+x,l); h+=l; }
	pthread_mutex_unlock(&CM); return n;
}
static s64 w_pwrite(struct ntfs_device *d, const void *b, s64 n, s64 o)
{
	if(n<=0) return 0; if(!((n|o)&(BL-1))){ s64 r=d_w(d,b,n,o); cache_olvida(o,n); return r; }
	s64 i=o/BL, f=(o+n+BL-1)/BL, tam=(f-i)*BL, r=n; unsigned char *t=valloc(tam), *p; if(!t){ errno=ENOMEM; return -1; }
	pthread_mutex_lock(&CM); p=bloque(d,i); if(p) memcpy(t,p,BL); if(p&&f-1!=i){ p=bloque(d,f-1); if(p) memcpy(t+tam-BL,p,BL); }
	if(!p) r=d_w(d,b,n,o);
	else { memcpy(t+(o-i*BL),b,n); if(d_w(d,t,tam,i*BL)!=tam) r=-1; for(s64 k=i;k<f;k++) if(r<0){ if(cq[k%NB]==k) cq[k%NB]=-1; } else { memcpy(cm+(size_t)(k%NB)*BL,t+(k-i)*BL,BL); cq[k%NB]=k; } }
	pthread_mutex_unlock(&CM); free(t); return r;
}
#define L(v) pthread_mutex_lock(&(v)->m)
/* Las carpetas NO se quedan abiertas entre operaciones: al cerrar un fichero, ntfs-3g reabre su carpeta para
 * actualizar el índice, y tenerla abierta dos veces puede dañarlo. */
#define U(v) do { soltar_carpetas(v); pthread_mutex_unlock(&(v)->m); } while (0)
static void soltar_carpetas(flyvol *v);
static int er(void){ return errno ? errno : EIO; }

/* Dispositivo por funciones (FSKit). Solo hay un volumen por proceso, que es como FSKit lanza cada módulo. */
static fv_disk fd_; static s64 fpos;
static int f_open(struct ntfs_device *d,int fl){ NDevSetOpen(d); if((fl&O_ACCMODE)==O_RDONLY) NDevSetReadOnly(d); fpos=0; return 0; }
static int f_close(struct ntfs_device *d){ NDevClearOpen(d); return fd_.sync?fd_.sync(fd_.ctx):0; }
static s64 f_seek(struct ntfs_device *d,s64 o,int w){ (void)d; fpos=w==SEEK_SET?o:w==SEEK_CUR?fpos+o:fd_.size+o; return fpos; }
static s64 f_pread(struct ntfs_device *d,void *b,s64 n,s64 o)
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
	fd_=*k; ntfs_log_set_handler(ntfs_log_handler_null); ntfs_set_char_encoding("utf8"); errno=0;
#ifdef ENABLE_NFCONV
	ntfs_macosx_normalize_filenames(1);
#endif
	struct ntfs_device *d=ntfs_device_alloc("flyfuse",0,&fops,NULL); if(!d) return er();
	ntfs_volume *vol=ntfs_device_mount(d, rw?NTFS_MNT_NONE:NTFS_MNT_RDONLY); if(!vol){ int e=er(); ntfs_device_free(d); return e; }
	return abrir(vol,NULL,rw,out);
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
	cache_vacia(); orig = vol->dev->d_ops; ops = *orig; ops.pread = w_pread; ops.pwrite = w_pwrite; vol->dev->d_ops = &ops;
	ntfs_volume_get_free_space(vol);
	/* ntfs-3g no deja rastro si el disco se saca a medias. Se marca «sucio» ANTES de escribir nada; fv_close quita la
	 * marca solo si todo ha ido bien. Windows también la entiende y revisa el disco. */
	if (rw && (ntfs_volume_write_flags(vol, vol->flags | VOLUME_IS_DIRTY) || vol->dev->d_ops->sync(vol->dev))) { int e = er(); fv_close(v); return e; }
	*out = v; return 0;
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
int fv_close(flyvol *v){ int r=0; L(v); for(int i=0;i<NCACHE;i++){ int e=soltar(&v->c[i]); if(e) r=e; } if(v->rw && !r && !v->error){ if(v->vol->dev->d_ops->sync(v->vol->dev) || ntfs_volume_write_flags(v->vol, v->vol->flags & ~VOLUME_IS_DIRTY)) r=er(); } if(v->fd>=0) close(v->fd); if(ntfs_umount(v->vol, FALSE)) r=er(); if(v->error) r=v->error; pthread_mutex_unlock(&v->m); free(v); return r; }
int fv_statfs(flyvol *v, fv_info *i){ L(v); memset(i,0,sizeof *i); i->bsize=v->vol->cluster_size; i->blocks=v->vol->nr_clusters; i->bfree=v->vol->free_clusters>0?v->vol->free_clusters:0; i->readonly=!v->rw; i->dirty=v->dirty; if(v->vol->vol_name) strlcpy(i->name, v->vol->vol_name, sizeof i->name); U(v); return 0; }
int fv_getattr(flyvol *v, uint64_t ino, fv_attr *a)
{
	L(v); abierto *o=coger(v,ino); if(!o){ int e=er(); U(v); return e==EIO?ESTALE:e; }
	memset(a,0,sizeof *a); a->ino=ino; a->dir=!o->na; a->nlink=a->dir?2:le16_to_cpu(o->ni->mrec->link_count);
	a->size=o->na?o->na->data_size:4096; a->alloc=o->na?(NAttrNonResident(o->na)?o->na->allocated_size:0):4096;
	a->mtime=ntfs2timespec(o->ni->last_data_change_time); a->ctime=ntfs2timespec(o->ni->last_mft_change_time);
	a->atime=ntfs2timespec(o->ni->last_access_time); a->btime=ntfs2timespec(o->ni->creation_time);
	U(v); return 0;
}
int fv_lookup(flyvol *v, uint64_t dir, const char *name, uint64_t *ino)
{
	L(v); int r=0; abierto *d=coger(v,dir);
	if(!d) r=er(); else { errno=0; u64 m=ntfs_inode_lookup_by_mbsname(d->ni,name); if(m==(u64)-1) r=er()==EIO?ENOENT:er(); else { *ino=MREF(m); if(*ino<16 && *ino!=5) r=ENOENT; } }
	U(v); return r;
}
struct dctx { fv_dircb cb; void *ctx; s64 desde; int pend, stop; uint64_t ino; char *name; int dir; };
static int filldir(void *x, const ntfschar *n, const int len, const int type, const s64 pos, const MFT_REF m, const unsigned dt)
{
	struct dctx *c=x; if(pos<c->desde) return 0;
	if(type==FILE_NAME_DOS || (MREF(m)<16 && MREF(m)!=5)) return 0;
	if(c->pend){ c->pend=0; if(c->cb(c->ctx,c->ino,c->name,c->dir,pos)){ free(c->name); c->name=NULL; c->stop=1; return -1; } free(c->name); c->name=NULL; }
	char *s=NULL; if(ntfs_ucstombs(n,len,&s,0)<0) return 0;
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
	ntfs_attr *na=o->na; int cb=v->vol->cluster_size_bits; int64_t fin=off+len; *n=0;
	if(!NAttrNonResident(na)||NAttrCompressed(na)||NAttrEncrypted(na)) return ENOTSUP;   /* va por el motor */
	if(!o->mapped){ if(ntfs_attr_map_whole_runlist(na)) return er(); o->mapped=1; }
	if(fin>na->data_size) fin=na->data_size;
	while(off<fin && *n<max){
		int64_t l; if(!escribir && off>=na->initialized_size){ e[*n]=(fv_extent){off,-1,fin-off}; (*n)++; break; }  /* nunca enseñar basura */
		runlist_element *rl=ntfs_attr_find_vcn(na,off>>cb); if(!rl) return er();
		l=((rl->vcn+rl->length)<<cb)-off; if(l>fin-off) l=fin-off; if(!escribir && off+l>na->initialized_size) l=na->initialized_size-off;
		e[*n]=(fv_extent){off, rl->lcn>=0 ? ((rl->lcn-rl->vcn)<<cb)+off : -1, l}; (*n)++; off+=l;
	}
	return 0;
}
static int mapa(flyvol *v, abierto *o, int64_t off, int64_t len, fv_extent *e, int max, int *n){ return mapa2(v,o,off,len,e,max,n,0); }
int fv_extents(flyvol *v, uint64_t ino, int64_t off, int64_t len, fv_extent *e, int max, int *n)
{ L(v); abierto *o=coger(v,ino); int r=!o?er():!o->na?EISDIR:mapa(v,o,off,len,e,max,n); U(v); return r; }
int64_t fv_read_motor(flyvol *v, uint64_t ino, int64_t off, void *buf, size_t len)
{ L(v); abierto *o=coger(v,ino); int64_t r=!o?-er():!o->na?-EISDIR:0; if(!r){ errno=0; r=ntfs_attr_pread(o->na,off,len,buf); if(r<0) r=-er(); } U(v); return r; }
static s64 d_datos(flyvol *v, void *p, s64 n, s64 o)
{ if(!((n|o)&(BL-1))) return v->fd>=0?pread(v->fd,p,n,o):f_pread(NULL,p,n,o);   /* el tramo final del fichero no es múltiplo de 4 KB */
  s64 i=o&~(s64)(BL-1), t=((o+n+BL-1)&~(s64)(BL-1))-i; char *q=valloc(t); if(!q) return -1; s64 r=v->fd>=0?pread(v->fd,q,t,i):f_pread(NULL,q,t,i); if(r>=o-i+n){ memcpy(p,q+(o-i),n); r=n; } else r=-1; free(q); return r; }
int64_t fv_read(flyvol *v, uint64_t ino, int64_t off, void *buf, size_t len)
{
	fv_extent e[64]; int n, r; int64_t hecho=0;
	while((size_t)hecho<len){
		L(v); abierto *o=coger(v,ino); r=!o?er():!o->na?EISDIR:mapa(v,o,off+hecho,len-hecho,e,64,&n); U(v);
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
	L(v); abierto *o=coger(v,ino); int64_t r=!o?-er():!o->na?-EISDIR:0;
	if(!r && (NAttrCompressed(o->na)||NAttrEncrypted(o->na))) r=-ENOTSUP;
	if(!r){ size_t h=0; while(h<len){ errno=0; s64 x=ntfs_attr_pwrite(o->na,off+h,len-h,(const char*)buf+h); if(x<=0){ r=h?(int64_t)h:-(errno?errno:ENOSPC); break; } h+=x; } if(h==len) r=h; o->mapped=0; o->sucio=1; }
	U(v); return r;
}
int fv_truncate(flyvol *v, uint64_t ino, int64_t size)
{ if(!v->rw) return EROFS; L(v); abierto *o=coger(v,ino); int r=!o?er():!o->na?EISDIR:0; if(!r){ errno=0; if(ntfs_attr_truncate(o->na,size)) r=er(); o->mapped=0; o->sucio=1; } U(v); return r; }
int fv_alloc(flyvol *v, uint64_t ino, int64_t size)
{ if(!v->rw) return EROFS; L(v); abierto *o=coger(v,ino); int r=!o?er():!o->na?EISDIR:0; if(!r&&(NAttrCompressed(o->na)||NAttrEncrypted(o->na))) r=ENOTSUP; if(!r){ errno=0; if(ntfs_attr_truncate_solid(o->na,size)) r=er(); o->mapped=0; o->sucio=1; } U(v); return r; }
int fv_commit(flyvol *v, uint64_t ino, int64_t valido)
{
	L(v); abierto *o=coger(v,ino); int r=!o?er():!o->na?EISDIR:0;
	if(!r && NAttrNonResident(o->na) && valido>o->na->initialized_size && valido<=o->na->data_size){
		ntfs_attr_search_ctx *c=ntfs_attr_get_search_ctx(o->ni,NULL); errno=0;
		if(!c||ntfs_attr_lookup(AT_DATA,AT_UNNAMED,0,CASE_SENSITIVE,0,NULL,0,c)) r=er();
		else { c->attr->initialized_size=cpu_to_sle64(valido); o->na->initialized_size=valido; ntfs_inode_mark_dirty(c->ntfs_ino); o->sucio=1; }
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
	if(!v->rw) return EROFS; ntfschar *u; int l, r=ucs(name,&u,&l); if(r) return r;
	L(v); abierto *d=coger(v,dir); if(!d) r=er(); else { errno=0;
		if(ntfs_inode_lookup_by_mbsname(d->ni,name)!=(u64)-1) r=EEXIST;
		else { errno=0; ntfs_inode *ni=ntfs_create(d->ni,const_cpu_to_le32(0),u,l,isdir?S_IFDIR:S_IFREG); if(!ni) r=er(); else { *ino=ni->mft_no; ntfs_inode_update_mbsname(d->ni,name,ni->mft_no); /* ntfs-3g recuerda los «no existe» */ ntfs_inode_update_times(d->ni,NTFS_UPDATE_MCTIME); if(ntfs_inode_close_in_dir(ni,d->ni)) r=er(); } } }
	U(v); free(u); return r;
}
static int quitar(flyvol *v, uint64_t dir, const char *name)
{
	ntfschar *u; int l, r=ucs(name,&u,&l); if(r) return r; errno=0;
	abierto *d=coger(v,dir); u64 m=d?ntfs_inode_lookup_by_mbsname(d->ni,name):(u64)-1;
	if(m==(u64)-1) r=ENOENT; else if(MREF(m)<16) r=EPERM; else { soltar_ino(v,MREF(m)); soltar_ino(v,dir); errno=0;
		ntfs_inode *dn=ntfs_inode_open(v->vol,dir), *ni=ntfs_inode_open(v->vol,MREF(m));
		if(!dn||!ni) r=er(); else if(ntfs_delete(v->vol,NULL,ni,dn,u,l)) r=er(); /* cierra los dos */ }
	free(u); return r;
}
int fv_remove(flyvol *v, uint64_t dir, const char *name){ if(!v->rw) return EROFS; L(v); int r=quitar(v,dir,name); U(v); return r; }
int fv_rename(flyvol *v, uint64_t dir, const char *name, uint64_t nd, const char *nn)
{
	if(!v->rw) return EROFS; ntfschar *u; int l, r=ucs(nn,&u,&l); if(r) return r; uint64_t src, dst;
	if((r=fv_lookup(v,dir,name,&src))){ free(u); return r; }
	int hay=!fv_lookup(v,nd,nn,&dst); if(hay && dst==src && dir==nd && !strcmp(name,nn)){ free(u); return 0; }
	L(v); if(hay && dst!=src) r=quitar(v,nd,nn);
	if(!r){ soltar_ino(v,src); soltar_ino(v,nd); errno=0; ntfs_inode *ni=ntfs_inode_open(v->vol,src), *d=ntfs_inode_open(v->vol,nd);
		if(!ni||!d) r=er(); else if(ntfs_link(ni,d,u,l)) r=er(); else ntfs_inode_update_mbsname(d,nn,ni->mft_no); if(ni) ntfs_inode_close(ni); if(d) ntfs_inode_close(d); if(!r) r=quitar(v,dir,name); }
	U(v); free(u); return r;
}
int fv_sync(flyvol *v){ int r=0; if(!v->rw) return 0; L(v); for(int i=0;i<NCACHE;i++) if(v->c[i].ni){ if(v->c[i].sucio){ ntfs_inode_update_times(v->c[i].ni,NTFS_UPDATE_MCTIME); v->c[i].sucio=0; } if(ntfs_inode_sync(v->c[i].ni)) r=er(); } if(v->vol->dev->d_ops->sync(v->vol->dev)) r=er(); if(v->error){ r=v->error; v->error=0; } U(v); return r; }
void fv_get_counters(flyvol *v, fv_counters *c, int reset){ (void)v; *c=cnt; if(reset) memset(&cnt,0,sizeof cnt); }
