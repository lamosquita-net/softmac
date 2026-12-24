/* flyio: block cache over the raw device, shared by the exFAT and NTFS engines of FlyFUSE.
   Why: on Mac OS X 10.5 the buffered node /dev/diskN moves everything in 4 KB transfers. The raw node
   /dev/rdiskN takes large ones, but only aligned to the sector; this layer does the aligning.
   - 256 KB blocks, each with a bitmap of valid and dirty 4 KB pages.
   - Reads that follow data already cached fill the rest of the block; the others, 16 KB.
   - One thread writes: full blocks at once, the others after FLUSH_SECS seconds, in disk order.
   - Another reads AHEAD blocks in advance when a file is being read in sequence.
   - After a failed write every later write and sync fails: data that did not reach the disk is never
     reported as saved.
   Licence: GPL v2 or later. */
#include "flyio.h"
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>
#ifdef __APPLE__
#include <sys/disk.h>
#endif

#define PAGE 4096
#define NPAGES 64
#define BLOCK ((off_t) PAGE * NPAGES)
#define RANDOM_PAGES 4
#define FLUSH_SECS 2
#define AHEAD 2
#define SPARES 3 /* the engine, the writer and the reader */
#define BIT(p) ((uint64_t) 1 << (p))

struct block {
	off_t no;
	uint64_t valid, dirty;
	unsigned long used;
	time_t since, writing; /* when it became dirty; the same for what is being written now */
	int busy;     /* a transfer is under way without the lock: BUSY_READ or BUSY_WRITE */
	int copied;   /* BUSY_WRITE from a copy: the block may be modified meanwhile */
	char *data;
};
enum { IDLE, BUSY_READ, BUSY_WRITE };
struct flyio {
	int fd, rw, nblocks, error, ndirty;
	off_t size, ahead;
	size_t max_io; /* never give the driver more than this at once: see limits() */
	unsigned long clock;
	struct block *blocks, *last;
	char *spare[SPARES]; /* for those copies */
	pthread_mutex_t lock;
	pthread_cond_t work, ahead_work, idle; /* for the writer; for the reader; a transfer ended */
	pthread_t writer, reader;
	pid_t thread_pid; /* the engines fork after opening: threads do not survive that */
	int stop;
	struct flyio *next;
};
static struct flyio *all; /* opening and closing are done from one thread */
void (*flyio_idle)(void);

static int full_io(struct flyio *f, int wr, char *p, size_t n, off_t off)
{
	while (n > 0) {
		size_t m = n < f->max_io ? n : f->max_io;
		ssize_t r = wr ? pwrite(f->fd, p, m, off) : pread(f->fd, p, m, off);
		if (r < 0 && errno == EINTR)
			continue;
		if (r <= 0) {
			if (r == 0)
				errno = EIO;
			return -1;
		}
		p += r; n -= r; off += r;
	}
	return 0;
}

/* Transfers pages [a, b) of a block; the last page of the device may be short. */
static int page_io(struct flyio *f, int wr, struct block *k, char *data, int a, int b)
{
	off_t from = k->no * BLOCK + (off_t) a * PAGE, to = k->no * BLOCK + (off_t) b * PAGE;
	if (to > f->size)
		to = f->size;
	return full_io(f, wr, data + (size_t) a * PAGE, to - from, from);
}

/* These two release the lock during the transfer: whatever the caller had looked up must be looked up again. */
static int write_block(struct flyio *f, struct block *k)
{
	uint64_t d = k->dirty, have = k->valid, holes = 0;
	int a = 0, b, e = 0, i, first = 0, last = NPAGES - 1, runs = 0;
	char *data = k->data, *copy = NULL;
	k->dirty = 0;
	f->ndirty--;
	k->writing = k->since;
	k->busy = BUSY_WRITE;
	/* A small write takes as long as a large one, and half a second in an old USB stick: when the changes are
	   scattered, everything from the first to the last goes in one, with what was already there in between. */
	while (!(d & BIT(first)))
		first++;
	while (!(d & BIT(last)))
		last--;
	for (b = first; b <= last; b++) {
		runs += (d & BIT(b)) && (b == first || !(d & BIT(b - 1)));
		if (!(have & BIT(b)))
			holes |= BIT(b);
	}
	/* A block that is not full is likely metadata, and will be touched again at once: write a copy of it,
	   so that nobody has to wait for the disk and no half-changed record is ever written. */
	for (i = 0; d != ~(uint64_t) 0 && !copy && i < SPARES; i++)
		if (f->spare[i]) {
			copy = f->spare[i];
			f->spare[i] = NULL;
			for (b = 0; b < NPAGES; b++)
				if ((d | (runs > 1 ? have : 0)) & BIT(b))
					memcpy(copy + (size_t) b * PAGE, k->data + (size_t) b * PAGE, PAGE);
			data = copy;
		}
	k->copied = copy != NULL;
	pthread_mutex_unlock(&f->lock);
	if (runs > 2 && holes && copy) { /* reading what is missing is quick */
		for (a = first; a <= last && holes; a = b) {
			for (b = a + 1; b <= last && !(holes & BIT(a)) == !(holes & BIT(b)); b++)
				;
			if ((holes & BIT(a)) && page_io(f, 0, k, copy, a, b) != 0)
				break;
		}
		if (a > last)
			holes = 0;
		a = 0;
	}
	if (runs > 1 && !holes) {
		if (page_io(f, 1, k, data, first, last + 1) != 0)
			e = errno ? errno : EIO;
		a = NPAGES;
	}
	while (a < NPAGES && !e) {
		if (!(d & BIT(a))) { a++; continue; }
		for (b = a; b < NPAGES && (d & BIT(b)); b++)
			;
		if (page_io(f, 1, k, data, a, b) != 0)
			e = errno ? errno : EIO;
		a = b;
	}
	pthread_mutex_lock(&f->lock);
	k->busy = IDLE;
	for (i = 0; copy; i++)
		if (!f->spare[i]) {
			f->spare[i] = copy;
			copy = NULL;
		}
	if (e) {
		f->error = e;
		k->valid = (k->valid & ~d) | k->dirty; /* not on disk: never serve it as if it were */
	}
	pthread_cond_broadcast(&f->idle);
	return e ? -1 : 0;
}

static int read_pages(struct flyio *f, struct block *k, int p, int e)
{
	int rc, err;
	k->busy = BUSY_READ;
	pthread_mutex_unlock(&f->lock);
	rc = page_io(f, 0, k, k->data, p, e);
	if (rc != 0 && e > p + 1) { /* a bad sector further on must not spoil a page that can be read */
		e = p + 1;
		rc = page_io(f, 0, k, k->data, p, e);
	}
	err = errno;
	pthread_mutex_lock(&f->lock);
	k->busy = IDLE;
	for (; rc == 0 && p < e; p++)
		k->valid |= BIT(p);
	pthread_cond_broadcast(&f->idle);
	errno = err;
	return rc;
}

/* Lowest dirty block from `from` on, going round. */
enum { ANY, FULL, PARTIAL };
static struct block *next_dirty(struct flyio *f, off_t from, int which)
{
	struct block *hi = NULL, *lo = NULL;
	int i;
	for (i = 0; i < f->nblocks; i++) {
		struct block *k = &f->blocks[i];
		if (!k->dirty || k->busy || (which != ANY && (k->dirty == ~(uint64_t) 0) != (which == FULL)))
			continue;
		if (k->no >= from) {
			if (!hi || k->no < hi->no) hi = k;
		} else if (!lo || k->no < lo->no)
			lo = k;
	}
	return hi ? hi : lo;
}

/* Has any block that is not full waited long enough, or is the cache filling up? */
static int overdue(struct flyio *f)
{
	time_t now = time(NULL);
	int i, partial = 0;
	for (i = 0; i < f->nblocks; i++) /* only these: a big copy fills the cache with full ones, and that is fine */
		partial += f->blocks[i].dirty && f->blocks[i].dirty != ~(uint64_t) 0;
	if (partial * 2 > f->nblocks)
		return 1;
	for (i = 0; i < f->nblocks; i++) {
		struct block *k = &f->blocks[i];
		if (k->dirty && k->dirty != ~(uint64_t) 0 && !k->busy && (now < k->since || now - k->since >= FLUSH_SECS))
			return 1;
	}
	return 0;
}

static int flush_all(struct flyio *f)
{
	off_t from = 0;
	for (;;) {
		struct block *k = next_dirty(f, from, ANY);
		int i, writing = 0;
		if (k) {
			from = k->no;
			write_block(f, k);
			continue;
		}
		for (i = 0; i < f->nblocks; i++)
			writing |= f->blocks[i].busy == BUSY_WRITE;
		if (!writing && !f->ndirty)
			break;
		pthread_cond_wait(&f->idle, &f->lock);
	}
	if (f->error) {
		errno = f->error;
		return -1;
	}
	return 0;
}

static void *writer(void *arg)
{
	struct flyio *f = arg;
	off_t from = 0;
	int told = 1;
	pthread_mutex_lock(&f->lock);
	while (!f->stop) {
		struct block *k;
		/* Metadata goes before data, and all of it together: a long copy must not hold it back, and if the
		   disk is pulled out, records that belong together must have reached it together. */
		if (overdue(f)) {
			int left = f->nblocks;
			off_t at = 0;
			while (left-- > 0 && (k = next_dirty(f, at, PARTIAL)) && k->no >= at) {
				at = k->no + 1;
				write_block(f, k);
			}
			continue;
		}
		if ((k = next_dirty(f, from, FULL))) {
			from = k->no;
			write_block(f, k);
		} else if (f->ndirty) {
			struct timespec t = { time(NULL) + 1, 0 };
			pthread_cond_timedwait(&f->work, &f->lock, &t);
		} else if (!told && flyio_idle) {
			told = 1;
			pthread_mutex_unlock(&f->lock);
			flyio_idle();
			pthread_mutex_lock(&f->lock);
		} else {
			pthread_cond_wait(&f->work, &f->lock);
			told = 0;
		}
	}
	pthread_mutex_unlock(&f->lock);
	return NULL;
}

time_t flyio_saved_until(void)
{
	time_t t = time(NULL) + 1;
	struct flyio *f;
	int i;
	if (!all)
		return t - 36; /* the buffered device: the system writes everything within 30 seconds */
	for (f = all; f; f = f->next) {
		pthread_mutex_lock(&f->lock);
		for (i = 0; i < f->nblocks; i++) {
			struct block *k = &f->blocks[i];
			if (k->dirty && k->since < t)
				t = k->since;
			if (k->busy == BUSY_WRITE && k->writing < t)
				t = k->writing;
		}
		if (f->error)
			t = 0;
		pthread_mutex_unlock(&f->lock);
	}
	return t;
}

static struct block *find(struct flyio *f, off_t no)
{
	int i;
	if (f->last && f->last->no == no)
		return f->last;
	for (i = 0; i < f->nblocks; i++)
		if (f->blocks[i].no == no)
			return f->last = &f->blocks[i];
	return NULL;
}

/* The block, or NULL when the lock was released to make room: ask again. */
static struct block *get(struct flyio *f, off_t no)
{
	struct block *k = find(f, no);
	int i;
	if (!k) {
		for (i = 0; i < f->nblocks; i++)
			if (!f->blocks[i].busy && (!k || (!f->blocks[i].dirty && k->dirty) ||
					(!f->blocks[i].dirty == !k->dirty && f->blocks[i].used < k->used)))
				k = &f->blocks[i]; /* the oldest, but a clean one if there is any */
		if (!k) {
			pthread_cond_wait(&f->idle, &f->lock);
			return NULL;
		}
		if (k->dirty) {
			write_block(f, k);
			return NULL;
		}
		k->no = no;
		k->valid = 0;
		f->last = k;
	}
	k->used = ++f->clock;
	return k;
}

static int run_end(struct flyio *f, struct block *k, int p, int max)
{
	int e = p;
	while (e < NPAGES && e < max && !(k->valid & BIT(e)) && k->no * BLOCK + (off_t) e * PAGE < f->size)
		e++;
	return e;
}

/* Reads the AHEAD blocks that follow the one being read in sequence. */
static void *reader(void *arg)
{
	struct flyio *f = arg;
	pthread_mutex_lock(&f->lock);
	while (!f->stop) {
		off_t no = f->ahead;
		int i;
		if (no < 0) {
			pthread_cond_wait(&f->ahead_work, &f->lock);
			continue;
		}
		f->ahead = -1;
		for (i = 0; i < AHEAD && !f->stop && f->ahead < 0 && (no + i) * BLOCK < f->size; i++) {
			struct block *k = find(f, no + i);
			if (k && (k->busy || k->valid))
				continue;
			while (!(k = get(f, no + i)))
				;
			if (!k->busy && !k->valid && read_pages(f, k, 0, run_end(f, k, 0, NPAGES)) != 0)
				break;
		}
	}
	pthread_mutex_unlock(&f->lock);
	return NULL;
}

/* Is what comes just before page p already here? Then this is a sequential read. */
static int sequential(struct flyio *f, struct block *k, int p)
{
	struct block *prev;
	if (p > 0)
		return (k->valid & BIT(p - 1)) != 0;
	prev = k->no > 0 ? find(f, k->no - 1) : NULL;
	return prev && (prev->valid & BIT(NPAGES - 1));
}

static void start_threads(struct flyio *f)
{
	if (f->thread_pid == getpid() || f->nblocks < 8)
		return;
	f->stop = 0;
	if (pthread_create(&f->writer, NULL, writer, f) != 0)
		return;
	if (pthread_create(&f->reader, NULL, reader, f) != 0) {
		f->stop = 1;
		pthread_cond_signal(&f->work);
		pthread_mutex_unlock(&f->lock);
		pthread_join(f->writer, NULL);
		pthread_mutex_lock(&f->lock);
		return;
	}
	f->thread_pid = getpid();
}

static ssize_t transfer(struct flyio *f, int wr, char *buf, size_t n, off_t off)
{
	size_t done = 0;
	int rc = 0;
	if (off < 0) { errno = EINVAL; return -1; }
	if (wr && !f->rw) { errno = EROFS; return -1; }
	if (off >= f->size) {
		if (wr && n) { errno = ENOSPC; return -1; }
		return 0;
	}
	if ((off_t) n > f->size - off)
		n = f->size - off;
	pthread_mutex_lock(&f->lock);
	start_threads(f);
	while (done < n && !(wr && f->error)) {
		struct block *k = get(f, (off + done) / BLOCK);
		size_t in = (off + done) % BLOCK, len = n - done, pin = in % PAGE, plen = PAGE;
		int p = in / PAGE, valid;
		off_t pend;
		if (!k)
			continue;
		pend = k->no * BLOCK + (off_t) (p + 1) * PAGE;
		if (pend > f->size)
			plen = PAGE - (pend - f->size);
		if (len > plen - pin)
			len = plen - pin;
		valid = (k->valid & BIT(p)) != 0;
		if (k->busy && (!valid || (wr && !(k->busy == BUSY_WRITE && k->copied)))) {
			pthread_cond_wait(&f->idle, &f->lock);
			continue;
		}
		if (!valid && !(wr && len == plen)) {
			int max = p + 1;
			if (!wr)
				max = sequential(f, k, p) ? NPAGES : p + RANDOM_PAGES;
			if ((rc = read_pages(f, k, p, run_end(f, k, p, max))) != 0)
				break;
			continue;
		}
		if (wr) {
			memcpy(k->data + in, buf + done, len);
			if (!k->dirty) {
				f->ndirty++;
				k->since = time(NULL);
				pthread_cond_signal(&f->work);
			}
			k->dirty |= BIT(p);
			k->valid |= BIT(p);
			if (k->dirty == ~(uint64_t) 0 || f->ndirty * 2 > f->nblocks)
				pthread_cond_signal(&f->work);
		} else {
			memcpy(buf + done, k->data + in, len);
			if (p == NPAGES / 4 && pin == 0 && k->valid == ~(uint64_t) 0) {
				f->ahead = k->no + 1;
				pthread_cond_signal(&f->ahead_work);
			}
		}
		done += len;
	}
	if (wr && f->error) { /* possibly from a delayed write */
		errno = f->error;
		rc = -1;
	}
	if (f->ndirty && f->thread_pid != getpid() && flush_all(f) != 0) /* no threads: do not delay anything */
		rc = -1;
	pthread_mutex_unlock(&f->lock);
	return rc ? -1 : (ssize_t) done;
}

/* Nothing may be pending or under way when the process forks. */
static void before_fork(void)
{
	struct flyio *f;
	int i;
	for (f = all; f; f = f->next) {
		pthread_mutex_lock(&f->lock);
		flush_all(f);
		f->ahead = -1;
		for (i = 0; i < f->nblocks; i++)
			if (f->blocks[i].busy) {
				pthread_cond_wait(&f->idle, &f->lock);
				i = -1;
			}
	}
}
static void after_fork_parent(void)
{
	struct flyio *f;
	for (f = all; f; f = f->next)
		pthread_mutex_unlock(&f->lock);
}
static void after_fork_child(void)
{
	struct flyio *f;
	for (f = all; f; f = f->next) {
		pthread_mutex_init(&f->lock, NULL);
		pthread_cond_init(&f->work, NULL);
		pthread_cond_init(&f->ahead_work, NULL);
		pthread_cond_init(&f->idle, NULL);
	}
}

ssize_t flyio_pread(struct flyio *f, void *buf, size_t n, off_t off) { return transfer(f, 0, buf, n, off); }
ssize_t flyio_pwrite(struct flyio *f, const void *buf, size_t n, off_t off) { return transfer(f, 1, (char *) buf, n, off); }

int flyio_sync(struct flyio *f)
{
	int rc, e;
	pthread_mutex_lock(&f->lock);
	rc = flush_all(f);
	e = errno;
#ifdef DKIOCSYNCHRONIZECACHE
	if (f->rw)
		ioctl(f->fd, DKIOCSYNCHRONIZECACHE, NULL); /* many USB sticks do not support it */
#endif
	pthread_mutex_unlock(&f->lock);
	errno = e;
	return rc;
}

int flyio_close(struct flyio *f)
{
	int rc = flyio_sync(f), e = errno, i;
	struct flyio **q;
	if (f->thread_pid == getpid()) {
		pthread_mutex_lock(&f->lock);
		f->stop = 1;
		pthread_cond_signal(&f->work);
		pthread_cond_signal(&f->ahead_work);
		pthread_mutex_unlock(&f->lock);
		pthread_join(f->writer, NULL);
		pthread_join(f->reader, NULL);
	}
	for (q = &all; *q; q = &(*q)->next)
		if (*q == f) {
			*q = f->next;
			break;
		}
	close(f->fd);
	for (i = 0; i < f->nblocks; i++)
		free(f->blocks[i].data);
	for (i = 0; i < SPARES; i++)
		free(f->spare[i]);
	free(f->blocks);
	free(f);
	errno = e;
	return rc;
}

/* A transfer with more memory segments than the driver takes is split by Mac OS X 10.5, and with USB disks
   (32 segments, so 128 KB) that writes the second half over the first: silent corruption, seen on a
   Power Mac G5. So: one page per segment, and no more pages than segments. */
static void limits(struct flyio *f)
{
	f->max_io = BLOCK;
#ifdef DKIOCGETMAXSEGMENTCOUNTWRITE
	{
		struct stat st;
		uint64_t segs = 0, bytes = 0;
		if (fstat(f->fd, &st) != 0 || S_ISREG(st.st_mode))
			return;
		if (ioctl(f->fd, DKIOCGETMAXSEGMENTCOUNTWRITE, &segs) != 0 || segs == 0)
			segs = 16; /* unknown: 64 KB */
		if (segs * PAGE < f->max_io)
			f->max_io = segs * PAGE;
		if (ioctl(f->fd, DKIOCGETMAXBYTECOUNTWRITE, &bytes) == 0 && bytes >= PAGE && bytes < f->max_io)
			f->max_io = bytes / PAGE * PAGE;
	}
#endif
}

struct flyio *flyio_open(const char *path, int rw, off_t size, int nblocks)
{
	static int handlers;
	struct flyio *f = calloc(1, sizeof *f);
	int i;
	if (!f)
		return NULL;
	f->rw = rw; f->size = size; f->nblocks = nblocks;
	f->blocks = calloc(nblocks, sizeof *f->blocks);
	f->fd = f->blocks ? open(path, rw ? O_RDWR : O_RDONLY) : -1;
	for (i = 0; f->fd != -1 && i < nblocks; i++) {
		f->blocks[i].no = -1;
		if (!(f->blocks[i].data = valloc(BLOCK)))
			break;
	}
	if (f->fd == -1 || i < nblocks) {
		int e = errno;
		if (f->fd != -1)
			close(f->fd);
		while (i-- > 0)
			free(f->blocks[i].data);
		free(f->blocks);
		free(f);
		errno = e;
		return NULL;
	}
	for (i = 0; i < SPARES; i++)
		f->spare[i] = valloc(BLOCK); /* without them it only waits more */
	limits(f);
	pthread_mutex_init(&f->lock, NULL);
	pthread_cond_init(&f->work, NULL);
	pthread_cond_init(&f->ahead_work, NULL);
	pthread_cond_init(&f->idle, NULL);
	f->ahead = -1;
	if (!handlers) {
		handlers = 1;
		pthread_atfork(before_fork, after_fork_parent, after_fork_child);
	}
	f->next = all;
	all = f;
	return f;
}

struct flyio *flyio_open_disk(const char *disk, int rw, off_t size)
{
	char raw[64];
	if (strncmp(disk, "/dev/disk", 9) != 0 || strlen(disk) > 40) {
		errno = EINVAL;
		return NULL;
	}
	strcpy(raw, "/dev/r");
	strcat(raw, disk + 5);
	return flyio_open(raw, rw, size, 64); /* 16 MB */
}
