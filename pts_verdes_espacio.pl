:- use_module(library(http/json)).

:- dynamic punto_verde/4.

cargar_puntos_verdes :-
    retractall(punto_verde(_, _, _, _)),
    open('datos/puntos_verdes.geojson', read, Stream, [encoding(utf8)]),
    json_read_dict(Stream, Dict),
    close(Stream),
    Features = Dict.get(features),
    maplist(assert_punto_verde, Features).

assert_punto_verde(Feature) :-
    Id = Feature.get(id),
    Geometry = Feature.get(geometry),
    Props = Feature.get(properties),
    Coords = Geometry.get(coordinates),
    [Lon, Lat] = Coords,
    Nombre = Props.get('Nombre'),
    assertz(punto_verde(Id, Nombre, Lat, Lon)).
