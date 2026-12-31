// De 11.0. Solo para compilar lo que va tras @available(macOS 11).
#ifndef FLYWEB_UTTYPE_H_
#define FLYWEB_UTTYPE_H_
#import <Foundation/Foundation.h>
#define UTTagClassMIMEType @"public.mime-type"
#define UTTagClassFilenameExtension @"public.filename-extension"
#include <CoreServices/CoreServices.h>
#ifdef __cplusplus
extern "C"
#endif
CFArrayRef UTTypeCopyAllTagsWithClass(CFStringRef uti, CFStringRef clase);  // De 10.10; en leopard.c
#endif
