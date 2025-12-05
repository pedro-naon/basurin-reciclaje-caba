:- module(consultas, [
    tipo_residuo_a_contenedor/2,
    punto_de_disposicion/7,
    mostrar_plan/1,
    mostrar_plan/2
]).

:- set_prolog_flag(encoding, utf8).
:- encoding(utf8).

tipo_residuo_a_contenedor(contenedor_verde, contenedor_verde).
tipo_residuo_a_contenedor(contenedor_negro, contenedor_negro).
tipo_residuo_a_contenedor(punto_verde,      punto_verde).
tipo_residuo_a_contenedor(punto_verde_movil, punto_verde).


punto_de_disposicion(contenedor_verde, Direccion, Lat, Lon, Dia, Desde, Hasta) :-
    contenedor_verde(_, Direccion, Lat, Lon),
    horario_contenedor(verde, Dia, Desde, Hasta).

punto_de_disposicion(contenedor_negro, Direccion, Lat, Lon, Dia, Desde, Hasta) :-
    contenedor_negro(_, Direccion, Lat, Lon),
    horario_contenedor(negro, Dia, Desde, Hasta).

punto_de_disposicion(punto_verde, Nombre, Lat, Lon, Dia, Desde, Hasta) :-
    punto_verde(_, Nombre, Lat, Lon),
    horario_punto_verde(Nombre, Dia, Desde, Hasta).

punto_de_disposicion(punto_verde, Nombre, Lat, Lon, Dia, Desde, Hasta) :-
    punto_verde_movil_espacio(Nombre, Lat, Lon, _),
    horario_punto_verde_movil(Nombre, Dia, Desde, Hasta).


mostrar_plan(Plan) :-
    mostrar_plan(Plan, 1).

mostrar_plan([], _).
mostrar_plan([paso(Tipo, Nombre, _, _, Desde, Hasta, Residuos)|Resto], N) :-
    format("~w) Ir a ~w (~w) entre las ~w y las ~w y tirar: ~w~n",
           [N, Nombre, Tipo, Desde, Hasta, Residuos]),
    N1 is N + 1,
    mostrar_plan(Resto, N1).