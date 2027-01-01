#!/usr/bin/env python3
"""Fecha de compilación de las versiones para publicar (base::GetBuildTime()).

Chromium deja de usar la lista HSTS de fábrica 70 días después de esa fecha (TransportSecurityState::IsBuildTimely).
No es el día en que se compila: sale de build/util/LASTCHANGE.committime, la fecha de un commit. Con un commit viejo la
versión nace con parte del plazo gastado, o caducada (las 2.x llevaban la del commit de Brave 1.69.168, 11-09-2024).

Uso:
  fecha-compilacion.py poner <src> [días]   antes de gn gen: si LASTCHANGE.committime falta, tiene más de [días] (7) o
                                            está en el futuro, lo pone a las 00:00 UTC de hoy. Si vale, no lo toca.
  fecha-compilacion.py ver <out> [días]     al acabar: enseña la fecha de gen/base/generated_build_date.h y hasta cuándo
                                            vale. Con [días], falla si tiene más.

gn lee ese fichero al generar (build/timestamp.gni), así que al cambiarlo se rehace gn y se recompila lo que depende de
//base:build_time y se vuelve a enlazar. Por eso se redondea al día y no se toca mientras sea reciente: repetir gn o
compilar no recompila nada. LASTCHANGE (el commit que sale en «Revisión») no cambia.
"""
import datetime
import os
import re
import sys
import time

DIA = 86400
PLAZO_HSTS = 70  # net/http/transport_security_state.cc, IsBuildTimely()


def fecha(t):
    return datetime.datetime.fromtimestamp(t, datetime.timezone.utc).strftime('%d-%m-%Y')


def poner(src, dias):
    ruta = os.path.join(src, 'build', 'util', 'LASTCHANGE.committime')
    if not os.path.isdir(os.path.dirname(ruta)):
        sys.exit(f'fecha de compilación: no existe {os.path.dirname(ruta)}')
    ahora = int(time.time())
    try:
        with open(ruta) as f:
            actual = int(f.read())
    except (FileNotFoundError, ValueError):
        actual = None
    if actual is not None and 0 <= ahora - actual <= dias * DIA:
        print(f'Fecha de compilación: {fecha(actual)}, reciente; no se toca')
        return
    nueva = ahora - ahora % DIA
    with open(ruta + '.nuevo', 'w') as f:
        f.write(str(nueva))
    os.replace(ruta + '.nuevo', ruta)
    antes = 'no había' if actual is None else f'era {fecha(actual)}'
    print(f'Fecha de compilación: {fecha(nueva)} ({antes}); se recompila lo que depende de base/build_time')


def ver(out, dias):
    ruta = os.path.join(out, 'gen', 'base', 'generated_build_date.h')
    try:
        with open(ruta) as f:
            m = re.search(r'^#define BASE_GENERATED_BUILD_DATE_TIMESTAMP (\d+)', f.read(), re.M)
    except FileNotFoundError:
        sys.exit(f'fecha de compilación: no existe {ruta}')
    if not m:
        sys.exit(f'fecha de compilación: no entiendo {ruta}')
    t = int(m.group(1))
    edad = (time.time() - t) / DIA
    print(f'Fecha de compilación: {fecha(t)}; la lista HSTS de fábrica vale hasta el {fecha(t + PLAZO_HSTS * DIA)}')
    if dias is not None and not 0 <= edad <= dias:
        sys.exit(f'fecha de compilación: {edad:.0f} días, y para publicar el máximo es {dias}. Pon al día la fecha con '
                 '«fecha-compilacion.py poner <src>» y vuelve a hacer gn gen y compilar')


def main():
    a = sys.argv[1:]
    if len(a) not in (2, 3) or a[0] not in ('poner', 'ver') or (len(a) == 3 and not a[2].isdigit()):
        sys.exit(__doc__)
    dias = int(a[2]) if len(a) == 3 else None
    if a[0] == 'poner':
        poner(a[1], 7 if dias is None else dias)
    else:
        ver(a[1], dias)


if __name__ == '__main__':
    main()
