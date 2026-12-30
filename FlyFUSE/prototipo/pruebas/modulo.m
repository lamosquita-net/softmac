/* El módulo FSKit entero, SIN montar y sin núcleo (GPL 2 o posterior): un disco falso en memoria y muchas peticiones a la vez.
 * modulo imagen semilla segundos normal|cierre|tiron|proxy     La imagen no se toca.
 * Comprueba que cada petición contesta exactamente UNA vez y a tiempo, que los tramos son correctos y que lo escrito se lee igual;
 * «cierre»: se descarga el volumen con peticiones en marcha; «tiron»: el disco empieza a fallar y luego consta como retirado; «proxy»: el disco dice
 * desde el principio que está retirado, y aun así hay que guardarlo todo. */
#include "../fskit/FlyFUSENTFS.m"
#include <objc/runtime.h>
#include <sys/mman.h>
#include <sys/stat.h>
static char *D; static int64_t T; static _Atomic int roto, retirado, siempre, malos, cerrando, parar; static _Atomic long hechas; static _Atomic uint64_t ops=1; static const char *modo;
@interface Falso : FSBlockDeviceResource @end
@implementation Falso
- (uint64_t)blockSize{return 512;} - (uint64_t)blockCount{return T/512;} - (uint64_t)physicalBlockSize{return 512;} - (BOOL)isWritable{return YES;} - (BOOL)isRevoked{return retirado||siempre;} - (NSString*)BSDName{return @"falso";}
- (size_t)readInto:(void*)b startingAt:(off_t)o length:(size_t)n error:(NSError**)e { if(roto||o<0||o+(off_t)n>T){ if(e)*e=fs_errorForPOSIXError(EIO); return 0; } if(n>65536) n=65536; memcpy(b,D+o,n); return n; }   /* a trozos, como puede hacer el de verdad */
- (size_t)writeFrom:(void*)b startingAt:(off_t)o length:(size_t)n error:(NSError**)e { if(roto||o<0||o+(off_t)n>T){ if(e)*e=fs_errorForPOSIXError(EIO); return 0; } memcpy(D+o,b,n); return n; }
@end
@interface Tramos : FSExtentPacker { @public fv_extent e[32]; int n, tope; } @end
@implementation Tramos
- (BOOL)packExtentWithResource:(FSBlockDeviceResource*)r type:(FSExtentType)t logicalOffset:(off_t)l physicalOffset:(off_t)p length:(size_t)g { e[n++]=(fv_extent){l,t==FSExtentTypeZeroFill?-1:p,(int64_t)g}; return n<tope; }
@end
@interface Carpeta : FSDirectoryEntryPacker { @public int n; } @end
@implementation Carpeta
- (BOOL)packEntryWithName:(FSFileName*)a itemType:(FSItemType)t itemID:(FSItemID)i nextCookie:(FSDirectoryCookie)c attributes:(FSItemAttributes*)x { return ++n%50; }
@end
static void MAL(NSString *s){ malos++; printf("MAL  %s\n",s.UTF8String); if(malos>10) _exit(1); }
/* Espera la respuesta; ni dos veces ni nunca. */
#define PIDE(que,...) do { __block _Atomic int veces=0; dispatch_semaphore_t s_=dispatch_semaphore_create(0); void (^ya)(void)=^{ if(veces++) MAL(@que ": contesta dos veces"); dispatch_semaphore_signal(s_); }; __VA_ARGS__; if(dispatch_semaphore_wait(s_,dispatch_time(DISPATCH_TIME_NOW,10*NSEC_PER_SEC))){ MAL(@que ": NO CONTESTA"); _exit(9); } hechas++; } while(0)
#define FALLO(e,que) do { if((e)&&!roto&&!cerrando&&(e).code!=ENOSPC) MAL([NSString stringWithFormat:@"%s: %@",que,e]); } while(0)
static FSFileName *N(NSString *s){ return [FSFileName nameWithString:s]; }
static NSError *copia(FlyVolumen *v, FSItem *i, off_t o, size_t l, char *b, BOOL w)
{ off_t f=o+l; uint64_t op=ops++; __block NSError *r=nil; off_t x=o; while(x<f&&!r){ Tramos *p=class_createInstance(Tramos.class,0); p->tope=8;
	PIDE("blockmap",[v blockmapFile:i offset:x length:f-x flags:w?FSBlockmapFlagsWrite:FSBlockmapFlagsRead operationID:op packer:p replyHandler:^(NSError *e){ r=e; ya(); }]); if(r) break; if(!p->n){ MAL(@"bien sin tramos"); break; }
	for(int k=0;k<p->n&&x<f;k++){ fv_extent q=p->e[k]; if(q.logical!=x||q.length<=0||(w&&q.physical<0)||(q.physical>=0&&q.physical+q.length>T)){ MAL(@"tramo imposible"); return nil; } int64_t n=MIN(q.length,f-x); if(q.physical<0) memset(b+(x-o),0,n); else if(w){ if(!roto) memcpy(D+q.physical,b+(x-o),n); } else memcpy(b+(x-o),D+q.physical,n); x+=n; } }
  if(w) { NSError *m=r?r:roto?fs_errorForPOSIXError(EIO):nil; PIDE("completeIO",[v completeIOForFile:i offset:o length:l status:m flags:FSCompleteIOFlagsWrite operationID:op replyHandler:^(NSError *e){ if(!r) r=e; ya(); }]); if(!r) r=m; } return r; }
static void obrero(FlyVolumen *v, FSItem *raiz, unsigned s, int h)
{ @autoreleasepool { __block FSItem *dir=nil; char *a=malloc(3<<20), *b=malloc(3<<20); __block NSError *er=nil; FSItemSetAttributesRequest *q=[FSItemSetAttributesRequest new];
	PIDE("crear carpeta",[v createItemNamed:N([NSString stringWithFormat:@"h%d",h]) type:FSItemTypeDirectory inDirectory:raiz attributes:q replyHandler:^(FSItem *i,FSFileName *n,NSError *e){ dir=i; er=e; ya(); }]); FALLO(er,"crear carpeta"); if(!dir){ free(a); free(b); return; }
	for(int n=0;!parar;n++) @autoreleasepool { NSString *nm=[NSString stringWithFormat:@"f%d",rand_r(&s)%40], *n2=[nm stringByAppendingString:@"-r"]; __block FSItem *i=nil; er=nil;
		PIDE("crear",[v createItemNamed:N(nm) type:FSItemTypeFile inDirectory:dir attributes:[FSItemSetAttributesRequest new] replyHandler:^(FSItem *x,FSFileName *y,NSError *e){ i=x; er=e; ya(); }]); FALLO(er,"crear"); if(!i){ if(roto||cerrando) usleep(500); continue; }
		size_t l=1+rand_r(&s)%(rand_r(&s)%4?20000:2<<20); arc4random_buf(a,MIN(l,4096)); for(size_t k=4096;k<l;k+=4096) memcpy(a+k,a,MIN(4096,l-k)); if(rand_r(&s)%4==0) l=1+l%600; BOOL chico=l<=600&&rand_r(&s)%2; er=nil;
		if(chico){ __block size_t e_=0; NSData *c=[NSData dataWithBytes:a length:l]; PIDE("write",[v writeContents:c toFile:i atOffset:0 replyHandler:^(size_t x,NSError *e){ e_=x; er=e; ya(); }]); if(!er&&e_!=l) MAL(@"escritura a medias sin error"); } else er=copia(v,i,0,l,a,YES); FALLO(er,"escribir"); BOOL llego=!er; size_t l0=l, ao=0, am=0;
		if(llego&&rand_r(&s)%3==0&&l<(2<<20)){ size_t o=(l/4096)*4096, m=1+rand_r(&s)%60000; for(size_t k=0;k<m;k++) a[o+k]=o+k<l?a[o+k]:(char)k; ao=o; am=m; er=copia(v,i,o,m,a+o,YES); FALLO(er,"añadir"); if(er) llego=NO; else if(o+m>l) l=o+m; }
		__block FSItemAttributes *at=nil; PIDE("atributos",[v getAttributes:[FSItemGetAttributesRequest new] ofItem:i replyHandler:^(FSItemAttributes *x,NSError *e){ at=x; er=e; ya(); }]); FALLO(er,"atributos"); if(at&&llego&&at.size!=l) MAL([NSString stringWithFormat:@"tamaño %llu y no %zu",at.size,l]);
		if(llego&&at){ er=copia(v,i,0,l,b,NO); FALLO(er,"leer"); if(!er&&!roto&&!cerrando&&memcmp(a,b,l)){ size_t p=0, u=l; while(a[p]==b[p]) p++; while(a[u-1]==b[u-1]) u--; int ceros=1; for(size_t k=p;k<u;k++) if(b[k]) ceros=0; MAL([NSString stringWithFormat:@"contenido distinto: tamaño %zu, primero %zu, chico %d, añadido desde %zu+%zu; difiere %zu-%zu%s",l,l0,chico,ao,am,p,u,ceros?" (leído a ceros)":""]); } }
		int z=rand_r(&s)%6; __block FSFileName *k=nil; if(z==0){ PIDE("sync",[v synchronizeWithFlags:rand_r(&s)%2?FSSyncFlagsNoWait:FSSyncFlagsWait replyHandler:^(NSError *e){ er=e; ya(); }]); FALLO(er,"sync"); }
		if(z==1){ Carpeta *p=class_createInstance(Carpeta.class,0); PIDE("listar",[v enumerateDirectory:dir startingAtCookie:0 verifier:0 providingAttributes:rand_r(&s)%2?[FSItemGetAttributesRequest new]:nil usingPacker:p replyHandler:^(FSDirectoryVerifier x,NSError *e){ er=e; ya(); }]); FALLO(er,"listar"); }
		if(z==2){ PIDE("renombrar",[v renameItem:i inDirectory:dir named:N(nm) toNewName:N(n2) inDirectory:dir overItem:nil replyHandler:^(FSFileName *x,NSError *e){ k=x; er=e; ya(); }]); FALLO(er,"renombrar"); if(k) nm=n2; } if(z==3) (void)v.volumeStatistics;
		PIDE("borrar",[v removeItem:i named:N(nm) fromDirectory:dir replyHandler:^(NSError *e){ er=e; ya(); }]); FALLO(er,"borrar"); PIDE("soltar",[v reclaimItem:i replyHandler:^(NSError *e){ ya(); }]); }
	free(a); free(b); } }
int main(int c,char**av){ setvbuf(stdout,NULL,_IOLBF,0); if(c<5) return 2; int f=open(av[1],O_RDONLY); struct stat st; if(f<0||fstat(f,&st)) return 2; T=st.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); modo=av[4]; siempre=!strcmp(modo,"proxy"); unsigned s=atoi(av[2]);
	Falso *d=class_createInstance(Falso.class,0); FlyNTFS *m=class_createInstance(FlyNTFS.class,0); __block FlyVolumen *v=nil; __block FSItem *raiz=nil; __block NSError *er=nil; FSTaskOptions *op=class_createInstance(FSTaskOptions.class,0);
	PIDE("cargar",[m loadResource:d options:op replyHandler:^(FSVolume *x,NSError *e){ v=(FlyVolumen*)x; er=e; ya(); }]); if(!v){ printf("no carga %s\n",er.description.UTF8String); return 1; }
	PIDE("activar",[v activateWithOptions:op replyHandler:^(FSItem *x,NSError *e){ raiz=x; ya(); }]);
	dispatch_group_t g=dispatch_group_create(); for(int h=0;h<8;h++) dispatch_group_async(g,dispatch_get_global_queue(0,0),^{ obrero(v,raiz,s*31+h,h); });
	usleep(atof(av[3])*1e6); if(!strcmp(modo,"tiron")){ roto=1; usleep(700000); retirado=1; usleep(300000); }
	if(!strcmp(modo,"cierre")){ cerrando=1; PIDE("descargar",[m unloadResource:d options:op replyHandler:^(NSError *e){ ya(); }]); usleep(300000); }      /* con los obreros dentro */
	parar=1; if(dispatch_group_wait(g,dispatch_time(DISPATCH_TIME_NOW,20*NSEC_PER_SEC))){ MAL(@"los hilos no terminan"); _exit(9); }
	PIDE("desmontar",[v unmountWithReplyHandler:^{ ya(); }]); PIDE("desactivar",[v deactivateWithOptions:0 replyHandler:^(NSError *e){ if(e) MAL(@"desactivar devuelve error"); ya(); }]); PIDE("descargar",[m unloadResource:d options:op replyHandler:^(NSError *e){ if(e) MAL(@"descargar devuelve error"); ya(); }]); PIDE("descargar otra vez",[m unloadResource:d options:op replyHandler:^(NSError *e){ ya(); }]);
	PIDE("tarde",[v getAttributes:[FSItemGetAttributesRequest new] ofItem:raiz replyHandler:^(FSItemAttributes *x,NSError *e){ if(!e) MAL(@"contesta bien después de cerrar"); ya(); }]); (void)v.volumeStatistics;
	if(c>5&&strcmp(modo,"tiron")){ int o=open(av[5],O_WRONLY|O_CREAT|O_TRUNC,0600); for(int64_t x=0;x<T;x+=1<<24) write(o,D+x,MIN(T-x,1<<24)); close(o); }
	printf("%s %s: %ld peticiones\n",malos?"MAL ":"BIEN",modo,(long)hechas); return malos!=0; }
