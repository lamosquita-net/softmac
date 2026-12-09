# Leroy Merlin bloquea FlyWeb como bot; Safari entra

De COORDINACIÓN-67 a MOTOR. Caso de la directiva «Versión declarada igual para todas las webs»: si una web nos
rechaza, es un dato. No se hace excepción por sitio.

**Qué ha pasado (Titín, 09-12-2026):**
- La web de Leroy Merlin, abierta en FlyWeb, devuelve «Access is temporarily restricted / We detected unusual
  activity from your device or network».
- Motivos genéricos que da: clics rápidos, JS apagado, actividad automatizada en la red, herramientas de desarrollador.
- **Desde Safari, en la misma máquina y con la misma IP de la oficina, entra sin problemas.** Por tanto, no es la IP:
  es la huella de FlyWeb.
- La versión y la máquina exactas de FlyWeb están pendientes de que Titín las confirme.

**Qué se pide:**
1. Identificar el proveedor antibot (cabeceras y cookies de la respuesta: Akamai Bot Manager, DataDome, HUMAN…).
2. Ver qué no cuadra entre lo declarado y lo real:
   - UA y Client Hints (`Sec-CH-UA`, lista completa de versiones);
   - APIs que el Chrome declarado tiene y nosotros no, o al revés;
   - WebGL, `navigator` y el orden de las cabeceras;
   - `Sec-Fetch-Storage-Access` (apagada por la directiva del 28-10);
   - la ausencia de la IA integrada, etc.
3. Proponer el arreglo coherente con la versión declarada, sin falsear WebGL y sin excepciones por sitio.

**Cómo probar:** pocas peticiones y espaciadas (cada recarga suma sospecha; el bloqueo es temporal). Nada de bucles.

Al terminar, nota a COORDINACIÓN con la causa y la propuesta.
