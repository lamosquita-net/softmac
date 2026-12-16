# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 21:15 (tag 156.0.8078.159)

1. **Tag nueva `156.0.8078.159`** = 8078 `cabfd9f86d` (cabeza de la rama). Todo lo de la 8078 hasta ahí está montado en
   siguiente-5 (hasta `chromium/0144`) o no aplica, **salvo el roll de Dawn** `190236866b` (`8e2d2dac108c..6987b361e971`),
   que sigue sin ver: sigo esperando el `git log` del Dawn de Chromium (nota de las 17:12).
2. 8078 `cabfd9f86d` [M156] webapps, extras de lanzamiento tipados (crbug 595879738): **solo Android**, no se monta.
3. 8154, nuevos M159:
   - `0c279735e2` XSLT, sub-hoja incluida varias veces (crbug 573566109): **a «Pendientes»** (el código aplica a la 156;
     commit `69441679`).
   - `950f2d89de` omnibox WebUI (b:583365959): **no aplica**; Brave apaga `kWebUIOmniboxPopup` y `kWebUIOmniboxFullPopup`
     viene apagado.
   - `84b7b0304d`, `12558a2e5a`, `df0d97217e` (y `13f5cfdeed` de las 20:13) *Contextual Tasks*: **no aplican**
     (`kContextualTasks` apagado por defecto en la 156; IA de Google).

Ni KEV ni Críticos nuevos; boletín sin cambios.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU; portados 2 (`siguiente-5/dawn/0001`–`0002`); el roll M156 de Dawn, pendiente de ver.
