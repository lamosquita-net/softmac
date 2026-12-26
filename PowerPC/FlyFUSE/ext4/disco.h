/* FlyFUSE: el disco ext4, tal como lo ve libext2fs. Licencia: GPL 2 o posterior.
 * Se abre solo para leer. Lo que se «escribe» (el repaso del diario, ver ext4-fuse.c) se queda en memoria. */
#ifndef DISCO_H
#define DISCO_H
#include <ext2fs/ext2fs.h>
extern io_manager disco_io_manager;
int disco_abre(const char *ruta);                              /* 0, o -1 y errno */
int disco_lee(void *buf, size_t n, unsigned long long pos);    /* 0, o -1 y errno */
void disco_olvida(void);                                       /* tira lo escrito en memoria */
#endif
