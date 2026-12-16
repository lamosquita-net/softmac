/*
 * Centinela G5: lo que comparten la kext y el lector.
 * Tipos de tamaño fijo y alineados a 4 bytes: la kext va en ppc y el lector puede ir en ppc o ppc64.
 */
#ifndef CENTINELA_H
#define CENTINELA_H

#define CEN_VERSION        "0.1"
#define CEN_CTL_NOMBRE     "net.softmac.centinelag5"   /* control del kernel (PF_SYSTEM) */

/* getsockopt(SYSPROTO_CONTROL, ...) sobre el control */
#define CEN_OPT_LEER       1   /* copia y saca del anillo tantas conexiones como quepan en el búfer */
#define CEN_OPT_ESTADO     2   /* struct cen_estado */

#define CEN_ANILLO         512 /* conexiones que guarda la kext hasta que el lector las recoge */

struct cen_conexion {
    uint32_t seq;         /* número de orden desde que se cargó la kext */
    uint32_t segundos;    /* hora (época Unix) */
    int32_t  pid;
    uint8_t  familia;     /* AF_INET o AF_INET6 */
    uint8_t  proto;       /* IPPROTO_TCP o IPPROTO_UDP */
    uint16_t puerto;      /* destino, orden del host */
    uint8_t  dir[16];     /* destino: 4 bytes en IPv4, 16 en IPv6 */
    char     nombre[20];  /* nombre corto del proceso (MAXCOMLEN = 16) */
};

struct cen_estado {
    uint32_t version;     /* 0x00000100 = 0.1 */
    uint32_t anotadas;    /* conexiones anotadas desde la carga */
    uint32_t perdidas;    /* se sobrescribieron antes de que el lector las recogiera */
    uint32_t sockets;     /* sockets con el filtro enganchado ahora */
};

#endif
