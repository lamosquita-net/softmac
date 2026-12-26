"""Pruebas del comparador local de ADN en bruto, con datos inventados y sin red."""
import gzip
import math
import os
from pathlib import Path
import random
import socket
import tempfile
import time
import zipfile

# Bloqueamos la red por completo durante todas las pruebas.
def _sin_red(*a, **k):
    raise AssertionError("intento de usar la red")


socket.socket.connect = _sin_red
socket.getaddrinfo = _sin_red

import comparar as C
import comparar_mapa as M

ok = 0


def es(que, a, b):
    global ok
    assert a == b, f"{que}: {a!r} en vez de {b!r}"
    ok += 1


def cierto(que, cond, detalle=""):
    global ok
    assert cond, f"{que}" + (f": {detalle}" if detalle else "")
    ok += 1


def falla(fn):
    try:
        fn()
        return ""
    except ValueError as e:
        return str(e)


ALELOS_PAR = ("A", "T")
ALELOS_POR_CROM = (("A", "G"), ("C", "T"), ("A", "C"), ("G", "T"))


def _construye_posiciones(rng, marcadores_por_cm=30):
    """Genera posiciones ordenadas (crom, pos_bp, cm, a_ref, a_alt) sobre GRCh37."""
    mapa = []
    for crom in range(1, 23):
        pts = M.PUNTOS[crom]
        ini_bp, fin_bp = pts[0][0] + 100_000, pts[-1][0] - 100_000
        largo_cm = M.total_cm(crom)
        n = max(650, int(round(largo_cm * marcadores_por_cm)))
        paso = (fin_bp - ini_bp) / n
        # Evitamos posiciones repetidas repartiendo con un pequeño desplazamiento aleatorio.
        lista = []
        par_alelos = ALELOS_POR_CROM[crom % len(ALELOS_POR_CROM)]
        for i in range(n):
            bp = int(ini_bp + i * paso + rng.uniform(0, paso * 0.4))
            cm = M.posicion_a_cm(crom, bp)
            lista.append((bp, cm, par_alelos[0], par_alelos[1]))
        mapa.append((crom, lista))
    return mapa


def _persona_aleatoria(rng, mapa):
    """Genera dos haplotipos independientes (alelo1, alelo2) con MAF ~0.5 (realista y exigente)."""
    hap1 = {}
    hap2 = {}
    for crom, lista in mapa:
        h1 = [a if rng.random() < 0.5 else b for _, _, a, b in lista]
        h2 = [a if rng.random() < 0.5 else b for _, _, a, b in lista]
        hap1[crom] = h1
        hap2[crom] = h2
    return hap1, hap2


def _meiosis(rng, mapa, hap1, hap2):
    """Simula un gameto recombinando ambos cromosomas parentales (~1 cruce cada 100 cM)."""
    gameto = {}
    for crom, lista in mapa:
        largo_cm = M.total_cm(crom)
        # Número de cruces por distribución de Poisson con media largo_cm / 100.
        lam = largo_cm / 100.0
        limite = math.exp(-lam)
        k = 0
        prod = 1.0
        while True:
            k += 1
            prod *= rng.random()
            if prod <= limite:
                n_cruces = k - 1
                break
        cm_min, cm_max = lista[0][1], lista[-1][1]
        cruces = sorted(rng.uniform(cm_min, cm_max) for _ in range(n_cruces))
        activo = rng.randint(0, 1)
        fuentes = (hap1[crom], hap2[crom])
        j = 0
        n_c = len(cruces)
        out = []
        for idx, (_, cm, _, _) in enumerate(lista):
            while j < n_c and cm >= cruces[j]:
                activo ^= 1
                j += 1
            out.append(fuentes[activo][idx])
        gameto[crom] = out
    return gameto


def _genotipos_de_haps(mapa, hap1, hap2):
    return {crom: [a + b for a, b in zip(hap1[crom], hap2[crom])] for crom, _ in mapa}


def _escribe_ancestry(ruta, mapa, genos, con_bom=False):
    cod = "utf-8-sig" if con_bom else "utf-8"
    with open(ruta, "w", encoding=cod, newline="\n") as f:
        f.write("#AncestryDNA raw data download (sintético)\n")
        f.write("rsid\tchromosome\tposition\tallele1\tallele2\n")
        n = 0
        for crom, lista in mapa:
            gs = genos[crom]
            for (bp, _, _, _), gt in zip(lista, gs):
                n += 1
                f.write(f"rs{n}\t{crom}\t{bp}\t{gt[0]}\t{gt[1]}\n")
        # Añadimos líneas no autosómicas y sin llamada para comprobar que se ignoran sin fallar.
        f.write("rs900001\tX\t100000\tA\tA\n")
        f.write("rs900002\tY\t100000\tG\tG\n")
        f.write("rs900003\tMT\t100\tC\tC\n")
        f.write("rs900004\t23\t100000\tT\tT\n")
        f.write("rs900005\t0\t100000\t0\t0\n")
        f.write("rs900006\t1\t9999999\t0\t0\n")
        f.write("rs900007\t2\t9999999\tI\tI\n")
        f.write("rs900008\t3\t9999999\tD\tI\n")


def _texto_myheritage(mapa, genos):
    lineas = [
        "##fileformat=MyHeritage (sintético)",
        'RSID,CHROMOSOME,POSITION,RESULT',
    ]
    n = 0
    for crom, lista in mapa:
        gs = genos[crom]
        for (bp, _, _, _), gt in zip(lista, gs):
            n += 1
            lineas.append(f'"rs{n}","{crom}","{bp}","{gt}"')
    lineas.append('"rs990001","X","100000","AA"')
    lineas.append('"rs990002","1","500000","--"')
    lineas.append('"rs990003","2","500000","DD"')
    lineas.append('"rs990004","3","500000","NN"')
    return "\n".join(lineas) + "\n"


def _escribe_23andme(ruta, mapa, genos):
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write("# This data file generated by 23andMe (sintético)\n")
        f.write("# rsid\tchromosome\tposition\tgenotype\n")
        n = 0
        for crom, lista in mapa:
            gs = genos[crom]
            for (bp, _, _, _), gt in zip(lista, gs):
                n += 1
                f.write(f"rs{n}\t{crom}\t{bp}\t{gt}\n")
        f.write("rs980001\tXY\t100000\tAG\n")
        f.write("rs980002\tPAR\t100000\tCT\n")
        f.write("rs980003\t1\t700000\t--\n")


def _escribe_ftdna(ruta, mapa, genos, gz=False, con_bom=False):
    abrir = (
        (lambda p: gzip.open(p, "wt", encoding="utf-8-sig" if con_bom else "utf-8", newline="\n"))
        if gz
        else (lambda p: open(p, "w", encoding="utf-8-sig" if con_bom else "utf-8", newline="\n"))
    )
    with abrir(ruta) as f:
        f.write("RSID,CHROMOSOME,POSITION,RESULT\n")
        n = 0
        for crom, lista in mapa:
            gs = genos[crom]
            for (bp, _, _, _), gt in zip(lista, gs):
                n += 1
                f.write(f"rs{n},{crom},{bp},{gt}\n")
        f.write("rs970001,24,100000,AA\n")
        f.write("rs970002,25,100000,CC\n")
        f.write("rs970003,26,100000,GG\n")


def _escribe_livingdna(ruta, mapa, genos):
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write("rsid\tchr\tpos\tgenotype\n")
        n = 0
        for crom, lista in mapa:
            gs = genos[crom]
            for (bp, _, _, _), gt in zip(lista, gs):
                n += 1
                f.write(f"rs{n}\tchr{crom}\t{bp}\t{gt}\n")


# --- 0. Pruebas del mapa genético ---
suma_mapa = sum(M.total_cm(c) for c in range(1, 23))
cierto("suma mapa autosómico ~3545.2", abs(suma_mapa - 3545.2) < 0.01, str(suma_mapa))
for acro in (13, 14, 15, 21, 22):
    primero = M.PUNTOS[acro][0][0]
    es(f"acrocéntrico {acro} en 0", M.posicion_a_cm(acro, 0), 0.0)
    es(f"acrocéntrico {acro} antes del inicio", M.posicion_a_cm(acro, primero - 1_000_000), 0.0)
    es(f"acrocéntrico {acro} en el inicio", M.posicion_a_cm(acro, primero), 0.0)
for c in range(1, 23):
    ultimo_bp = M.PUNTOS[c][-1][0]
    ultimo_cm = M.total_cm(c)
    es(f"saturación GRCh38 chr{c}", M.posicion_a_cm(c, ultimo_bp + 5_000_000), ultimo_cm)
    vals = [M.posicion_a_cm(c, p) for p in range(0, ultimo_bp + 1, 5_000_000)]
    cierto(f"no negativo y creciente chr{c}", all(v >= 0 for v in vals) and vals == sorted(vals))
cierto("meseta centromérica chr1", M.posicion_a_cm(1, 128_900_000) - M.posicion_a_cm(1, 121_500_000) < 0.5)


with tempfile.TemporaryDirectory(prefix="genea-comparar-") as tmp:
    d = Path(tmp)
    rng = random.Random(20261225)
    mapa = _construye_posiciones(rng, marcadores_por_cm=30)
    total_marcadores = sum(len(lista) for _, lista in mapa)
    cierto("marcadores sintéticos suficientes", total_marcadores >= 100_000, str(total_marcadores))

    # --- 1. Gemelos / misma persona: Ancestry .txt vs MyHeritage CSV entrecomillado en .zip con BOM ---
    hap_a1, hap_a2 = _persona_aleatoria(rng, mapa)
    genos_a = _genotipos_de_haps(mapa, hap_a1, hap_a2)
    f_anc = d / "gemelo_a.txt"
    f_zip = d / "gemelo_b.zip"
    _escribe_ancestry(f_anc, mapa, genos_a)
    csv_mh = "\ufeff" + _texto_myheritage(mapa, genos_a)
    with zipfile.ZipFile(f_zip, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("__MACOSX/._myheritage.csv", b"\x00\x05\x16\x07basura")
        zf.writestr("LEEME.txt", "Archivo informativo pequeño\n")
        zf.writestr("myheritage_raw.csv", csv_mh.encode("utf-8"))

    t0 = time.time()
    r_gem = C.compara(str(f_anc), Path(f_zip))
    t_gem = time.time() - t0
    es("gemelos claves", sorted(r_gem.keys()), ["cm_total", "detalle", "tramo_mayor", "tramos"])
    es("gemelos 22 tramos", r_gem["tramos"], 22)
    cierto("gemelos cm ~3500+", 3480.0 <= r_gem["cm_total"] <= 3550.0, str(r_gem["cm_total"]))
    cierto("gemelos tramo mayor chr1", r_gem["tramo_mayor"] > 280.0, str(r_gem["tramo_mayor"]))
    es("gemelos tipos", (type(r_gem["cm_total"]), type(r_gem["tramo_mayor"]), type(r_gem["tramos"])), (float, float, int))
    es("gemelos longitud detalle", len(r_gem["detalle"]), 22)
    es("gemelos claves tramo", sorted(r_gem["detalle"][0].keys()), ["cm", "cromosoma", "fin", "inicio", "marcadores"])

    # --- 2. Madre e hija con 3 errores aislados IBS0 (23andMe vs FamilyTreeDNA) ---
    hap_p1, hap_p2 = _persona_aleatoria(rng, mapa)
    gameto_madre = _meiosis(rng, mapa, hap_a1, hap_a2)
    gameto_padre = _meiosis(rng, mapa, hap_p1, hap_p2)
    genos_hija = _genotipos_de_haps(mapa, gameto_madre, gameto_padre)
    # Inyectamos exactamente 3 errores aislados IBS0 en medio de los cromosomas 1, 5 y 12.
    inyectados = 0
    for c_err in (1, 5, 12):
        mid = len(genos_a[c_err]) // 2
        for k in range(mid, len(genos_a[c_err])):
            ga = genos_a[c_err][k]
            if ga[0] == ga[1]:
                otro = "T" if ga[0] != "T" else "A"
                genos_hija[c_err][k] = otro + otro
                inyectados += 1
                break
    es("3 errores IBS0 inyectados", inyectados, 3)

    f_madre = d / "madre_23.txt"
    f_hija = d / "hija_ftdna.csv"
    _escribe_23andme(f_madre, mapa, genos_a)
    _escribe_ftdna(f_hija, mapa, genos_hija, con_bom=True)
    t0 = time.time()
    r_mh = C.compara(f_madre, f_hija)
    t_mh = time.time() - t0
    es("madre-hija 22 tramos sin cortes", r_mh["tramos"], 22)
    cierto("madre-hija ~3450-3550 cM", 3450.0 <= r_mh["cm_total"] <= 3550.0, str(r_mh["cm_total"]))

    # --- 3. Hermanas sintéticas (recombinación independiente de padre y madre) ---
    gam_m2 = _meiosis(rng, mapa, hap_a1, hap_a2)
    gam_p2 = _meiosis(rng, mapa, hap_p1, hap_p2)
    genos_hermana2 = _genotipos_de_haps(mapa, gam_m2, gam_p2)
    f_h2 = d / "hermana2_anc.txt"
    _escribe_ancestry(f_h2, mapa, genos_hermana2)
    t0 = time.time()
    r_herm = C.compara(f_hija, f_h2)
    t_herm = time.time() - t0
    cierto("hermanas ~2300-2900 cM", 2300.0 <= r_herm["cm_total"] <= 2900.0, str(r_herm["cm_total"]))
    cierto("hermanas ~30-45 tramos", 30 <= r_herm["tramos"] <= 45, str(r_herm["tramos"]))

    # --- 4. Dos personas sin parentesco (Living DNA con chr1..chr22 vs Ancestry) ---
    hap_x1, hap_x2 = _persona_aleatoria(rng, mapa)
    genos_x = _genotipos_de_haps(mapa, hap_x1, hap_x2)
    f_x = d / "no_pariente.tsv"
    _escribe_livingdna(f_x, mapa, genos_x)
    r_no = C.compara(f_anc, f_x)
    es("no parientes 0 cM", (r_no["cm_total"], r_no["tramo_mayor"], r_no["tramos"], r_no["detalle"]), (0.0, 0.0, 0, []))

    # --- 5. Primo lejano sintético: 1 tramo conocido de ~35 cM y >800 marcadores en chr4 (.gz) ---
    hap_y1, hap_y2 = _persona_aleatoria(rng, mapa)
    lista_chr4 = dict(mapa)[4]
    cm_ini, cm_fin = 100.0, 135.0
    indices_tramo = [i for i, (_, cm, _, _) in enumerate(lista_chr4) if cm_ini <= cm <= cm_fin]
    cierto("tramo inyectado >800 marcadores", len(indices_tramo) > 800, str(len(indices_tramo)))
    for i in indices_tramo:
        # Comparten exactamente un haplotipo (HIR) en todo el tramo.
        hap_y1[4][i] = hap_a1[4][i]
    genos_y = _genotipos_de_haps(mapa, hap_y1, hap_y2)
    f_y = d / "primo_lejano.csv.gz"
    _escribe_ftdna(f_y, mapa, genos_y, gz=True, con_bom=True)
    r_pr = C.compara(f_anc, f_y)
    es("primo 1 tramo", r_pr["tramos"], 1)
    t_pr = r_pr["detalle"][0]
    es("primo en chr4", t_pr["cromosoma"], 4)
    cierto("primo ~35 cM", 33.5 <= t_pr["cm"] <= 37.5, str(t_pr["cm"]))
    cierto("primo >800 marcadores", t_pr["marcadores"] > 800, str(t_pr["marcadores"]))
    es("primo total coincide", r_pr["cm_total"], r_pr["tramo_mayor"])

    # --- 6. Ficheros inválidos y comprobación de privacidad en mensajes de error ---
    f_vacio = d / "vacio.txt"
    f_vacio.write_text("", encoding="utf-8")
    f_basura = d / "basura.txt"
    f_basura.write_text("hola esto no es ADN\nrs777777\t1\t12345\tACGT\n", encoding="utf-8")
    f_pdf = d / "falso.pdf"
    f_pdf.write_bytes(b"%PDF-1.4\n1 0 obj\n<< /Type /Catalog >>\nendobj\n")
    f_png = d / "imagen.txt"
    f_png.write_bytes(b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR")
    f_zip_vacio = d / "vacio.zip"
    with zipfile.ZipFile(f_zip_vacio, "w") as zf:
        zf.writestr("__MACOSX/._x.txt", b"nada")
    f_zip_roto = d / "roto.zip"
    f_zip_roto.write_bytes(b"PK\x03\x04esto no es un zip valido")
    f_gz_roto = d / "roto.gz"
    f_gz_roto.write_bytes(b"\x1f\x8b\x08roto")
    f_gz_falso = d / "falso.gz"
    f_gz_falso.write_text("texto sin comprimir", encoding="utf-8")
    f_corto = d / "corto.txt"
    f_corto.write_text(
        "rsid\tchromosome\tposition\tallele1\tallele2\n"
        + "".join(f"rs{i}\t1\t{i * 1000}\tA\tG\n" for i in range(1, 200)),
        encoding="utf-8",
    )
    f_lista = d / "parientes.csv"
    f_lista.write_text(
        "Match Name,Total cM shared,Percent DNA\nPersona Inventada,120.5,1.6%\n",
        encoding="utf-8",
    )

    casos_malos = [
        ("inexistente", d / "no_existe.txt"),
        ("carpeta", d),
        ("vacío", f_vacio),
        ("basura", f_basura),
        ("pdf falso", f_pdf),
        ("png camuflado", f_png),
        ("zip sin ficheros útiles", f_zip_vacio),
        ("zip roto", f_zip_roto),
        ("gz roto", f_gz_roto),
        ("gz sin comprimir", f_gz_falso),
        ("pocos marcadores", f_corto),
        ("lista de parientes", f_lista),
    ]
    for nombre, malo in casos_malos:
        msg = falla(lambda m=malo: C.compara(m, f_anc))
        cierto(f"error en {nombre}", bool(msg), "no lanzó ValueError")
        cierto(f"sin filtrar rs en {nombre}", "rs777777" not in msg and "ACGT" not in msg, msg)
        cierto(f"sin filtrar ruta en {nombre}", tmp not in msg, msg)

    # Confirmamos que no se escribió ningún fichero temporal ni copia extra.
    esperados = {
        "gemelo_a.txt", "gemelo_b.zip", "madre_23.txt", "hija_ftdna.csv",
        "hermana2_anc.txt", "no_pariente.tsv", "primo_lejano.csv.gz",
        "vacio.txt", "basura.txt", "falso.pdf", "imagen.txt", "vacio.zip",
        "roto.zip", "roto.gz", "falso.gz", "corto.txt", "parientes.csv",
    }
    es("sin copias en disco", {p.name for p in d.iterdir()}, esperados)

    print(
        f"Resultados sintéticos ({total_marcadores} marcadores): "
        f"gemelos={r_gem['cm_total']} cM/{r_gem['tramos']}t ({t_gem:.2f}s), "
        f"madre-hija={r_mh['cm_total']} cM/{r_mh['tramos']}t ({t_mh:.2f}s), "
        f"hermanas={r_herm['cm_total']} cM/{r_herm['tramos']}t ({t_herm:.2f}s), "
        f"primo={r_pr['cm_total']} cM/{r_pr['tramos']}t"
    )

print("PRUEBAS BIEN:", ok)
