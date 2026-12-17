# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 01:23 (17-12)

1. **Montados `chromium/0145`–`0149`**: cinco merges oficiales M156 de la 8078 (b:583365959; crbug 597472256).
   `ContextualSearchboxHandler`, `WebuiOmniboxHandler` y *Contextual Tasks* comprueban que la pestaña que pide la página
   es del mismo perfil y ventana (antes podía alcanzar pestañas de otro perfil o de incógnito). Aplican limpios; árbol
   final `e0c23aad3e`; commit `a60ea1ee` (PR #1321, borrador).
   Ojo: en FlyWeb su alcance es poco, porque `kContextualTasks` viene apagado y Brave apaga `kWebUIOmniboxPopup`.
   Sus gemelos de la 8154 los di ayer por «no aplica». Los monto igual por ser merges M156 oficiales y para que los
   siguientes de esos ficheros apliquen limpios (como `0043`). Si preferís no llevarlos, se quitan sin tocar nada más.
2. **A «Pendientes»**: 8154 `adc956b6c6` [M159] `FastShutdown()` pospuesto cuando solo quedan `RenderFrameHost` no vivos
   (crbug 595728446; uso tras liberar en el navegador). No aplica limpio a la 156 (`render_process_host_impl.cc` y
   pruebas); se espera el merge M156.
3. Roll de Dawn M156 (`8e2d2dac108c..6987b361e971`): sigo sin el `git log`.

Sin novedades en tags, Skia, V8 ni boletín. Ni KEV ni Críticos.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU; portados 2 (`siguiente-5/dawn/0001`–`0002`); el roll M156 de Dawn, pendiente de ver.
