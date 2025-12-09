/*  contenedores_negros_espacio.pl
    Contenedores negros/grises (residuos húmedos / no reciclables) –
    dataset GCBA contenedores_negros.geojson (~27.800 contenedores).
    Hecho generado:  contenedor_negro(Id, Direccion, Lat, Lon).
*/
:- encoding(utf8).
:- dynamic contenedor_negro/4.

cargar_contenedores_negros :-
    retractall(contenedor_negro(_, _, _, _)),
    cargar_puntos_geojson('contenedores_negros.geojson', 'DireccionNormalizada', assert_contenedor_negro).

assert_contenedor_negro(Id, Direccion, Lat, Lon) :-
    assertz(contenedor_negro(Id, Direccion, Lat, Lon)).
