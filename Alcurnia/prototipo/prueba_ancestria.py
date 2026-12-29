"""Pruebas de ancestria.py y ancestria_paneles.py con paneles y ADN sintéticos, sin red."""
from array import array
import ast
import gzip
import json
from pathlib import Path
import random
import socket
import struct
import tempfile
import time
import zipfile

# Bloqueamos la red por completo durante todas las pruebas.
def _sin_red(*a, **k):
    raise AssertionError("intento de usar la red")


socket.socket.connect = _sin_red
socket.getaddrinfo = _sin_red

import ancestria as A
import ancestria_paneles as AP

ok = 0


def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1


def cierto(que, cond, detalle=""):
    global ok
    assert cond, f"{que}" + (f": {detalle}" if detalle else "")
    ok += 1


def falla(fn, exc=ValueError):
    try:
        fn()
        return ""
    except exc as e:
        return str(e)


def _foto_carpeta(carpeta: Path):
    return {
        p.name: (p.stat().st_size, p.stat().st_mtime_ns)
        for p in sorted(carpeta.iterdir())
        if p.name != "__pycache__"
    }


# Pares de alelos no ambiguos (excluyen A/T y C/G).
_PARES_NO_AMB = (
    (1, 3), (3, 1),  # A/G, G/A
    (2, 4), (4, 2),  # C/T, T/C
    (1, 2), (2, 1),  # A/C, C/A
    (3, 4), (4, 3),  # G/T, T/G
)
_NUM_A_BASE = {1: "A", 2: "C", 3: "G", 4: "T"}
_COMP_NUM = {1: 4, 2: 3, 3: 2, 4: 1}


def _crea_panel_sintetico(
    ruta: Path,
    rng: random.Random,
    n_marc: int,
    componentes: list[str],
    poblaciones: list[dict],
    antiguo: bool = False,
    bytes_comp: int = 2,
    bytes_pob: int = 1,
    min_comunes: int | None = None,
    pob_comp_idx: list[int] | None = None,
    pob_faltante_prob: list[float] | None = None,
    rsid_base: int = 1_000_000,
):
    """Genera un fichero .zip de panel sintético bien diferenciado en memoria y lo guarda en tmp."""
    k = len(componentes)
    n = len(poblaciones)
    max_c = 254 if bytes_comp == 1 else 65534
    max_p = 254 if bytes_pob == 1 else 65534
    falt_p = max_p + 1

    marcadores_meta = []
    tabla_bytes = bytearray(n_marc * 10)
    pack_m = struct.Struct("<IBIB").pack_into

    arr_comp = array("B" if bytes_comp == 1 else "H", [0] * (n_marc * k))
    arr_pob = array("B" if bytes_pob == 1 else "H", [0] * (n_marc * n))
    # Guardamos también las frecuencias reales de cada componente para generar individuos sintéticos.
    frec_comp_real = []

    for m in range(n_marc):
        rs_num = rsid_base + m
        crom = (m % 22) + 1
        pos = 1_000_000 + (m // 22) * 1000
        ref, alt = _PARES_NO_AMB[m % len(_PARES_NO_AMB)]
        par_byte = (ref << 4) | alt
        pack_m(tabla_bytes, m * 10, rs_num, crom, pos, par_byte)
        marcadores_meta.append((rs_num, crom, pos, ref, alt))

        if k > 0:
            # Cada componente tiene una frecuencia distintiva para poder recuperar mezclas con claridad.
            dom = m % k
            fila_f = []
            base_c = m * k
            for j in range(k):
                if j == dom:
                    f = rng.uniform(0.75, 0.96)
                else:
                    f = rng.uniform(0.04, 0.25)
                fila_f.append(f)
                arr_comp[base_c + j] = int(round(f * max_c))
            frec_comp_real.append(fila_f)
        else:
            # Panel antiguo sin componentes propios: asignamos un "perfil base" por marcador.
            dom = m % max(1, n)
            frec_comp_real.append([0.85 if j == dom else 0.15 for j in range(min(n, 14))])

        base_p = m * n
        for p_idx in range(n):
            if pob_faltante_prob and rng.random() < pob_faltante_prob[p_idx]:
                arr_pob[base_p + p_idx] = falt_p
                continue
            if k > 0:
                comp_j = pob_comp_idx[p_idx] if pob_comp_idx else (p_idx % k)
                base_f = frec_comp_real[m][comp_j]
                ruido = rng.uniform(-0.04, 0.04) if p_idx < k else rng.uniform(-0.10, 0.10)
            else:
                # En antiguo, cada grupo se parece a su perfil j % 14.
                perfil = p_idx % len(frec_comp_real[m])
                base_f = frec_comp_real[m][perfil]
                ruido = rng.uniform(-0.04, 0.04)
            fp = min(0.99, max(0.01, base_f + ruido))
            arr_pob[base_p + p_idx] = int(round(fp * max_p))

    cab = {
        "nombre": "Panel sintético antiguo" if antiguo else "Panel sintético actual",
        "version": "1.0-test",
        "fecha": "2026-12-29",
        "antiguo": antiguo,
        "marcadores": n_marc,
        "componentes": componentes,
        "poblaciones": poblaciones,
        "fuentes": [
            {
                "nombre": "Datos inventados",
                "version": "1.0",
                "licencia": "CC0",
                "cita": "Generado en memoria para pruebas unitarias.",
            }
        ],
    }
    if min_comunes is not None:
        cab["min_marcadores_comunes"] = min_comunes

    cab_datos = A.CABECERA_DATOS.pack(
        A.FIRMA_DATOS, A.VERSION_FORMATO, n_marc, k, n, bytes_comp, bytes_pob, 0
    )
    datos_bytes = cab_datos + bytes(tabla_bytes) + arr_comp.tobytes() + arr_pob.tobytes()

    with zipfile.ZipFile(ruta, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("cabecera.json", json.dumps(cab, ensure_ascii=False).encode("utf-8"))
        zf.writestr("datos.bin", datos_bytes)

    return marcadores_meta, frec_comp_real


def _genera_adn_desde_mezcla(rng, marcadores_meta, frec_comp_real, pesos_comp, invertir_hebra=False):
    """Simula el genotipo diploide de una persona con una mezcla conocida de componentes."""
    filas = []
    # Pesos acumulados para elegir el componente de cada copia alélica.
    acum = []
    s = 0.0
    for w in pesos_comp:
        s += w
        acum.append(s)

    def elige_comp():
        r = rng.random() * s
        for idx, lim in enumerate(acum):
            if r <= lim:
                return idx
        return len(acum) - 1

    for m, (rs_num, crom, pos, ref, alt) in enumerate(marcadores_meta):
        f_row = frec_comp_real[m]
        c1 = elige_comp()
        c2 = elige_comp()
        a1 = alt if rng.random() < f_row[c1] else ref
        a2 = alt if rng.random() < f_row[c2] else ref
        if invertir_hebra:
            a1 = _COMP_NUM[a1]
            a2 = _COMP_NUM[a2]
        filas.append((f"rs{rs_num}", crom, pos, _NUM_A_BASE[a1] + _NUM_A_BASE[a2]))
    return filas


def _escribe_adn(ruta: Path, filas, formato: str, con_bom=False):
    cod = "utf-8-sig" if con_bom else "utf-8"
    if formato == "ancestry":
        with open(ruta, "w", encoding=cod, newline="\n") as f:
            f.write("#AncestryDNA raw data (sintético)\n")
            f.write("rsid\tchromosome\tposition\tallele1\tallele2\n")
            for rsid, crom, pos, gt in filas:
                f.write(f"{rsid}\t{crom}\t{pos}\t{gt[0]}\t{gt[1]}\n")
    elif formato == "23andme":
        with open(ruta, "w", encoding=cod, newline="\n") as f:
            f.write("# This data file generated by 23andMe (sintético)\n")
            f.write("# rsid\tchromosome\tposition\tgenotype\n")
            for rsid, crom, pos, gt in filas:
                f.write(f"{rsid}\t{crom}\t{pos}\t{gt}\n")
    elif formato == "myheritage_zip":
        lineas = ["##fileformat=MyHeritage (sintético)", "RSID,CHROMOSOME,POSITION,RESULT"]
        for rsid, crom, pos, gt in filas:
            lineas.append(f'"{rsid}","{crom}","{pos}","{gt}"')
        contenido = ("\ufeff" + "\n".join(lineas) + "\n").encode("utf-8")
        with zipfile.ZipFile(ruta, "w", compression=zipfile.ZIP_DEFLATED) as zf:
            zf.writestr("__MACOSX/._raw.csv", b"\x00\x05\x16\x07")
            zf.writestr("myheritage_raw.csv", contenido)
    elif formato == "ftdna_gz":
        with gzip.open(ruta, "wt", encoding=cod, newline="\n") as f:
            f.write("RSID,CHROMOSOME,POSITION,RESULT\n")
            for rsid, crom, pos, gt in filas:
                f.write(f"{rsid},{crom},{pos},{gt}\n")
    elif formato == "livingdna":
        with open(ruta, "w", encoding=cod, newline="\n") as f:
            f.write("rsid\tchr\tpos\tgenotype\n")
            for rsid, crom, pos, gt in filas:
                f.write(f"{rsid}\tchr{crom}\t{pos}\t{gt}\n")


CARPETA = Path(__file__).resolve().parent
foto_antes = _foto_carpeta(CARPETA)

# --- 0. Auditoría estática de privacidad y catálogo ---
prohibidos = {"socket", "urllib", "http", "ftplib", "ssl", "requests"}
for nombre_py in ("ancestria.py", "ancestria_paneles.py"):
    arbol = ast.parse((CARPETA / nombre_py).read_text(encoding="utf-8"))
    for nodo in ast.walk(arbol):
        if isinstance(nodo, ast.Import):
            for alias in nodo.names:
                cierto(f"{nombre_py} sin {alias.name}", alias.name.split(".")[0] not in prohibidos)
        elif isinstance(nodo, ast.ImportFrom) and nodo.module:
            cierto(f"{nombre_py} sin from {nodo.module}", nodo.module.split(".")[0] not in prohibidos)
        elif isinstance(nodo, ast.Call) and isinstance(nodo.func, ast.Name):
            cierto(f"{nombre_py} sin print", nodo.func.id != "print")

es("catálogo 14 componentes", len(AP.COMPONENTES), 14)
es("catálogo 2 paneles", len(AP.PANELES), 2)
for p_cat in AP.PANELES:
    cierto("catálogo sin URL", "url" not in p_cat and "http" not in json.dumps(p_cat).lower())
es("obtiene_panel actual", AP.obtiene_panel("actual")["antiguo"], False)
es("obtiene_panel antiguo", AP.obtiene_panel("antiguo")["antiguo"], True)
es("obtiene_panel desconocido", AP.obtiene_panel("nada"), None)

with tempfile.TemporaryDirectory(prefix="genea-ancestria-") as tmp:
    d = Path(tmp)
    rng = random.Random(20261229)
    comps = list(AP.COMPONENTES)
    pobs_actual = [
        {"nombre": f"Población {i + 1}", "zona": f"Zona {(i % 5) + 1}"}
        for i in range(20)
    ]
    pobs_actual[0] = {"nombre": "Iberia referencia", "zona": "Europa suroccidental"}
    pobs_actual[7] = {"nombre": "África occidental ref", "zona": "África occidental"}

    pobs_antiguo = [
        {
            "nombre": f"Grupo antiguo {i + 1}",
            "zona": f"Región {(i % 4) + 1}",
            "epoca": f"Edad del Bronce, hace unos {3500 + i * 200} años",
        }
        for i in range(15)
    ]
    # El último grupo tiene 95 % de datos faltantes para comprobar el filtro de cobertura.
    falt_ant = [0.10] * 14 + [0.95]

    f_panel = d / "panel_actual_test.zip"
    meta, frec_comp = _crea_panel_sintetico(
        f_panel, rng, n_marc=12_000, componentes=comps, poblaciones=pobs_actual,
        antiguo=False, bytes_comp=2, bytes_pob=1,
        pob_comp_idx=[i if i < 14 else (i % 14) for i in range(20)],
    )
    f_ant = d / "panel_antiguo_test.zip"
    meta_ant, _ = _crea_panel_sintetico(
        f_ant, rng, n_marc=12_000, componentes=[], poblaciones=pobs_antiguo,
        antiguo=True, bytes_comp=1, bytes_pob=1,
        min_comunes=4_000, pob_faltante_prob=falt_ant,
    )

    # --- 1. Lectura rápida de cabecera panel() ---
    t0 = time.perf_counter()
    info = A.panel(f_panel)
    dt_panel_ms = (time.perf_counter() - t0) * 1000.0
    es("panel claves", sorted(info.keys()), ["antiguo", "componentes", "fecha", "fuentes", "marcadores", "nombre", "poblaciones", "version"])
    es("panel poblaciones es int", (type(info["poblaciones"]), info["poblaciones"]), (int, 20))
    es("panel antiguo False", info["antiguo"], False)
    es("panel marcadores", info["marcadores"], 12_000)
    cierto("panel rápido (< 50 ms)", dt_panel_ms < 50.0, f"{dt_panel_ms:.2f} ms")

    info_ant = A.panel(f_ant)
    es("panel antiguo True", info_ant["antiguo"], True)
    es("panel antiguo poblaciones int", info_ant["poblaciones"], 15)

    # --- 2. Persona pura de 1 sola población en varios formatos + hebra invertida ---
    pesos_pura = [1.0] + [0.0] * 13
    filas_pura = _genera_adn_desde_mezcla(rng, meta, frec_comp, pesos_pura)
    filas_pura_inv = _genera_adn_desde_mezcla(rng, meta, frec_comp, pesos_pura, invertir_hebra=True)
    # También probamos invertir exactamente los mismos genotipos de filas_pura.
    _INV = {b: _NUM_A_BASE[_COMP_NUM[i]] for i, b in _NUM_A_BASE.items()}
    filas_pura_comp = [(rs, c, p, _INV[g[0]] + _INV[g[1]]) for rs, c, p, g in filas_pura]

    f_anc = d / "pura_anc.txt"
    f_23 = d / "pura_23.txt"
    f_mh = d / "pura_mh.zip"
    f_ft = d / "pura_ft.csv.gz"
    f_ld = d / "pura_ld.tsv"
    f_inv = d / "pura_inv.txt"
    _escribe_adn(f_anc, filas_pura, "ancestry")
    _escribe_adn(f_23, filas_pura, "23andme")
    _escribe_adn(f_mh, filas_pura, "myheritage_zip")
    _escribe_adn(f_ft, filas_pura, "ftdna_gz", con_bom=True)
    _escribe_adn(f_ld, filas_pura, "livingdna")
    _escribe_adn(f_inv, filas_pura_comp, "23andme")

    r_base = A.analiza(f_anc, f_panel)
    es("analiza claves", sorted(r_base.keys()), ["antiguas", "avisos", "cercanas", "componentes", "de", "fiabilidad", "marcadores", "panel"])
    es("sin ruta_antiguo -> None", r_base["antiguas"], None)
    es("pura componente #1", r_base["componentes"][0][0], comps[0])
    cierto("pura >= 90%", r_base["componentes"][0][1] >= 90.0, str(r_base["componentes"][0]))
    es("pura suma exacta 100.0", round(sum(v for _, v in r_base["componentes"]), 1), 100.0)
    es("pura población #1", r_base["cercanas"][0]["nombre"], "Iberia referencia")
    es("pura 10 cercanas", len(r_base["cercanas"]), 10)
    es("cercanas ordenadas", [x["distancia"] for x in r_base["cercanas"]], sorted(x["distancia"] for x in r_base["cercanas"]))
    es("cercanas claves", sorted(r_base["cercanas"][0].keys()), ["distancia", "nombre", "zona"])
    es("fiabilidad baja con 12k", r_base["fiabilidad"], "baja")

    for etq, ruta_fmt in (("23andme", f_23), ("myheritage_zip", f_mh), ("ftdna_gz", f_ft), ("livingdna", f_ld), ("hebra invertida", f_inv)):
        r_fmt = A.analiza(ruta_fmt, f_panel)
        es(f"formato {etq} componentes idénticos", r_fmt["componentes"], r_base["componentes"])
        es(f"formato {etq} cercanas idénticas", r_fmt["cercanas"], r_base["cercanas"])

    # --- 3. Mezcla conocida 60 % / 40 % + panel antiguo ---
    pesos_mezcla = [0.60, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.40] + [0.0] * 6
    filas_mezcla = _genera_adn_desde_mezcla(rng, meta, frec_comp, pesos_mezcla)
    f_mez = d / "mezcla.txt"
    _escribe_adn(f_mez, filas_mezcla, "ancestry")
    r_mez = A.analiza(f_mez, f_panel, ruta_antiguo=f_ant)
    mapa_c = dict(r_mez["componentes"])
    cierto("mezcla ~60% comp 0", 54.0 <= mapa_c[comps[0]] <= 66.0, str(mapa_c[comps[0]]))
    cierto("mezcla ~40% comp 7", 34.0 <= mapa_c[comps[7]] <= 46.0, str(mapa_c[comps[7]]))
    es("mezcla suma exacta 100.0", round(sum(v for _, v in r_mez["componentes"]), 1), 100.0)
    es("antiguas 10 grupos", len(r_mez["antiguas"]), 10)
    es("antiguas claves", sorted(r_mez["antiguas"][0].keys()), ["distancia", "epoca", "nombre", "zona"])
    cierto("grupo antiguo de baja cobertura excluido", all(x["nombre"] != "Grupo antiguo 15" for x in r_mez["antiguas"]))
    es("antiguas ordenadas", [x["distancia"] for x in r_mez["antiguas"]], sorted(x["distancia"] for x in r_mez["antiguas"]))

    # --- 4. ADN válido con pocos marcadores en común (< 5.000) -> NO lanza ValueError ---
    filas_no_solapan = [(f"rs{90_000_000 + i}", (i % 22) + 1, 50_000_000 + i * 500, "AG") for i in range(12_000)]
    f_pocos = d / "pocos_comunes.txt"
    _escribe_adn(f_pocos, filas_no_solapan, "23andme")
    r_pocos = A.analiza(f_pocos, f_panel, ruta_antiguo=f_ant)
    es("pocos comunes componentes []", r_pocos["componentes"], [])
    es("pocos comunes cercanas []", r_pocos["cercanas"], [])
    es("pocos comunes antiguas []", r_pocos["antiguas"], [])
    es("pocos comunes marcadores 0", r_pocos["marcadores"], 0)
    es("pocos comunes fiabilidad baja", r_pocos["fiabilidad"], "baja")
    cierto("pocos comunes aviso claro", any("pocos marcadores" in a for a in r_pocos["avisos"]))
    cierto("pocos comunes aviso antiguo", any("ADN antiguo" in a for a in r_pocos["avisos"]))

    r_pocos_sin_ant = A.analiza(f_pocos, f_panel)
    es("pocos comunes sin ruta_antiguo -> None", r_pocos_sin_ant["antiguas"], None)

    # --- 5. callback avance y cancelación ---
    pasos = []

    def cb_ok(p):
        pasos.append(p)
        return True

    A.analiza(f_anc, f_panel, ruta_antiguo=f_ant, avance=cb_ok)
    cierto("avance registró progreso", len(pasos) >= 5, str(len(pasos)))
    es("avance empieza en 0.0", pasos[0], 0.0)
    es("avance termina en 1.0", pasos[-1], 1.0)
    cierto("avance en [0,1] y creciente", all(0.0 <= p <= 1.0 for p in pasos) and pasos == sorted(pasos))

    llamadas = []

    def cb_cancel(p):
        llamadas.append(p)
        return len(llamadas) < 3

    msg_cancel = falla(lambda: A.analiza(f_anc, f_panel, avance=cb_cancel), exc=InterruptedError)
    cierto("cancelación lanza InterruptedError", bool(msg_cancel))

    # --- 6. Errores ValueError sin filtrar rutas ni genotipos ---
    f_texto = d / "no_es_adn.txt"
    f_texto.write_text("Hola, esto es una carta normal\ncon texto y nada de rs123456\n", encoding="utf-8")
    f_pdf = d / "falso.pdf"
    f_pdf.write_bytes(b"%PDF-1.4\n1 0 obj\n<< /Type /Catalog >>\nendobj\n")
    f_vacio = d / "vacio.txt"
    f_vacio.write_text("", encoding="utf-8")
    f_corto = d / "corto.txt"
    _escribe_adn(f_corto, filas_pura[:500], "ancestry")
    f_nozip = d / "nozip.zip"
    f_nozip.write_text("esto no es un zip", encoding="utf-8")
    f_sindatos = d / "sindatos.zip"
    with zipfile.ZipFile(f_sindatos, "w") as zf:
        zf.writestr("cabecera.json", "{}")

    for etq, fn in (
        ("inexistente", lambda: A.analiza(d / "no_existe.txt", f_panel)),
        ("texto cualquiera", lambda: A.analiza(f_texto, f_panel)),
        ("pdf falso", lambda: A.analiza(f_pdf, f_panel)),
        ("vacío", lambda: A.analiza(f_vacio, f_panel)),
        ("menos de 10k SNPs", lambda: A.analiza(f_corto, f_panel)),
        ("panel no existe", lambda: A.panel(d / "no_panel.zip")),
        ("panel no zip", lambda: A.panel(f_nozip)),
        ("panel sin datos.bin", lambda: A.panel(f_sindatos)),
        ("panel antiguo como principal", lambda: A.analiza(f_anc, f_ant)),
        ("panel actual como antiguo", lambda: A.analiza(f_anc, f_panel, ruta_antiguo=f_panel)),
    ):
        msg = falla(fn, exc=ValueError)
        cierto(f"ValueError en {etq}", bool(msg), "no lanzó ValueError")
        cierto(f"sin ruta en {etq}", tmp not in msg, msg)
        cierto(f"sin rsid en {etq}", "rs123456" not in msg, msg)

    # --- 7. Prueba de rendimiento realista: 700.000 líneas vs panel 45.000 x 14 x 60 ---
    pobs_60 = [{"nombre": f"Pob {i + 1}", "zona": f"Región {(i % 6) + 1}"} for i in range(60)]
    f_panel_grande = d / "panel_50k_60p.zip"
    meta_g, frec_g = _crea_panel_sintetico(
        f_panel_grande, rng, n_marc=45_000, componentes=comps, poblaciones=pobs_60,
        antiguo=False, bytes_comp=2, bytes_pob=1, rsid_base=2_000_000,
    )
    filas_g = _genera_adn_desde_mezcla(rng, meta_g, frec_g, pesos_mezcla)
    f_700k = d / "adn_700k.txt"
    with open(f_700k, "w", encoding="utf-8", newline="\n") as f:
        f.write("#AncestryDNA raw data (sintético 700k)\n")
        f.write("rsid\tchromosome\tposition\tallele1\tallele2\n")
        for rsid, crom, pos, gt in filas_g:
            f.write(f"{rsid}\t{crom}\t{pos}\t{gt[0]}\t{gt[1]}\n")
        # Rellenamos hasta 700.000 líneas con marcadores autosómicos adicionales.
        resto = 700_000 - len(filas_g)
        bloque = "".join(f"rs{9_000_000 + i}\t1\t{10_000 + i}\tA\tG\n" for i in range(1000))
        for _ in range(resto // 1000):
            f.write(bloque)

    t0 = time.perf_counter()
    info_g = A.panel(f_panel_grande)
    dt_cab_g_ms = (time.perf_counter() - t0) * 1000.0

    t0 = time.perf_counter()
    r_700 = A.analiza(f_700k, f_panel_grande)
    dt_700 = time.perf_counter() - t0

    es("700k fiabilidad alta", r_700["fiabilidad"], "alta")
    es("700k marcadores 45000", r_700["marcadores"], 45_000)
    es("700k suma 100.0", round(sum(v for _, v in r_700["componentes"]), 1), 100.0)
    cierto("700k < 30 s en este equipo", dt_700 < 30.0, f"{dt_700:.2f} s")
    tam_mb = f_panel_grande.stat().st_size / (1024 * 1024)

foto_despues = _foto_carpeta(CARPETA)
es("sin cambios fuera de tmp", foto_despues, foto_antes)

print(
    f"Panel 45k x 14 x 60: {tam_mb:.2f} MB | cabecera panel(): {dt_cab_g_ms:.2f} ms | "
    f"700.000 líneas analiza(): {dt_700:.2f} s"
)
print("PRUEBAS BIEN:", ok)
