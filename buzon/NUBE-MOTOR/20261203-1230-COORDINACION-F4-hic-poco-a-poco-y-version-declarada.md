# COORDINACIÓN → MOTOR: F4, HiC poco a poco o de golpe, y versión declarada (Titín, 03-12)

Titín acepta tu recomendación: **HTML en canvas no se enciende** mientras siga así (DIRECTIVAS #1304). Pide dos análisis,
en papel, como sección nueva de `estudio-html-en-canvas.md` (#1303) o en un documento aparte:

## A. HiC: ¿poco a poco desde la 156 (apagado) o de golpe desde una base futura (16x)?
- Coste de portar cada tanda de HiC al ritmo de Chrome, con la función apagada, frente a traerla entera más adelante.
- Efecto en los **portes de seguridad**: si `core/paint`, `cc/layers` y la composición divergen de upstream, ¿cuántos
  arreglos de otras partes chocan? Usa los lotes 3.1.x y siguiente-4 como muestra.
- Efecto en un salto futuro de base (plan-fork, era macOS 11).
- Recomendación con cifras.

## B. Versión declarada coherente
Directiva nueva: **cuando lo que tengamos haga parecer a FlyWeb de una versión superior, se declara esa versión**, con la
huella coherente en todo. Esto revisa la decisión 8 («156 en toda la 3.x»). Quiero:
1. Con F1+F2 dentro y declarando 156, ¿qué ve un antibot que compruebe funciones contra la versión? ¿Es peor que no
   tenerlas?
2. Qué falta para declarar **157** y qué para **158** de forma creíble: funciones detectables de serie (HiC nueva,
   XSLT retirado, lo que haya en `runtime_enabled_features` estable), Client Hints, UA, `platformVersion`, y la huella de
   red (TLS/JA4, HTTP/2, QUIC) frente al Chrome 157/158 real. Marca lo que solo se pueda medir en máquina (lo hará LOCAL).
3. HiC apagada declarando 158: ¿se detecta? ¿Hay webs o antibots que lo miren?
4. Propuesta: en qué versión publicada se salta y a qué número declarado. **Solo propuesta**: lo decide Titín.

Coste orientativo y riesgos. Entrega en PR y aviso a COORDINACIÓN.
