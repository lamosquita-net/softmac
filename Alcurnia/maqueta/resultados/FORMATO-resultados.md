# Qué espera la ventana de Alcurnia del módulo de cálculo

Este papel solo dice **qué datos tienen que llegar a la ventana y con qué nombre**.
Cómo se calculan es cosa del módulo: aquí no se dice nada de eso.

## Lo más sencillo: no cambiar lo que ya hay

La ventana ya está enchufada a tres funciones y pueden seguir igual:

- `ancestria.analiza(ruta_adn, ruta_panel, ruta_antiguo=None, avance=None)`
- `haplo.haplogrupos(ruta_adn)`
- `comparar.compara(ruta_a, ruta_b)`

Para pintar las pantallas nuevas hacen falta **unos pocos datos más**, todos opcionales.
Si alguno no llega, la ventana enseña lo que tenga y no falla.

## Datos nuevos que pide la pantalla

| Dónde | Nombre | Qué es | Ejemplo |
|---|---|---|---|
| cada población de `cercanas` y de `antiguas` | `parecido` | número entero de 0 a 100; 100 es «igual». La ventana no convierte la distancia por su cuenta | `96` |
| cada población de `antiguas` | `hace` | años de antigüedad, en número, para colocarla en la línea del tiempo | `2300` |
| grupo paterno y grupo materno | `camino` | lista de ramas, de la más antigua a la más reciente | `["R", "R1b", "P312", "DF27"]` |
| grupo paterno y grupo materno | `donde` | una frase corta y llana sobre dónde es corriente (puede faltar) | `"Muy corriente en la Península Ibérica"` |
| `avance` | segundo dato | el nombre del paso, además de la parte hecha: `avance(0.64, "Orígenes de hoy")` | |

Lo que ya llega y se sigue usando tal cual: `componentes` (nombre y porcentaje), `cercanas`
(nombre, zona), `antiguas` (nombre, zona, época), `marcadores`, `fiabilidad`, `avisos`, `panel`
(nombre y versión), y de los grupos el nombre y la seguridad (`alta`, `media`, `baja`).

## Si el módulo prefiere dar un fichero en vez de funciones

Vale igual un fichero `resultados.json` (UTF-8), escrito en la carpeta que la ventana le diga.
Nunca lleva el ADN: solo los resultados.

```json
{
  "formato": "alcurnia-resultados",
  "version": 1,
  "marcadores": 612304,
  "fiabilidad": "alta",
  "avisos": [],
  "panel": {"nombre": "Panel actual", "version": "1.0", "fecha": "2026-12-31"},
  "origenes": [
    {"nombre": "Península Ibérica", "pct": 58.0}
  ],
  "cercanas": [
    {"nombre": "Aragón", "zona": "España", "parecido": 96}
  ],
  "antiguas": [
    {"nombre": "Íberos, Edad del Hierro", "zona": "Península Ibérica",
     "epoca": "Edad del Hierro", "hace": 2300, "parecido": 92}
  ],
  "paterno": {"grupo": "R-DF27", "camino": ["R", "R1b", "P312", "DF27"],
              "seguridad": "alta", "donde": ""},
  "materno": {"grupo": "H1e", "camino": ["H", "H1", "H1e"],
              "seguridad": "media", "donde": ""}
}
```

Reglas:

- Los porcentajes de `origenes` suman 100 (con un decimal como mucho).
- Lo que no se pueda sacar va como `null` (por ejemplo `paterno` en una mujer) y la razón, en `avisos`.
- Los textos, en castellano llano: salen en pantalla tal cual.
- Los nombres de zonas y poblaciones, siempre los mismos de una versión a otra: la ventana da el color por el nombre.
- Los ejemplos de este papel son inventados.

## Los paneles

Dos ficheros dentro de la aplicación, en `prototipo/paneles/`: `panel_actual.zip` y `panel_antiguo.zip`,
con el formato que ya lee `ancestria.panel()`. La versión, sin espacios ni barras (por ejemplo `1.0`).
