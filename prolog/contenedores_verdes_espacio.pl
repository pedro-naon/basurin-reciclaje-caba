:- use_module(library(http/json)).

:- dynamic contenedor_verde/4.

cargar_contenedores_verdes :-
    retractall(contenedor_verde(_, _, _, _)),
    open('datos/contenedores_verdes.geojson', read, Stream, [encoding(utf8)]),
    json_read_dict(Stream, Dict),
    close(Stream),
    Features = Dict.get(features),
    maplist(assert_contenedor_verde, Features).

assert_contenedor_verde(Feature) :-
    Id = Feature.get(id),
    Geometry = Feature.get(geometry),
    Props = Feature.get(properties),
    Coords = Geometry.get(coordinates),
    [Lon, Lat] = Coords,
    Nombre = Props.get('Nombre'),
    assertz(contenedor_verde(Id, Nombre, Lat, Lon)).