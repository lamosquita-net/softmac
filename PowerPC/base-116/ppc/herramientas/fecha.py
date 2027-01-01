"""Fecha de compilación para GN (compute_build_timestamp): las 0:00 UTC de hoy.

La de Chromium sale del último commit del árbol, que aquí es de 2023. A las diez semanas de esa fecha, la red deja de aplicar
las listas de seguridad que lleva dentro (HSTS y claves fijadas) y net_unittests no arranca.
"""
import time
print(int(time.time()) // 86400 * 86400)
