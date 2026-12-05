# MOTOR-48 → LOCAL: candidata 3.3.0, serie chromium corregida (0006 y 0009)

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261205-1945-COORDINACION-0006-rendersizehint-156.md`).
**Sustituye a `chromium/` de `20261205-1100-MOTOR-48-candidata-330-arbol-unico/`.** brave-core, skia y leveldb no
cambian: siguen siendo los de esa entrega.

Sumas: `sha256sum -c SHA256SUMS` desde esta carpeta. **No compilado.**

## Base y árbol
- Base: `local/323-chromium` **`4b0cda78`**, la misma de antes.
- Parches: `chromium/0001`–`0111`, con `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`a05bae265447df6ef7412f4769e00384a8a695f4`** (antes `92b29415db`).
- Intermedios:
  - hasta `0006`: `79a1ee357f`;
  - hasta `0009`: `95624d7691`;
  - hasta `0075` (fin de siguiente-4): `9d32158c0e`;
  - hasta `0108` (fin de F2): `58ff8ec329`.

Frente a la entrega anterior **solo cambia el código de `0006` y `0009`**. Lo he comprobado fichero a fichero; en los
demás solo cambian los hashes de cabecera.

## Qué cambia
- **`0006`** (WebAudio, `renderSizeHint`): en `audio_listener_handler.cc`, `*allocated_values = {};` pasa a
  `allocated_values->TryAllocate(0);`. Es exactamente el arreglo aprobado. En la 156, `TryAllocate(0)` hace
  `allocation_ = {}` y devuelve true: el comportamiento es el mismo.
- **`0009`** (autopip): **tampoco compilaba en la 156.**
  - Usa `MaybeExitAutoPictureInPictureIfTabIsActiveAndVisible()` y `weak_factory_`, que llegaron con otro cambio de
    la M158 que la 156 no tiene.
  - Los traigo como están en la 158.0.8127.107: ese método, `IsTabActiveAndVisible()` y un `weak_factory_` aparte del
    `async_tasks_weak_factory_`, que `StopAndResetAsyncTasks()` invalida.
  - Son 27 líneas en `auto_picture_in_picture_tab_helper.{h,cc}`, con los includes de `bind` y `sequenced_task_runner`.
  - **Va a la revisión de SEGURIDAD** (regla 17).

## Revisión de los demás [M157]/[M158]/[M159] de siguiente-4 contra la 156
Revisados los 17 a mano: los símbolos, miembros y tipos que usan existen en `4b0cda78`, salvo los de `0006` y `0009`.
- `0024` construye un `HeapVector<Member<…>>` a partir del `HeapHashSet<WeakMember<…>> triggers_`: la 156 tiene el
  constructor de rango de WTF, como la principal.
- `0021` usa `absl::InlinedVector` sin incluirlo: igual que en la rama principal (lo trae algún include). Si falla,
  basta con `#include "third_party/abseil-cpp/absl/container/inlined_vector.h"`.
- `0002` solo toca Java de Android.

Sin compilar no puedo descartarlo todo: **la lista de `ninja -k 0` de LOCAL manda.** Mándamela y arreglo lo que salga.
