/* SPDX-License-Identifier: GPL-2.0-or-later */
/* FlyFUSE - frente FSKit para NTFS, PROTOTIPO de solo lectura con los datos por el núcleo (blockmap).
 * Compila para macOS 15.4+ en x86_64 y arm64. SIN EJECUTAR: para cargarlo hacen falta una firma y un perfil con el permiso FSKit. */
#import <FSKit/FSKit.h>
#import <ExtensionFoundation/ExtensionFoundation.h>
#include "flyvol.h"
static NSError *E(int e){ return e ? fs_errorForPOSIXError(e) : nil; }
static int64_t rd(void *c, void *b, int64_t n, int64_t o){ NSError *e=nil; size_t r=[(__bridge FSBlockDeviceResource *)c readInto:b startingAt:o length:n error:&e]; if(e){ errno=EIO; return -1; } return r; }
static int64_t nowr(void *c, const void *b, int64_t n, int64_t o){ errno=EROFS; return -1; }
static uint64_t deFS(uint64_t i){ return i==FSItemIDRootDirectory?FV_ROOT:i; }
static uint64_t aFS(uint64_t i){ return i==FV_ROOT?FSItemIDRootDirectory:i; }   /* los 16 primeros de NTFS nunca se enseñan: no chocan */

@interface FlyItem : FSItem @property uint64_t ino, padre; @end
@implementation FlyItem @end

@interface FlyVolumen : FSVolume <FSVolumeOperations, FSVolumeKernelOffloadedIOOperations, FSVolumeReadWriteOperations>
@property flyvol *v; @property (strong) FSBlockDeviceResource *disco;
@end
@implementation FlyVolumen
- (FSItemAttributes *)atributos:(FlyItem *)i error:(int *)err {
	fv_attr a; if((*err=fv_getattr(_v,i.ino,&a))) return nil; FSItemAttributes *r=[FSItemAttributes new];
	r.type=a.dir?FSItemTypeDirectory:FSItemTypeFile; r.mode=a.dir?(S_IFDIR|0755):(S_IFREG|0644); r.linkCount=a.nlink; r.uid=getuid(); r.gid=getgid(); r.flags=0;
	r.size=a.size; r.allocSize=a.alloc; r.fileID=aFS(i.ino); r.parentID=i.ino==FV_ROOT?FSItemIDParentOfRoot:aFS(i.padre);
	r.modifyTime=a.mtime; r.changeTime=a.ctime; r.accessTime=a.atime; r.birthTime=a.btime;
	if(!a.dir){ fv_extent e; int n; r.inhibitKernelOffloadedIO = a.size && fv_extents(_v,i.ino,0,1,&e,1,&n)==ENOTSUP; }  /* pequeños y comprimidos: por el motor */
	return r; }
- (NSInteger)maximumLinkCount { return 1024; }
- (NSInteger)maximumNameLength { return 255; }
- (BOOL)restrictsOwnershipChanges { return YES; }
- (BOOL)truncatesLongNames { return NO; }
- (NSInteger)maximumFileSizeInBits { return 44; }   /* obligatorio uno de los dos tamaños máximos, o no monta */
- (FSVolumeSupportedCapabilities *)supportedVolumeCapabilities { FSVolumeSupportedCapabilities *c=[FSVolumeSupportedCapabilities new]; c.supportsPersistentObjectIDs=YES; c.supports64BitObjectIDs=YES; c.supportsHardLinks=YES; c.supportsJournal=YES; c.supportsSparseFiles=YES; c.supports2TBFiles=YES; c.supportsFastStatFS=YES; c.caseFormat=FSVolumeCaseFormatInsensitiveCasePreserving; return c; }
- (FSStatFSResult *)volumeStatistics { fv_info i; fv_statfs(_v,&i); FSStatFSResult *r=[[FSStatFSResult alloc] initWithFileSystemTypeName:@"flyntfs"]; r.blockSize=i.bsize; r.ioSize=1<<20; r.totalBlocks=i.blocks; r.freeBlocks=r.availableBlocks=i.bfree; r.usedBlocks=i.blocks-i.bfree; return r; }
- (void)activateWithOptions:(FSTaskOptions *)o replyHandler:(void(^)(FSItem *,NSError *))reply { FlyItem *i=[FlyItem new]; i.ino=FV_ROOT; reply(i,nil); }
- (void)deactivateWithOptions:(FSDeactivateOptions)o replyHandler:(void(^)(NSError *))reply { reply(nil); }
- (void)mountWithOptions:(FSTaskOptions *)o replyHandler:(void(^)(NSError *))reply { reply(nil); }
- (void)unmountWithReplyHandler:(void(^)(void))reply { fv_sync(_v); reply(); }
- (void)synchronizeWithFlags:(FSSyncFlags)f replyHandler:(void(^)(NSError *))reply { reply(E(fv_sync(_v))); }
- (void)getAttributes:(FSItemGetAttributesRequest *)q ofItem:(FSItem *)i replyHandler:(void(^)(FSItemAttributes *,NSError *))reply { int e; FSItemAttributes *a=[self atributos:(FlyItem *)i error:&e]; reply(a,E(e)); }
- (void)lookupItemNamed:(FSFileName *)n inDirectory:(FSItem *)d replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply {
	uint64_t ino; NSString *s=n.string; int e=s?fv_lookup(_v,((FlyItem *)d).ino,s.fileSystemRepresentation,&ino):EILSEQ; if(e){ reply(nil,nil,E(e)); return; }
	FlyItem *i=[FlyItem new]; i.ino=ino; i.padre=((FlyItem *)d).ino; reply(i,n,nil); }
- (void)reclaimItem:(FSItem *)i replyHandler:(void(^)(NSError *))reply { reply(nil); }
struct ed { void *pk, *yo; uint64_t dir; BOOL conAtr; };
static int mete(void *x, uint64_t ino, const char *name, int dir, uint64_t next){ struct ed *c=x; FSItemAttributes *a=nil;
	if(c->conAtr) return ENOTSUP; return ![(__bridge FSDirectoryEntryPacker *)c->pk packEntryWithName:[FSFileName nameWithCString:name] itemType:dir?FSItemTypeDirectory:FSItemTypeFile itemID:aFS(ino) nextCookie:next attributes:a]; }
- (void)enumerateDirectory:(FSItem *)d startingAtCookie:(FSDirectoryCookie)ck verifier:(FSDirectoryVerifier)vf providingAttributes:(FSItemGetAttributesRequest *)q usingPacker:(FSDirectoryEntryPacker *)pk replyHandler:(void(^)(FSDirectoryVerifier,NSError *))reply {
	/* Los atributos se piden DESPUÉS de recorrer la carpeta: el núcleo común no admite llamadas dentro del recorrido. */
	uint64_t dir=((FlyItem *)d).ino; int eof, e; if(!q){ struct ed c={(__bridge void *)pk,(__bridge void *)self,dir,NO}; e=fv_readdir(_v,dir,ck,mete,&c,&eof); reply(1,E(e)); return; }
	NSMutableArray *l=[NSMutableArray array]; e=fv_readdir(_v,dir,ck,junta,(__bridge void *)l,&eof); if(e){ reply(1,E(e)); return; }
	for(NSArray *x in l){ FlyItem *i=[FlyItem new]; i.ino=[x[0] unsignedLongLongValue]; i.padre=dir; int k; FSItemAttributes *a=[self atributos:i error:&k]; if(!a) continue;
		if(![pk packEntryWithName:[FSFileName nameWithString:x[1]] itemType:a.type itemID:aFS(i.ino) nextCookie:[x[2] unsignedLongLongValue] attributes:a]) break; }
	reply(1,nil); }
static int junta(void *x, uint64_t ino, const char *name, int dir, uint64_t next){ NSMutableArray *l=(__bridge NSMutableArray *)x; NSString *s=@(name); if(s) [l addObject:@[@(ino),s,@(next)]]; return l.count>=256; }
/* --- datos: el núcleo lee el disco; nosotros solo decimos DÓNDE está cada trozo --- */
- (void)blockmapFile:(FSItem *)f offset:(off_t)o length:(size_t)len flags:(FSBlockmapFlags)fl operationID:(FSOperationID)op packer:(FSExtentPacker *)pk replyHandler:(void(^)(NSError *))reply {
	if(fl&FSBlockmapFlagsWrite){ reply(E(EROFS)); return; } fv_extent e[64]; int n; off_t fin=o+len;
	while(o<fin){ int r=fv_extents(_v,((FlyItem *)f).ino,o,fin-o,e,64,&n); if(r){ reply(E(r)); return; } if(!n) break;
		for(int i=0;i<n;i++){ size_t l=e[i].physical<0?e[i].length:(e[i].length+4095)&~4095LL;
			if(![pk packExtentWithResource:_disco type:e[i].physical<0?FSExtentTypeZeroFill:FSExtentTypeData logicalOffset:e[i].logical physicalOffset:e[i].physical<0?0:e[i].physical length:l]){ reply(nil); return; } o=e[i].logical+l; } }
	reply(nil); }
- (void)completeIOForFile:(FSItem *)f offset:(off_t)o length:(size_t)l status:(NSError *)s flags:(FSCompleteIOFlags)fl operationID:(FSOperationID)op replyHandler:(void(^)(NSError *))reply { reply(nil); }
- (void)createFileNamed:(FSFileName *)n inDirectory:(FSItem *)d attributes:(FSItemSetAttributesRequest *)a packer:(FSExtentPacker *)p replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { reply(nil,nil,E(EROFS)); }
- (void)lookupItemNamed:(FSFileName *)n inDirectory:(FSItem *)d packer:(FSExtentPacker *)p replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { [self lookupItemNamed:n inDirectory:d replyHandler:reply]; }
- (void)readFromFile:(FSItem *)f offset:(off_t)o length:(size_t)l intoBuffer:(FSMutableFileDataBuffer *)b replyHandler:(void(^)(size_t,NSError *))reply { int64_t r=fv_read(_v,((FlyItem *)f).ino,o,b.mutableBytes,MIN(l,b.length)); reply(r<0?0:r,r<0?E((int)-r):nil); }
/* --- escritura: cerrada en la 0.1 --- */
- (void)writeContents:(NSData *)c toFile:(FSItem *)f atOffset:(off_t)o replyHandler:(void(^)(size_t,NSError *))reply { reply(0,E(EROFS)); }
- (void)setAttributes:(FSItemSetAttributesRequest *)a onItem:(FSItem *)i replyHandler:(void(^)(FSItemAttributes *,NSError *))reply { reply(nil,E(EROFS)); }
- (void)readSymbolicLink:(FSItem *)i replyHandler:(void(^)(FSFileName *,NSError *))reply { reply(nil,E(EINVAL)); }
- (void)createItemNamed:(FSFileName *)n type:(FSItemType)t inDirectory:(FSItem *)d attributes:(FSItemSetAttributesRequest *)a replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { reply(nil,nil,E(EROFS)); }
- (void)createSymbolicLinkNamed:(FSFileName *)n inDirectory:(FSItem *)d attributes:(FSItemSetAttributesRequest *)a linkContents:(FSFileName *)c replyHandler:(void(^)(FSItem *,FSFileName *,NSError *))reply { reply(nil,nil,E(EROFS)); }
- (void)createLinkToItem:(FSItem *)i named:(FSFileName *)n inDirectory:(FSItem *)d replyHandler:(void(^)(FSFileName *,NSError *))reply { reply(nil,E(EROFS)); }
- (void)removeItem:(FSItem *)i named:(FSFileName *)n fromDirectory:(FSItem *)d replyHandler:(void(^)(NSError *))reply { reply(E(EROFS)); }
- (void)renameItem:(FSItem *)i inDirectory:(FSItem *)d named:(FSFileName *)n toNewName:(FSFileName *)m inDirectory:(FSItem *)k overItem:(FSItem *)o replyHandler:(void(^)(FSFileName *,NSError *))reply { reply(nil,E(EROFS)); }
@end

@interface FlyNTFS : FSUnaryFileSystem <FSUnaryFileSystemOperations> { flyvol *_vol; } @end
@implementation FlyNTFS
/* Solo mira el sector de arranque: rápido, y rechaza exFAT, que comparte tipo de partición. */
- (void)probeResource:(FSResource *)r replyHandler:(void(^)(FSProbeResult *,NSError *))reply {
	if(![r isKindOfClass:FSBlockDeviceResource.class]){ reply(FSProbeResult.notRecognizedProbeResult,nil); return; } unsigned char *b=valloc(4096);
	if(rd((__bridge void *)r,b,4096,0)!=4096||memcmp(b+3,"NTFS    ",8)){ free(b); reply(FSProbeResult.notRecognizedProbeResult,nil); return; }
	uuid_t u={0}; memcpy(u,b+0x48,8); free(b);   /* número de serie del volumen */
	reply([FSProbeResult usableProbeResultWithName:@"NTFS" containerID:[[FSContainerIdentifier alloc] initWithUUID:[[NSUUID alloc] initWithUUIDBytes:u]]],nil); }
- (void)loadResource:(FSResource *)r options:(FSTaskOptions *)o replyHandler:(void(^)(FSVolume *,NSError *))reply {
	if(![r isKindOfClass:FSBlockDeviceResource.class]){ reply(nil,E(ENOTBLK)); return; } FSBlockDeviceResource *d=(id)r;
	fv_disk k={(__bridge void *)d,(int64_t)(d.blockCount*d.blockSize),(uint32_t)d.blockSize,rd,nowr,NULL}; int e=fv_open_disk(&k,0,&_vol); if(e){ reply(nil,E(e)); return; }
	fv_info i; fv_statfs(_vol,&i); FlyVolumen *v=[[FlyVolumen alloc] initWithVolumeID:[[FSVolumeIdentifier alloc] init] volumeName:[FSFileName nameWithString:i.name[0]?@(i.name):@"NTFS"]]; v.v=_vol; v.disco=d; self.containerStatus=FSContainerStatus.ready; reply(v,nil); }
- (void)unloadResource:(FSResource *)r options:(FSTaskOptions *)o replyHandler:(void(^)(NSError *))reply { int e=_vol?fv_close(_vol):0; _vol=NULL; reply(E(e)); }
@end
