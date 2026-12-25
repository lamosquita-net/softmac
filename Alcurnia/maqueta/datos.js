/* Familia, lugares y documentos INVENTADOS. No corresponden a nadie real. */
'use strict';

const HOY = 2026;
const CASA = 'clara'; // la persona desde la que se cuentan los parentescos y las ramas

const RAMAS = {
  V: { nombre: 'Valdorre', raiz: 'julian' },
  B: { nombre: 'Bremosa', raiz: 'rosa' },
  Q: { nombre: 'Quintelar', raiz: 'mateo' },
  L: { nombre: 'Landas', raiz: 'ines' },
};

// id: [nombre, apellidos, sexo, nace, lugar, muere, lugar, padre, madre, oficio]
const _P = {
  ramon:   ['Ramón', 'Valdorre Mesía', 'h', 1834, 'Valdehoyo', 1899, 'Valdehoyo', null, null, 'Labrador'],
  josefa:  ['Josefa', 'Cendra Olmar', 'm', 1840, 'Valdehoyo', 1907, 'Valdehoyo', null, null, 'Hilandera'],
  tomas:   ['Tomás', 'Valdorre Cendra', 'h', 1866, 'Valdehoyo', 1931, 'Puertoclaro', 'ramon', 'josefa', 'Carpintero de ribera'],
  mercedes:['Mercedes', 'Ostal Viñé', 'm', 1871, 'Puertoclaro', 1944, 'Puertoclaro', null, null, 'Redera'],
  bruno:   ['Bruno', 'Bremosa Alcor', 'h', 1874, 'Montelún', 1939, 'Montelún', null, null, 'Maestro'],
  pilar:   ['Pilar', 'Tejal Soto', 'm', 1879, 'Montelún', 1962, 'Puertoclaro', null, null, 'Modista'],
  esteban: ['Esteban', 'Quintelar Mours', 'h', 1869, 'San Telmo de la Ría', 1918, 'San Telmo de la Ría', null, null, 'Farero'],
  luisa:   ['Luisa', 'Roncal Bayón', 'm', 1876, 'San Telmo de la Ría', 1953, 'Puertoclaro', null, null, 'Partera'],
  gabriel: ['Gabriel', 'Landas Orduz', 'h', 1878, 'Villa Arenal', 1949, 'Villa Arenal', null, null, 'Impresor'],
  amparo:  ['Amparo', 'Perúel', 'm', 1884, '', null, '', null, null, ''],
  julian:  ['Julián', 'Valdorre Ostal', 'h', 1898, 'Puertoclaro', 1971, 'Puertoclaro', 'tomas', 'mercedes', 'Constructor de barcas'],
  rosa:    ['Rosa', 'Bremosa Tejal', 'm', 1903, 'Montelún', 1988, 'Puertoclaro', 'bruno', 'pilar', 'Maestra'],
  mateo:   ['Mateo', 'Quintelar Roncal', 'h', 1901, 'San Telmo de la Ría', 1979, 'Puertoclaro', 'esteban', 'luisa', 'Radiotelegrafista'],
  ines:    ['Inés', 'Landas Perúel', 'm', 1907, 'Villa Arenal', 1996, 'Puertoclaro', 'gabriel', 'amparo', 'Encuadernadora'],
  teresa:  ['Teresa', 'Valdorre Bremosa', 'm', 1926, 'Puertoclaro', 2015, 'Montelún', 'julian', 'rosa', 'Enfermera'],
  andres:  ['Andrés', 'Valdorre Bremosa', 'h', 1929, 'Puertoclaro', 2004, 'Puertoclaro', 'julian', 'rosa', 'Delineante naval'],
  elvira:  ['Elvira', 'Quintelar Landas', 'm', 1932, 'Puertoclaro', 2019, 'Puertoclaro', 'mateo', 'ines', 'Fotógrafa'],
  lucas:   ['Lucas', 'Quintelar Landas', 'h', 1935, 'Puertoclaro', 2021, 'Villa Arenal', 'mateo', 'ines', 'Tipógrafo'],
  jaime:   ['Jaime', 'Valdorre Quintelar', 'h', 1955, 'Puertoclaro', null, '', 'andres', 'elvira', 'Marino mercante'],
  clara:   ['Clara', 'Valdorre Quintelar', 'm', 1958, 'Puertoclaro', null, '', 'andres', 'elvira', 'Archivera'],
  nuria:   ['Nuria', 'Valdorre Quintelar', 'm', 1963, 'Puertoclaro', null, '', 'andres', 'elvira', 'Bióloga'],
  martin:  ['Martín', 'Escarpa Dueñal', 'h', 1955, 'Villa Arenal', null, '', null, null, 'Músico'],
  oscar:   ['Óscar', 'Valdorre Lindes', 'h', 1984, 'Puertoclaro', null, '', 'jaime', null, 'Cocinero'],
  irene:   ['Irene', 'Escarpa Valdorre', 'm', 1983, 'Puertoclaro', null, '', 'martin', 'clara', 'Arquitecta'],
  hugo:    ['Hugo', 'Escarpa Valdorre', 'h', 1986, 'Puertoclaro', null, '', 'martin', 'clara', 'Profesor'],
  pablo:   ['Pablo', 'Serrel Abadal', 'h', 1981, 'Montelún', null, '', null, null, 'Médico'],
  leo:     ['Leo', 'Serrel Escarpa', 'h', 2012, 'Montelún', null, '', 'pablo', 'irene', ''],
  vera:    ['Vera', 'Serrel Escarpa', 'm', 2015, 'Montelún', null, '', 'pablo', 'irene', ''],
};

const PERSONAS = {};
for (const [id, d] of Object.entries(_P)) {
  const [nombre, apellidos, sexo, nace, lugarN, muere, lugarM, padre, madre, oficio] = d;
  PERSONAS[id] = { id, nombre, apellidos, sexo, nace, lugarN, muere, lugarM, padre, madre, oficio };
}

// [él, ella, año, lugar, id de la prueba]
const BODAS = [
  ['ramon', 'josefa', 1862, 'Valdehoyo', null],
  ['tomas', 'mercedes', 1895, 'Puertoclaro', 'd2'],
  ['bruno', 'pilar', 1900, 'Montelún', null],
  ['esteban', 'luisa', 1898, 'San Telmo de la Ría', null],
  ['gabriel', 'amparo', 1905, 'Villa Arenal', null],
  ['julian', 'rosa', 1924, 'Puertoclaro', 'f3'],
  ['mateo', 'ines', 1930, 'Villa Arenal', 'd5'],
  ['andres', 'elvira', 1953, 'Puertoclaro', 'f5'],
  ['martin', 'clara', 1981, 'Puertoclaro', 'f8'],
  ['pablo', 'irene', 2010, 'Montelún', null],
];

// Hechos sueltos: [año, título, lugar, detalle, prueba]
const HECHOS = {
  tomas:   [[1889, 'Se muda a la costa', 'Puertoclaro', 'Deja el campo y entra de aprendiz en un taller de barcas.', null], [1902, 'Abre taller propio', 'Puertoclaro', 'Tres operarios el primer año.', 'd3']],
  bruno:   [[1899, 'Plaza de maestro', 'Montelún', 'Escuela de niños, 41 alumnos.', null]],
  esteban: [[1894, 'Destinado al faro', 'San Telmo de la Ría', 'Vive en el propio faro hasta su muerte.', null]],
  julian:  [[1921, 'Vuelve del servicio militar', 'Puertoclaro', '', null], [1934, 'Bota la «Mercedes II»', 'Puertoclaro', 'La barca lleva el nombre de su madre.', 'f2']],
  mateo:   [[1922, 'Embarca como radiotelegrafista', 'San Telmo de la Ría', 'Ruta de cabotaje, cuatro años.', 'd4']],
  rosa:    [[1923, 'Primera escuela', 'Puertoclaro', '', null]],
  elvira:  [[1951, 'Compra su primera cámara', 'Puertoclaro', 'La mayoría de las fotos de la familia son suyas.', 'd6'], [1968, 'Abre estudio de fotografía', 'Puertoclaro', 'Calle del Muelle, 14.', 'f6']],
  andres:  [[1947, 'Entra en el astillero', 'Puertoclaro', 'Empieza de aprendiz con 18 años.', null], [1994, 'Se jubila', 'Puertoclaro', '', null]],
  clara:   [[1976, 'Estudia Historia', 'Montelún', '', null], [1984, 'Archivera municipal', 'Puertoclaro', '', null]],
  lucas:   [[1960, 'Hereda la imprenta', 'Villa Arenal', 'La había fundado su abuelo Gabriel.', null]],
};

const NOTAS = {
  elvira: 'Revelaba en la despensa. En casa se decía que el año se medía en carretes, no en meses.',
  tomas: 'Hay dos versiones de por qué dejó Valdehoyo: una sequía o una discusión con su hermano. Falta comprobarlo.',
  amparo: 'Solo aparece en la partida de matrimonio de su hija Inés. No se conoce su segundo apellido ni dónde nació.',
  clara: 'Empezó este árbol en 1998 con las cajas de fotos de su madre.',
  julian: 'Firmaba las barcas con una estrella pequeña bajo la proa.',
};

// Pruebas de nacimiento y defunción que sí tenemos
const PRUEBAS = { tomas: { n: 'd1' }, julian: { n: 'd2' }, mateo: { n: 'd4' }, ines: { n: 'd5' } };

/* Fotos y documentos. "gente": quién sale y dónde (x, y del centro de la cara, en una lámina de 600 × 400). */
const MEDIOS = [
  { id: 'd1', tipo: 'doc', forma: 'partida', anio: 1866, titulo: 'Partida de nacimiento de Tomás', lugar: 'Valdehoyo', de: ['tomas', 'ramon', 'josefa'],
    texto: 'En la villa de Valdehoyo, a nueve de marzo de mil ochocientos sesenta y seis, se presenta un niño a quien ponen por nombre Tomás, hijo de Ramón Valdorre, labrador, y de Josefa Cendra, hilandera, ambos vecinos de esta villa.' },
  { id: 'f1', tipo: 'foto', forma: 'faro', anio: 1896, titulo: 'El faro de San Telmo', lugar: 'San Telmo de la Ría', gente: [['esteban', 214, 258]] },
  { id: 'd2', tipo: 'doc', forma: 'libro', anio: 1898, titulo: 'Libro de familia de Tomás y Mercedes', lugar: 'Puertoclaro', de: ['tomas', 'mercedes', 'julian'],
    texto: 'Matrimonio celebrado en Puertoclaro el 12 de octubre de 1895. Primer hijo: Julián, nacido el 4 de febrero de 1898.' },
  { id: 'd3', tipo: 'doc', forma: 'carta', anio: 1902, titulo: 'Licencia del taller de barcas', lugar: 'Puertoclaro', de: ['tomas', 'julian'],
    texto: 'Se concede a don Tomás Valdorre Cendra licencia para abrir taller de carpintería de ribera junto al muelle pequeño, con la obligación de dejar libre el paso a las redes.' },
  { id: 'd4', tipo: 'doc', forma: 'carta', anio: 1922, titulo: 'Contrato de Mateo a bordo', lugar: 'San Telmo de la Ría', de: ['mateo'],
    texto: 'Don Mateo Quintelar Roncal, natural de San Telmo de la Ría, de veintiún años, embarca como radiotelegrafista por el plazo de un año, prorrogable.' },
  { id: 'f3', tipo: 'foto', forma: 'boda', anio: 1924, titulo: 'Boda de Julián y Rosa', lugar: 'Puertoclaro', gente: [['julian', 262, 168], ['rosa', 338, 180], ['tomas', 142, 174], ['mercedes', 196, 192], ['bruno', 456, 172], ['pilar', 404, 192]] },
  { id: 'd5', tipo: 'doc', forma: 'partida', anio: 1930, titulo: 'Partida de matrimonio de Mateo e Inés', lugar: 'Villa Arenal', de: ['mateo', 'ines', 'gabriel', 'amparo'],
    texto: 'Contraen matrimonio don Mateo Quintelar Roncal, de veintinueve años, y doña Inés Landas Perúel, de veintitrés, natural de Villa Arenal, hija de Gabriel, impresor, y de Amparo Perúel.' },
  { id: 'f2', tipo: 'foto', forma: 'barco', anio: 1934, titulo: 'La «Mercedes II» el día que la botaron', lugar: 'Puertoclaro', gente: [['julian', 196, 236], ['andres', 246, 268]] },
  { id: 'f4', tipo: 'foto', forma: 'grupo', anio: 1938, titulo: 'Dos familias en el muelle', lugar: 'Puertoclaro', gente: [['rosa', 130, 170], ['teresa', 196, 206], ['andres', 258, 218], ['elvira', 338, 226], ['ines', 404, 174], ['mateo', 470, 164]] },
  { id: 'd6', tipo: 'doc', forma: 'carta', anio: 1951, titulo: 'Factura de una cámara', lugar: 'Puertoclaro', de: ['elvira'],
    texto: 'Una cámara de fuelle, de segunda mano, con su funda. Pagada en seis plazos por la señorita Elvira Quintelar.' },
  { id: 'f5', tipo: 'foto', forma: 'boda', anio: 1953, titulo: 'Boda de Andrés y Elvira', lugar: 'Puertoclaro', gente: [['andres', 262, 168], ['elvira', 338, 180], ['rosa', 196, 192], ['julian', 142, 174], ['ines', 404, 192], ['mateo', 456, 172]] },
  { id: 'f6', tipo: 'foto', forma: 'casa', anio: 1968, titulo: 'El estudio de la calle del Muelle', lugar: 'Puertoclaro', gente: [['elvira', 250, 262]] },
  { id: 'f7', tipo: 'foto', forma: 'playa', anio: 1966, titulo: 'Verano en la playa larga', lugar: 'Puertoclaro', gente: [['andres', 150, 200], ['jaime', 250, 240], ['clara', 330, 250], ['nuria', 410, 272]] },
  { id: 'f8', tipo: 'foto', forma: 'boda', anio: 1981, titulo: 'Boda de Clara y Martín', lugar: 'Puertoclaro', gente: [['martin', 262, 168], ['clara', 338, 180], ['elvira', 404, 192], ['andres', 456, 172], ['nuria', 196, 192], ['jaime', 142, 174]] },
  { id: 'f9', tipo: 'foto', forma: 'playa', anio: 2018, titulo: 'Leo y Vera con su abuela', lugar: 'Puertoclaro', gente: [['clara', 190, 206], ['leo', 310, 252], ['vera', 400, 268]] },
  { id: 'f10', tipo: 'foto', forma: 'grupo', anio: 1949, titulo: 'Sin identificar, caja de Elvira', lugar: '', gente: [[null, 196, 186], [null, 300, 176], [null, 404, 190]] },
];

const HISTORIA = [
  [1873, 1874, 'Primera República'],
  [1918, 1919, 'Gripe de 1918'],
  [1931, 1936, 'Segunda República'],
  [1936, 1939, 'Guerra Civil'],
  [1978, 1978, 'Constitución'],
  [2020, 2021, 'Pandemia'],
];
