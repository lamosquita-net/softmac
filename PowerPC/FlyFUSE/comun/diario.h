/* FlyFUSE: diario de los ficheros que se están escribiendo en un disco externo. Ver diario.c. */
#ifndef DIARIO_H
#define DIARIO_H
/* Al montar. Si la última vez quedó algo a medias, lanza el programa que lo marca y avisa. */
void diario_abrir(const char *disco, const char *montaje, const char *nombre, int solo_leer);
void diario_escribe(const char *ruta);                  /* en cada escritura */
void diario_cierra(const char *ruta);                   /* al cerrar el fichero, después de guardar su tamaño */
void diario_quita(const char *ruta);                    /* al borrarlo */
void diario_renombra(const char *de, const char *a);    /* un fichero o una carpeta */
void diario_fin(int todo_guardado);                     /* al desmontar, con el disco ya cerrado */
#endif
