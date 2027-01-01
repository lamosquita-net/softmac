// Va delante de cada fichero C, C++ y Objective-C (-include). zlib redefine fdopen si no se ha leído antes <stdio.h>.
#ifndef FLYWEB_PREVIO_H_
#define FLYWEB_PREVIO_H_
#include <stdint.h>
#include <stdio.h>
#ifdef __cplusplus
#include <cstddef>
using std::nullptr_t;   // libstdc++ solo la da en std
#endif
// Anotaciones para el analizador de Apple, posteriores a 10.5.
#define CF_CONSUMED
#define CF_RELEASES_ARGUMENT
#define CF_RETURNS_RETAINED __attribute__((cf_returns_retained))
#define CF_RETURNS_NOT_RETAINED __attribute__((cf_returns_not_retained))
#define NS_RELEASES_ARGUMENT __attribute__((ns_consumed))
#define NS_RETURNS_RETAINED __attribute__((ns_returns_retained))
#define NS_RETURNS_NOT_RETAINED __attribute__((ns_returns_not_retained))
#define NS_RETURNS_INNER_POINTER __attribute__((objc_returns_inner_pointer))
#define NS_REQUIRES_SUPER __attribute__((objc_requires_super))
#define NS_DESIGNATED_INITIALIZER __attribute__((objc_designated_initializer))
#define NS_UNAVAILABLE __attribute__((unavailable))
#define NS_NOESCAPE __attribute__((noescape))
#define NS_ASSUME_NONNULL_BEGIN _Pragma("clang assume_nonnull begin")
#define NS_ASSUME_NONNULL_END _Pragma("clang assume_nonnull end")
#define CF_ASSUME_NONNULL_BEGIN _Pragma("clang assume_nonnull begin")
#define CF_ASSUME_NONNULL_END _Pragma("clang assume_nonnull end")
#define NS_ENUM(t, n) enum n : t n; enum n : t
#define NS_OPTIONS(t, n) enum n : t n; enum n : t
#define CF_ENUM(t, n) enum n : t n; enum n : t
#define CF_OPTIONS(t, n) enum n : t n; enum n : t
#endif
