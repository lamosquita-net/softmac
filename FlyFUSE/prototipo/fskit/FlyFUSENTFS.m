/* FlyFUSE - frente FSKit para NTFS, con los datos movidos por el núcleo de macOS (GPL 2 o posterior). PROTOTIPO.
 * Compila para macOS 15.4+ en x86_64 y arm64. Probado en Intel con macOS 15.8, solo con imágenes; arm64 sin probar. */
#import <FSKit/FSKit.h>
#import <ExtensionFoundation/ExtensionFoundation.h>
#include "flyvol.h"
#include <os/log.h>
#include <pthread.h>
#ifdef FLYTRAZA
#define TR(f,...) os_log(OS_LOG_DEFAULT,"FLYTR " f,##__VA_ARGS__)
#else
#define TR(f,...) (void)0
#endif
#ifdef FLYMIDE   /* solo para medir: cuántas veces nos llama macOS, en qué orden y cuánto tardamos; sale por el registro al desmontar */
#include <stdatomic.h>
static struct { const char *n; uint64_t a, b; } mt[1<<16]; static _Atomic unsigned mn;
typedef struct { const char *n; uint64_t t; } mm; static void mfin(mm *m){ unsigned k=mn++; if(k<1<<16){ mt[k].n=m->n; mt[k].a=m->t; mt[k].b=clock_gettime_nsec_np(CLOCK_UPTIME_RAW); } }
#define MIDE(x) __attribute__((cleanup(mfin),unused)) mm mm_={x,clock_gettime_nsec_np(CLOCK_UPTIME_RAW)}
static void msaca(void){ unsigned n=MIN(mn,1u<<16); struct { const char *n; uint64_t c, t; } r[24]={0}; int q=0; for(unsigned i=0;i<n;i++){ int k=0; while(k<q&&strcmp(r[k].n,mt[i].n)) k++; if(k==q&&q<23) r[q++].n=mt[i].n; r[k].c++; r[k].t+=mt[i].b-mt[i].a; }
	for(int k=0;k<q;k++) os_log(OS_LOG_DEFAULT,"FLYMIDE total %{public}s veces=%llu media=%.1f us",r[k].n,r[k].c,r[k].t/1e3/r[k].c);
	for(unsigned i=n/2;i<n&&i<n/2+40;i++) os_log(OS_LOG_DEFAULT,"FLYMIDE orden %{public}s empieza=%.1f tarda=%.1f",mt[i].n,(mt[i].a-mt[n/2].a)/1e3,(mt[i].b-mt[i].a)/1e3); mn=0; }
#else
#define MIDE(x) (void)0
#define msaca() (void)0
#endif
#ifdef FLYEXT      /* el mismo módulo con el motor ext2/3/4 */
#define TIPO @"flyext"
#define SIN_NOMBRE @"ext"
#define MAYUSCULAS FSVolumeCaseFormatSensitive
#else
#define TIPO @"flyntfs"
#define SIN_NOMBRE @"NTFS"
#define MAYUSCULAS FSVolumeCaseFormatInsensitiveCasePreserving
#endif
static NSError *E(int e){ return e ? fs_errorForPOSIXError(e) : nil; }
static int64_t rd(void *c, void *b, int64_t n, int64_t o){ int64_t h=0; while(h<n){ NSError *e=nil; size_t r=[(__bridge FSBlockDeviceResource *)c readInto:(char *)b+h startingAt:o+h length:n-h error:&e]; if(e){ errno=EIO; return -1; } if(!r) break; h+=r; } return h; }   /* Apple avisa de que puede dar menos de lo pedido */
static int64_t wr(void *c, const void *b, int64_t n, int64_t o){ uint64_t t0=clock_gettime_nsec_np(CLOCK_UPTIME_RAW); (void)t0; int64_t h=0; while(h<n){ NSError *e=nil; size_t r=[(__bridge FSBlockDeviceResource *)c writeFrom:(char *)b+h startingAt:o+h length:n-h error:&e]; if(e||!r){ errno=EIO; return -1; } h+=r; } TR("escribe %lld+%lld %.1f ms",o,n,(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)-t0)/1e6); return h; }
/* Los datos van directos al disco; los de control, juntos cada segundo (fv_agrupa). Al propio disco no hay forma de pedirle que vacíe su memoria. */
static uint64_t aFS(uint64_t i){ return i==FV_ROOT?FSItemIDRootDirectory:i; }   /* los 16 primeros de NTFS nunca se enseñan: no chocan */

/* Un objeto por fichero, siempre el mismo mientras macOS lo use. «pend»: ya borrado para el usuario, pero macOS aún puede
 * tenerlo abierto; se borra del disco en reclaimItem. Si hay un corte antes, el fichero sigue entero. */
@interface FlyItem : FSItem @property uint64_t ino, padre; @property int motor; /* -1: sin mirar */ @property BOOL pend, muerto; @property (copy) NSString *nombre; @end
@implementation FlyItem @end

/* La puerta: cada petición pasa por ella mientras usa el motor. Al cerrar se espera a las que estén dentro, y las que lleguen
 * después reciben un error en vez de tocar memoria ya devuelta: si el módulo se cae, macOS puede quedarse colgado.
 * Solo en las funciones finales, nunca en una que llame a otra que también la use. */
static void sal(pthread_rwlock_t **p){ if(*p) pthread_rwlock_unlock(*p); }
#define ENTRA(...) __attribute__((cleanup(sal))) pthread_rwlock_t *puerta_=&_puerta; pthread_rwlock_rdlock(puerta_); if(_cerrado){ __VA_ARGS__; return; }

@interface FlyVolumen : FSVolume <FSVolumeOperations, FSVolumeKernelOffloadedIOOperations, FSVolumeReadWriteOperations>
@property flyvol *v; @property BOOL rw, junta, fiable; @property (strong) FSBlockDeviceResource *disco;
- (int)cierra;
@end
@implementation FlyVolumen { NSMutableDictionary<NSNumber *,FlyItem *> *_tabla; NSMutableDictionary<NSNumber *,NSArray *> *_listas; NSMutableArray<NSNumber *> *_orden; uint64_t _sello; NSMutableSet<NSNumber *> *_vuelo; pthread_rwlock_t _puerta; BOOL _cerrado; fv_info _ultima; }
- (instancetype)initWithVolumeID:(FSVolumeIdentifier *)i volumeName:(FSFileName *)n { if((self=[super initWithVolumeID:i volumeName:n])){ _tabla=[NSMutableDictionary new]; _listas=[NSMutableDictionary new]; _orden=[NSMutableArray new]; _vuelo=[NSMutableSet new]; pthread_rwlock_init(&_puerta,NULL); } return self; }
- (void)dealloc { pthread_rwlock_destroy(&_puerta); }
/* Desenchufado: no insistir, cada intento podría esperar 30 s. Apple avisa de que en algunos objetos «revoked» vale siempre SÍ: solo cuenta
 * si al cargar valía NO; si no, nos saltaríamos el último guardado al expulsar. */
- (BOOL)perdido { return _fiable && _disco.revoked; }
/* Cierra una sola vez; después nadie vuelve a tocar el motor. */
- (int)cierra { pthread_rwlock_wrlock(&_puerta); int e=0; if(!_cerrado){ [self vacia]; e=fv_close(_v); _v=NULL; _cerrado=YES; } pthread_rwlock_unlock(&_puerta); return e; }
- (FlyItem *)item:(uint64_t)ino padre:(uint64_t)p { FlyItem *i=_tabla[@(ino)]; if(!i){ i=[FlyItem new]; i.ino=ino; i.motor=-1; _tabla[@(ino)]=i; } if(p) i.padre=p; return i; }
- (void)olvida:(uint64_t)ino { FlyItem *i=_tabla[@(ino)]; i.muerto=YES; [_tabla removeObjectForKey:@(ino)]; }
- (FSItemAttributes *)atributos:(uint64_t)ino padre:(uint64_t)padre item:(FlyItem *)i error:(int *)err {
	fv_attr a; if((*err=fv_getattr(_v,ino,&a))) return nil; FSItemAttributes *r=[FSItemAttributes new];
	BOOL l=a.tipo==S_IFLNK; r.type=a.dir?FSItemTypeDirectory:l?FSItemTypeSymlink:FSItemTypeFile; r.mode=a.dir?(S_IFDIR|0777):l?(S_IFLNK|0777):a.motor==2?(S_IFREG|0444):(S_IFREG|0666);   /* de todos los usuarios, como FAT y exFAT; comprimidos y cifrados: que se vea ANTES de escribir que no se puede */
	 r.linkCount=i.pend?0:a.nlink; r.uid=getuid(); r.gid=getgid(); r.flags=0;
	r.size=a.size; r.allocSize=a.alloc; r.fileID=aFS(ino); r.parentID=ino==FV_ROOT?FSItemIDParentOfRoot:aFS(padre);
	r.modifyTime=a.mtime; r.changeTime=a.ctime; r.accessTime=a.atime; r.birthTime=a.btime;
	if(!a.dir&&!l){ int m=a.motor!=0; if(i){ if(i.motor<0) i.motor=m; m=i.motor; } r.inhibitKernelOffloadedIO=m; }   /* no cambia mientras el fichero esté en uso */
	return r; }
- (FSItemAttributes *)atributos:(FlyItem *)i error:(int *)e { if(i.muerto){ *e=ESTALE; return nil; } return [self atributos:i.ino padre:i.padre item:i error:e]; }
- (NSInteger)maximumLinkCount { return 1024; }
- (NSInteger)maximumNameLength { return 255; }
- (BOOL)restrictsOwnershipChanges { return YES; }
- (BOOL)truncatesLongNames { return NO; }
- (NSInteger)maximumFileSizeInBits { return 44; }   /* obligatorio uno de los dos tamaños máximos, o no monta */
- (FSVolumeSupportedCapabilities *)supportedVolumeCapabilities { FSVolumeSupportedCapabilities *c=[FSVolumeSupportedCapabilities new]; c.supportsPersistentObjectIDs=YES; c.supports64BitObjectIDs=YES; c.supportsHardLinks=YES; c.supportsJournal=YES; c.supportsSparseFiles=YES; c.supports2TBFiles=YES; c.supportsFastStatFS=YES; c.doesNotSupportSettingFilePermissions=YES; c.caseFormat=MAYUSCULAS; c.supportsSymbolicLinks=MAYUSCULAS==FSVolumeCaseFormatSensitive; return c; }
- (FSStatFSResult *)volumeStatistics { fv_info i; pthread_rwlock_rdlock(&_puerta); BOOL c=_cerrado; if(!c) fv_statfs(_v,&i); @synchronized(self){ if(c) i=_ultima; else _ultima=i; } pthread_rwlock_unlock(&_puerta); FSStatFSResult *r=[[FSStatFSResult alloc] initWithFileSystemTypeName:TIPO]; r.blockSize=i.bsize; r.ioSize=1<<20; r.totalBlocks=i.blocks; r.freeBlocks=r.availableBlocks=i.bfree; r.usedBlocks=i.blocks-i.bfree; return r; }
- (void)activateWithOptions:(FSTaskOptions *)o replyHandler:(void(^)(FSItem *,NSError *))reply { ENTRA(reply(nil,E(ENXIO))) TR("activate %{public}s",[o.taskOptions componentsJoinedByString:@" "].UTF8String); FlyItem *r; @synchronized(self){ r=[self item:FV_ROOT padre:FV_ROOT]; } reply(r,nil); }
/* Desmontar y desactivar contestan siempre «hecho»: con un error, macOS podría quedarse con el volumen a medio soltar, y ya no hay nada
 * que reintentar. Los fallos de escritura se han dado antes, en synchronize, y quedan en el registro. */
- (void)deactivateWithOptions:(FSDeactivateOptions)o replyHandler:(void(^)(NSError *))reply { msaca(); [self reposa:"desactivar"]; reply(nil); }
- (void)reposa:(const char *)q { ENTRA((void)0) if(self.perdido){ os_log(OS_LOG_DEFAULT,"FlyFUSE: el disco ya no está (%{public}s)",q); return; } [self vacia]; int e=fv_reposo(_v); TR("%{public}s -> %d",q,e); if(e) os_log(OS_LOG_DEFAULT,"FlyFUSE: fallo al %{public}s (%d)",q,e); }
- (void)mountWithOptions:(FSTaskOptions *)o replyHandler:(void(^)(NSError *))reply { TR("mount %{public}s",[o.taskOptions componentsJoinedByString:@" "].UTF8String); reply(nil); }
- (void)unmountWithReplyHandler:(void(^)(void))reply { [self reposa:"desmontar"]; reply(); }
- (void)synchronizeWithFlags:(FSSyncFlags)f replyHandler:(void(^)(NSError *))reply { ENTRA(reply(nil)) MIDE("sync"); int e=f==FSSyncFlagsNoWait&&_junta?0:fv_sync(_v); /* sin esperar: ya sale solo cada segundo */ TR("sync %ld -> %d",(long)f,e); reply(E(e)); }
- (void)getAttributes:(FSItemGetAttributesRequest *)q ofItem:(FSItem *)i replyHandler:(void(^)(FSItemAttributes *,NSError *))reply { ENTRA(reply(nil,E(ESTALE))) MIDE("getattr"); int e; FSItemAttributes *a; @synchronized(self){ a=[self atributos:(FlyItem *)i error:&e]; } reply(a,E(e)); }
- (FSFileName *)guardado:(FlyItem *)i en:(uint64_t)d como:(NSString *)s { char b[1024]; return fv_nombre(_v,d,i.ino,s.UTF8String,b,sizeof b)?[FSFileName nameWithString:s]:[FSFileName nameWithCString:b]; }
- (void)lookupItemNamed:(FSFileName *)n inDirectory:(FSItem *)d replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { ENTRA(reply(nil,nil,E(ESTALE))) MIDE("lookup");
	uint64_t ino, dir=((FlyItem *)d).ino; NSString *s=n.string; FlyItem *i=nil; FSFileName *g=nil; int e;
	@synchronized(self){ e=((FlyItem *)d).muerto?ENOENT:s?fv_lookup(_v,dir,s.UTF8String,&ino):EILSEQ; if(!e && _tabla[@(ino)].pend) e=ENOENT; if(!e){ i=[self item:ino padre:dir]; g=[self guardado:i en:dir como:s]; } }
	reply(i,g,E(e)); }
- (void)reclaimItem:(FSItem *)x replyHandler:(void(^)(NSError *))reply { ENTRA(reply(nil)) MIDE("reclaim"); FlyItem *i=(FlyItem *)x;
	@synchronized(self){ if(self.perdido) [_tabla removeObjectForKey:@(i.ino)]; else if(!i.muerto){ if(i.pend) [self remata:i]; else { fv_asienta(_v,i.ino); if(_tabla[@(i.ino)]==i && i.ino!=FV_ROOT) [_tabla removeObjectForKey:@(i.ino)]; } } }
	TR("reclaim ino=%llu pend=%d",i.ino,i.pend); reply(nil); }
/* --- borrados pendientes --- */
- (int)remata:(FlyItem *)i { int e=fv_remove(_v,i.padre,i.nombre.UTF8String); if(e) os_log(OS_LOG_DEFAULT,"FlyFUSE: borrado pendiente sin hacer (%d)",e); [self olvida:i.ino]; return e; }
- (void)vacia { if(self.perdido) return; @synchronized(self){ for(FlyItem *i in _tabla.allValues) if(i.pend) [self remata:i]; } }
- (int)aparta:(FlyItem *)i a:(uint64_t)dir { NSString *t=[NSString stringWithFormat:@"borrado.flyfuse-%llx",i.ino]; int e=fv_rename(_v,i.padre,i.nombre.UTF8String,dir,t.UTF8String,NULL); if(!e){ i.nombre=t; i.padre=dir; } return e; }
- (int)libera:(NSString *)s en:(uint64_t)dir { uint64_t k; if(fv_lookup(_v,dir,s.UTF8String,&k)) return 0; FlyItem *p=_tabla[@(k)]; return p.pend?[self aparta:p a:dir]:0; }
/* --- carpetas --- */
/* Cada recorrido trabaja sobre una foto de la carpeta: así, borrar mientras se lista (rm -r) no se salta nada. */
static int junta(void *x, uint64_t ino, const char *name, int dir, uint64_t next){ NSString *s=@(name); if(s) [(__bridge NSMutableArray *)x addObject:@[@(ino),s,@(dir)]]; return 0; }
- (void)enumerateDirectory:(FSItem *)d startingAtCookie:(FSDirectoryCookie)ck verifier:(FSDirectoryVerifier)vf providingAttributes:(FSItemGetAttributesRequest *)q usingPacker:(FSDirectoryEntryPacker *)pk replyHandler:(void(^)(FSDirectoryVerifier,NSError *))reply { ENTRA(reply(vf,E(ESTALE))) MIDE("readdir");
	uint64_t dir=((FlyItem *)d).ino; int eof, e=0; if(((FlyItem *)d).muerto){ reply(vf,E(ENOENT)); return; }
	@synchronized(self){ NSArray *l=ck?_listas[@(vf)]:nil;
		if(!l){ NSMutableArray *m=[NSMutableArray array]; if((e=fv_readdir(_v,dir,0,junta,(__bridge void *)m,&eof))){ reply(vf,E(e)); return; } l=m; if(!ck||!vf) vf=++_sello; _listas[@(vf)]=l; [_orden addObject:@(vf)]; if(_orden.count>16){ [_listas removeObjectForKey:_orden[0]]; [_orden removeObjectAtIndex:0]; } }
		uint64_t k=ck;      /* 0 y 1 son «.» y «..», que solo se dan si no piden atributos */
		if(q && k<2) k=2;
		for(;k<l.count+2;k++){ FSFileName *n; uint64_t ino; FSItemType t; FSItemAttributes *a=nil;
			if(k<2){ n=[FSFileName nameWithString:k?@"..":@"."]; ino=k&&dir!=FV_ROOT?((FlyItem *)d).padre:dir; t=FSItemTypeDirectory; }
			else { NSArray *x=l[k-2]; ino=[x[0] unsignedLongLongValue]; FlyItem *i=_tabla[@(ino)]; if(i.pend) continue; n=[FSFileName nameWithString:x[1]]; t=[x[2] boolValue]?FSItemTypeDirectory:FSItemTypeFile;
				if(q){ int z; a=[self atributos:ino padre:dir item:i error:&z]; if(!a) continue; t=a.type; } }
			if(![pk packEntryWithName:n itemType:t itemID:aFS(ino) nextCookie:k+1 attributes:a]) break; } }
	reply(vf,nil); }
/* --- datos: el núcleo lee y escribe el disco; nosotros solo decimos DÓNDE está cada trozo y qué ha terminado --- */
- (void)blockmapFile:(FSItem *)f offset:(off_t)o length:(size_t)len flags:(FSBlockmapFlags)fl operationID:(FSOperationID)op packer:(FSExtentPacker *)pk replyHandler:(void(^)(NSError *))reply { ENTRA(reply(E(ESTALE))) MIDE("blockmap");
	FlyItem *i=(FlyItem *)f; BOOL w=(fl&FSBlockmapFlagsWrite)!=0; if(i.muerto){ reply(E(ESTALE)); return; } if(w&&!_rw){ reply(E(EROFS)); return; } fv_extent e[32]; int n=0;
	BOOL c=NO; if(w && op) @synchronized(_vuelo){ c=![_vuelo containsObject:@(op)]; if(c) [_vuelo addObject:@(op)]; }
	int r=w?fv_mapw(_v,i.ino,o,len,e,32,&n,c):fv_extents(_v,i.ino,o,len,e,32,&n); TR("blockmap %c ino=%llu %lld+%lu op=%llu -> %d tramos=%d",w?'W':'R',i.ino,o,len,(uint64_t)op,r,n); if(r){ if(c) @synchronized(_vuelo){ [_vuelo removeObject:@(op)]; } reply(E(r)); return; }   /* no llegó a contarse */
	/* Nunca contestar «bien» sin ningún tramo: FSKit volvería a preguntar por el mismo sitio. Leer pasado el final son ceros; escribir sin sitio, un error. */
	if(!n&&len){ if(w){ if(c){ fv_finw(_v,i.ino,o,len,0,1); @synchronized(_vuelo){ [_vuelo removeObject:@(op)]; } } reply(E(EIO)); return; } e[0]=(fv_extent){o,-1,(int64_t)len}; n=1; }
	/* Último control antes de entregarlos: seguidos, desde donde se pidió, sin tramos vacíos y dentro del disco. Uno malo podría dejar al núcleo
	 * preguntando sin fin o hacerle escribir donde no debe. */
	{ int64_t x=o, t=(int64_t)(_disco.blockCount*_disco.blockSize); BOOL mal=NO; for(int k=0;k<n&&!mal;k++){ mal=e[k].length<=0||e[k].logical!=x||(e[k].physical<0?w:e[k].physical>t-e[k].length); x+=e[k].length; }
		if(mal){ os_log_error(OS_LOG_DEFAULT,"FlyFUSE: tramos imposibles, no se entregan (ino %llu, %lld+%lu)",i.ino,o,len); if(c){ fv_finw(_v,i.ino,o,len,0,1); @synchronized(_vuelo){ [_vuelo removeObject:@(op)]; } } reply(E(EIO)); return; } }
	for(int k=0;k<n;k++) if(![pk packExtentWithResource:_disco type:e[k].physical<0?FSExtentTypeZeroFill:FSExtentTypeData logicalOffset:e[k].logical physicalOffset:e[k].physical<0?0:e[k].physical length:e[k].length]) break;
	reply(nil); }
- (void)completeIOForFile:(FSItem *)f offset:(off_t)o length:(size_t)l status:(NSError *)s flags:(FSCompleteIOFlags)fl operationID:(FSOperationID)op replyHandler:(void(^)(NSError *))reply { ENTRA(reply(nil)) MIDE("completeIO");
	FlyItem *i=(FlyItem *)f; TR("completeIO ino=%llu %lld+%lu fl=%lx op=%llu e=%ld",i.ino,o,l,(long)fl,(uint64_t)op,(long)s.code); BOOL c=NO; if(op) @synchronized(_vuelo){ c=[_vuelo containsObject:@(op)]; if(c) [_vuelo removeObject:@(op)]; }   /* siempre, aunque el fichero ya no esté */
	if(i.muerto||!(fl&FSCompleteIOFlagsWrite)){ reply(nil); return; } reply(E(fv_finw(_v,i.ino,o,l,s==nil||s.code==0,c))); }
- (void)readFromFile:(FSItem *)f offset:(off_t)o length:(size_t)l intoBuffer:(FSMutableFileDataBuffer *)b replyHandler:(void(^)(size_t,NSError *))reply { ENTRA(reply(0,E(ESTALE))) MIDE("read"); FlyItem *i=(FlyItem *)f; int64_t r=i.muerto?-ESTALE:fv_read(_v,i.ino,o,b.mutableBytes,MIN(l,b.length)); reply(r<0?0:r,r<0?E((int)-r):nil); }
- (void)writeContents:(NSData *)c toFile:(FSItem *)f atOffset:(off_t)o replyHandler:(void(^)(size_t,NSError *))reply { ENTRA(reply(0,E(ESTALE))) MIDE("write"); FlyItem *i=(FlyItem *)f; int64_t r=i.muerto?-ESTALE:fv_write(_v,i.ino,o,c.bytes,c.length); TR("write ino=%llu %lld+%lu -> %lld",i.ino,o,(unsigned long)c.length,r); int e=r<0?(int)-r:(NSUInteger)r<c.length?ENOSPC:0; reply(r<0?0:r,E(e)); }   /* a medias también es un error: Apple lo pide así */
/* --- cambios --- */
- (int)pon:(FSItemSetAttributesRequest *)a a:(FlyItem *)i { int e=0; struct timespec m,b,x; BOOL hm=[a isValid:FSItemAttributeModifyTime], hb=[a isValid:FSItemAttributeBirthTime], hx=[a isValid:FSItemAttributeAccessTime];
	if([a isValid:FSItemAttributeSize]){ fv_attr z; if(!(e=fv_getattr(_v,i.ino,&z)) && !z.dir) e=fv_truncate(_v,i.ino,a.size); TR("truncate ino=%llu a %llu -> %d",i.ino,a.size,e); }
	if(hm) m=a.modifyTime; if(hb) b=a.birthTime; if(hx) x=a.accessTime; if(!e && (hm||hb||hx)) e=fv_settimes(_v,i.ino,hm?&m:NULL,hb?&b:NULL,hx?&x:NULL);
	a.consumedAttributes=FSItemAttributeSize|FSItemAttributeModifyTime|FSItemAttributeBirthTime|FSItemAttributeAccessTime|FSItemAttributeMode|FSItemAttributeUID|FSItemAttributeGID|FSItemAttributeFlags;   /* permisos y dueño: NTFS no los tiene; no es un error */
	return e; }
- (void)setAttributes:(FSItemSetAttributesRequest *)a onItem:(FSItem *)x replyHandler:(void(^)(FSItemAttributes *,NSError *))reply { ENTRA(reply(nil,E(ESTALE))) MIDE("setattr"); FlyItem *i=(FlyItem *)x; int e=_rw?i.muerto?ESTALE:0:EROFS; FSItemAttributes *r=nil; if(!e) @synchronized(self){ e=[self pon:a a:i]; if(!e) r=[self atributos:i error:&e]; } reply(r,E(e)); }
- (void)createItemNamed:(FSFileName *)n type:(FSItemType)t inDirectory:(FSItem *)d attributes:(FSItemSetAttributesRequest *)a replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { ENTRA(reply(nil,nil,E(ESTALE))) MIDE("create");
	NSString *s=n.string; uint64_t dir=((FlyItem *)d).ino, ino; FlyItem *i=nil; int e=!_rw?EROFS:!s?EILSEQ:((FlyItem *)d).muerto?ENOENT:t!=FSItemTypeFile&&t!=FSItemTypeDirectory?ENOTSUP:0;
	if(!e) @synchronized(self){ if(!(e=[self libera:s en:dir]) && !(e=fv_create(_v,dir,s.UTF8String,t==FSItemTypeDirectory,&ino))){ [self olvida:ino]; i=[self item:ino padre:dir]; e=[self pon:a a:i]; if(e){ fv_remove(_v,dir,s.UTF8String); [self olvida:ino]; i=nil; } } }
	reply(i,i?[FSFileName nameWithString:s]:nil,E(e)); }
- (void)createFileNamed:(FSFileName *)n inDirectory:(FSItem *)d attributes:(FSItemSetAttributesRequest *)a packer:(FSExtentPacker *)p replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { [self createItemNamed:n type:FSItemTypeFile inDirectory:d attributes:a replyHandler:reply]; }
- (void)lookupItemNamed:(FSFileName *)n inDirectory:(FSItem *)d packer:(FSExtentPacker *)p replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { [self lookupItemNamed:n inDirectory:d replyHandler:reply]; }
- (void)readSymbolicLink:(FSItem *)i replyHandler:(void(^)(FSFileName *,NSError *))reply { ENTRA(reply(nil,E(ESTALE))) char b[4200]; int e=((FlyItem *)i).muerto?ESTALE:fv_readlink(_v,((FlyItem *)i).ino,b,sizeof b); reply(e?nil:[FSFileName nameWithCString:b],E(e)); }
- (void)createSymbolicLinkNamed:(FSFileName *)n inDirectory:(FSItem *)d attributes:(FSItemSetAttributesRequest *)a linkContents:(FSFileName *)c replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { ENTRA(reply(nil,nil,E(ESTALE)))
	NSString *s=n.string, *t=c.string; uint64_t dir=((FlyItem *)d).ino, ino; FlyItem *i=nil; int e=!_rw?EROFS:!s||!t?EILSEQ:((FlyItem *)d).muerto?ENOENT:0;
	if(!e) @synchronized(self){ if(!(e=[self libera:s en:dir]) && !(e=fv_symlink(_v,dir,s.UTF8String,t.UTF8String,&ino))){ [self olvida:ino]; i=[self item:ino padre:dir]; } }
	reply(i,i?[FSFileName nameWithString:s]:nil,E(e)); }
- (void)createLinkToItem:(FSItem *)x named:(FSFileName *)n inDirectory:(FSItem *)d replyHandler:(void(^)(FSFileName *,NSError *))reply { ENTRA(reply(nil,E(ESTALE))) FlyItem *i=(FlyItem *)x; NSString *s=n.string; uint64_t dir=((FlyItem *)d).ino; int e=!_rw?EROFS:!s?EILSEQ:i.muerto||i.pend?ENOENT:0; if(!e) @synchronized(self){ if(!(e=[self libera:s en:dir])) e=fv_link(_v,i.ino,dir,s.UTF8String); } reply(e?nil:[FSFileName nameWithString:s],E(e)); }
- (void)removeItem:(FSItem *)x named:(FSFileName *)n fromDirectory:(FSItem *)d replyHandler:(void(^)(NSError *))reply { ENTRA(reply(E(ESTALE))) MIDE("remove");
	FlyItem *i=(FlyItem *)x; NSString *s=n.string; uint64_t dir=((FlyItem *)d).ino; fv_attr a; int e=!_rw?EROFS:!s?EILSEQ:i.muerto||i.pend?ENOENT:0;
	if(!e) @synchronized(self){ e=fv_getattr(_v,i.ino,&a);
		if(!e && a.dir){ for(FlyItem *p in _tabla.allValues) if(p.pend && p.padre==i.ino) [self aparta:p a:FV_ROOT]; if(!(e=fv_remove(_v,dir,s.UTF8String))) [self olvida:i.ino]; }
		else if(!e && a.nlink>1) e=fv_remove(_v,dir,s.UTF8String);
		else if(!e){ i.pend=YES; i.padre=dir; i.nombre=s; } }
	TR("remove ino=%llu -> %d",i.ino,e); reply(E(e)); }
- (void)renameItem:(FSItem *)x inDirectory:(FSItem *)d named:(FSFileName *)n toNewName:(FSFileName *)m inDirectory:(FSItem *)k overItem:(FSItem *)o replyHandler:(void(^)(FSFileName *,NSError *))reply { ENTRA(reply(nil,E(ESTALE))) MIDE("rename");
	FlyItem *i=(FlyItem *)x; NSString *s=n.string, *t=m.string; uint64_t a=((FlyItem *)d).ino, b=((FlyItem *)k).ino, viejo=0; char ap[256]; int e=!_rw?EROFS:!s||!t?EILSEQ:i.muerto||i.pend?ENOENT:0;
	if(!e) @synchronized(self){ e=[self libera:t en:b]; if(!e && fv_lookup(_v,b,t.UTF8String,&viejo)) viejo=0;
		if(!e && viejo && viejo!=i.ino) for(FlyItem *p in _tabla.allValues) if(p.pend && p.padre==viejo) [self aparta:p a:FV_ROOT];
		if(!e && !(e=fv_rename(_v,a,s.UTF8String,b,t.UTF8String,ap))){ i.padre=b;
			if(viejo && viejo!=i.ino){ FlyItem *v=_tabla[@(viejo)]; fv_attr z;
				if(!*ap) [self olvida:viejo];      /* era una carpeta vacía: ya no está */
				else if(v && !fv_getattr(_v,viejo,&z) && z.nlink==1){ v.pend=YES; v.padre=b; v.nombre=@(ap); }
				else { fv_remove(_v,b,ap); if(!v||fv_getattr(_v,viejo,&z)) [self olvida:viejo]; } } } }
	TR("rename ino=%llu sobre=%llu -> %d",i.ino,viejo,e); reply(e?nil:[FSFileName nameWithString:t],E(e)); }
@end

#import "puente.h"
@interface FlyNTFS () { flyvol *_vol; FlyVolumen *_fv; } @end
@implementation FlyNTFS
/* Solo mira el sector de arranque: rápido, y rechaza exFAT, que comparte tipo de partición. */
- (void)probeResource:(FSResource *)r replyHandler:(void(^)(FSProbeResult *,NSError *))reply {
	if(![r isKindOfClass:FSBlockDeviceResource.class]){ reply(FSProbeResult.notRecognizedProbeResult,nil); return; } unsigned char *b=valloc(4096); if(!b){ reply(nil,E(ENOMEM)); return; }
#ifdef FLYEXT
	if(rd((__bridge void *)r,b,4096,0)!=4096||b[1080]!=0x53||b[1081]!=0xEF){ free(b); reply(FSProbeResult.notRecognizedProbeResult,nil); return; } uuid_t u; memcpy(u,b+1128,16); char nom[17]={0}; memcpy(nom,b+1144,16); free(b); NSString *no=nom[0]?@(nom):nil;
	reply([FSProbeResult usableProbeResultWithName:no?no:SIN_NOMBRE containerID:[[FSContainerIdentifier alloc] initWithUUID:[[NSUUID alloc] initWithUUIDBytes:u]]],nil); return;
#else
	if(rd((__bridge void *)r,b,4096,0)!=4096||memcmp(b+3,"NTFS    ",8)){ free(b); reply(FSProbeResult.notRecognizedProbeResult,nil); return; }
	uuid_t u={0}; memcpy(u,b+0x48,8); free(b);   /* número de serie del volumen */
	reply([FSProbeResult usableProbeResultWithName:@"NTFS" containerID:[[FSContainerIdentifier alloc] initWithUUID:[[NSUUID alloc] initWithUUIDBytes:u]]],nil);
#endif
	}
/* «mount -r» y «-o rdonly» llegan como opciones de la tarea; si se piden, no se escribe NADA, ni siquiera los ceros del final de un fichero. */
static BOOL soloLeer(FSTaskOptions *o){ for(NSString *x in o.taskOptions) for(NSString *t in [x componentsSeparatedByString:@","]) if([@[@"-r",@"rdonly",@"ro",@"-ordonly",@"-oro"] containsObject:t]) return YES; return NO; }
- (void)loadResource:(FSResource *)r options:(FSTaskOptions *)o replyHandler:(void(^)(FSVolume *,NSError *))reply {
	if(![r isKindOfClass:FSBlockDeviceResource.class]){ reply(nil,E(ENOTBLK)); return; } [self suelta]; /* por si no se cerró el anterior */ FSBlockDeviceResource *d=(id)r; TR("load escribible=%d sector=%llu fisico=%llu opciones=%{public}s",d.writable,d.blockSize,d.physicalBlockSize,[o.taskOptions componentsJoinedByString:@" "].UTF8String);
	fv_disk k={(__bridge void *)d,(int64_t)(d.blockCount*d.blockSize),(uint32_t)d.blockSize,rd,wr,NULL}; int rw=d.writable&&!soloLeer(o), e=fv_open_disk(&k,rw,&_vol);
	if(e && rw){ os_log(OS_LOG_DEFAULT,"FlyFUSE: no se abre para escribir (%d); se intenta solo para leer",e); rw=0; e=fv_open_disk(&k,0,&_vol); }   /* sucio, hibernado o con el diario sin aplicar */
	if(e){ reply(nil,E(e)); return; }
	if(!e) os_log(OS_LOG_DEFAULT,"FlyFUSE: %{public}@ abierto %{public}s; opciones: %{public}@",d.BSDName,rw?"para escribir":"solo para leer",[o.taskOptions componentsJoinedByString:@" "]);
	fv_info i; fv_statfs(_vol,&i); FlyVolumen *v=[[FlyVolumen alloc] initWithVolumeID:[[FSVolumeIdentifier alloc] init] volumeName:[FSFileName nameWithString:i.name[0]?@(i.name):SIN_NOMBRE]]; v.v=_vol; v.rw=rw; if(rw){ int z=fv_agrupa(_vol); v.junta=!z; if(z) os_log(OS_LOG_DEFAULT,"FlyFUSE: sin agrupar (%d)",z); } v.disco=d; v.fiable=!d.revoked; _fv=v; self.containerStatus=FSContainerStatus.ready; reply(v,nil); }
- (void)unloadResource:(FSResource *)r options:(FSTaskOptions *)o replyHandler:(void(^)(NSError *))reply { [self suelta]; reply(nil); }
- (void)suelta { @synchronized(self){ int e=_fv?[_fv cierra]:0; _vol=NULL; _fv=nil; TR("unload -> %d",e); if(e) os_log_error(OS_LOG_DEFAULT,"FlyFUSE: fallo al cerrar (%d)",e); } }
@end
