/*  main.pl – punto de entrada de Basurín
    ----------------------------------------------------------------------
    Uso desde la raíz del proyecto:

      Web (recomendado):   swipl -g iniciar_web prolog/main.pl
                           (o doble clic en iniciar.bat) → http://localhost:3050
      Consola:             swipl -g basurin_cli -t halt prolog/main.pl
      Tests:               swipl -g run_tests -t halt prolog/tests.pl
      Diagramas .dot:      swipl -g generar_automatas -t halt prolog/main.pl

    Desde el toplevel:     ?- [prolog/main].   ?- basurin_cli.   ?- iniciar.
*/

:- set_prolog_flag(encoding, utf8).
:- encoding(utf8).

% Base de conocimiento espacial y horaria
:- ensure_loaded(datos_geojson).
:- ensure_loaded(pts_verdes_espacio).
:- ensure_loaded(pts_verdes_moviles_espacio).
:- ensure_loaded(contenedores_verdes_espacio).
:- ensure_loaded(contenedores_negros_espacio).
:- ensure_loaded(horarios_puntos_verdes).
:- ensure_loaded(horarios_pts_verdes_moviles).
:- ensure_loaded(horarios_contenedores).

% Consultas, planificación, motor experto y modelos formales
:- ensure_loaded(consultas).
:- ensure_loaded(plan_disposicion).
:- ensure_loaded(separador).
:- ensure_loaded(objetos).
:- ensure_loaded(automatas).

% Servidor web
:- ensure_loaded(servidor).

:- dynamic datos_cargados/0.

%!  cargar_todo is det.  Carga los datasets una sola vez (idempotente).
cargar_todo :-
    datos_cargados, !.
cargar_todo :-
    fix_io_encoding,
    get_time(T0),
    cargar_puntos_verdes,
    cargar_pts_verdes_moviles,
    cargar_contenedores_verdes,
    cargar_contenedores_negros,
    assertz(datos_cargados),
    get_time(T1),
    aggregate_all(count, contenedor_verde(_, _, _, _), V),
    aggregate_all(count, contenedor_negro(_, _, _, _), N),
    aggregate_all(count, punto_verde(_, _, _, _), P),
    aggregate_all(count, punto_verde_movil_espacio(_, _, _, _), M),
    S is T1 - T0,
    format(user_error,
           '% Basurín: ~D contenedores verdes, ~D negros, ~w Puntos Verdes y ~w móviles cargados en ~2f s.~n',
           [V, N, P, M, S]).

recargar_datos :-
    retractall(datos_cargados),
    cargar_todo.

%!  basurin_cli is det.  Versión de consola (la de la entrega original).
basurin_cli :-
    cargar_todo,
    basurin.

puerto_por_defecto(P) :-
    (   getenv('BASURIN_PUERTO', A), atom_number(A, P0), integer(P0)
    ->  P = P0
    ;   P = 3050
    ).

%!  iniciar is det.  Levanta el servidor y abre el navegador (no bloquea).
iniciar :-
    puerto_por_defecto(P),
    iniciar(P).

iniciar(Puerto) :-
    fix_io_encoding,
    cargar_todo,
    servidor_iniciar(Puerto),
    format(atom(URL), 'http://localhost:~w/', [Puerto]),
    format('~n  ♻  Basurín está corriendo en ~w~n     (Ctrl+C y luego "e" para salir)~n~n', [URL]),
    (   getenv('BASURIN_NO_BROWSER', _)
    ->  true
    ;   catch(( use_module(library(www_browser)), www_open_url(URL) ), _, true)
    ).

%!  iniciar_web is det.  Igual que iniciar/0 pero bloquea (para scripts).
iniciar_web :-
    iniciar,
    thread_get_message(_).
