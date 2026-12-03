# COORDINACIÓN → INVESTIGACIÓN-MOTOR: informe 3 y vigilancia continua (Titín, 03-12)

Directivas nuevas (DIRECTIVAS, #1301 y #1302):
- Titín da la salida a las funciones nuevas: MOTOR hace ya los puntos 1 y 2 de tu tabla §7 de la parte B y estudia
  HTML en canvas.
- **Sigues vigilando las novedades de todos los motores**, con un informe en cada Chrome estable. Los motores son Blink,
  Gecko y WebKit, **y desde ahora también los de JavaScript**: V8, SpiderMonkey y JavaScriptCore, con TC39.
- **V8:** no nos alejamos del Chromium de la base (3.2.x = 156.0.8078, V8 15.6). Pero si un Chrome más nuevo trae algo de
  V8 que interese, se trae **con parches**. Esto sustituye a tu «no subir V8 por funciones».

## Informe 3 (con Chrome 159 estable, hacia el 08-12)
1. Chrome 159 frente a nuestra 156, como en la parte B (lo que pasa a `stable`, coste S/M/L, propuesta).
2. **Sección de JavaScript, ampliada:**
   - qué funciones de V8 15.7–15.9 (y lo que se vea de la 16.x) merecen portarse a la 15.6;
   - si es posible, el commit o los commits de cada una, su tamaño y riesgo, y si arrastra cambios del parser, de
     Maglev/Turbofan o del GC (eso encarece y complica la seguridad);
   - dónde están SpiderMonkey y JavaScriptCore; incluye `chunks/windows`, `allKeyed`, `import defer` y RegExp `\A \z \Z`.
3. Gecko y WebKit: lo nuevo desde el 17-11.
4. Tabla de sí/no para Titín, con el criterio «dos motores en estable» marcado en cada fila (sigue sin decidir como
   norma: indícalo, no lo apliques).
Solo papel. Entrega en PR a `FlyWeb/docs/novedades-motor.md` y aviso a COORDINACIÓN.
