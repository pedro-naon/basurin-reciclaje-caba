:- set_prolog_flag(encoding, utf8).
:- encoding(utf8).

:- use_module(library(lists)).
:- use_module(consultas, [tipo_residuo_a_contenedor/2]).

distancia(Lat1, Lon1, Lat2, Lon2, Dist) :-
    DLat is Lat1 - Lat2,
    DLon is Lon1 - Lon2,
    Dist is sqrt(DLat*DLat + DLon*DLon).

agrupar_residuos_por_destino(Residuos, Grupos) :-
    agrupar_residuos_por_destino_(Residuos, [], Grupos).

agrupar_residuos_por_destino_([], Acc, Acc).
agrupar_residuos_por_destino_([residuo(Nombre, Tipo)|R], Acc, Grupos) :-
    tipo_residuo_a_contenedor(Tipo, Destino),
    insertar_en_grupo(Destino, Nombre, Acc, Acc1),
    agrupar_residuos_por_destino_(R, Acc1, Grupos).

insertar_en_grupo(Dest, Nombre, [], [grupo(Dest,[Nombre])]).
insertar_en_grupo(Dest, Nombre, [grupo(Dest,L)|R], [grupo(Dest,[Nombre|L])|R]) :- !.
insertar_en_grupo(Dest, Nombre, [grupo(Otro,L)|R], [grupo(Otro,L)|R2]) :-
    Dest \= Otro,
    insertar_en_grupo(Dest, Nombre, R, R2).

facility_for_destino(contenedor_negro, Direccion, Lat, Lon, Dia, Desde, Hasta) :-
    contenedor_negro(_, Direccion, Lat, Lon),
    horario_contenedor(negro, Dia, Desde, Hasta).

facility_for_destino(contenedor_verde, Direccion, Lat, Lon, Dia, Desde, Hasta) :-
    contenedor_verde(_, Direccion, Lat, Lon),
    horario_contenedor(verde, Dia, Desde, Hasta).

facility_for_destino(punto_verde, Nombre, Lat, Lon, Dia, Desde, Hasta) :-
    punto_verde(_, Nombre, Lat, Lon),
    horario_punto_verde(Nombre, Dia, Desde, Hasta).

facility_for_destino(punto_verde, Nombre, Lat, Lon, Dia, Desde, Hasta) :-
    punto_verde_movil_espacio(Nombre, Lat, Lon, _),
    horario_punto_verde_movil(Nombre, Dia, Desde, Hasta).

candidate_facilities(Dest, Dia, LatU, LonU, K, Facilities) :-
    findall(D-Fac,
            ( facility_for_destino(Dest,Nombre,Lat,Lon,Dia,Desde,Hasta),
              distancia(LatU, LonU, Lat, Lon, D),
              Fac = fac(Dest,Nombre,Lat,Lon,Desde,Hasta)
            ),
            Pairs),
    keysort(Pairs, Sorted),
    tomar_k(K, Sorted, KPairs),
    pairs_to_facilities(KPairs, Facilities).

tomar_k(0, _, []) :- !.
tomar_k(_, [], []) :- !.
tomar_k(K, [X|Xs], [X|R]) :-
    K1 is K - 1,
    tomar_k(K1, Xs, R).

pairs_to_facilities([], []).
pairs_to_facilities([_-fac(D,N,Lat,Lon,De,Ha)|R], [fac(D,N,Lat,Lon,De,Ha)|R2]) :-
    pairs_to_facilities(R, R2).

destinos_y_candidatos([], _, _, _, [], []).
destinos_y_candidatos([grupo(Dest,_)|R], LatU, LonU, Dia, [Dest|RD], [C|RC]) :-
    candidate_facilities(Dest, Dia, LatU, LonU, 3, C),
    C \= [],
    destinos_y_candidatos(R, LatU, LonU, Dia, RD, RC).
destinos_y_candidatos([grupo(Dest,_)|R], LatU, LonU, Dia, D, C) :-
    candidate_facilities(Dest, Dia, LatU, LonU, 3, []),
    destinos_y_candidatos(R, LatU, LonU, Dia, D, C).

combinar_facilities([], [], []).
combinar_facilities([D|RD], [Cands|RC], [sel(D,Fac)|RSel]) :-
    member(Fac, Cands),
    combinar_facilities(RD, RC, RSel).

construir_pasos_desde_seleccion([], _, []).
construir_pasos_desde_seleccion([sel(D, fac(D,N,Lat,Lon,De,Ha))|R], Grupos,
                                [paso(D,N,Lat,Lon,De,Ha,Rs)|RP]) :-
    member(grupo(D,Rs), Grupos),
    construir_pasos_desde_seleccion(R, Grupos, RP).

distancia_cadena(Lat0, Lon0, [], 0, Lat0, Lon0).
distancia_cadena(Lat0, Lon0, [paso(_,_,Lat,Lon,_,_,_)|R], T, LatF, LonF) :-
    distancia(Lat0, Lon0, Lat, Lon, D),
    distancia_cadena(Lat, Lon, R, TR, LatF, LonF),
    T is D + TR.

distancia_recorrido(_, _, [], 0).
distancia_recorrido(L0, O0, Pasos, Tot) :-
    Pasos = [paso(_,_,Lat1,Lon1,_,_,_)|R],
    distancia(L0, O0, Lat1, Lon1, D0),
    distancia_cadena(Lat1, Lon1, R, DC, LatF, LonF),
    distancia(LatF, LonF, L0, O0, DE),
    Tot is D0 + DC + DE.

mejor_orden_pasos(LU, OU, Pasos, Mejor, Dist) :-
    findall(D-O,
            ( permutation(Pasos, O),
              distancia_recorrido(LU, OU, O, D)
            ),
            Pairs),
    Pairs \= [],
    keysort(Pairs, [Dist-Mejor|_]).

plan_disposicion(Residuos, LatU, LonU, Dia, Plan) :-
    agrupar_residuos_por_destino(Residuos, Grupos),
    destinos_y_candidatos(Grupos, LatU, LonU, Dia, Destinos, CandsList),
    Destinos \= [],
    findall(D-O,
            ( combinar_facilities(Destinos, CandsList, Sel),
              construir_pasos_desde_seleccion(Sel, Grupos, Pasos),
              mejor_orden_pasos(LatU, LonU, Pasos, O, D)
            ),
            Planes),
    Planes \= [],
    keysort(Planes, [_-Plan|_]).
