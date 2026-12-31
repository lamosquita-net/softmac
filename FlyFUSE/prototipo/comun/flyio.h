/* flyio: block cache over the raw device, shared by the exFAT and NTFS engines of FlyFUSE.
   Licence: GPL v2 or later. */
#ifndef FLYIO_H
#define FLYIO_H
#include <sys/types.h>
#include <time.h>
struct flyio;
/* path: raw device (or a file, for tests); size: device size in bytes. NULL and errno on failure. */
struct flyio *flyio_open(const char *path, int rw, off_t size, int blocks);
/* Same, given /dev/diskN: opens /dev/rdiskN. NULL when that is not possible (keep the old path then). */
struct flyio *flyio_open_disk(const char *disk, int rw, off_t size);
ssize_t flyio_pread(struct flyio *f, void *buf, size_t n, off_t off);
ssize_t flyio_pwrite(struct flyio *f, const void *buf, size_t n, off_t off);
int flyio_sync(struct flyio *f);   /* 0, or -1 and errno: also reports errors of earlier delayed writes */
int flyio_close(struct flyio *f);  /* sync, then release everything even on error */
/* Everything written before this moment is already on the disk. */
time_t flyio_saved_until(void);
/* Called from another thread when nothing is left to write; NULL for none. */
extern void (*flyio_idle)(void);
/* Called for every transfer of 2 s or more, with the one before it (offset and size); wr: 1 write, 0 read. */
extern void (*flyio_slow)(int wr, off_t off, size_t n, double secs, int pwr, off_t poff, size_t pn);
/* [0] reads, [1] writes; jumps: writes that did not follow the previous one. */
struct flyio_stats { unsigned long count[2], jumps; double bytes[2], secs[2], worst; };
extern struct flyio_stats flyio_stats;
#endif
