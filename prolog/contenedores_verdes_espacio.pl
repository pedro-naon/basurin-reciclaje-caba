/*  contenedores_verdes_espacio.pl
    Contenedores verdes (reciclables) – dataset GCBA contenedores_verdes.geojson.
    Hecho generado:  contenedor_verde(Id, Direccion, Lat, Lon).
*/
:- encoding(utf8).
:- dynamic contenedor_verde/4.

cargar_contenedores_verdes :-
    retractall(contenedor_verde(_, _, _, _)),
    cargar_puntos_geojson('contenedores_verdes.geojson', 'Nombre', assert_contenedor_verde).

assert_contenedor_verde(Id, Direccion, Lat, Lon) :-
    assertz(contenedor_verde(Id, Direccion, Lat, Lon)).
