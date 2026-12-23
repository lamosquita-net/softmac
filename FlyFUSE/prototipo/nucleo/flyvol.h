/* SPDX-License-Identifier: GPL-2.0-or-later */
/* FlyFUSE - núcleo común. Una sola interfaz para todos los motores (NTFS, ext) y todos los
 * frentes (FSKit, NFS local, FUSE del G5). Nada de aquí depende de macOS moderno.
 * Todas las funciones devuelven 0 o un errno POSITIVO, salvo fv_read/fv_write (bytes o -errno). */
#ifndef FLYVOL_H
#define FLYVOL_H
#include <stdint.h>
#include <sys/types.h>
#include <time.h>
#define FV_ROOT 5u                       /* raíz NTFS; cada motor dará la suya con fv_root() */
typedef struct flyvol flyvol;
typedef struct { uint64_t ino, size, alloc; int dir; uint32_t nlink; struct timespec mtime, ctime, atime, btime; } fv_attr;
typedef struct { uint64_t bsize, blocks, bfree; char name[256]; int readonly, dirty; } fv_info;
typedef struct { int64_t logical, physical, length; } fv_extent;   /* physical < 0: ceros, no leer el disco */
typedef struct { uint64_t reads, rbytes, writes, wbytes, unaligned; } fv_counters;
/* ino, nombre UTF-8, es carpeta, cookie de la entrada SIGUIENTE. Devuelve !=0 para parar. */
typedef int (*fv_dircb)(void *ctx, uint64_t ino, const char *name, int dir, uint64_t next);

int  fv_open(const char *path, int rw, flyvol **out);   /* EBUSY hibernado · EUCLEAN-like EROFS sucio */
/* Para FSKit: el disco no es una ruta, sino tres funciones. Siempre se las llama con bloques enteros de 4 KB. */
typedef struct { void *ctx; int64_t size; uint32_t sector;
	int64_t (*pread)(void *ctx, void *buf, int64_t n, int64_t off); int64_t (*pwrite)(void *ctx, const void *buf, int64_t n, int64_t off); int (*sync)(void *ctx); } fv_disk;
int  fv_open_disk(const fv_disk *, int rw, flyvol **out);
int  fv_close(flyvol *);
int  fv_statfs(flyvol *, fv_info *);
int  fv_getattr(flyvol *, uint64_t ino, fv_attr *);
int  fv_lookup(flyvol *, uint64_t dir, const char *name, uint64_t *ino);
int  fv_readdir(flyvol *, uint64_t dir, uint64_t cookie, fv_dircb, void *ctx, int *eof);
int64_t fv_read(flyvol *, uint64_t ino, int64_t off, void *buf, size_t len);         /* por extensiones */
int64_t fv_read_motor(flyvol *, uint64_t ino, int64_t off, void *buf, size_t len);   /* como en el G5 */
int64_t fv_write(flyvol *, uint64_t ino, int64_t off, const void *buf, size_t len);
int  fv_extents(flyvol *, uint64_t ino, int64_t off, int64_t len, fv_extent *ext, int max, int *n);
int  fv_create(flyvol *, uint64_t dir, const char *name, int isdir, uint64_t *ino);
int  fv_remove(flyvol *, uint64_t dir, const char *name);
int  fv_rename(flyvol *, uint64_t dir, const char *name, uint64_t ndir, const char *nname);
int  fv_truncate(flyvol *, uint64_t ino, int64_t size);
/* Escritura directa: reservar todo de una vez, escribir los datos en los tramos y, SOLO si han llegado al disco,
 * confirmar hasta dónde son válidos. Es el par blockmapFile / completeIO de FSKit. */
int  fv_alloc(flyvol *, uint64_t ino, int64_t size);
int  fv_commit(flyvol *, uint64_t ino, int64_t valido);
int64_t fv_write_directo(flyvol *, uint64_t ino, int64_t off, const void *buf, size_t len);
int  fv_sync(flyvol *);
void fv_get_counters(flyvol *, fv_counters *, int reset);
#endif
