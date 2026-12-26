/* FlyFUSE: monta ext2, ext3 y ext4 solo para leer, con libext2fs (e2fsprogs) y libfuse.
 * Uso: ext4-fuse dispositivo punto_de_montaje opciones_de_fuse       Licencia: GPL 2 o posterior.
 * Sale con 2 si el disco usa algo que libext2fs no conoce. Lo que haya que contar, por stderr.
 *
 * - El disco se abre solo para leer (ver disco.c). Si se quitó sin expulsar de un Linux, lo último está en su diario:
 *   se repasa en memoria, igual que haría Linux, y se ve lo mismo que vería Linux. En el disco no cambia nada.
 * - Los usuarios de ese Linux no son los de este Mac: todo se puede leer, como en exFAT y NTFS.
 * - Los nombres se enseñan con las tildes separadas, como los quiere el Finder; los que no son UTF-8, con %XX. */
#define FUSE_USE_VERSION 26
#include <errno.h>
#include <fuse.h>
#include <iconv.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "disco.h"

errcode_t ext2fs_run_ext3_journal(ext2_filsys *fs);    /* debugfs/journal.c */

static ext2_filsys fs;

static int error(errcode_t e)
{
	if (e == EXT2_ET_NO_MEMORY || e == ENOMEM) return -ENOMEM;
	if (e == EXT2_ET_NO_DIRECTORY) return -ENOTDIR;
	return -EIO;
}

/* ---- Carpetas: se leen enteras una vez y se guardan ordenadas. El disco no cambia, así que nunca caducan. */

struct entrada { char *nombre; ext2_ino_t ino; int tipo; };
struct carpeta { ext2_ino_t ino; int n, hueco, mal; unsigned long uso; struct entrada *e; };
#define CARPETAS 64
#define ENTRADAS 300000
static struct carpeta *carpetas[CARPETAS];
static unsigned long reloj;

/* El nombre como lo ve el Mac, en 256 bytes */
static void visible(char *s, const char *d, size_t n)
{
	static iconv_t cd;
	char *in = (char *) d, *out = s, *p = s;
	size_t ni = n, no = 255, i;
	for (i = 0; i < n && !(d[i] & 0x80); i++) ;
	if (i < n) {
		if (!cd) cd = iconv_open("UTF-8-MAC", "UTF-8");
		if (cd != (iconv_t) -1) {
			iconv(cd, NULL, NULL, NULL, NULL);
			if (iconv(cd, &in, &ni, &out, &no) != (size_t) -1 && iconv(cd, NULL, NULL, &out, &no) != (size_t) -1) {
				*out = 0;
				return;
			}
			if (errno == EILSEQ || errno == EINVAL) {
				for (i = 0; i < n && p < s + 252; i++)
					p += sprintf(p, d[i] & 0x80 ? "%%%02X" : "%c", (unsigned char) d[i]);
				*p = 0;
				return;
			}
		}
	}
	memcpy(s, d, n);
	s[n] = 0;
}

static int por_nombre(const void *a, const void *b)
{
	return strcmp(((const struct entrada *) a)->nombre, ((const struct entrada *) b)->nombre);
}

static int apunta(ext2_ino_t dir, int cual, struct ext2_dir_entry *d, int off, int bs, char *buf, void *x)
{
	struct carpeta *c = x;
	int n = ext2fs_dirent_name_len(d);
	char s[768];
	if (cual == DIRENT_CHECKSUM || !d->inode || (n <= 2 && !memcmp(d->name, "..", n)))
		return 0;
	if (c->n == c->hueco) {
		int h = c->hueco ? c->hueco * 2 : 32;
		struct entrada *e = realloc(c->e, h * sizeof *e);
		if (!e) { c->mal = 1; return DIRENT_ABORT; }
		c->e = e;
		c->hueco = h;
	}
	visible(s, d->name, n);
	if (!(c->e[c->n].nombre = strdup(s))) { c->mal = 1; return DIRENT_ABORT; }
	c->e[c->n].ino = d->inode;
	c->e[c->n++].tipo = ext2fs_dirent_file_type(d);
	return 0;
}

static void suelta(struct carpeta *c)
{
	int i;
	if (!c) return;
	for (i = 0; i < c->n; i++) free(c->e[i].nombre);
	free(c->e);
	free(c);
}

static int carpeta(ext2_ino_t ino, struct carpeta **r)
{
	struct carpeta *c;
	struct ext2_inode in;
	errcode_t e;
	int i, viejo, total;
	for (i = 0; i < CARPETAS; i++)
		if (carpetas[i] && carpetas[i]->ino == ino) {
			(*r = carpetas[i])->uso = ++reloj;
			return 0;
		}
	if ((e = ext2fs_read_inode(fs, ino, &in))) return error(e);
	if (!LINUX_S_ISDIR(in.i_mode)) return -ENOTDIR;
	if (in.i_flags & EXT4_ENCRYPT_FL) return -EACCES;        /* sin la clave, los nombres no se pueden leer */
	if (!(c = calloc(1, sizeof *c))) return -ENOMEM;
	c->ino = ino;
	e = ext2fs_dir_iterate2(fs, ino, 0, NULL, apunta, c);
	if (e || c->mal) {
		suelta(c);
		return e ? error(e) : -ENOMEM;
	}
	qsort(c->e, c->n, sizeof *c->e, por_nombre);
	for (;;) {                                               /* sitio: fuera la que hace más que no se usa */
		int libre = -1;
		for (i = total = 0, viejo = -1; i < CARPETAS; i++) {
			if (!carpetas[i]) { libre = i; continue; }
			total += carpetas[i]->n;
			if (viejo < 0 || carpetas[i]->uso < carpetas[viejo]->uso) viejo = i;
		}
		if (libre >= 0 && (viejo < 0 || total + c->n <= ENTRADAS)) {
			c->uso = ++reloj;
			*r = carpetas[libre] = c;
			return 0;
		}
		suelta(carpetas[viejo]);
		carpetas[viejo] = NULL;
	}
}

static int inodo(const char *ruta, ext2_ino_t *ino)
{
	*ino = EXT2_ROOT_INO;
	while (*ruta) {
		struct carpeta *c;
		struct entrada k, *e;
		char tal[256], mac[768];
		size_t n;
		int r;
		while (*ruta == '/') ruta++;
		if (!(n = strcspn(ruta, "/"))) break;
		if (n > 255) return -ENAMETOOLONG;
		memcpy(tal, ruta, n);
		tal[n] = 0;
		ruta += n;
		if ((r = carpeta(*ino, &c))) return r;
		k.nombre = tal;
		if (!(e = c->n ? bsearch(&k, c->e, c->n, sizeof k, por_nombre) : NULL)) {
			visible(mac, tal, n);                        /* desde el Terminal pueden venir con la tilde unida */
			k.nombre = mac;
			e = c->n ? bsearch(&k, c->e, c->n, sizeof k, por_nombre) : NULL;
		}
		if (!e) return -ENOENT;
		*ino = e->ino;
	}
	return 0;
}

/* ---- Datos de cada fichero */

static int lee_inodo(ext2_ino_t ino, struct ext2_inode_large *in)
{
	errcode_t e;
	memset(in, 0, sizeof *in);
	e = ext2fs_read_inode_full(fs, ino, (struct ext2_inode *) in, sizeof *in);
	return e ? error(e) : 0;
}

/* Este Mac cuenta los segundos con 32 bits: hasta 2038. Una fecha posterior se enseña como la última posible. */
static void fecha(struct timespec *t, __u32 s, __u32 extra)
{
	t->tv_sec = (extra & EXT4_EPOCH_MASK) ? INT_MAX : (int) s;
	t->tv_nsec = (extra & EXT4_NSEC_MASK) >> EXT4_EPOCH_BITS;
	if (t->tv_nsec > 999999999) t->tv_nsec = 0;
}

static int f_getattr(const char *ruta, struct stat *st)
{
	struct ext2_inode_large in;
	ext2_ino_t ino;
	size_t con;
	int r = inodo(ruta, &ino);
	if (r || (r = lee_inodo(ino, &in))) return r;
	memset(st, 0, sizeof *st);
	st->st_ino = ino;
	st->st_mode = (in.i_mode & S_IFMT) | 0444 | (LINUX_S_ISDIR(in.i_mode) || (in.i_mode & 0111) ? 0111 : 0);
	st->st_nlink = in.i_links_count;
	st->st_size = EXT2_I_SIZE(&in);
	st->st_blocks = ext2fs_get_stat_i_blocks(fs, (struct ext2_inode *) &in);
	st->st_blksize = fs->blocksize;
	if (LINUX_S_ISCHR(in.i_mode) || LINUX_S_ISBLK(in.i_mode))
		st->st_rdev = in.i_block[0] ? makedev((in.i_block[0] >> 8) & 0xff, in.i_block[0] & 0xff)
			: makedev((in.i_block[1] >> 8) & 0xfff, (in.i_block[1] & 0xff) | ((in.i_block[1] >> 12) & 0xfff00));
	con = EXT2_INODE_SIZE(fs->super) > EXT2_GOOD_OLD_INODE_SIZE ? EXT2_GOOD_OLD_INODE_SIZE + in.i_extra_isize : 0;
#define EXTRA(campo) (offsetof(struct ext2_inode_large, campo) + 4 <= con ? in.campo : 0)
	fecha(&st->st_atimespec, in.i_atime, EXTRA(i_atime_extra));
	fecha(&st->st_mtimespec, in.i_mtime, EXTRA(i_mtime_extra));
	fecha(&st->st_ctimespec, in.i_ctime, EXTRA(i_ctime_extra));
	return 0;
}

static int f_readdir(const char *ruta, void *buf, fuse_fill_dir_t pon, off_t off, struct fuse_file_info *fi)
{
	static const mode_t modo[] = { 0, S_IFREG, S_IFDIR, S_IFCHR, S_IFBLK, S_IFIFO, S_IFSOCK, S_IFLNK };
	struct carpeta *c;
	struct stat st;
	ext2_ino_t ino;
	int i, r = inodo(ruta, &ino);
	if (r || (r = carpeta(ino, &c))) return r;
	memset(&st, 0, sizeof st);
	st.st_mode = S_IFDIR;
	pon(buf, ".", &st, 0);
	pon(buf, "..", &st, 0);
	for (i = 0; i < c->n; i++) {
		st.st_ino = c->e[i].ino;
		st.st_mode = (unsigned) c->e[i].tipo < sizeof modo / sizeof *modo ? modo[c->e[i].tipo] : 0;
		if (pon(buf, c->e[i].nombre, &st, 0)) return -ENOMEM;
	}
	return 0;
}

struct fichero {
	ext2_ino_t ino;
	struct ext2_inode_large in;
	unsigned long long tam;
	ext2_extent_handle_t ext;      /* ext4: su árbol de tramos */
	ext2_file_t dentro;            /* el contenido cabe en el propio inodo */
	unsigned long long l, n, f;    /* último tramo: n bloques desde l están en el disco en f; con f = 0, son ceros */
};

static int abre(ext2_ino_t ino, struct fichero **r)
{
	struct fichero *x = calloc(1, sizeof *x);
	errcode_t e = 0;
	int m;
	if (!x) return -ENOMEM;
	x->ino = ino;
	if ((m = lee_inodo(ino, &x->in))) { free(x); return m; }
	if (x->in.i_flags & EXT4_ENCRYPT_FL) { free(x); return -EACCES; }
	x->tam = EXT2_I_SIZE(&x->in);
	if (x->in.i_flags & EXT4_INLINE_DATA_FL)
		e = ext2fs_file_open2(fs, ino, (struct ext2_inode *) &x->in, 0, &x->dentro);
	else if (x->in.i_flags & EXT4_EXTENTS_FL)
		e = ext2fs_extent_open2(fs, ino, (struct ext2_inode *) &x->in, &x->ext);
	if (e) { free(x); return error(e); }
	*r = x;
	return 0;
}

static void cierra(struct fichero *x)
{
	if (x->ext) ext2fs_extent_free(x->ext);
	if (x->dentro) ext2fs_file_close(x->dentro);
	free(x);
}

/* Deja en x el tramo que contiene el bloque b del fichero */
static errcode_t tramo(struct fichero *x, unsigned long long b)
{
	struct ext2fs_extent t;
	errcode_t e;
	if (x->n && b >= x->l && b < x->l + x->n) return 0;
	x->n = 0;
	if (x->ext) {
		e = ext2fs_extent_goto2(x->ext, 0, b);
		if (!e && !(e = ext2fs_extent_get(x->ext, EXT2_EXTENT_CURRENT, &t))) {
			x->l = t.e_lblk;
			x->f = t.e_flags & EXT2_EXTENT_FLAGS_UNINIT ? 0 : t.e_pblk;
			x->n = t.e_len;
			return b >= x->l && b < x->l + x->n ? 0 : EXT2_ET_EXTENT_HEADER_BAD;
		}
		if (e != EXT2_ET_EXTENT_NOT_FOUND) return e;
		/* Un hueco: llega hasta el tramo siguiente, o hasta el final */
		x->l = b;
		x->f = 0;
		x->n = 1;
		e = ext2fs_extent_get(x->ext, EXT2_EXTENT_CURRENT, &t);
		while (!e && (t.e_lblk <= b || !(t.e_flags & EXT2_EXTENT_FLAGS_LEAF)))
			e = ext2fs_extent_get(x->ext, EXT2_EXTENT_NEXT_LEAF, &t);
		if (!e) x->n = t.e_lblk - b;
		else if (e == EXT2_ET_EXTENT_NO_NEXT) x->n = x->tam / fs->blocksize + 1 - b;
		return 0;
	} else {                               /* ext2 y ext3: de bloque en bloque, juntando los seguidos */
		blk64_t p, q;
		if ((e = ext2fs_bmap2(fs, x->ino, (struct ext2_inode *) &x->in, NULL, 0, b, NULL, &p))) return e;
		for (x->l = b, x->f = p, x->n = 1; x->n < 64 && (b + x->n) * fs->blocksize < x->tam; x->n++)
			if (ext2fs_bmap2(fs, x->ino, (struct ext2_inode *) &x->in, NULL, 0, b + x->n, NULL, &q) || q != (p ? p + x->n : 0))
				break;
		return 0;
	}
}

static int lee(struct fichero *x, char *buf, size_t n, unsigned long long pos)
{
	size_t hecho = 0;
	if (pos >= x->tam) return 0;
	if (n > x->tam - pos) n = x->tam - pos;
	if (x->dentro) {
		unsigned int leido = 0;
		errcode_t e = ext2fs_file_llseek(x->dentro, pos, EXT2_SEEK_SET, NULL);
		if (!e) e = ext2fs_file_read(x->dentro, buf, n, &leido);
		return e ? error(e) : (int) leido;
	}
	while (hecho < n) {
		unsigned long long p = pos + hecho, hay;
		size_t m = n - hecho;
		errcode_t e = tramo(x, p / fs->blocksize);
		if (e) return hecho ? (int) hecho : error(e);
		hay = (x->l + x->n) * fs->blocksize - p;
		if (m > hay) m = hay;
		if (!x->f)
			memset(buf + hecho, 0, m);
		else if (disco_lee(buf + hecho, m, x->f * fs->blocksize + (p - x->l * fs->blocksize)) != 0)
			return hecho ? (int) hecho : -EIO;
		hecho += m;
	}
	return hecho;
}

static int f_open(const char *ruta, struct fuse_file_info *fi)
{
	struct fichero *x;
	ext2_ino_t ino;
	int r;
	if ((fi->flags & O_ACCMODE) != O_RDONLY) return -EROFS;
	if ((r = inodo(ruta, &ino)) || (r = abre(ino, &x))) return r;
	fi->fh = (uintptr_t) x;
	return 0;
}
static int f_read(const char *ruta, char *buf, size_t n, off_t off, struct fuse_file_info *fi)
{
	return lee((struct fichero *) (uintptr_t) fi->fh, buf, n, off);
}
static int f_release(const char *ruta, struct fuse_file_info *fi)
{
	cierra((struct fichero *) (uintptr_t) fi->fh);
	return 0;
}

static int f_readlink(const char *ruta, char *buf, size_t n)
{
	struct ext2_inode_large in;
	struct fichero *x;
	ext2_ino_t ino;
	int r = inodo(ruta, &ino);
	if (r || (r = lee_inodo(ino, &in))) return r;
	if (!LINUX_S_ISLNK(in.i_mode)) return -EINVAL;
	if (in.i_flags & EXT4_ENCRYPT_FL) return -EACCES;
	if (ext2fs_is_fast_symlink((struct ext2_inode *) &in)) {
		r = EXT2_I_SIZE(&in) < n - 1 ? EXT2_I_SIZE(&in) : n - 1;
		memcpy(buf, in.i_block, r);
	} else {
		if ((r = abre(ino, &x))) return r;
		r = lee(x, buf, n - 1, 0);
		cierra(x);
		if (r < 0) return r;
	}
	buf[r] = 0;
	return 0;
}

static int f_statfs(const char *ruta, struct statvfs *s)
{
	memset(s, 0, sizeof *s);
	s->f_bsize = s->f_frsize = fs->blocksize;
	s->f_blocks = ext2fs_blocks_count(fs->super);
	s->f_bfree = s->f_bavail = ext2fs_free_blocks_count(fs->super);
	s->f_files = fs->super->s_inodes_count;
	s->f_ffree = s->f_favail = fs->super->s_free_inodes_count;
	s->f_namemax = 255;
	return 0;
}

static struct fuse_operations ops = {
	.getattr = f_getattr, .readdir = f_readdir, .open = f_open, .read = f_read, .release = f_release,
	.readlink = f_readlink, .statfs = f_statfs
};

int main(int argc, char *argv[])
{
	const int modo = EXT2_FLAG_64BITS | EXT2_FLAG_SKIP_MMP;
	char fijas[256], *a[] = { "ext4-fuse", "-s", "-o", fijas, "-o", NULL, NULL, NULL };
	struct carpeta *raiz;
	errcode_t e;
	if (argc != 4 || strlen(argv[1]) > 200) {
		fprintf(stderr, "Uso: ext4-fuse dispositivo punto_de_montaje opciones\n");
		return 64;
	}
	initialize_ext2_error_table();
	if (disco_abre(argv[1]) != 0) {
		perror(argv[1]);
		return 1;
	}
	if ((e = ext2fs_open(argv[1], modo, 0, 0, disco_io_manager, &fs))) {
		fprintf(stderr, "%s: %s\n", argv[1], error_message(e));
		return e == EXT2_ET_UNSUPP_FEATURE || e == EXT2_ET_REV_TOO_HIGH ? 2 : 1;
	}
	if (ext2fs_has_feature_journal_needs_recovery(fs->super)) {
		ext2fs_free(fs);
		/* EXT2_FLAG_RW: libext2fs lo exige para repasar el diario; lo que escribe se queda en disco.c */
		if (!(e = ext2fs_open(argv[1], modo | EXT2_FLAG_RW, 0, 0, disco_io_manager, &fs))) {
			e = ext2fs_run_ext3_journal(&fs);
			if (fs && !e) e = ext2fs_flush(fs);
			if (fs) ext2fs_free(fs);
		}
		if (e) {
			disco_olvida();
			fprintf(stderr, "DIARIO: %s\n", error_message(e));
		}
		if ((e = ext2fs_open(argv[1], modo, 0, 0, disco_io_manager, &fs))) {
			fprintf(stderr, "%s: %s\n", argv[1], error_message(e));
			return 1;
		}
	}
	if (carpeta(EXT2_ROOT_INO, &raiz)) {
		fprintf(stderr, "%s: no se puede leer la carpeta principal\n", argv[1]);
		return 1;
	}
	snprintf(fijas, sizeof fijas, "ro,allow_other,default_permissions,fsname=%s", argv[1]);
	a[5] = argv[3];
	a[6] = argv[2];
	return fuse_main(7, a, &ops, NULL);
}
