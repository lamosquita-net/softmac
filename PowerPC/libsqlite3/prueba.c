/* Prueba de libsqlite3 en ppc64: crea una base en memoria con FTS3 y R*Tree y lee lo escrito. */
#include <stdio.h>
#include <sqlite3.h>
static int fila(void *p, int n, char **v, char **c) { (void)p; (void)c; int i; for (i = 0; i < n; i++) printf("%s%s", i ? " | " : "  ", v[i] ? v[i] : "NULL"); printf("\n"); return 0; }
int main(void) {
    sqlite3 *db; char *err = NULL;
    printf("libsqlite3 %s (%d bits)\n", sqlite3_libversion(), (int)(sizeof(void *) * 8));
    if (sqlite3_open(":memory:", &db) != SQLITE_OK) { printf("no abre\n"); return 1; }
    const char *sql =
        "create virtual table t using fts3(texto);"
        "insert into t values('el raton del G5 ya va en 64 bits');"
        "select 'fts3', texto from t where texto match 'raton';"
        "create virtual table r using rtree(id, x0, x1);"
        "insert into r values(1, 0, 10);"
        "select 'rtree', id from r where x0 <= 5 and x1 >= 5;";
    if (sqlite3_exec(db, sql, fila, NULL, &err) != SQLITE_OK) { printf("error: %s\n", err); return 1; }
    sqlite3_close(db);
    return 0;
}
