/* FlyFUSE: lo justo de libblkid para compilar debugfs/journal.c. Solo lo usa para buscar un diario que está en otro disco;
 * aquí nunca se encuentra, y el disco se monta sin repasarlo. */
#ifndef FLYFUSE_BLKID_H
#define FLYFUSE_BLKID_H
typedef void *blkid_cache;
#define blkid_get_cache(c, n) ((void) (*(c) = NULL))
#define blkid_put_cache(c) ((void) (c))
#define blkid_get_devname(c, t, v) ((void) (v), (char *) NULL)
#define blkid_devno_to_devname(d) ((char *) NULL)
#endif
