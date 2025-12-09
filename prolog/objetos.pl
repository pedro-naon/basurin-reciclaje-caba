/*  objetos.pl
    ----------------------------------------------------------------------
    Diccionario de objetos cotidianos -> (residuo, respuestas).
    Permite al usuario buscar "caja de pizza" en lugar de navegar las
    categorías: el objeto ya trae precargadas las respuestas a las preguntas
    del motor experto, que decide igual que en el flujo normal.

    objeto(Nombre, Residuo, Respuestas, Sinonimos)
    Respuestas en el mismo orden que pregunta/4 (1 = sí, 2 = no).
*/

:- encoding(utf8).

objeto('Botella de gaseosa o agua',      plastico,  [2, 2], 'botella pet plástico bidón').
objeto('Envase de yogur enjuagado',      plastico,  [2, 2], 'pote yogur postre').
objeto('Envase de plástico con restos',  plastico,  [1, 2], 'tupper envase sucio queso crema').
objeto('Bolsa de supermercado',          plastico,  [2, 2], 'bolsa camiseta nylon').
objeto('Paquete de snacks o galletitas', plastico,  [2, 1], 'envoltorio papas fritas golosina alfajor metalizado sachet').
objeto('Sachet de leche o mayonesa',     plastico,  [2, 1], 'sachet aderezo').
objeto('Film o papel film',              plastico,  [2, 1], 'film transparente').
objeto('Frasco de vidrio limpio',        vidrio,    [2, 2], 'frasco mermelada conserva').
objeto('Botella de vino o cerveza',      vidrio,    [2, 2], 'botella vidrio porrón').
objeto('Frasco con restos',              vidrio,    [1, 2], 'frasco sucio').
objeto('Vaso o botella rota',            vidrio,    [2, 1], 'vidrio roto copa astillado').
objeto('Diario o revista',               papel,     [2, 2], 'periódico folleto').
objeto('Hojas de papel o cuaderno',      papel,     [2, 2], 'hoja impresa fotocopia sobre').
objeto('Servilleta o papel de cocina usado', papel, [2, 1], 'rollo servilleta pañuelo descartable').
objeto('Papel mojado',                   papel,     [1, 2], 'papel húmedo').
objeto('Caja de cartón limpia',          carton,    [2, 2], 'caja envío mudanza cereal').
objeto('Caja de pizza con grasa',        carton,    [2, 1], 'pizza delivery').
objeto('Maple o cartón de huevos',       carton,    [2, 2], 'huevera maple').
objeto('Lata de gaseosa o cerveza',      metal,     [2],    'lata aluminio').
objeto('Lata de conserva',               metal,     [1],    'lata atún arvejas tomate').
objeto('Tapitas metálicas y papel aluminio', metal, [2],    'tapa corona aluminio').
objeto('Yerba o café usado',             organico,  [1, 2], 'mate saquito té borra').
objeto('Cáscaras de frutas y verduras',  organico,  [1, 2], 'cáscara banana papa manzana').
objeto('Cáscaras de huevo',              organico,  [1, 2], 'huevo').
objeto('Restos de carne o huesos',       organico,  [2, 1], 'hueso pollo asado carne').
objeto('Comida cocinada sobrante',       organico,  [2, 1], 'fideos arroz guiso sobras').
objeto('Celular o tablet en desuso',     raee,      [1],    'teléfono smartphone tableta').
objeto('Cargadores y cables',            raee,      [2],    'cable cargador auriculares').
objeto('Notebook o computadora',         raee,      [1],    'laptop pc monitor teclado mouse').
objeto('Pequeño electrodoméstico',       raee,      [2],    'tostadora licuadora secador plancha pava eléctrica').
objeto('Lamparita de bajo consumo o LED', raee,     [2],    'foco lámpara bombita').
objeto('Pilas AA, AAA o 9V',             pilas,     [1],    'pila batería control remoto').
objeto('Batería de celular',             pilas,     [1],    'batería litio').
objeto('Batería de auto o moto',         pilas,     [2],    'acumulador').
objeto('Ropa en buen estado',            textil,    [1],    'remera pantalón campera abrigo zapatillas').
objeto('Medias o ropa rota',             textil,    [2],    'trapo media rota textil').
objeto('Mueble viejo',                   madera,    [1],    'silla mesa placard colchón sillón').
objeto('Palitos o restos chicos de madera', madera, [2],    'escarbadientes palito helado corcho').
objeto('Neumático',                      caucho,    [],     'cubierta goma rueda').
objeto('Plato o taza rota',              ceramica,  [],     'porcelana cerámica maceta loza').
objeto('Espejo o vidrio de ventana',     ceramica,  [],     'espejo ventana vidrio plano').
objeto('Tetra Brik de leche o jugo',     compuesto, [2],    'tetra brick cartón leche vino caja jugo').
objeto('Tetra Brik con restos',          compuesto, [1],    'tetra sucio').
objeto('Aceite de cocina usado',         aceite,    [1, 2], 'aceite fritura girasol').
objeto('Aceite en botella cerrada',      aceite,    [1, 1], 'aceite botella').
objeto('Aceite de motor',                aceite,    [2, 2], 'lubricante auto').
objeto('Bandeja de telgopor',            telgopor,  [2],    'telgopor bandeja carne embalaje').
objeto('Telgopor con restos de comida',  telgopor,  [1],    'telgopor sucio vaso térmico').
objeto('Pañales',                        no_reciclable, [], 'pañal toallita higiénica').
objeto('Colillas de cigarrillo',         no_reciclable, [], 'pucho colilla cigarrillo').
objeto('Chicles y polvo de barrer',      no_reciclable, [], 'chicle tierra pelos').
