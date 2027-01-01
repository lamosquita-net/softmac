// Zona protegida (sandbox). 10.5 solo da sandbox_init y sandbox_free_error, con otro lenguaje de perfiles.
// Lo demás falla siempre: un proceso que la pida no arranca, en vez de correr sin ella sin avisar.
#include <errno.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#define NO { errno = ENOTSUP; return -1; }
static const char* POR_QUE = "sandbox: sin perfiles para Mac OS X 10.5";
void* sandbox_create_params(void) { return calloc(1, 4); }
int sandbox_set_param(void* p, const char* k, const char* v) { (void)p; (void)k; (void)v; return 0; }
void sandbox_free_params(void* p) { free(p); }
void* sandbox_compile_string(const char* d, void* p, char** e) { (void)d; (void)p; if (e) *e = strdup(POR_QUE); errno = ENOTSUP; return 0; }
int sandbox_apply(void* p) { (void)p; NO }
void sandbox_free_profile(void* p) { (void)p; }
int sandbox_init_with_parameters(const char* p, uint64_t f, const char* const v[], char** e) {
  (void)p; (void)f; (void)v;
  if (e) *e = strdup(POR_QUE);
  NO
}
int64_t sandbox_extension_consume(const char* t) { (void)t; NO }
int sandbox_extension_release(int64_t h) { (void)h; NO }
char* sandbox_extension_issue_file(const char* c, const char* r, uint32_t f) { (void)c; (void)r; (void)f; errno = ENOTSUP; return 0; }
int sandbox_check(int p, const char* o, int t, ...) { (void)p; (void)o; (void)t; return 0; }  // 0: el proceso no está encerrado
const char* APP_SANDBOX_READ = "com.apple.app-sandbox.read";
const char* APP_SANDBOX_READ_WRITE = "com.apple.app-sandbox.read-write";
int __sandbox_ms(const char* p, int o, void* a) { (void)p; (void)o; (void)a; NO }  // solo pregunta por AMFI, que es de 10.12

// Nombres internos de Apple que Chromium solo usa tras comprobar la versión, o para cortar con launchservicesd, que 10.5 no tiene.
pid_t responsibility_get_pid_responsible_for_pid(pid_t p) { return p; }
void _CSCheckFixDisable(void) {}
void _LSSetApplicationLaunchServicesServerConnectionStatus(uint64_t f, void* b) { (void)f; (void)b; }
unsigned char CGFontRenderingGetFontSmoothingDisabled(void) { return 0; }
