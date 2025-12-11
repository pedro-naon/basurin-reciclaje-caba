/*  consultas.pl
    ----------------------------------------------------------------------
    Interfaz unificada sobre la base de conocimiento espacial y horaria:
    contenedores verdes, contenedores negros, Puntos Verdes fijos y
    Puntos Verdes Móviles.

    Tipos de destino (lo que decide el motor experto):
        contenedor_verde | contenedor_negro | punto_verde | punto_verde_movil
    Subtipos (lo que realmente se visita):
        contenedor_verde | contenedor_negro | punto_verde_fijo | punto_verde_movil
*/

:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

/* ---------------------------------------------------------------------
   Días de la semana
   --------------------------------------------------------------------- */

dias_semana([lunes, martes, miercoles, jueves, viernes, sabado, domingo]).

dia_por_num(N, Dia) :- dias_semana(L), nth1(N, L, Dia).

dia_label(lunes,     'Lunes').
dia_label(martes,    'Martes').
dia_label(miercoles, 'Miércoles').
dia_label(jueves,    'Jueves').
dia_label(viernes,   'Viernes').
dia_label(sabado,    'Sábado').
dia_label(domingo,   'Domingo').

%!  dia_siguiente(+Dia, +K, -DiaK) is det.  Dia + K días (circular).
dia_siguiente(Dia, K, DiaK) :-
    dia_por_num(N, Dia),
    N1 is ((N - 1 + K) mod 7) + 1,
    dia_por_num(N1, DiaK).

/* ---------------------------------------------------------------------
   Instalaciones (facilities)
   facility(?Tipo, ?Subtipo, ?Nombre, ?Lat, ?Lon, ?Dia, ?Desde, ?Hasta)
   Se consulta primero el horario (pocos hechos) y después el espacio,
   así no se recorren 27.000 contenedores si ese día no hay servicio.
   --------------------------------------------------------------------- */

facility(contenedor_verde, contenedor_verde, Dir, Lat, Lon, Dia, De, Ha) :-
    horario_contenedor(verde, Dia, De, Ha),
    contenedor_verde(_, Dir, Lat, Lon).
facility(contenedor_negro, contenedor_negro, Dir, Lat, Lon, Dia, De, Ha) :-
    horario_contenedor(negro, Dia, De, Ha),
    contenedor_negro(_, Dir, Lat, Lon).
facility(punto_verde, punto_verde_fijo, Nombre, Lat, Lon, Dia, De, Ha) :-
    punto_verde(_, Nombre, Lat, Lon),
    horario_punto_verde(Nombre, Dia, De, Ha).
facility(punto_verde, punto_verde_movil, Nombre, Lat, Lon, Dia, De, Ha) :-
    pvm_facility(Nombre, Lat, Lon, Dia, De, Ha).
facility(punto_verde_movil, punto_verde_movil, Nombre, Lat, Lon, Dia, De, Ha) :-
    pvm_facility(Nombre, Lat, Lon, Dia, De, Ha).

pvm_facility(Nombre, Lat, Lon, Dia, De, Ha) :-
    punto_verde_movil_espacio(Nombre, Lat, Lon, _),
    horario_punto_verde_movil(Nombre, Dia, De, Ha).

%  Compatibilidad con la versión entregada: punto_de_disposicion/7.
punto_de_disposicion(Tipo, Nombre, Lat, Lon, Dia, Desde, Hasta) :-
    facility(Tipo, _, Nombre, Lat, Lon, Dia, Desde, Hasta).

tipo_residuo_a_contenedor(contenedor_verde,  contenedor_verde).
tipo_residuo_a_contenedor(contenedor_negro,  contenedor_negro).
tipo_residuo_a_contenedor(punto_verde,       punto_verde).
tipo_residuo_a_contenedor(punto_verde_movil, punto_verde_movil).

/* ---------------------------------------------------------------------
   Horarios
   Hora = todo_el_dia  -> no se filtra por hora
   Hora = H (0..23)    -> sólo sirven las facilities que siguen abiertas
                          a partir de la hora H de ese día.
   --------------------------------------------------------------------- */

sirve_en_hora(_, _, todo_el_dia) :- !.
sirve_en_hora(_De, Ha, Hora) :- number(Hora), Ha > Hora.

abierto_en(De, Ha, Hora) :- number(Hora), De =< Hora, Hora < Ha.

%!  estado_horario(+Desde, +Hasta, +Hora, -Estado) is det.
%   abierto | abre_mas_tarde | todo_el_dia
estado_horario(_, _, todo_el_dia, todo_el_dia) :- !.
estado_horario(De, Ha, Hora, abierto) :- abierto_en(De, Ha, Hora), !.
estado_horario(_, _, _, abre_mas_tarde).

/* ---------------------------------------------------------------------
   Distancias
   --------------------------------------------------------------------- */

%!  distancia_km(+Lat1, +Lon1, +Lat2, +Lon2, -Km) is det.
%   Distancia de gran círculo (fórmula de Haversine), radio terrestre 6371 km.
distancia_km(Lat1, Lon1, Lat2, Lon2, Km) :-
    P1 is Lat1 * pi / 180, P2 is Lat2 * pi / 180,
    DP is (Lat2 - Lat1) * pi / 180,
    DL is (Lon2 - Lon1) * pi / 180,
    A is sin(DP/2)**2 + cos(P1) * cos(P2) * sin(DL/2)**2,
    Km is 2 * 6371 * atan2(sqrt(A), sqrt(1 - A)).

%  Versión de la entrega original (euclídea en grados), conservada para
%  comparar en el informe.
distancia(Lat1, Lon1, Lat2, Lon2, Dist) :-
    DLat is Lat1 - Lat2,
    DLon is Lon1 - Lon2,
    Dist is sqrt(DLat*DLat + DLon*DLon).

%!  minutos_caminando(+Km, -Min) is det.  Velocidad peatonal de 4,5 km/h.
minutos_caminando(Km, Min) :- Min is max(1, round(Km / 4.5 * 60)).

/* ---------------------------------------------------------------------
   Búsquedas por cercanía
   --------------------------------------------------------------------- */

%!  mas_cercanas(+Tipo, +Dia, +Hora, +Lat, +Lon, +K, -Facs) is det.
%   Las K facilities más cercanas del Tipo pedido, disponibles ese día y
%   a partir de esa hora. Cada elemento es
%   fac(Tipo, Subtipo, Nombre, Lat, Lon, Desde, Hasta, DistKm).
%   Optimización: primero se busca dentro de una "caja" de ±0,02° (~2,2 km)
%   alrededor del usuario: comparar coordenadas es mucho más barato que
%   Haversine. El resultado es EXACTO sólo si la K-ésima candidata está
%   dentro del círculo inscripto en la caja (radio 2,2 km): cualquier punto
%   fuera de la caja está más lejos que eso. Si no, se recorre todo.
mas_cercanas(Tipo, Dia, Hora, LatU, LonU, K, Facs) :-
    (   cercanas_en_caja(Tipo, Dia, Hora, LatU, LonU, 0.02, K, Facs0),
        length(Facs0, K),
        last(Facs0, fac(_, _, _, _, _, _, _, DK)),
        DK =< 2.2
    ->  Facs = Facs0
    ;   cercanas_en_caja(Tipo, Dia, Hora, LatU, LonU, inf, K, Facs)
    ).

cercanas_en_caja(Tipo, Dia, Hora, LatU, LonU, Radio, K, Facs) :-
    findall(D-fac(Tipo, Sub, N, Lat, Lon, De, Ha, D),
            ( facility(Tipo, Sub, N, Lat, Lon, Dia, De, Ha),
              en_caja(Radio, LatU, LonU, Lat, Lon),
              sirve_en_hora(De, Ha, Hora),
              distancia_km(LatU, LonU, Lat, Lon, D) ),
            Pares),
    keysort(Pares, Ordenados),
    pairs_values(Ordenados, Todas),
    tomar_k(K, Todas, Facs).

en_caja(inf, _, _, _, _) :- !.
en_caja(R, LatU, LonU, Lat, Lon) :-
    abs(Lat - LatU) =< R,
    abs(Lon - LonU) =< R * 1.22.          % 1/cos(34.6°): misma distancia en km

tomar_k(0, _, []) :- !.
tomar_k(_, [], []) :- !.
tomar_k(K, [X|Xs], [X|R]) :- K1 is K - 1, tomar_k(K1, Xs, R).

%!  contar_facilities(+Tipo, +Dia, +Hora, -N) is det.
%   Para los contenedores, el horario es el mismo para todos: si ese día
%   hay servicio, N es la cantidad de hechos (O(1) con number_of_clauses).
contar_facilities(Tipo, Dia, Hora, N) :-
    contenedor_tipo(Tipo, Color, Pred), !,
    (   horario_contenedor(Color, Dia, De, Ha), sirve_en_hora(De, Ha, Hora)
    ->  ( predicate_property(Pred, number_of_clauses(N)) -> true ; N = 0 )
    ;   N = 0
    ).
contar_facilities(Tipo, Dia, Hora, N) :-
    aggregate_all(count,
                  ( facility(Tipo, _, _, _, _, Dia, De, Ha),
                    sirve_en_hora(De, Ha, Hora) ),
                  N).

contenedor_tipo(contenedor_verde, verde, contenedor_verde(_, _, _, _)).
contenedor_tipo(contenedor_negro, negro, contenedor_negro(_, _, _, _)).

%!  proximo_dia_disponible(+Tipo, +Dia, -DiaProx, -Desde, -Hasta) is semidet.
%   Primer día posterior a Dia (hasta una semana) con al menos una facility
%   de ese Tipo; devuelve la franja más amplia de ese día.
proximo_dia_disponible(Tipo, Dia, DiaProx, Desde, Hasta) :-
    between(1, 7, K),
    dia_siguiente(Dia, K, DiaProx),
    aggregate_all(min(De), horario_tipo(Tipo, DiaProx, De, _), Desde),
    aggregate_all(max(Ha), horario_tipo(Tipo, DiaProx, _, Ha), Hasta),
    number(Desde), !.

horario_tipo(contenedor_verde, Dia, De, Ha) :- horario_contenedor(verde, Dia, De, Ha).
horario_tipo(contenedor_negro, Dia, De, Ha) :- horario_contenedor(negro, Dia, De, Ha).
horario_tipo(punto_verde, Dia, De, Ha) :- horario_punto_verde(_, Dia, De, Ha).
horario_tipo(punto_verde, Dia, De, Ha) :- horario_punto_verde_movil(_, Dia, De, Ha).
horario_tipo(punto_verde_movil, Dia, De, Ha) :- horario_punto_verde_movil(_, Dia, De, Ha).

/* ---------------------------------------------------------------------
   Salida por consola (compatibilidad)
   --------------------------------------------------------------------- */

mostrar_plan(Plan) :- mostrar_plan(Plan, 1).

mostrar_plan([], _).
mostrar_plan([paso(Tipo, Nombre, _, _, Desde, Hasta, Residuos)|Resto], N) :-
    format("~w) Ir a ~w (~w) entre las ~w y las ~w y tirar: ~w~n",
           [N, Nombre, Tipo, Desde, Hasta, Residuos]),
    N1 is N + 1,
    mostrar_plan(Resto, N1).
