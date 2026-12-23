/*
 * flyshare-montar: monta una carpeta compartida SMB 2/3 como disco del Finder, con MacFUSE 2.0.3 y libsmb2.
 * Lo lanza FlyShare PPC; la contraseña llega por la entrada estándar (nunca en la línea de órdenes, que se ve con ps).
 *
 *   flyshare-montar <ip> <compartida> <usuario> <servidor> [icono.icns]   (contraseña por stdin)
 *
 * Escribe en la salida estándar el punto de montaje (/Volumes/<compartida>) y sale con 0 cuando el disco ya está
 * montado; el proceso que sirve el disco sigue en segundo plano hasta que se expulsa.
 *
 * Nada se borra en el servidor: «eliminar» (también vaciar la papelera del Finder) mueve a la carpeta
 * «Papelera de FlyShare» de la raíz de la compartida, como en la app. Sustituir un fichero al guardar mueve
 * también el antiguo allí.
 */
#define FUSE_USE_VERSION 26
#include <stdint.h>
#include <fuse.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <time.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include "smb2.h"
#include "libsmb2.h"

#define PAPELERA "Papelera de FlyShare"

static struct smb2_context *smb2;
static char *g_ip, *g_compartida, *g_usuario, g_clave[256];
static uint32_t g_trozo_l, g_trozo_e;
static int g_sin_espacio;   /* el servidor no da el espacio libre */

static int conectar(void)
{
    if (smb2) smb2_destroy_context(smb2);
    if ((smb2 = smb2_init_context()) == NULL) return -ENOMEM;
    smb2_set_security_mode(smb2, SMB2_NEGOTIATE_SIGNING_ENABLED);
    smb2_set_timeout(smb2, 30);
    smb2_set_user(smb2, g_usuario);
    smb2_set_password(smb2, g_clave);
    if (smb2_connect_share(smb2, g_ip, g_compartida, g_usuario) < 0) return -EIO;
    g_trozo_l = smb2_get_max_read_size(smb2);
    g_trozo_e = smb2_get_max_write_size(smb2);
    if (g_trozo_l == 0 || g_trozo_l > 1048576) g_trozo_l = 1048576;
    if (g_trozo_e == 0 || g_trozo_e > 1048576) g_trozo_e = 1048576;
    return 0;
}

/* Si el servidor cortó (reinicio, red), se vuelve a conectar antes de la operación */
static int listo(void)
{
    if (smb2 && smb2_get_fd(smb2) >= 0) return 0;
    return conectar();
}

/* FUSE da «/a/b»; libsmb2 quiere «a/b» */
static const char *r(const char *p) { while (*p == '/') p++; return p; }

static const char *base(const char *p) { const char *b = strrchr(p, '/'); return b ? b + 1 : p; }

static int en_papelera(const char *p)
{
    p = r(p);
    return !strncmp(p, PAPELERA, strlen(PAPELERA)) && (p[strlen(PAPELERA)] == '/' || !p[strlen(PAPELERA)]);
}

/* Mueve p a la Papelera de FlyShare con un nombre libre. No borra nada. */
static int a_papelera(const char *p)
{
    struct smb2_stat_64 st;
    char destino[1024], sello[32];
    time_t t = time(NULL);
    int i, rc;
    if (smb2_stat(smb2, PAPELERA, &st) < 0 && (rc = smb2_mkdir(smb2, PAPELERA)) < 0) return rc;
    strftime(sello, sizeof sello, "%Y-%m-%d %H%M%S", localtime(&t));
    snprintf(destino, sizeof destino, "%s/%s", PAPELERA, base(r(p)));
    for (i = 2; smb2_stat(smb2, destino, &st) == 0 && i < 100; i++)
        snprintf(destino, sizeof destino, "%s/%s (%s %d)", PAPELERA, base(r(p)), sello, i);
    return smb2_rename(smb2, r(p), destino);
}

static void a_stat(const struct smb2_stat_64 *s, struct stat *st)
{
    memset(st, 0, sizeof *st);
    if (s->smb2_type == SMB2_TYPE_DIRECTORY) { st->st_mode = S_IFDIR | 0755; st->st_nlink = 2; }
    else { st->st_mode = S_IFREG | 0644; st->st_nlink = 1; }
    st->st_size = s->smb2_size;
    st->st_blocks = (s->smb2_size + 511) / 512;
    st->st_blksize = 65536;
    st->st_mtimespec.tv_sec = s->smb2_mtime; st->st_mtimespec.tv_nsec = s->smb2_mtime_nsec;
    st->st_atimespec.tv_sec = s->smb2_atime; st->st_atimespec.tv_nsec = s->smb2_atime_nsec;
    st->st_ctimespec.tv_sec = s->smb2_ctime; st->st_ctimespec.tv_nsec = s->smb2_ctime_nsec;
    st->st_uid = getuid(); st->st_gid = getgid();
}

static int fs_getattr(const char *p, struct stat *st)
{
    struct smb2_stat_64 s;
    int rc;
    if ((rc = listo()) < 0) return rc;
    rc = smb2_stat(smb2, r(p), &s);
    if (getenv("FLYSHARE_DEPURAR")) fprintf(stderr, "getattr «%s»: %d %s\n", p, rc, rc < 0 ? smb2_get_error(smb2) : "");
    if (rc < 0) return rc;
    a_stat(&s, st);
    return 0;
}

static int fs_fgetattr(const char *p, struct stat *st, struct fuse_file_info *fi)
{
    struct smb2_stat_64 s;
    int rc;
    if ((rc = listo()) < 0) return rc;
    if ((rc = smb2_fstat(smb2, (struct smb2fh *)(uintptr_t)fi->fh, &s)) < 0) return rc;
    a_stat(&s, st);
    return 0;
}

static int fs_readdir(const char *p, void *buf, fuse_fill_dir_t filler, off_t off, struct fuse_file_info *fi)
{
    struct smb2dir *d;
    struct smb2dirent *e;
    struct stat st;
    int rc;
    if ((rc = listo()) < 0) return rc;
    if ((d = smb2_opendir(smb2, r(p))) == NULL) return -ENOENT;
    while ((e = smb2_readdir(smb2, d)) != NULL) {
        a_stat(&e->st, &st);
        if (filler(buf, e->name, &st, 0)) break;
    }
    smb2_closedir(smb2, d);
    return 0;
}

static int abrir(const char *p, int flags, struct fuse_file_info *fi)
{
    struct smb2fh *fh;
    int rc;
    if ((rc = listo()) < 0) return rc;
    if ((fh = smb2_open(smb2, r(p), flags)) == NULL) return -EACCES;
    fi->fh = (uint64_t)(uintptr_t)fh;
    return 0;
}

static int fs_open(const char *p, struct fuse_file_info *fi)
{
    return abrir(p, fi->flags & (O_ACCMODE | O_TRUNC), fi);
}

static int fs_create(const char *p, mode_t m, struct fuse_file_info *fi)
{
    const char *b = base(p);
    if (!strncmp(b, "._", 2)) return -EACCES;      /* sin ficheros AppleDouble en el servidor */
    return abrir(p, (fi->flags & (O_ACCMODE | O_TRUNC | O_EXCL)) | O_CREAT, fi);
}

static int fs_release(const char *p, struct fuse_file_info *fi)
{
    if (smb2 && fi->fh) smb2_close(smb2, (struct smb2fh *)(uintptr_t)fi->fh);
    return 0;
}

static int fs_read(const char *p, char *buf, size_t n, off_t off, struct fuse_file_info *fi)
{
    size_t hecho = 0;
    while (hecho < n) {
        uint32_t pide = n - hecho > g_trozo_l ? g_trozo_l : (uint32_t)(n - hecho);
        int rc = smb2_pread(smb2, (struct smb2fh *)(uintptr_t)fi->fh, (uint8_t *)buf + hecho, pide, off + hecho);
        if (rc < 0) return hecho ? (int)hecho : rc;
        if (rc == 0) break;
        hecho += rc;
    }
    return (int)hecho;
}

static int fs_write(const char *p, const char *buf, size_t n, off_t off, struct fuse_file_info *fi)
{
    size_t hecho = 0;
    while (hecho < n) {
        uint32_t pide = n - hecho > g_trozo_e ? g_trozo_e : (uint32_t)(n - hecho);
        int rc = smb2_pwrite(smb2, (struct smb2fh *)(uintptr_t)fi->fh, (const uint8_t *)buf + hecho, pide, off + hecho);
        if (rc < 0) return hecho ? (int)hecho : rc;
        if (rc == 0) break;
        hecho += rc;
    }
    return (int)hecho;
}

static int fs_truncate(const char *p, off_t len)
{
    int rc;
    if ((rc = listo()) < 0) return rc;
    return smb2_truncate(smb2, r(p), len);
}

static int fs_ftruncate(const char *p, off_t len, struct fuse_file_info *fi)
{
    return smb2_ftruncate(smb2, (struct smb2fh *)(uintptr_t)fi->fh, len);
}

static int fs_mkdir(const char *p, mode_t m)
{
    int rc;
    if ((rc = listo()) < 0) return rc;
    return smb2_mkdir(smb2, r(p));
}

/* Eliminar = mover a la Papelera de FlyShare. Dentro de ella no se hace nada: se vacía desde el servidor. */
static int fs_unlink(const char *p)
{
    int rc;
    if ((rc = listo()) < 0) return rc;
    if (en_papelera(p)) return -EPERM;
    return a_papelera(p);
}

static int fs_rmdir(const char *p)
{
    struct smb2dir *d;
    struct smb2dirent *e;
    int rc, lleno = 0;
    if ((rc = listo()) < 0) return rc;
    if (en_papelera(p)) return -EPERM;
    if ((d = smb2_opendir(smb2, r(p))) == NULL) return -ENOENT;
    while ((e = smb2_readdir(smb2, d)) != NULL)
        if (strcmp(e->name, ".") && strcmp(e->name, "..")) { lleno = 1; break; }
    smb2_closedir(smb2, d);
    if (lleno) return -ENOTEMPTY;
    return a_papelera(p);
}

/* Renombrar encima de algo que ya existe (lo hacen los programas al guardar): lo antiguo va a la papelera */
static int fs_rename(const char *de, const char *a)
{
    struct smb2_stat_64 st;
    int rc;
    if ((rc = listo()) < 0) return rc;
    if (smb2_stat(smb2, r(a), &st) == 0) {
        if (en_papelera(a)) return -EPERM;
        if ((rc = a_papelera(a)) < 0) return rc;
    }
    return smb2_rename(smb2, r(de), r(a));
}

static int fs_statfs(const char *p, struct statvfs *v)
{
    struct smb2_statvfs s;
    int rc;
    if ((rc = listo()) < 0) return rc;
    memset(v, 0, sizeof *v);
    if (g_sin_espacio || smb2_statvfs(smb2, r(p), &s) < 0) {
        /* Hay servidores que no dan el espacio libre. Si statfs falla al montar, el núcleo rechaza todo el
         * montaje (EPERM), así que se dan valores de relleno: 1 TB libre en bloques de 4 KB. Además, tras esa
         * respuesta libsmb2 puede quedar desacompasada con el servidor: se reconecta y no se vuelve a preguntar */
        if (!g_sin_espacio) { g_sin_espacio = 1; conectar(); }
        v->f_bsize = v->f_frsize = 4096;
        v->f_blocks = v->f_bfree = v->f_bavail = 268435456;
        v->f_files = v->f_ffree = v->f_favail = 1000000;
        v->f_namemax = 255;
        return 0;
    }
    v->f_bsize = s.f_bsize; v->f_frsize = s.f_frsize ? s.f_frsize : s.f_bsize;
    v->f_blocks = s.f_blocks; v->f_bfree = s.f_bfree; v->f_bavail = s.f_bavail;
    v->f_files = s.f_files; v->f_ffree = s.f_ffree; v->f_favail = s.f_favail;
    v->f_namemax = 255;
    return 0;
}

/* Permisos, dueños y fechas: el servidor manda; se aceptan sin hacer nada para que el Finder no proteste */
static int fs_chmod(const char *p, mode_t m) { return 0; }
static int fs_chown(const char *p, uid_t u, gid_t g) { return 0; }
static int fs_utimens(const char *p, const struct timespec tv[2]) { return 0; }
static int fs_flush(const char *p, struct fuse_file_info *fi) { return 0; }
static int fs_fsync(const char *p, int d, struct fuse_file_info *fi) { return 0; }

/* Número del formato en la tabla de FlyFUSE (fusefs.fs/Contents/Info.plist): es lo que el Finder enseña en
 * Información, «Formato: SMB 3.1.1». Con MacFUSE, que no tiene esos números, sale el nombre genérico */
static int formato(void)
{
    switch (smb2_get_dialect(smb2)) {
    case 0x0202: return 111; case 0x0210: return 112;
    case 0x0300: return 113; case 0x0302: return 114; case 0x0311: return 115;
    }
    return 110;
}

static struct fuse_operations ops;

int main(int argc, char **argv)
{
    char punto[512], opciones[1024], *a[8];
    int i, n = 0, rc;
    struct stat st;
    if (argc < 5) {
        fprintf(stderr, "uso: %s <ip> <compartida> <usuario> <servidor> [icono.icns]  (contraseña por stdin)\n", argv[0]);
        return 2;
    }
    g_ip = argv[1]; g_compartida = argv[2]; g_usuario = argv[3];
    if (!fgets(g_clave, sizeof g_clave, stdin)) g_clave[0] = 0;
    g_clave[strcspn(g_clave, "\r\n")] = 0;
    if (strchr(g_compartida, '/') || strchr(g_compartida, ',') || !*g_compartida) {
        fprintf(stderr, "Nombre de compartida no válido.\n"); return 2;
    }
    if (conectar() < 0) { fprintf(stderr, "%s\n", smb2_get_error(smb2)); return 1; }

    /* Punto de montaje: /Volumes/<compartida>, o «<compartida> 2»… si ya hay uno */
    snprintf(punto, sizeof punto, "/Volumes/%s", g_compartida);
    for (i = 2; lstat(punto, &st) == 0 && i < 50; i++) snprintf(punto, sizeof punto, "/Volumes/%s %d", g_compartida, i);
    if (mkdir(punto, 0755) < 0) { fprintf(stderr, "No puedo crear %s\n", punto); return 1; }

    ops.getattr = fs_getattr; ops.fgetattr = fs_fgetattr; ops.readdir = fs_readdir;
    ops.open = fs_open; ops.create = fs_create; ops.release = fs_release;
    ops.read = fs_read; ops.write = fs_write; ops.truncate = fs_truncate; ops.ftruncate = fs_ftruncate;
    ops.mkdir = fs_mkdir; ops.unlink = fs_unlink; ops.rmdir = fs_rmdir; ops.rename = fs_rename;
    ops.statfs = fs_statfs; ops.chmod = fs_chmod; ops.chown = fs_chown; ops.utimens = fs_utimens;
    ops.flush = fs_flush; ops.fsync = fs_fsync;

    /* noappledouble: sin ficheros «._» en el servidor; -s: un solo hilo (libsmb2 no es seguro entre hilos) */
    snprintf(opciones, sizeof opciones, "volname=%s,fsname=flyshare@%s/%s,noappledouble,daemon_timeout=120,fssubtype=%d%s%s",
             g_compartida, argv[4], g_compartida, formato(), argc > 5 ? ",volicon=" : "", argc > 5 ? argv[5] : "");
    a[n++] = argv[0]; a[n++] = punto; a[n++] = "-s"; a[n++] = "-o"; a[n++] = opciones;
    if (getenv("FLYSHARE_DEPURAR")) a[n++] = "-d";   /* depuración: en primer plano y con trazas de FUSE */
    a[n] = NULL;
    printf("%s\n", punto);
    fflush(stdout);
    rc = fuse_main(n, a, &ops, NULL);
    /* Ya expulsado: se quita la carpeta vacía que creamos para montar (rmdir solo puede con carpetas vacías) */
    rmdir(punto);
    if (smb2) smb2_destroy_context(smb2);
    return rc;
}
