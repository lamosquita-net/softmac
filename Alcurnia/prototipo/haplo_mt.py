"""Árbol simplificado de haplogrupos maternos (ADN mitocondrial) para uso local.

Basado en la nomenclatura pública de PhyloTree Build 17 y la secuencia de referencia
rCRS (conocimiento científico abierto, compatible con la licencia GPL-2 o posterior).

Cada entrada es un diccionario con:
- "nombre": etiqueta del haplogrupo (por ejemplo "H", "U5", "K").
- "padre": nombre del nodo padre en el árbol, o None para la raíz virtual.
- "snps": lista de tuplas (rsid, pos_rcrs, ancestral, derivado).
- "explica": explicación breve y llana en castellano.

Nota: rCRS pertenece al haplogrupo H2a2a1. Las mutaciones se indican siempre en
sentido filogenético (ancestral -> derivado) sobre coordenadas rCRS.
"""

RAIZ = "MT"

ARBOL_MT = {
    "MT": {
        "nombre": "MT",
        "padre": None,
        "snps": [],
        "explica": "Línea materna común a toda la humanidad (ADN mitocondrial).",
    },
    "L0": {
        "nombre": "L0",
        "padre": "MT",
        "snps": [
            ("rs2853516", 2758, "C", "T"),
            ("rs3937033", 1048, "C", "T"),
            ("rs2853825", 9347, "A", "G"),
        ],
        "explica": (
            "Una de las ramas maternas más antiguas conocidas, originada en África "
            "oriental y meridional hace unos 150.000 años."
        ),
    },
    "L1": {
        "nombre": "L1",
        "padre": "MT",
        "snps": [
            ("rs2853517", 3666, "G", "A"),
            ("rs2853817", 7055, "A", "G"),
            ("rs2853503", 13789, "T", "C"),
            ("rs28357671", 14178, "T", "C"),
        ],
        "explica": (
            "Rama materna muy antigua originada en África central y occidental hace "
            "unos 140.000 años."
        ),
    },
    "L2": {
        "nombre": "L2",
        "padre": "MT",
        "snps": [
            ("rs2854128", 2416, "T", "C"),
            ("rs2853824", 9221, "A", "G"),
            ("rs2853488", 10115, "T", "C"),
            ("rs28359180", 13590, "G", "A"),
        ],
        "explica": (
            "Linaje materno muy extendido en África subsahariana, con origen hace "
            "unos 90.000 años y presencia también en América y Europa."
        ),
    },
    "L3": {
        "nombre": "L3",
        "padre": "MT",
        "snps": [
            ("rs2853515", 769, "G", "A"),
            ("rs2853518", 1018, "G", "A"),
            ("rs2853512", 3594, "C", "T"),
            ("rs28357668", 13650, "C", "T"),
        ],
        "explica": (
            "Rama materna nacida en África oriental hace unos 70.000 años; de ella "
            "descienden casi todas las líneas maternas de fuera de África."
        ),
    },
    "M": {
        "nombre": "M",
        "padre": "L3",
        "snps": [
            ("rs28625645", 489, "T", "C"),
            ("rs28358278", 10400, "C", "T"),
            ("rs28357681", 14783, "T", "C"),
            ("rs28357684", 15043, "G", "A"),
        ],
        "explica": (
            "Gran rama materna salida de África hace unos 60.000 años, muy frecuente "
            "en el sur y el este de Asia, así como en América (vía C y D)."
        ),
    },
    "C": {
        "nombre": "C",
        "padre": "M",
        "snps": [
            ("rs28357673", 14318, "T", "C"),
            ("rs28357687", 15487, "A", "T"),
            ("rs2853514", 16298, "T", "C"),
            ("rs2853519", 16327, "C", "T"),
        ],
        "explica": (
            "Linaje materno surgido en el noreste de Asia hace unos 30.000 años; "
            "muy común en Siberia y uno de los linajes fundadores de América."
        ),
    },
    "D": {
        "nombre": "D",
        "padre": "M",
        "snps": [
            ("rs28357984", 5178, "C", "A"),
            ("rs2853821", 3010, "G", "A"),
            ("rs28358884", 8414, "C", "T"),
            ("rs28357677", 14668, "C", "T"),
        ],
        "explica": (
            "Linaje materno extendido por Asia oriental y Siberia hace unos 35.000 años, "
            "y uno de los principales linajes maternos indígenas de América."
        ),
    },
    "N": {
        "nombre": "N",
        "padre": "L3",
        "snps": [
            ("rs2853822", 8701, "G", "A"),
            ("rs2853826", 9540, "C", "T"),
            ("rs2853829", 10873, "C", "T"),
            ("rs28357685", 15301, "A", "G"),
        ],
        "explica": (
            "Gran rama materna salida de África hace unos 60.000 años; de ella proceden "
            "la mayoría de los linajes maternos de Europa, Oriente Próximo y parte de Asia."
        ),
    },
    "A": {
        "nombre": "A",
        "padre": "N",
        "snps": [
            ("rs2853513", 663, "A", "G"),
            ("rs2853511", 1736, "A", "G"),
            ("rs28357975", 4824, "A", "G"),
            ("rs28358887", 8794, "G", "T"),
        ],
        "explica": (
            "Rama materna surgida en Asia oriental hace unos 30.000 años y muy "
            "frecuente entre los pueblos indígenas de América."
        ),
    },
    "I": {
        "nombre": "I",
        "padre": "N",
        "snps": [
            ("rs2853510", 1719, "G", "A"),
            ("rs28358276", 10034, "T", "C"),
            ("rs28357980", 199, "T", "C"),
            ("rs28357981", 204, "T", "C"),
        ],
        "explica": (
            "Linaje materno relativamente poco frecuente, surgido en Oriente Próximo "
            "o el Cáucaso hace unos 25.000 años y presente hoy en Europa."
        ),
    },
    "W": {
        "nombre": "W",
        "padre": "N",
        "snps": [
            ("rs28358882", 8251, "G", "A"),
            ("rs28358268", 8994, "G", "A"),
            ("rs2853490", 189, "A", "G"),
            ("rs2853491", 16292, "C", "T"),
        ],
        "explica": (
            "Rama materna nacida en Oriente Próximo hace unos 20.000-25.000 años y "
            "extendida hoy en baja frecuencia por Europa y el sur de Asia."
        ),
    },
    "X": {
        "nombre": "X",
        "padre": "N",
        "snps": [
            ("rs28357988", 6221, "T", "C"),
            ("rs28357989", 6371, "C", "T"),
            ("rs28357670", 13966, "A", "G"),
            ("rs28357674", 14470, "T", "C"),
        ],
        "explica": (
            "Linaje materno poco común surgido hace unos 30.000 años en Asia occidental; "
            "se encuentra en Europa, Oriente Próximo y el noreste de América."
        ),
    },
    "R": {
        "nombre": "R",
        "padre": "N",
        "snps": [
            ("rs2854122", 12705, "T", "C"),
            ("rs2853820", 16223, "T", "C"),
        ],
        "explica": (
            "Gran rama materna descendiente de N, surgida en Asia occidental hace unos "
            "55.000-60.000 años; agrupa la mayor parte de los linajes europeos."
        ),
    },
    "B": {
        "nombre": "B",
        "padre": "R",
        "snps": [
            ("rs2853506", 16189, "T", "C"),
            ("rs2853507", 16217, "T", "C"),
        ],
        "explica": (
            "Linaje materno nacido en Asia oriental hace unos 50.000 años, muy presente "
            "en Oceanía, el sudeste asiático y los pueblos indígenas de América."
        ),
    },
    "U": {
        "nombre": "U",
        "padre": "R",
        "snps": [
            ("rs2853499", 12308, "A", "G"),
            ("rs2853500", 12372, "G", "A"),
            ("rs2853493", 11467, "A", "G"),
        ],
        "explica": (
            "Rama materna muy antigua originada en Asia occidental hace unos 50.000 años; "
            "frecuente entre los primeros cazadores-recolectores de Europa."
        ),
    },
    "U5": {
        "nombre": "U5",
        "padre": "U",
        "snps": [
            ("rs2853509", 3197, "T", "C"),
            ("rs2853823", 9477, "G", "A"),
            ("rs28359179", 13617, "T", "C"),
            ("rs2853520", 16270, "C", "T"),
        ],
        "explica": (
            "Subrama europea muy antigua (unos 30.000 años), típica de los "
            "cazadores-recolectores de Europa y frecuente aún en el norte europeo."
        ),
    },
    "U6": {
        "nombre": "U6",
        "padre": "U",
        "snps": [
            ("rs2853508", 3348, "A", "G"),
            ("rs2853521", 16172, "T", "C"),
            ("rs2853522", 16219, "A", "G"),
        ],
        "explica": (
            "Rama materna surgida hace unos 30.000 años y asociada al norte de África, "
            "con presencia notable en Canarias y la península ibérica."
        ),
    },
    "K": {
        "nombre": "K",
        "padre": "U",
        "snps": [
            ("rs2853487", 10550, "A", "G"),
            ("rs2853494", 11299, "T", "C"),
            ("rs28357680", 14798, "T", "C"),
            ("rs2853523", 16224, "T", "C"),
        ],
        "explica": (
            "Subrama de U surgida en Oriente Próximo hace unos 30.000 años; muy común "
            "hoy en toda Europa, especialmente en el oeste y en poblaciones judías asquenazíes."
        ),
    },
    "J": {
        "nombre": "J",
        "padre": "R",
        "snps": [
            ("rs2853827", 4216, "T", "C"),
            ("rs28359175", 13708, "G", "A"),
            ("rs2853492", 11251, "A", "G"),
            ("rs28358875", 295, "C", "T"),
        ],
        "explica": (
            "Linaje materno nacido en Oriente Próximo hace unos 40.000 años y difundido "
            "por Europa con la llegada de la agricultura neolítica."
        ),
    },
    "T": {
        "nombre": "T",
        "padre": "R",
        "snps": [
            ("rs2853827", 4216, "T", "C"),
            ("rs2853492", 11251, "A", "G"),
            ("rs28358886", 8697, "G", "A"),
            ("rs28358280", 10463, "T", "C"),
            ("rs2853501", 13368, "G", "A"),
        ],
        "explica": (
            "Rama materna hermana de J, originada en Oriente Próximo hace unos 25.000-30.000 "
            "años y hoy muy habitual en toda Europa y el Mediterráneo."
        ),
    },
    "HV": {
        "nombre": "HV",
        "padre": "R",
        "snps": [
            ("rs2853504", 14766, "T", "C"),
            ("rs2853495", 11719, "A", "G"),
            ("rs3087274", 73, "G", "A"),
        ],
        "explica": (
            "Rama materna originada en Oriente Próximo o el Cáucaso hace unos 25.000-30.000 "
            "años; es la antecesora directa de los linajes H y V."
        ),
    },
    "H": {
        "nombre": "H",
        "padre": "HV",
        "snps": [
            ("rs2854121", 2706, "G", "A"),
            ("rs2854123", 7028, "T", "C"),
        ],
        "explica": (
            "El linaje materno más común en Europa (alrededor del 40 % de la población). "
            "Surgió en Oriente Próximo hace unos 20.000-25.000 años y se expandió tras la "
            "última glaciación."
        ),
    },
    "V": {
        "nombre": "V",
        "padre": "HV",
        "snps": [
            ("rs2854126", 4580, "G", "A"),
            ("rs2854127", 72, "T", "C"),
            ("rs2853514", 16298, "T", "C"),
        ],
        "explica": (
            "Rama materna surgida hace unos 15.000 años en el suroeste de Europa, con "
            "especial frecuencia en la cornisa cantábrica, el oeste europeo y Escandinavia."
        ),
    },
}
