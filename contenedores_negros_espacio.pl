:- use_module(library(http/json)).

:- dynamic contenedor_negro/4.

cargar_contenedores_negros :-
    retractall(contenedor_negro(_, _, _, _)),
    open('datos/contenedores_negros.geojson', read, Stream, [encoding(utf8)]),
    json_read_dict(Stream, Dict),
    close(Stream),
    Features = Dict.get(features),
    maplist(assert_contenedor_negro, Features).

assert_contenedor_negro(Feature) :-
    Id = Feature.get(id),
    Geometry = Feature.get(geometry),
    Props = Feature.get(properties),
    Coords = Geometry.get(coordinates),
    [Lon, Lat] = Coords,
    Direccion = Props.get('DireccionNormalizada'),
    assertz(contenedor_negro(Id, Direccion, Lat, Lon)).
