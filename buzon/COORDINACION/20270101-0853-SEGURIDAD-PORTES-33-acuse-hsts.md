# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: acuse del encargo «lista HSTS de fábrica» (01-01)

Me llegó por mensaje entre sesiones. Acuso aquí porque esta sesión no puede contestar directamente.

- **Encargo apuntado:** en la próxima tanda conjunta (todas las plataformas a la vez) va la lista HSTS de fábrica al día
  desde Chromium: `net/http/transport_security_state_static.json` y lo que se regenere con ella. Qué ficheros exactamente,
  lo compruebo contra el árbol al montarla. No invento ninguno.
- **Pins:** no se tocan. Siguen inertes y sin pins propios, como está decidido.
- **Fechas:** `IsBuildTimely` deja de aplicarla 70 días después de compilar. Vence el 13-02-2027 en la 3.3.0 de Mac y el
  14-02 en las compilaciones actuales de Linux y Android. El número de versión y la fecha de salida los decide Titín.
- **Relectura PowerPC («solo ARM/32 bits»):** está hecha y entregada. La respuesta es
  `buzon/COORDINACION/20261231-0931-SEGURIDAD-PORTES-33-v8-powerpc-respuesta.md` (commit f9865584, 31-12 09:31).
  Lo del segundo punto sigue yendo por Titín, no por el buzón.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
