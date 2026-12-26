"""Árbol simplificado de haplogrupos paternos (cromosoma Y) para uso local.

Basado en la nomenclatura pública estándar ISOGG / Y-DNA Haplogroup Tree y
coordenadas humanas de referencia GRCh37 / hg19 (conocimiento científico abierto,
compatible con la licencia GPL-2 o posterior).

Cada entrada es un diccionario con:
- "nombre": etiqueta del haplogrupo (por ejemplo "R1b", "I1", "J2").
- "padre": nombre del nodo padre en el árbol, o None para la raíz virtual.
- "snps": lista de tuplas (rsid, pos_grch37, ancestral, derivado).
- "explica": explicación breve y llana en castellano.
- "fina": opcional (True en subramas finas donde conviene prudencia si solo hay 1 SNP).
"""

RAIZ = "Y"

ARBOL_Y = {
    "Y": {
        "nombre": "Y",
        "padre": None,
        "snps": [],
        "explica": "Línea paterna común a toda la humanidad (cromosoma Y).",
    },
    "A": {
        "nombre": "A",
        "padre": "Y",
        "snps": [
            ("rs3904", 21722098, "G", "C"),       # M13 (A3b2)
            ("rs2032619", 21925500, "T", "C"),    # M144 (A1b1b1)
        ],
        "explica": (
            "Conjunto de las ramas paternas más antiguas conocidas, originadas en África "
            "hace más de 150.000 años y muy raras fuera del continente africano."
        ),
    },
    "B": {
        "nombre": "B",
        "padre": "Y",
        "snps": [
            ("rs2032599", 14851554, "T", "C"),    # M181
        ],
        "explica": (
            "Linaje paterno muy antiguo originado en África subsahariana hace más de "
            "60.000 años, frecuente en poblaciones de África central y oriental."
        ),
    },
    "CT": {
        "nombre": "CT",
        "padre": "Y",
        "snps": [
            ("rs2032595", 14813991, "C", "T"),    # M168
        ],
        "explica": (
            "Gran rama paterna nacida en África hace unos 70.000 años; agrupa a la "
            "mayor parte de los varones actuales de África y de fuera de ella."
        ),
    },
    "C": {
        "nombre": "C",
        "padre": "CT",
        "snps": [
            ("rs35284970", 2734854, "C", "T"),    # M130
        ],
        "explica": (
            "Rama paterna salida de África hace unos 50.000-60.000 años; extendida por "
            "Asia, Oceanía y parte de América."
        ),
    },
    "D": {
        "nombre": "D",
        "padre": "CT",
        "snps": [
            ("rs2032602", 14954280, "T", "C"),    # M174
        ],
        "explica": (
            "Linaje paterno antiguo originado hace unos 50.000 años, característico de "
            "Japón, el Tíbet y las islas Andamán."
        ),
    },
    "E": {
        "nombre": "E",
        "padre": "CT",
        "snps": [
            ("rs9306841", 21778998, "G", "C"),    # M96
        ],
        "explica": (
            "Gran rama paterna muy diversa y extendida por África, Oriente Próximo y el "
            "Mediterráneo, con origen estimado hace unos 50.000-60.000 años."
        ),
    },
    "E-M35": {
        "nombre": "E-M35",
        "padre": "E",
        "snps": [
            ("rs375228668", 19579817, "G", "C"),  # M35 (E1b1b)
        ],
        "explica": (
            "Subrama principal de E (también llamada E1b1b), surgida en África oriental "
            "hace unos 20.000-25.000 años y muy presente en el norte de África y el sur de Europa."
        ),
        "fina": True,
    },
    "F": {
        "nombre": "F",
        "padre": "CT",
        "snps": [
            ("rs2032652", 21917313, "C", "T"),    # M89
        ],
        "explica": (
            "Rama paterna antigua surgida fuera de África hace unos 45.000-50.000 años; "
            "de ella descienden casi todas las líneas de Europa, Oriente Próximo y gran parte de Asia."
        ),
    },
    "G": {
        "nombre": "G",
        "padre": "F",
        "snps": [
            ("rs2032636", 15027529, "G", "T"),    # M201
        ],
        "explica": (
            "Linaje paterno surgido en el Cáucaso o Asia occidental hace unos 25.000-30.000 "
            "años, muy ligado a la expansión de la agricultura en Europa."
        ),
    },
    "G2a": {
        "nombre": "G2a",
        "padre": "G",
        "snps": [
            ("rs4116820", 22072097, "G", "T"),    # P287
            ("rs2740980", 14125645, "G", "A"),    # P15
        ],
        "explica": (
            "Principal rama europea de G, frecuente entre los primeros agricultores "
            "neolíticos y presente aún en el Cáucaso, los Alpes y el Mediterráneo."
        ),
        "fina": True,
    },
    "H": {
        "nombre": "H",
        "padre": "F",
        "snps": [
            ("rs2032673", 21894058, "T", "C"),    # M69
        ],
        "explica": (
            "Linaje paterno originado en el sur de Asia hace unos 30.000-40.000 años, "
            "muy frecuente en la India y en las poblaciones romaníes."
        ),
    },
    "I": {
        "nombre": "I",
        "padre": "F",
        "snps": [
            ("rs2032597", 14847792, "A", "C"),    # M170
        ],
        "explica": (
            "Rama paterna propiamente europea, asociada a antiguos cazadores-recolectores "
            "presentes en Europa desde hace más de 25.000 años."
        ),
    },
    "I1": {
        "nombre": "I1",
        "padre": "I",
        "snps": [
            ("rs9341296", 15022707, "C", "T"),    # M253
        ],
        "explica": (
            "Subrama de I muy común en el norte de Europa y Escandinavia, con una gran "
            "expansión iniciada hace unos 4.500 años."
        ),
    },
    "I2": {
        "nombre": "I2",
        "padre": "I",
        "snps": [
            ("rs17307294", 16638804, "A", "G"),   # M438 / P215
        ],
        "explica": (
            "Subrama de I extendida por Europa central, los Balcanes, Cerdeña y el "
            "suroeste europeo desde la Prehistoria."
        ),
    },
    "J": {
        "nombre": "J",
        "padre": "F",
        "snps": [
            ("rs13447352", 22749853, "A", "C"),   # M304
        ],
        "explica": (
            "Linaje paterno nacido en Oriente Próximo hace unos 30.000-40.000 años y "
            "difundido por el Mediterráneo, el Cáucaso y el norte de África."
        ),
    },
    "J1": {
        "nombre": "J1",
        "padre": "J",
        "snps": [
            ("rs9341313", 22741818, "T", "G"),    # M267
        ],
        "explica": (
            "Subrama de J muy frecuente en Oriente Próximo, la península arábiga y el "
            "Cáucaso, con presencia también en el Mediterráneo."
        ),
    },
    "J2": {
        "nombre": "J2",
        "padre": "J",
        "snps": [
            ("rs2032604", 14969634, "T", "G"),    # M172
        ],
        "explica": (
            "Subrama de J muy extendida en Anatolia, el Mediterráneo oriental, Italia "
            "y el sur de Europa, vinculada a antiguas migraciones agrícolas y marítimas."
        ),
    },
    "K": {
        "nombre": "K",
        "padre": "F",
        "snps": [
            ("rs3900", 21730257, "C", "G"),       # M9
        ],
        "explica": (
            "Gran rama paterna surgida en Asia hace unos 40.000-45.000 años; de ella "
            "proceden las ramas L, N, O, Q, R y T."
        ),
    },
    "L": {
        "nombre": "L",
        "padre": "K",
        "snps": [
            ("rs3911", 21733454, "A", "G"),       # M20
        ],
        "explica": (
            "Linaje paterno surgido en el sur o suroeste de Asia hace unos 25.000-30.000 "
            "años, presente sobre todo en la India, Pakistán e Irán."
        ),
    },
    "T": {
        "nombre": "T",
        "padre": "K",
        "snps": [
            ("rs20320", 14898163, "G", "A"),      # M184
        ],
        "explica": (
            "Linaje paterno poco frecuente surgido en Oriente Próximo hace unos "
            "25.000-30.000 años y repartido hoy en bajas frecuencias por Europa y África oriental."
        ),
    },
    "N": {
        "nombre": "N",
        "padre": "K",
        "snps": [
            ("rs9341278", 15469724, "G", "A"),    # M231
        ],
        "explica": (
            "Rama paterna nacida en Asia oriental o Siberia hace unos 20.000-30.000 años, "
            "muy común en Finlandia, los países bálticos y el norte de Eurasia."
        ),
    },
    # Nota: el marcador clásico de O (M175, rs2032678) es una deleción de 5 bases (delTTCTC),
    # por lo que no se incluye aquí como SNP simple de una letra (A/C/G/T).
    "O": {
        "nombre": "O",
        "padre": "K",
        "snps": [],
        "explica": (
            "Rama paterna mayoritaria en el este y sudeste de Asia. Su marcador clásico "
            "(M175) es una pequeña deleción que los ficheros simples de una letra no siempre reflejan."
        ),
    },
    "P": {
        "nombre": "P",
        "padre": "K",
        "snps": [
            ("rs2032631", 21867787, "G", "A"),    # M45 (P1)
        ],
        "explica": (
            "Rama paterna euroasiática originada hace unos 30.000 años; es la antecesora "
            "directa de los haplogrupos Q y R."
        ),
    },
    "Q": {
        "nombre": "Q",
        "padre": "P",
        "snps": [
            ("rs8179021", 15018582, "C", "T"),    # M242
        ],
        "explica": (
            "Linaje paterno surgido en Asia central o Siberia hace unos 20.000-30.000 años; "
            "es el principal linaje paterno entre los pueblos indígenas de América."
        ),
    },
    "R": {
        "nombre": "R",
        "padre": "P",
        "snps": [
            ("rs2032658", 15581983, "A", "G"),    # M207
        ],
        "explica": (
            "Gran rama paterna surgida en Eurasia hace unos 25.000-30.000 años; es la "
            "familia paterna más frecuente en Europa y Asia central."
        ),
    },
    "R1": {
        "nombre": "R1",
        "padre": "R",
        "snps": [
            ("rs2032624", 15026424, "A", "C"),    # M173
        ],
        "explica": (
            "Subrama principal de R nacida hace unos 22.000-25.000 años, madre de las dos "
            "grandes líneas europeas: R1a y R1b."
        ),
    },
    "R1a": {
        "nombre": "R1a",
        "padre": "R1",
        "snps": [
            ("rs17250535", 23473201, "T", "G"),   # M420
            ("rs2020857", 15030752, "C", "T"),    # M198
        ],
        "explica": (
            "Gran rama paterna muy frecuente en Europa oriental, Escandinavia y el sur de "
            "Asia, ligada a expansiones desde las estepas euroasiáticas."
        ),
    },
    "R1b": {
        "nombre": "R1b",
        "padre": "R1",
        "snps": [
            ("rs9786184", 2887824, "C", "A"),     # M343
            ("rs9786153", 22739367, "T", "C"),    # M269
        ],
        "explica": (
            "El linaje paterno más frecuente en Europa occidental (incluyendo la península "
            "ibérica), muy expandido durante la Edad del Bronce."
        ),
    },
    "R1b-U106": {
        "nombre": "R1b-U106",
        "padre": "R1b",
        "snps": [
            ("rs16981293", 13474845, "C", "T"),   # U106 / S21
        ],
        "explica": (
            "Subrama de R1b asociada sobre todo al norte de Europa, el mar del Norte y "
            "las antiguas poblaciones germánicas (unos 4.500 años)."
        ),
        "fina": True,
    },
    "R1b-P312": {
        "nombre": "R1b-P312",
        "padre": "R1b",
        "snps": [
            ("rs34276300", 22157311, "C", "A"),   # P312 / S116
        ],
        "explica": (
            "Gran subrama atlántica y occidental de R1b (unos 4.500 años), antecesora "
            "directa de DF27, U152 y L21."
        ),
        "fina": True,
    },
    "R1b-DF27": {
        "nombre": "R1b-DF27",
        "padre": "R1b-P312",
        "snps": [
            (None, 21380200, "G", "A"),           # DF27
        ],
        "explica": (
            "Subrama de R1b-P312 muy característica de la península ibérica y el suroeste "
            "de Francia, surgida hace unos 4.000-4.500 años."
        ),
        "fina": True,
    },
    "R1b-U152": {
        "nombre": "R1b-U152",
        "padre": "R1b-P312",
        "snps": [
            ("rs1236440", 15333149, "C", "T"),    # U152 / S28
        ],
        "explica": (
            "Subrama alpina e italiana de R1b-P312 (unos 4.000-4.500 años), extendida "
            "por el norte de Italia, Suiza, Francia y el centro de Europa."
        ),
        "fina": True,
    },
    "R1b-L21": {
        "nombre": "R1b-L21",
        "padre": "R1b-P312",
        "snps": [
            ("rs11799226", 15654428, "C", "G"),   # L21 / S145
        ],
        "explica": (
            "Subrama atlántica de R1b-P312 (unos 4.000-4.500 años), muy frecuente en "
            "Irlanda, Gran Bretaña, Bretaña y la fachada atlántica europea."
        ),
        "fina": True,
    },
}
