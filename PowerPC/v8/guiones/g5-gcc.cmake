# Compilación cruzada 7,1 -> powerpc-apple-darwin9 (10.5, 32 bits) con el GCC 15 de PowerPC/cadena.
# Pide en el entorno: G5 (raíz de la cadena) y G5V8 (carpeta de trabajo de V8).
set(CMAKE_SYSTEM_NAME Darwin)
set(CMAKE_SYSTEM_VERSION 9.8.0)
set(CMAKE_SYSTEM_PROCESSOR ppc)
set(_t $ENV{G5}/cadena/bin/powerpc-apple-darwin9-)
set(CMAKE_C_COMPILER ${_t}gcc)
set(CMAKE_CXX_COMPILER ${_t}g++)
set(CMAKE_ASM_COMPILER ${_t}gcc)
foreach(h AR RANLIB NM STRIP LINKER INSTALL_NAME_TOOL)
  string(TOLOWER ${h} m)
  if(h STREQUAL LINKER)
    set(m ld)
  endif()
  set(CMAKE_${h} ${_t}${m} CACHE FILEPATH "" FORCE)
endforeach()
set(CMAKE_OSX_SYSROOT "" CACHE STRING "" FORCE)      # GCC ya lleva dentro la ruta del SDK 10.5
set(CMAKE_OSX_ARCHITECTURES "" CACHE STRING "" FORCE)
set(CMAKE_OSX_DEPLOYMENT_TARGET 10.5 CACHE STRING "" FORCE)
# Ninguna ruta de esta máquina dentro de los objetos; precisión exacta como pide el Portfile.
set(_c "-ffp-contract=off -ffile-prefix-map=$ENV{G5V8}=. -I$ENV{G5V8}/guiones/compat")
set(CMAKE_C_FLAGS_INIT "${_c}")
# V8 lee el mismo dato con tipos distintos y cuenta con esta opción (Chromium y Node la ponen; el CMake del port, no). Sin ella GCC
# rompe, según expanda o no una función, casos como String::SlowAsIntegerIndex: "4294967294" salía 4.
set(CMAKE_CXX_FLAGS_INIT "${_c} -fno-strict-aliasing -fpermissive -D_GLIBCXX_USE_C99_MATH=1")
set(CMAKE_C_FLAGS_RELEASE "-O2 -DNDEBUG" CACHE STRING "")
set(CMAKE_CXX_FLAGS_RELEASE "-O2 -DNDEBUG" CACHE STRING "")
set(CMAKE_EXE_LINKER_FLAGS_INIT "-nodefaultrpaths -static-libstdc++ -static-libgcc -Wl,-exported_symbols_list,$ENV{G5V8}/guiones/exporta.txt")
set(CMAKE_FIND_ROOT_PATH $ENV{G5V8}/dep-ppc)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
set(CMAKE_CROSSCOMPILING_EMULATOR $ENV{G5V8}/guiones/correr-ppc.py)
