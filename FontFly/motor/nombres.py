"""Familia y estilo de una fuente antigua, para que salga bien colocada en los menús de hoy."""
import re

PESOS = [('extralight', 200), ('ultralight', 200), ('thin', 100), ('hairline', 100), ('semilight', 350), ('light', 300), ('book', 400),
         ('medium', 500), ('semibold', 600), ('demibold', 600), ('demi', 600), ('extrabold', 800), ('ultrabold', 800), ('extrablack', 950),
         ('ultra', 900), ('black', 900), ('heavy', 850), ('bold', 700)]
NORMALES = {'', 'regular', 'roman', 'normal', 'plain'}


def separar(s):
    """BoldItalic -> Bold Italic"""
    return re.sub(r'(?<=[a-z0-9])(?=[A-Z])', ' ', s.replace('_', ' ').replace('-', ' ')).strip()


def nombre_ps(s):
    """Un nombre PostScript no admite espacios ni algunos signos, y no pasa de 63 caracteres."""
    return re.sub(r'[^!-~]|[\[\](){}<>/%]', '', s)[:63] or 'SinNombre'


def nombrar(ps, info, fam_maleta=None, bits=0):
    """-> dict(familia, estilo, peso, cursiva, negra)"""
    limpio = lambda k: ' '.join(str(info.get(k) or '').split())
    fam, full = limpio('FamilyName'), limpio('FullName')
    if not fam: fam = ' '.join((fam_maleta or '').split()) or separar(ps.split('-')[0])
    pegado = lambda s: re.sub(r'[\s_-]', '', s).lower()
    resto = ''
    if full and pegado(full).startswith(pegado(fam)):
        i = n = 0
        while n < len(pegado(fam)): n += bool(pegado(full[i])); i += 1
        resto = full[i:]
    if not resto.strip(' -') and '-' in ps: resto = separar(ps.split('-', 1)[1])
    if not resto.strip(' -') and pegado(ps).startswith(pegado(fam)): resto = separar(ps[len(pegado(fam)):]) if ' ' not in ps else ''
    if not resto.strip(' -') and pegado(limpio('Weight')) not in NORMALES | {'medium', 'book'}: resto = limpio('Weight')
    if not resto.strip(' -') and '-' not in ps and not pegado(ps).startswith(pegado(fam)) and pegado(full) in ('', pegado(fam)): fam = separar(ps)
    if not resto.strip(' -') and (m := re.match(r'(.+?[a-z0-9])\s?((?:Extra|Semi|Demi|Ultra)?\s?(?:Bold|Light|Black|Heavy|Medium|Book)?\s?(?:Italic|Ital|Oblique|Obl)?)$', fam)) and m[2]:
        fam = m[1]; resto = separar(re.sub(r'Obl$', 'Oblique', re.sub(r'Ital$', 'Italic', m[2])))        # «FastLaneBold» -> FastLane Bold
    resto = ' '.join(resto.replace('-', ' ').split())
    try: angulo = float(info.get('ItalicAngle') or 0)
    except (TypeError, ValueError): angulo = 0
    p = pegado(resto)
    cursiva = bool(re.search(r'ital|obli|slant|kursiv', p)) or p in ('it', 'obl') or (not p and bool(bits & 2)) or (abs(angulo) > 1 and bool(bits & 2))
    if not resto and bits & 1: resto = 'Bold'
    if cursiva and not re.search(r'ital|obli|slant|kursiv|\bit\b|\bobl\b', resto.lower()): resto = (resto + ' Italic').strip()
    if pegado(resto) in NORMALES: resto = 'Regular'
    peso = next((v for k, v in PESOS if k in pegado(resto)), 400)
    return dict(familia=fam, estilo=resto, peso=peso, cursiva=cursiva, negra=pegado(resto) in ('bold', 'bolditalic', 'boldoblique'))


def tabla_de_nombres(n, ps):
    """Los programas antiguos solo entienden cuatro estilos por familia; los nuevos leen los nombres 16 y 17."""
    e = n['estilo'].replace('Oblique', 'Italic')
    if e in ('Regular', 'Bold', 'Italic', 'Bold Italic'):
        d = dict(familyName=n['familia'], styleName=e)
        if e != n['estilo']: d.update(typographicFamily=n['familia'], typographicSubfamily=n['estilo'])
    else:
        sin = re.sub(r'\s*\b(Italic|Oblique|Ital|It|Obl)\b', '', n['estilo']).strip() if n['cursiva'] else n['estilo']
        d = dict(familyName=f"{n['familia']} {sin}".strip(), styleName='Italic' if n['cursiva'] else 'Regular',
                 typographicFamily=n['familia'], typographicSubfamily=n['estilo'])
    full = n['familia'] if n['estilo'] == 'Regular' else f"{n['familia']} {n['estilo']}"
    d.update(uniqueFontIdentifier=ps, fullName=full, psName=ps, version='Version 1.000')
    return d
