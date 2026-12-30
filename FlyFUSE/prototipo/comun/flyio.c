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
#include <sys/time.h>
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
#ifndef AHEAD
#define AHEAD 2
#endif
#ifndef GROUP
#define GROUP 1 /* consecutive whole blocks moved in one transfer: the disk gives more with 1 MB than with 256 KB */
#endif
#define READS 5 /* groups read at the same time: the reader and four of the engine */
#define COPY_PAGES 32 /* a request this large is part of a long read */
#define SPARES 3 /* the engine, the writer and the reader */
#define BIT(p) ((uint64_t) 1 << (p))

struct block {
	off_t no;
	uint64_t valid, dirty;
	unsigned long used;
	unsigned long seq, wseq; /* order in which it became dirty; the same for what is being written now */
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
	unsigned long clock, seq;
	struct block *blocks, *last;
	char *spare[SPARES]; /* for those copies */
	char *group_in[READS], *group_out; /* of whoever reads and of the writer; NULL: taken, one block at a time */
	pthread_mutex_t lock;
	pthread_cond_t work, ahead_work, idle; /* for the writer; for the reader; a transfer ended */
	pthread_t writer, reader;
	pid_t thread_pid; /* the engines fork after opening: threads do not survive that */
	int stop;
	struct flyio *next;
};
static struct flyio *all; /* opening and closing are done from one thread */
void (*flyio_idle)(void);

/* Tells about the transfers that take seconds, with the one before: some USB sticks stop for 30 s after certain ones */
void (*flyio_slow)(int wr, off_t off, size_t n, double secs, int pwr, off_t poff, size_t pn);
struct flyio_stats flyio_stats;
static pthread_mutex_t stats_lock = PTHREAD_MUTEX_INITIALIZER;
static double now_secs(void)
{
	struct timeval t;
	gettimeofday(&t, NULL);
	return t.tv_sec + t.tv_usec / 1e6;
}
static void account(int wr, off_t off, size_t n, double from)
{
	static struct { int wr; off_t off; size_t n; } prev;
	double d = now_secs() - from;
	int pwr;
	off_t poff;
	size_t pn;
	pthread_mutex_lock(&stats_lock);
	pwr = prev.wr; poff = prev.off; pn = prev.n;
	prev.wr = wr; prev.off = off; prev.n = n;
	flyio_stats.count[wr]++;
	flyio_stats.bytes[wr] += n;
	flyio_stats.secs[wr] += d;
	if (wr && !(pwr && poff + (off_t) pn == off))
		flyio_stats.jumps++;
	if (d > flyio_stats.worst)
		flyio_stats.worst = d;
	pthread_mutex_unlock(&stats_lock);
	if (d >= 2 && flyio_slow)
		flyio_slow(wr, off, n, d, pwr, poff, pn);
}
static int full_io(struct flyio *f, int wr, char *p, size_t n, off_t off)
{
	while (n > 0) {
		size_t m = n < f->max_io ? n : f->max_io;
		double t = now_secs();
		ssize_t r = wr ? pwrite(f->fd, p, m, off) : pread(f->fd, p, m, off);
		account(wr, off, m, t);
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
	k->wseq = k->seq;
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

#if GROUP > 1
static struct block *find(struct flyio *f, off_t no);
/* Writes a run of consecutive full blocks, starting at k. Returns the last one written. */
static off_t write_group(struct flyio *f, struct block *k)
{
	struct block *g[GROUP];
	off_t from = k->no;
	char *out = f->group_out;
	int n = 1, i, e = 0;
	g[0] = k;
	while (out && n < GROUP && (from + n + 1) * BLOCK <= f->size && (k = find(f, from + n)) &&
			!k->busy && k->dirty == ~(uint64_t) 0)
		g[n++] = k;
	if (n == 1) {
		write_block(f, g[0]);
		return from;
	}
	for (i = 0; i < n; i++) {
		g[i]->dirty = 0;
		g[i]->writing = g[i]->since;
		g[i]->wseq = g[i]->seq;
		g[i]->busy = BUSY_WRITE;
		g[i]->copied = 0; /* nobody modifies them until it ends */
	}
	f->ndirty -= n;
	f->group_out = NULL; /* taken: a sync may be writing at the same time as the writer */
	pthread_mutex_unlock(&f->lock);
	for (i = 0; i < n; i++)
		memcpy(out + i * BLOCK, g[i]->data, BLOCK);
	if (full_io(f, 1, out, n * BLOCK, from * BLOCK) != 0)
		e = errno ? errno : EIO;
	pthread_mutex_lock(&f->lock);
	f->group_out = out;
	for (i = 0; i < n; i++) {
		g[i]->busy = IDLE;
		if (e)
			g[i]->valid = 0; /* not on disk: never serve it as if it were */
	}
	if (e)
		f->error = e;
	pthread_cond_broadcast(&f->idle);
	return from + n - 1;
}
#endif

/* Lowest dirty block from `from` on, going round. */
enum { FULL, PARTIAL };
static struct block *next_dirty(struct flyio *f, off_t from, int which)
{
	struct block *hi = NULL, *lo = NULL;
	int i;
	for (i = 0; i < f->nblocks; i++) {
		struct block *k = &f->blocks[i];
		if (!k->dirty || k->busy || (k->dirty == ~(uint64_t) 0) != (which == FULL))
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

/* Writes what is dirty now, in disk order, and waits for it. What others write meanwhile is not its business:
   chasing it, during a long copy this would never end and would write every block half full. */
static int flush_all(struct flyio *f)
{
	unsigned long upto = f->seq;
	off_t from = 0;
	for (;;) {
		struct block *k, *hi = NULL, *lo = NULL;
		int i, pending = 0;
		for (i = 0; i < f->nblocks; i++) {
			k = &f->blocks[i];
			pending |= (k->dirty && k->seq <= upto) || (k->busy == BUSY_WRITE && k->wseq <= upto);
			if (!k->dirty || k->seq > upto || k->busy)
				continue;
			if (k->no >= from) {
				if (!hi || k->no < hi->no) hi = k;
			} else if (!lo || k->no < lo->no)
				lo = k;
		}
		k = hi ? hi : lo;
		if (k) {
#if GROUP > 1
			if (k->dirty == ~(uint64_t) 0) {
				from = write_group(f, k);
				continue;
			}
#endif
			from = k->no;
			write_block(f, k);
			continue;
		}
		if (!pending)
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
#if GROUP > 1
			from = write_group(f, k);
#else
			from = k->no;
			write_block(f, k);
#endif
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

#if GROUP > 1
/* Reads `count` blocks from `no` on in one transfer, even what is already here, and fills in only what is missing.
   Always whole and aligned: a USB stick stopped answering for 30 s after a 128 KB read followed, a little further on, by
   one of 256 or 512 KB (Dec 2026, also without FlyFUSE); with whole 256 KB or 1 MB pieces, never.
   Returns 1 if something was read, 0 if there was nothing to do, -1 on error. It releases the lock. */
static int read_whole(struct flyio *f, off_t no, int count)
{
	struct block *g[GROUP], *k;
	char *in;
	off_t from = no * BLOCK, to = (no + count) * BLOCK;
	int n = 0, i, p, b, rc, err;
	if (to > f->size)
		to = f->size;
	for (;;) {
		for (b = 0; b < READS && !f->group_in[b]; b++)
			;
		if (b < READS)
			break;
		pthread_cond_wait(&f->idle, &f->lock);
	}
	in = f->group_in[b];
	f->group_in[b] = NULL;
	for (i = 0; i < count && (no + i) * BLOCK < to; i++) {
		if ((k = find(f, no + i)) && (k->busy || k->valid == ~(uint64_t) 0))
			continue;
		while (!(k = get(f, no + i)))
			;
		if (k->busy || k->valid == ~(uint64_t) 0)
			continue;
		k->busy = BUSY_READ; /* reserved from now on */
		g[n++] = k;
	}
	if (n == 0) {
		f->group_in[b] = in;
		pthread_cond_broadcast(&f->idle);
		return 0;
	}
	pthread_mutex_unlock(&f->lock);
	rc = full_io(f, 0, in, to - from, from);
	err = errno;
	pthread_mutex_lock(&f->lock);
	for (i = 0; i < n; i++) {
		off_t at = g[i]->no * BLOCK;
		for (p = 0; rc == 0 && p < NPAGES && at + (off_t) p * PAGE < to; p++)
			if (!(g[i]->valid & BIT(p))) {
				off_t m = to - at - (off_t) p * PAGE;
				memcpy(g[i]->data + (size_t) p * PAGE, in + (at - from) + (size_t) p * PAGE, m < PAGE ? m : PAGE);
				g[i]->valid |= BIT(p);
			}
		g[i]->busy = IDLE;
	}
	f->group_in[b] = in;
	pthread_cond_broadcast(&f->idle);
	errno = err;
	return rc == 0 ? 1 : -1;
}
#endif

/* Reads the AHEAD blocks that follow the one being read in sequence. */
static void *reader(void *arg)
{
	struct flyio *f = arg;
	pthread_mutex_lock(&f->lock);
	while (!f->stop) {
		off_t no = f->ahead;
		int i, end = AHEAD;
		if (no < 0) {
			pthread_cond_wait(&f->ahead_work, &f->lock);
			continue;
		}
		f->ahead = -1;
#if GROUP > 1
		end += (GROUP - (no + end) % GROUP) % GROUP; /* so that what is missing comes in whole groups */
#endif
		for (i = 0; i < end && !f->stop && f->ahead < 0 && (no + i) * BLOCK < f->size; i++) {
			struct block *k = find(f, no + i);
			if (k && (k->busy || k->valid))
				continue;
#if GROUP > 1
			{
				off_t base = no + i - (no + i) % GROUP;
				if (read_whole(f, base, GROUP) < 0)
					break;
				i = base + GROUP - 1 - no;
				continue;
			}
#endif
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
				/* a large request is a copy, even if it arrives out of order (NFS) */
				max = n >= 8 * PAGE || sequential(f, k, p) ? NPAGES : p + RANDOM_PAGES;
#if GROUP > 1
			/* NFS asks for the pieces of a long read in any order. On error, page by page: below */
			if (max == NPAGES) {
				int g = n >= COPY_PAGES * PAGE ? GROUP : 1;
				if (read_whole(f, k->no - k->no % g, g) >= 0)
					continue;
				if (!(k = find(f, (off + done) / BLOCK)) || k->busy || (k->valid & BIT(p)))
					continue;
			}
#endif
			if ((rc = read_pages(f, k, p, run_end(f, k, p, max))) != 0)
				break;
			continue;
		}
		if (wr) {
			memcpy(k->data + in, buf + done, len);
			if (!k->dirty) {
				f->ndirty++;
				k->since = time(NULL);
				k->seq = ++f->seq;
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
	pthread_mutex_unlock(&f->lock); /* it can take seconds: the others go on meanwhile */
	if (f->rw)
		ioctl(f->fd, DKIOCSYNCHRONIZECACHE, NULL); /* many USB sticks do not support it */
#else
	pthread_mutex_unlock(&f->lock);
#endif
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
	for (i = 0; i < READS; i++)
		free(f->group_in[i]);
	free(f->group_out);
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
	f->max_io = GROUP * BLOCK;
#if defined(DKIOCGETMAXSEGMENTCOUNTWRITE) && defined(__ppc__) /* Intel and Apple silicon: not that system; the driver splits */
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
#if GROUP > 1
	for (i = 0; i < READS; i++)
		f->group_in[i] = valloc(GROUP * BLOCK);
	if (!f->group_in[0]) { /* one is enough, but without any nobody could read */
		for (i = 0; i < nblocks; i++)
			free(f->blocks[i].data);
		for (i = 1; i < READS; i++)
			free(f->group_in[i]);
		for (i = 0; i < SPARES; i++)
			free(f->spare[i]);
		close(f->fd);
		free(f->blocks);
		free(f);
		errno = ENOMEM;
		return NULL;
	}
	f->group_out = rw ? valloc(GROUP * BLOCK) : NULL;
#endif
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
