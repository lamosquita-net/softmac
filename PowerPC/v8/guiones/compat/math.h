// De 10.5 (no de PowerPC ni de 32 bits): el <math.h> del SDK no tiene guarda y vuelve a definir isnan y compañía
// como macros en cada inclusión, y rompe std::isnan. En C++ se quitan siempre; <cmath> da las funciones.
#include_next <math.h>
#ifdef __cplusplus
#undef fpclassify
#undef isfinite
#undef isinf
#undef isnan
#undef isnormal
#undef signbit
#undef isgreater
#undef isgreaterequal
#undef isless
#undef islessequal
#undef islessgreater
#undef isunordered
#endif
