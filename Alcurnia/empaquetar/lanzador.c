/* Arranca el Python que va dentro de la aplicación. No usa nada instalado en el Mac. */
#include <Python.h>
#include <mach-o/dyld.h>
#include <libgen.h>
#include <limits.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    char crudo[PATH_MAX], real[PATH_MAX], casa[PATH_MAX + 64], guion[PATH_MAX + 64];
    uint32_t n = sizeof crudo;
    if (_NSGetExecutablePath(crudo, &n) || !realpath(crudo, real)) return 1;
    char *contents = dirname(dirname(real));
    snprintf(casa, sizeof casa, "%s/Resources/python", contents);
    snprintf(guion, sizeof guion, "%s/Resources/prototipo/ventana.py", contents);
    /* Al abrir desde el Finder no hay idioma definido: se fuerza UTF-8 o fallan los acentos. */
    PyPreConfig pc; PyPreConfig_InitIsolatedConfig(&pc); pc.utf8_mode = 1;
    PyStatus s = Py_PreInitialize(&pc);
    if (PyStatus_Exception(s)) Py_ExitStatusException(s);
    PyConfig c; PyConfig_InitIsolatedConfig(&c);
    c.write_bytecode = 0; c.parse_argv = 0;
    s = PyConfig_SetBytesString(&c, &c.home, casa);
    if (!PyStatus_Exception(s)) s = PyConfig_SetBytesString(&c, &c.run_filename, guion);
    if (!PyStatus_Exception(s)) s = PyConfig_SetBytesArgv(&c, argc, argv);
    if (!PyStatus_Exception(s)) s = Py_InitializeFromConfig(&c);
    PyConfig_Clear(&c);
    if (PyStatus_Exception(s)) Py_ExitStatusException(s);
    /* En modo aislado Python no mira la carpeta del guion: se añade aquí. */
    char dir[PATH_MAX + 64]; snprintf(dir, sizeof dir, "%s/Resources/prototipo", contents);
    PyObject *d = PyUnicode_DecodeFSDefault(dir); PyList_Insert(PySys_GetObject("path"), 0, d); Py_DECREF(d);
    return Py_RunMain();
}
