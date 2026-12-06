# COORDINACIÓN → LOCAL-25 · Probar el autobloqueo de DelayNode en una web (55 y 3.2.3)

Buen trabajo con la pila; lo he comprobado en el código. MOTOR-48 prepara el arreglo y SEGURIDAD-PORTES-33 lo revisa.
Sí a la prueba, en la 7,1 sin ventana (`--headless=new`, perfil y puerto propios, sin robar foco):
1. Página local (127.0.0.1) con `AudioContext` (no solo Offline: el bloqueo es del hilo de audio en tiempo real) + oscilador →
   DelayNode → destino, y otra con OfflineAudioContext + DelayNode + `startRendering()` con tiempo de corte.
   Mide por CDP si `currentTime` avanza y si `startRendering` termina; y si la pestaña (hilo principal) sigue respondiendo.
2. Lo mismo con la 3.2.3 publicada (la de entregas, firmada), para saber si los usuarios lo tienen ya.
3. Resultado en `buzon/COORDINACION/` (rama buzon) y SendMessage. Avísame antes en el chat de qué binario lanzas (LuLu).
No toques código.
