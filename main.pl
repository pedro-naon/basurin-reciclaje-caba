:- set_prolog_flag(encoding, utf8).
:- encoding(utf8).

:- ensure_loaded(pts_verdes_espacio).
:- ensure_loaded(pts_verdes_moviles_espacio).
:- ensure_loaded(contenedores_verdes_espacio).
:- ensure_loaded(contenedores_negros_espacio).

:- ensure_loaded(horarios_puntos_verdes).
:- ensure_loaded(horarios_pts_verdes_moviles).
:- ensure_loaded(horarios_contenedores).

:- use_module(consultas).
:- ensure_loaded(plan_disposicion).

:- ensure_loaded(separador).

cargar_todo :-
    cargar_puntos_verdes,
    cargar_pts_verdes_moviles,
    cargar_contenedores_verdes,
    cargar_contenedores_negros.

basurin_cli :-
    cargar_todo,
    basurin.