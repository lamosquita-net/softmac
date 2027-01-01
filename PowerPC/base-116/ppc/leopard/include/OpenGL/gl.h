// AppKit y CoreVideo de 10.5 incluyen el gl.h entero, y sus funciones chocan con las de GLES de ANGLE. Aquí van solo los tipos, como
// en el gltypes.h de los SDK modernos. Quien llame al OpenGL del sistema define antes FLYWEB_OPENGL_DEL_SISTEMA.
#ifndef FLYWEB_GL_H_
#define FLYWEB_GL_H_
typedef unsigned int GLenum, GLbitfield, GLuint;
typedef unsigned char GLboolean, GLubyte;
typedef signed char GLbyte;
typedef short GLshort;
typedef int GLint, GLsizei;
typedef unsigned short GLushort;
typedef float GLfloat, GLclampf;
typedef double GLdouble, GLclampd;
typedef void GLvoid;
typedef long GLintptr, GLsizeiptr;
typedef char GLchar;
#endif
#ifdef FLYWEB_OPENGL_DEL_SISTEMA
#include_next <OpenGL/gl.h>
#endif
