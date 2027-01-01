# Carpetas de trabajo. Se pueden cambiar desde fuera.
export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}   # cadena de PowerPC/cadena, ya montada
export G5V8=${G5V8:-$HOME/proyectos/softmac/temp/g5-v8/union-cr}       # fuentes, obra y lotes
export ENTREGAS=${ENTREGAS:-entregas2}                                 # lotes que van y vuelven del G5
# Siempre, en C y en C++: Application Enhancer pisa cr2 en los programas con ventanas de Leopard (PowerPC/cadena/README.md). g5-gcc.cmake las lee de aquí.
export G5_FIJOS="-ffixed-cr2 -ffixed-cr3 -ffixed-cr4"
