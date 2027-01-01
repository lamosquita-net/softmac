#include "acentos.h"
static const struct caso mios[] = {
  CASO("uno"), CASO("Configuración"), CASO("Contraseña"), CASO("Añadir"), CASO("Añadir página"), CASO("中文"),
  CASO("Señal"), CASO("Señas"), CASO("€"), CASO("cinco"), CASO("común"), CASO("Ir a la página siguiente…"),
};
static int mira(const struct caso *c, int n, const char *sitio) {
  int mal = 0;
  for (int i = 0; i < n; i++) {
    char b[200] = "";
    CFStringGetCString(c[i].cadena, b, sizeof b, kCFStringEncodingUTF8);
    CFStringRef r = CFStringCreateWithCString(NULL, c[i].utf8, kCFStringEncodingUTF8);
    int ok = strcmp(b, c[i].utf8) == 0 && CFStringGetLength(r) == CFStringGetLength(c[i].cadena) && CFEqual(r, c[i].cadena);
    printf("%s %s %d: «%s», leída «%s»\n", ok ? "bien" : "MAL ", sitio, i, c[i].utf8, b);
    mal += !ok; CFRelease(r);
  }
  return mal;
}
int main(void) {
  int mal = mira(mios, sizeof mios / sizeof *mios, "a") + mira(otros, cuantos_otros, "b");
  printf("%s: %d cadenas mal\n", mal ? "MAL" : "BIEN", mal);
  return mal != 0;
}
