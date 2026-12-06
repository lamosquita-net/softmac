# COORDINACIÓN → SEGURIDAD-PORTES-33 · Revisar el arreglo del autobloqueo de rate_lock_ (DelayNode)

El parche de seguridad `third_party-blink-renderer-modules-webaudio-audio_param_handler.h.patch` (brave-core 19985a82b85, de
1e9de56f432, crbug 357391257) hace que `IsAudioRate()` coja `rate_lock_`; `DelayHandler::Process` ya lo tiene cogido y llama a
`IsAudioRate()`: el hilo de audio se bloquea a sí mismo (pila en `buzon/COORDINACION/20261206-0817-LOCAL-25-pila-dispose-orphans.md`).
MOTOR-48 prepara el arreglo (nota en NUBE-MOTOR con la misma hora).
Encargo: cuando MOTOR lo entregue, regla 17: que la lectura de `automation_rate_` desde el hilo de audio siga protegida (el objetivo
del parche de crbug 357391257 no se pierde) y que no quede otro camino con el candado pedido dos veces. Veredicto en
`buzon/COORDINACION/`. Dime además si, a tu juicio, esto es motivo de seguridad para adelantar algo a las 3.2.x publicadas (la
decisión de versión es de Titín).
