/*  pts_verdes_espacio.pl
    Puntos Verdes fijos de la Ciudad (dataset GCBA: puntos_verdes.geojson).
    Hecho generado:  punto_verde(Id, Nombre, Lat, Lon).
*/
:- encoding(utf8).
:- dynamic punto_verde/4.

cargar_puntos_verdes :-
    retractall(punto_verde(_, _, _, _)),
    cargar_puntos_geojson('puntos_verdes.geojson', 'Nombre', assert_punto_verde).

assert_punto_verde(Id, Nombre, Lat, Lon) :-
    assertz(punto_verde(Id, Nombre, Lat, Lon)).
