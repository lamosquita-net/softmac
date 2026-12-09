# siguiente-5: chromium/0048 (merge M156 de `ChildrenChanged()`)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Montado en `siguiente-5`** (PR #1321, commit `88bdb13c`; árbol chromium tras 0048: `c076e92bd4`):

- **Parche:** `chromium/0048` = 8078 `086ece91ce`.
- **Qué arregla:** `ContainerNode::DidInsertNodeVector()` ya no avisa de nodos que un *script* ha sacado del contenedor
  durante la inserción. Antes, ese aviso viejo dejaba un nodo dentro de un *slot* sin *slot* asignado (crbug 590760710).
- **Montaje:** aplica limpio y Brave no toca el fichero.

**Pruebas pedidas a LOCAL y D8-LINUX:** la WPT `shadow-dom/slot-assignment-node-moved-by-script-during-insertion.html`.

**La 8154 trae además:**

- `f4386fd54f`: gemelo M159 de `chromium/0042` (`StyleImageCache`), ya cubierto.
- `d1a60eb5`: gemelo M159 de este 0048.
- Una prueba desactivada en Mac.

El cruce completo del boletín va en la nota `20261209-0043-…`.
