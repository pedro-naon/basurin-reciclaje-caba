/*  datos_geojson.pl
    ----------------------------------------------------------------------
    Utilidades compartidas para leer los datasets GeoJSON del GCBA
    (carpeta ../datos). Los cuatro módulos *_espacio.pl usan estos
    predicados en lugar de repetir el mismo código de lectura.

    La carpeta de datos se resuelve relativa a ESTE archivo, así el sistema
    funciona sin importar desde qué directorio se lance swipl.
*/

:- encoding(utf8).
:- use_module(library(json)).

:- multifile user:file_search_path/2.
:- dynamic   user:file_search_path/2.

:- prolog_load_context(directory, Dir),
   directory_file_path(Dir, '../datos', Rel),
   absolute_file_name(Rel, Datos),
   retractall(user:file_search_path(basurin_datos, _)),
   asserta(user:file_search_path(basurin_datos, Datos)).

%!  leer_features(+Archivo, -Features) is det.
%
%   Lee un FeatureCollection GeoJSON y devuelve su lista de features
%   como dicts de SWI-Prolog.
leer_features(Archivo, Features) :-
    absolute_file_name(basurin_datos(Archivo), Ruta, [access(read)]),
    setup_call_cleanup(
        open(Ruta, read, S, [encoding(utf8)]),
        json_read_dict(S, Dict),
        close(S)),
    get_dict(features, Dict, Features).

%!  feature_punto(+Feature, +Propiedad, -Id, -Nombre, -Lat, -Lon) is semidet.
%
%   Extrae de un feature de tipo Point su id, el valor de la propiedad
%   indicada (nombre o dirección) y sus coordenadas.
%   GeoJSON guarda las coordenadas como [Longitud, Latitud].
feature_punto(F, Propiedad, Id, Nombre, Lat, Lon) :-
    get_dict(id, F, Id),
    get_dict(geometry, F, Geo),
    get_dict(coordinates, Geo, [Lon, Lat|_]),
    get_dict(properties, F, Props),
    get_dict(Propiedad, Props, Nombre0),
    texto_string(Nombre0, Nombre).

texto_string(X, S) :- string(X), !, S = X.
texto_string(X, S) :- atom(X), !, atom_string(X, S).
texto_string(X, S) :- format(string(S), "~w", [X]).

%!  cargar_puntos_geojson(+Archivo, +Propiedad, :Assert) is det.
%
%   Recorre el archivo y llama a call(Assert, Id, Nombre, Lat, Lon) por
%   cada punto válido. Los features mal formados se ignoran.
cargar_puntos_geojson(Archivo, Propiedad, Assert) :-
    leer_features(Archivo, Features),
    forall(( member(F, Features),
             feature_punto(F, Propiedad, Id, Nombre, Lat, Lon) ),
           call(Assert, Id, Nombre, Lat, Lon)).
