#!/usr/bin/env python3
"""Cada integrity de las páginas es el del fichero del repositorio y ?v= está al día: python3 -B prueba.py"""
import base64, hashlib, pathlib, re, subprocess, sys

RAIZ = pathlib.Path(__file__).resolve().parent
vistos = 0
for pagina in RAIZ.rglob("*.html"):
    for etiqueta in re.findall(r"<(?:script|link)\b[^>]*\bintegrity=[^>]*>", pagina.read_text()):
        ruta = re.search(r'(?:src|href)="([^"?]+)', etiqueta).group(1)
        datos = (pagina.parent / ruta).read_bytes()
        bueno = "sha384-" + base64.b64encode(hashlib.sha384(datos).digest()).decode()
        assert f'integrity="{bueno}"' in etiqueta, f"{pagina.name}: integrity de {ruta} desfasado; ejecuta versionar.py"
        vistos += 1
assert vistos, "no se ha mirado ningún integrity"
subprocess.run([sys.executable, "-B", str(RAIZ / "versionar.py"), "--comprobar"], check=True)
print(f"TODO BIEN ({vistos} integrity)")
