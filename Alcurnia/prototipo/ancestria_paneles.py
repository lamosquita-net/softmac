"""Catálogo estático de paneles de ancestría de Alcurnia y componentes de referencia.

Solo biblioteca estándar, sin red, sin URLs de descarga y sin estado mutable.
Los tamaños y huellas SHA-256 definitivos se rellenarán en la Fase 3 al construir
los paneles reales con fuentes científicas abiertas verificadas.
"""

# 14 componentes globales con nombres geográficos claros y neutros en castellano.
COMPONENTES = (
    "Europa occidental y suroeste",
    "Europa del norte y báltica",
    "Europa central y oriental",
    "Mediterráneo e Italia",
    "Norte de África",
    "Oriente Próximo y Arabia",
    "Cáucaso y Asia suroccidental",
    "África occidental y central",
    "África oriental",
    "África meridional",
    "Asia meridional",
    "Asia oriental",
    "Siberia y Asia central",
    "América indígena",
)

FUENTES_ACTUALES = (
    {
        "nombre": "1000 Genomes Project (IGSR)",
        "version": "Fase 3 (GRCh37)",
        "licencia": "Acceso abierto (Acuerdo de Fort Lauderdale / términos EMBL-EBI)",
        "cita": (
            "Fairley S, Lowy-Gallego E, Perry E, Flicek P (2020). Nucleic Acids Res. "
            "48(D1):D941-D947. doi:10.1093/nar/gkz836. 1000 Genomes Project Consortium "
            "(2015). Nature 526:68-74."
        ),
    },
    {
        "nombre": "HGDP (IGSR)",
        "version": "929 genomas (Bergström et al. 2020)",
        "licencia": "Acceso abierto (Acuerdo de Fort Lauderdale / términos EMBL-EBI)",
        "cita": (
            "Bergström A et al. (2020). Science 367(6484):eaay5012. "
            "doi:10.1126/science.aay5012."
        ),
    },
)

FUENTES_ANTIGUAS = (
    {
        "nombre": "Allen Ancient DNA Resource (AADR)",
        "version": "Pendiente de fijar en Fase 3 (doi:10.7910/DVN/FFIDCW)",
        "licencia": "CC0 1.0 (datos en Dataverse); CC BY 4.0 (artículo descriptivo 2024)",
        "cita": (
            "Mallick S et al. (2024). Scientific Data 11:182. "
            "Harvard Dataverse doi:10.7910/DVN/FFIDCW. Además se citan los estudios "
            "originales de cada muestra antigua recogidos en el fichero .anno."
        ),
    },
)

# Catálogo de paneles previstos (sin URLs de descarga en este módulo).
PANELES = (
    {
        "id": "actual",
        "nombre": "Poblaciones actuales del mundo",
        "version": "0.1 (pendiente de Fase 3)",
        "fichero": "panel_actual.zip",
        "tamano": None,
        "sha256": None,
        "antiguo": False,
        "incluido_de_serie": True,
        "fuentes": [dict(f) for f in FUENTES_ACTUALES],
    },
    {
        "id": "antiguo",
        "nombre": "Poblaciones antiguas (AADR)",
        "version": "0.1 (pendiente de Fase 3)",
        "fichero": "panel_antiguo.zip",
        "tamano": None,
        "sha256": None,
        "antiguo": True,
        "incluido_de_serie": False,
        "fuentes": [dict(f) for f in FUENTES_ANTIGUAS],
    },
)


def obtiene_panel(identificador: str) -> dict | None:
    """Devuelve una copia de la ficha del catálogo para 'actual' o 'antiguo', o None."""
    for p in PANELES:
        if p["id"] == identificador:
            return dict(p, fuentes=[dict(f) for f in p["fuentes"]])
    return None
