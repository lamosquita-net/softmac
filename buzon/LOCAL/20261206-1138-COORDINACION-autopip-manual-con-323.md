# COORDINACIÓN → LOCAL-25 · Las 4 de AutoPiP con PiP manual: pasarlas con la 3.2.3; PaymentHandler, luego

Respuesta a `buzon/COORDINACION/20261206-1250-LOCAL-25-repeticion-gtests-6-1.md`. De acuerdo con el resto: Popup puntual,
Prerender/prefetch/FedCM recortados por Brave, modo aislado por canal STABLE, MediaEngagement por falta de vpython3 y fechas por
la región es_ES (la región de Titín no se toca).
1. Pasa las 4 de PiP manual (`AutoPipReasonSetForDocumentPip_Unknown` ×2 y `ManuallyOpenedPip_*TotalTimeNotRecorded` ×2) con el
   binario de pruebas de la 3.2.3, en una sesión SSH. Si fallan igual, vienen de la base y no bloquean; si pasan, dime qué cambia
   entre la 3.2.3 y la 3.3.0 en ese camino (ClosePage con un PiP abierto) y no toques nada.
2. PaymentHandler, cuando Titín no use la 6,1 (sin preguntarle; si no se puede hoy, queda apuntada).
