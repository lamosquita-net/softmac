/*
 * Sentinel: lo que comparten la kext y el servicio.
 * Tipos de tamaño fijo y alineados a 4 bytes: la kext va en ppc y el servicio puede ir en ppc o ppc64.
 */
#ifndef SENTINEL_H
#define SENTINEL_H

#define CEN_VERSION        "0.4.1"
#define CEN_VERSION_NUM    0x00000400
#define CEN_CTL_NOMBRE     "net.softmac.sentinel"   /* control del kernel (PF_SYSTEM) */

/* getsockopt(SYSPROTO_CONTROL, ...) sobre el control */
#define CEN_OPT_LEER       1   /* copia y saca del anillo tantas conexiones como quepan en el búfer */
#define CEN_OPT_ESTADO     2   /* struct cen_estado */
/* setsockopt(SYSPROTO_CONTROL, ...) */
#define CEN_OPT_SERVICIO   3   /* sin datos: esta conexión es el servicio que decide (solo una a la vez) */
#define CEN_OPT_RESPUESTA  4   /* struct cen_respuesta */
#define CEN_OPT_OLVIDAR    5   /* sin datos: vacía la caché de veredictos (al cambiar las reglas) */
#define CEN_OPT_ESPERA     6   /* uint32_t: milisegundos que la kext espera cada respuesta (CEN_ESPERA_MIN..MAX) */

#define CEN_ANILLO         512 /* conexiones que guarda la kext hasta que el servicio las recoge */
#define CEN_ESPERA_MS      2000 /* lo que espera la kext una respuesta si el servicio no dice otra cosa; después, permite */
#define CEN_ESPERA_MIN     500
#define CEN_ESPERA_MAX     60000 /* con el aviso en pantalla, el servicio pide hasta 60 s para que conteste la persona */

/* veredicto */
#define CEN_PERMITE        1
#define CEN_DENIEGA        2

/* motivo del veredicto */
#define CEN_M_SIN_SERVICIO 0   /* no hay servicio conectado: se permite */
#define CEN_M_RESPUESTA    1   /* lo decidió el servicio */
#define CEN_M_CACHE        2   /* decisión del servicio guardada para este programa */
#define CEN_M_TIEMPO       3   /* el servicio no contestó a tiempo: se permite */
#define CEN_M_PROPIO       4   /* el kernel o el propio servicio: siempre se permite */
#define CEN_M_LLENO        5   /* demasiadas preguntas a la vez: se permite */

struct cen_conexion {
    uint32_t seq;         /* número de orden desde que se cargó la kext */
    uint32_t segundos;    /* hora (época Unix) */
    int32_t  pid;
    uint8_t  familia;     /* AF_INET o AF_INET6 */
    uint8_t  proto;       /* IPPROTO_TCP o IPPROTO_UDP */
    uint16_t puerto;      /* destino, orden del host */
    uint8_t  dir[16];     /* destino: 4 bytes en IPv4, 16 en IPv6 */
    char     nombre[20];  /* nombre corto del proceso (MAXCOMLEN = 16) */
    uint8_t  veredicto;   /* CEN_PERMITE / CEN_DENIEGA (0 en las preguntas) */
    uint8_t  motivo;      /* CEN_M_* */
    uint16_t relleno;
};

/* La kext la envía al servicio (recv en el socket de control) y espera la respuesta. */
struct cen_pregunta {
    uint32_t id;
    struct cen_conexion c;
};

struct cen_respuesta {
    uint32_t id;
    uint8_t  veredicto;   /* CEN_PERMITE / CEN_DENIEGA */
    uint8_t  para_todo;   /* 1: vale para cualquier destino de este proceso (la kext lo guarda en caché) */
    uint16_t relleno;
};

struct cen_estado {
    uint32_t version;     /* CEN_VERSION_NUM de la kext */
    uint32_t anotadas;    /* conexiones anotadas desde la carga */
    uint32_t perdidas;    /* se sobrescribieron antes de que el servicio las recogiera */
    uint32_t sockets;     /* sockets con el filtro enganchado ahora */
    uint32_t denegadas;   /* conexiones denegadas desde la carga */
    uint32_t sin_respuesta; /* preguntas que agotaron la espera */
    uint32_t servicio;    /* pid del servicio conectado, 0 si no hay */
    uint32_t espera_ms;   /* espera actual por pregunta */
};

#endif
