/* FlyFUSE: cortados. Marca en rojo los ficheros que se quedaron a medias la última vez y avisa con una ventana.
 * Lo lanza el motor (comun/diario.c) al montar. No borra ni repara nada.
 * Uso: cortados <punto de montaje> <lista>     (con -n delante: escribe el aviso en la salida, para las pruebas) */
#include <CoreFoundation/CoreFoundation.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>

#define NOMBRES 6 /* los que se nombran en la ventana */

/* La etiqueta de color del Finder: bits 1 a 3 de sus indicadores, en los bytes 8 y 9 de FinderInfo. Rojo es el 6. */
static int rojo(const char *f)
{
    unsigned char i[32];
    if (getxattr(f, XATTR_FINDERINFO_NAME, i, 32, 0, XATTR_NOFOLLOW) != 32) memset(i, 0, 32);
    i[9] = (i[9] & ~0x0E) | (6 << 1);
    return setxattr(f, XATTR_FINDERINFO_NAME, i, 32, 0, XATTR_NOFOLLOW);
}

static void suma(char *t, size_t n, const char *x) { strncat(t, x, n - strlen(t) - 1); }

/* Para FlyFUSE.app: montaje y ruta, separados por ceros, en un fichero que solo lee quien está delante del Mac */
static FILE *para_la_app(void)
{
    char f[200];
    struct stat s;
    int d;
    if (geteuid() || getenv("FLYFUSE_DIARIO") || stat("/dev/console", &s)) return NULL;
    snprintf(f, sizeof f, "/Library/Application Support/FlyFUSE/a-medias-%d.txt", (int) s.st_uid);
    if ((d = open(f, O_WRONLY | O_CREAT | O_APPEND | O_NOFOLLOW, 0600)) < 0) return NULL;
    fchown(d, s.st_uid, s.st_gid);
    if (!fstat(d, &s) && s.st_size > 262144) ftruncate(d, 0); /* la app solo enseña los que siguen en rojo */
    return fdopen(d, "a");
}

int main(int argc, char **argv)
{
    int prueba = argc > 1 && !strcmp(argv[1], "-n"), i, n = 0, hay = 0, faltan = 0, marcados = 0;
    char *b, *p, *fin, **r = NULL, f[2048], t[4096] = "", titulo[600], num[200];
    const char *m, *l;
    struct stat s, ls;
    struct statfs sf;
    FILE *h, *app;
    argv += prueba;
    if (argc - prueba != 3) return 2;
    m = argv[1];
    l = argv[2];
    if (stat(l, &ls) || !(b = malloc(ls.st_size + 1)) || !(h = fopen(l, "r"))) return 1;
    fin = b + fread(b, 1, ls.st_size, h);
    fclose(h);
    *fin = 0; /* si el último registro se quedó sin terminar, aquí termina */
    for (p = b; p < fin; p += strlen(p) + 1) {
        for (i = 0; i < n && strcmp(r[i], p + 1); i++) ;
        if (*p == '+' && i == n) {
            if (!(r = realloc(r, (n + 1) * sizeof *r))) return 1;
            r[n++] = p + 1;
        } else if (*p == '-' && i < n) r[i] = r[--n];
    }
    /* Hasta que el volumen esté en su sitio no se puede tocar nada */
    for (i = 0; ; i++) {
        if (statfs(m, &sf) == 0 && !strcmp(sf.f_mntonname, m)) break;
        if (i == 150) return 1;
        usleep(100000);
    }
    sleep(1);
    app = prueba ? NULL : para_la_app();
    for (i = 0; i < n; i++) {
        const char *nombre = strrchr(r[i], '/');
        int esta;
        nombre = nombre ? nombre + 1 : r[i];
        snprintf(f, sizeof f, "%s%s", m, r[i]);
        esta = lstat(f, &s) == 0;
        /* Escrito después del corte: se terminó de copiar en otro ordenador */
        if (esta && s.st_mtime > ls.st_mtime + 120) continue;
        if (esta) marcados += rojo(f) == 0;
        if (esta && app) fprintf(app, "%s%c%s%c", m, 0, r[i], 0);
        hay += esta;
        faltan += !esta;
        if (hay + faltan <= NOMBRES) {
            suma(t, sizeof t, "\n•  ");
            suma(t, sizeof t, nombre);
            if (!esta) suma(t, sizeof t, "  (no está en el disco)");
        }
    }
    if (app) fclose(app);
    if (hay + faltan > NOMBRES) {
        snprintf(num, sizeof num, "\n…y %d más", hay + faltan - NOMBRES);
        suma(t, sizeof t, num);
    }
    snprintf(f, sizeof f, "%s", l);
    if (strlen(f) > 6) strcpy(f + strlen(f) - 6, ".visto");
    rename(l, f);
    if (!(hay + faltan)) return 0;
    snprintf(titulo, sizeof titulo, "«%.200s» no se expulsó bien la última vez", strrchr(m, '/') ? strrchr(m, '/') + 1 : m);
    snprintf(f, sizeof f, "%s a medio copiar:\n%s\n\n%s%s", hay + faltan == 1 ? "Este fichero se quedó" : "Estos ficheros se quedaron", t,
             marcados ? "Los que siguen en el disco están marcados en rojo. Cópialos otra vez: puede faltarles una parte." : "Cópialos otra vez: puede faltarles una parte.",
             /* exFAT se revisa solo al montar (sistema/mount_exfat); NTFS solo lo revisa a fondo Windows */
             strstr(l, "/ntfs-") ? "\n\nCuando puedas, conéctalo a un Windows y acepta la comprobación de errores que te ofrecerá." : "");
    if (prueba || getenv("FLYFUSE_DIARIO")) {
        printf("%s\n%s\n", titulo, f);
        return 0;
    }
    {
        CFURLRef icono = CFURLCreateWithFileSystemPath(NULL,
            CFSTR("/Library/Filesystems/fusefs.fs/Contents/Resources/FlyFUSE-disco.icns"), kCFURLPOSIXPathStyle, false);
        CFStringRef a = CFStringCreateWithCString(NULL, titulo, kCFStringEncodingUTF8);
        CFStringRef c = CFStringCreateWithCString(NULL, f, kCFStringEncodingUTF8);
        if (!a || !c) return 1;
        return CFUserNotificationDisplayNotice(0, kCFUserNotificationCautionAlertLevel, icono, NULL, NULL, a, c,
                                               CFSTR("Aceptar")) == 0 ? 0 : 1;
    }
}
