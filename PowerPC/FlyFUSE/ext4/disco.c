/* FlyFUSE: el disco ext4, tal como lo ve libext2fs. Licencia: GPL 2 o posterior.
 * Las lecturas pasan por la caché de comun/flyio. Las escrituras no llegan nunca al disco, que está abierto solo para
 * leer: se guardan en memoria, en trozos de 1 KB (el bloque más pequeño de ext2), y tapan lo que haya debajo al leer. */
#include "disco.h"
#include "flyio.h"
#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/disk.h>
#include <sys/ioctl.h>
#include <sys/stat.h>

#define TROZO 1024
#define CASILLAS 65536
#define TOPE (128 * 1024)        /* 128 MB de cambios como mucho */

struct trozo { unsigned long long no; struct trozo *sig; char datos[TROZO]; };
static struct trozo *tabla[CASILLAS];
static int ntrozos;
static struct flyio *f;
static off_t tam;

int disco_abre(const char *ruta)
{
	struct stat st;
	uint32_t bloque;
	uint64_t cuantos;
	int fd = open(ruta, O_RDONLY), e;
	if (fd < 0)
		return -1;
	if (fstat(fd, &st) == 0 && S_ISREG(st.st_mode))
		tam = st.st_size;
	else if (ioctl(fd, DKIOCGETBLOCKSIZE, &bloque) == 0 && ioctl(fd, DKIOCGETBLOCKCOUNT, &cuantos) == 0)
		tam = (off_t) bloque * cuantos;
	else {
		e = errno;
		close(fd);
		errno = e;
		return -1;
	}
	close(fd);
	f = strncmp(ruta, "/dev/disk", 9) == 0 ? flyio_open_disk(ruta, 0, tam) : flyio_open(ruta, 0, tam, 64);
	return f ? 0 : -1;
}

static struct trozo *busca(unsigned long long no)
{
	struct trozo *t = tabla[no % CASILLAS];
	while (t && t->no != no)
		t = t->sig;
	return t;
}

int disco_lee(void *buf, size_t n, unsigned long long pos)
{
	unsigned long long no;
	ssize_t r = flyio_pread(f, buf, n, pos);
	if (r < 0)
		return -1;
	if ((size_t) r != n) {        /* más allá del final: una partición recortada o un dato absurdo */
		errno = EIO;
		return -1;
	}
	for (no = pos / TROZO; ntrozos && n && no <= (pos + n - 1) / TROZO; no++) {
		struct trozo *t = busca(no);
		unsigned long long a = no * TROZO, de = a < pos ? pos : a, hasta = a + TROZO < pos + n ? a + TROZO : pos + n;
		if (t)
			memcpy((char *) buf + (de - pos), t->datos + (de - a), hasta - de);
	}
	return 0;
}

static errcode_t apunta(const char *buf, size_t n, unsigned long long pos)
{
	unsigned long long no;
	if (pos % TROZO || n % TROZO)
		return EXT2_ET_INVALID_ARGUMENT;
	for (no = pos / TROZO; n; no++, n -= TROZO, buf += TROZO) {
		struct trozo *t = busca(no);
		if (!t) {
			if (ntrozos >= TOPE || !(t = malloc(sizeof *t)))
				return EXT2_ET_NO_MEMORY;
			ntrozos++;
			t->no = no;
			t->sig = tabla[no % CASILLAS];
			tabla[no % CASILLAS] = t;
		}
		memcpy(t->datos, buf, TROZO);
	}
	return 0;
}

void disco_olvida(void)
{
	int i;
	for (i = 0; i < CASILLAS; i++)
		while (tabla[i]) {
			struct trozo *t = tabla[i];
			tabla[i] = t->sig;
			free(t);
		}
	ntrozos = 0;
}

/* Lo que sigue es la interfaz de libext2fs. El disco es uno y ya está abierto: abrir y cerrar solo cuentan el canal. */
static errcode_t abre(const char *nombre, int flags, io_channel *canal)
{
	io_channel c = calloc(1, sizeof *c);
	if (!c || !(c->name = strdup(nombre))) {
		free(c);
		return EXT2_ET_NO_MEMORY;
	}
	c->magic = EXT2_ET_MAGIC_IO_CHANNEL;
	c->manager = disco_io_manager;
	c->block_size = 1024;
	c->refcount = 1;
	*canal = c;
	return 0;
}
static errcode_t cierra(io_channel c)
{
	if (--c->refcount > 0)
		return 0;
	free(c->name);
	free(c);
	return 0;
}
static errcode_t bloque(io_channel c, int n) { c->block_size = n; return 0; }
static errcode_t vacia(io_channel c) { return 0; }
/* cuantos < 0: son bytes, no bloques */
static size_t bytes(io_channel c, int cuantos) { return cuantos < 0 ? (size_t) -cuantos : (size_t) cuantos * c->block_size; }
static errcode_t lee64(io_channel c, unsigned long long b, int cuantos, void *buf)
{
	return disco_lee(buf, bytes(c, cuantos), b * c->block_size) ? EXT2_ET_SHORT_READ : 0;
}
static errcode_t escribe64(io_channel c, unsigned long long b, int cuantos, const void *buf)
{
	return apunta(buf, bytes(c, cuantos), b * c->block_size);
}
static errcode_t lee(io_channel c, unsigned long b, int cuantos, void *buf) { return lee64(c, b, cuantos, buf); }
static errcode_t escribe(io_channel c, unsigned long b, int cuantos, const void *buf) { return escribe64(c, b, cuantos, buf); }

static struct struct_io_manager gestor = {
	.magic = EXT2_ET_MAGIC_IO_MANAGER, .name = "FlyFUSE", .open = abre, .close = cierra, .set_blksize = bloque,
	.read_blk = lee, .write_blk = escribe, .flush = vacia, .read_blk64 = lee64, .write_blk64 = escribe64
};
io_manager disco_io_manager = &gestor;
