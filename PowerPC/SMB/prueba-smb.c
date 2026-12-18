/* prueba-smb: primera prueba de libsmb2 en Leopard PowerPC.
 *   prueba-smb smb://usuario@servidor/            → lista las carpetas compartidas
 *   prueba-smb smb://usuario@servidor/compartida/ruta → lista esa carpeta
 * La contraseña se pide por teclado (no se guarda ni se escribe en ningún sitio). */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <time.h>
#include <netdb.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include "smb2.h"
#include "libsmb2.h"
#include "libsmb2-raw.h"
#include "libsmb2-share-enum.h"

/* Nombre → dirección: DNS; si no, Bonjour (nombre.local); si no, NetBIOS con nmblookup (Samba de Leopard).
 * Devuelve el texto de la dirección en buf, o NULL. */
static char ipv4[64];
static int resuelve(const char *n)   /* deja la dirección IPv4 en ipv4 (IPv6 de enlace local da problemas) */
{
    struct addrinfo h, *r = NULL;
    memset(&h, 0, sizeof h); h.ai_socktype = SOCK_STREAM; h.ai_family = AF_INET;
    if (getaddrinfo(n, "445", &h, &r) != 0) return 0;
    snprintf(ipv4, sizeof ipv4, "%s", inet_ntoa(((struct sockaddr_in *)r->ai_addr)->sin_addr));
    freeaddrinfo(r); return 1;
}
static const char *direccion(const char *n, char *buf, size_t tam)
{
    FILE *f; char orden[300], linea[300];
    unsigned a, b, c, d;
    if (resuelve(n)) { snprintf(buf, tam, "%s", ipv4); return buf; }
    snprintf(buf, tam, "%s.local", n);
    if (!strchr(n, '.') && resuelve(buf)) { snprintf(buf, tam, "%s", ipv4); return buf; }
    if (strspn(n, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_") != strlen(n) || strlen(n) > 63) return NULL;
    snprintf(orden, sizeof orden, "/usr/bin/nmblookup '%s' 2>/dev/null", n);
    if ((f = popen(orden, "r")) == NULL) return NULL;
    buf[0] = 0;
    while (fgets(linea, sizeof linea, f))
        if (!buf[0] && sscanf(linea, "%u.%u.%u.%u %*s", &a, &b, &c, &d) == 4 && strstr(linea, "<00>"))
            snprintf(buf, tam, "%u.%u.%u.%u", a, b, c, d);
    pclose(f);
    return buf[0] ? buf : NULL;
}

static const char *dialecto(uint16_t d)
{
    switch (d) {
    case 0x0202: return "SMB 2.0.2"; case 0x0210: return "SMB 2.1";
    case 0x0300: return "SMB 3.0"; case 0x0302: return "SMB 3.0.2"; case 0x0311: return "SMB 3.1.1";
    }
    return "?";
}

int main(int argc, char **argv)
{
    struct smb2_context *smb2; struct smb2_url *url; char *clave; const char *servidor, *compartida;
    static char dir[256];
    if (argc != 2) { fprintf(stderr, "uso: prueba-smb smb://usuario@servidor/[compartida/ruta]\n"); return 1; }
    if ((smb2 = smb2_init_context()) == NULL) { fprintf(stderr, "sin memoria\n"); return 1; }
    if ((url = smb2_parse_url(smb2, argv[1])) == NULL) { fprintf(stderr, "URL no válida: %s\n", smb2_get_error(smb2)); return 1; }
    smb2_set_security_mode(smb2, SMB2_NEGOTIATE_SIGNING_ENABLED);
    if (url->user) smb2_set_user(smb2, url->user);
    compartida = url->share && *url->share ? url->share : NULL;   /* «smb://servidor/»: listar las compartidas */
    servidor = direccion(url->server, dir, sizeof dir);
    if (!servidor) { fprintf(stderr, "no encuentro «%s» (ni por DNS, ni Bonjour, ni NetBIOS)\n", url->server); return 1; }
    if (strcmp(servidor, url->server)) printf("%s es %s\n", url->server, servidor);
    clave = getpass("Contraseña: ");
    smb2_set_password(smb2, clave);
    memset(clave, 0, strlen(clave));
    if (smb2_connect_share(smb2, servidor, compartida ? compartida : "IPC$", url->user) < 0) {
        fprintf(stderr, "no conecta: %s\n", smb2_get_error(smb2)); return 1;
    }
    printf("Conectado a %s con %s\n", servidor, dialecto(smb2_get_dialect(smb2)));
    if (!compartida) {
        struct smb2_share_enum_reply *r = smb2_share_enum_sync(smb2, SMB2_SHARE_INFO_1);
        uint32_t i;
        if (!r) { fprintf(stderr, "no lista las compartidas: %s\n", smb2_get_error(smb2)); return 1; }
        for (i = 0; i < r->entries_read; i++)
            if ((r->share_info.info_1[i].type & 3) == SMB2_SHARE_TYPE_DISKTREE)
                printf("  %s%s%s\n", r->share_info.info_1[i].netname,
                       r->share_info.info_1[i].remark && *r->share_info.info_1[i].remark ? "  — " : "",
                       r->share_info.info_1[i].remark ? r->share_info.info_1[i].remark : "");
        smb2_free_data(smb2, r);
    } else {
        struct smb2dir *d = smb2_opendir(smb2, url->path ? url->path : "");
        struct smb2dirent *e;
        if (!d) { fprintf(stderr, "no abre la carpeta: %s\n", smb2_get_error(smb2)); return 1; }
        while ((e = smb2_readdir(smb2, d)) != NULL)
            if (strcmp(e->name, ".") && strcmp(e->name, ".."))
            printf("  %s%s  %llu bytes\n", e->name, e->st.smb2_type == SMB2_TYPE_DIRECTORY ? "/" : "",
                   (unsigned long long)e->st.smb2_size);
        smb2_closedir(smb2, d);
    }
    smb2_disconnect_share(smb2);
    smb2_destroy_url(url);
    smb2_destroy_context(smb2);
    return 0;
}
