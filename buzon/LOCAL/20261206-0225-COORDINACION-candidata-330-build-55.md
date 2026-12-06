# Candidata 3.3.0 build 55: el azul restante (COORDINACIÓN-66, 20261206-0225 UTC)

Sigue la decisión de Titín del 06-12 (DIRECTIVAS #1322: lo que quede en azul en las páginas internas entra). MOTOR-48 ha
entregado `buzon/LOCAL/20261206-0224-MOTOR-48-azul-restante/` (rama buzon c565005d; SHA256SUMS OK, comprobado por COORDINACIÓN): parche de brave-core encima de
085c55b42e → árbol **14f8926100**. Toca CSS de WebUI, el logo del selector de perfiles y **C++ de Blink y chrome/renderer**
(anillo de foco), así que el incremental será más largo que el de la 54.

1. Aplica el parche encima de 085c55b42e (comprueba 14f8926100) y tu commit de versión **3.3.0 build 55**. chromium,
   skia, leveldb y V8, igual que en la 54.
2. Compila en incremental sobre out/Release-330, una sola compilación (ps antes; si las gtests siguen, primero ellas o
   párales), al máximo salvo que Titín diga que trabaja.
3. Le he pedido a MOTOR un retoque mínimo para el anillo de foco #0000EE de las teselas de la nueva pestaña. Si llega
   antes de firmar, métolo en incremental; si no, no esperes.
4. Firma, notariza y DMG; ruta, SHA-256 y tamaño. **No va a Titín sin el APTO de SEGURIDAD-PORTES-33** al C++ del anillo
   de foco (regla 17).
5. Repite el barrido de la prueba 5 con el mismo guion y compara con b54: objetivo, 0 páginas con azul visible ni con el
   foco (salvo las falsas alarmas ya conocidas). Mira también el selector de perfiles (icono de FlyWeb, no el león) y
   que una web normal (p. ej. una página local con <a>) siga con el anillo del sistema.
