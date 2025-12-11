/*  plan_disposicion.pl
    ----------------------------------------------------------------------
    Planificación del recorrido (mini-TSP acotado).

    Entrada:  lista de item(Clave, Etiqueta, TipoDestino), la ubicación del
              usuario, el día y (opcional) la hora.
    Salida:   plan(Pasos, Pendientes, Resumen, Stats)

    Algoritmo
      1. Agrupar los ítems por tipo de destino  -> d grupos (d <= 4).
      2. Generar variantes de asignación: los reciclables del contenedor
         verde también pueden dejarse en un Punto Verde; si ya hay que ir a
         un Punto Verde, se evalúa además la variante "fusionada" que ahorra
         una parada.
      3. Para cada grupo, tomar las K = 3 facilities más cercanas que estén
         disponibles ese día y a partir de esa hora (poda).
      4. Enumerar exhaustivamente las K^d combinaciones x d! órdenes y
         quedarse con el recorrido cerrado (casa -> ... -> casa) más corto.
      5. Los grupos sin facility disponible pasan a "pendientes", con el
         próximo día en que se pueden llevar.
    Ventanas de tiempo (TSPTW): si se indica la hora de salida, se simula
    la caminata (4,5 km/h + 5 min por parada, esperando si se llega antes
    de que abra) y un recorrido es FACTIBLE si se llega a cada lugar antes
    de que cierre.
    Criterio de comparación: k(ÍtemsPendientes, NoFactible, Km), por orden
    estándar de términos (primero menos pendientes, después factible, después
    menor distancia).
*/

:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).

candidatos_por_destino(3).

/* ---------------------------------------------------------------------
   API principal
   --------------------------------------------------------------------- */

%!  plan_disposicion(+Items, +LatU, +LonU, +Dia, +Hora, -Plan) is det.
plan_disposicion(Items, LatU, LonU, Dia, Hora, Plan) :-
    candidatos_por_destino(K),
    agrupar_items(Items, Grupos),
    findall(Clave-ev(Nombre, Eval),
            ( variante_grupos(Grupos, Nombre, Variante),
              evaluar_variante(Variante, LatU, LonU, Dia, Hora, K, Eval),
              Eval = eval(Clave, _, _, _, _, _) ),
            Evals),
    length(Evals, NVariantes),
    keysort(Evals, [_-ev(NombreVar, Mejor)|_]),
    Mejor = eval(_, Orden, Pendientes0, NRutas, KmGreedy, FuerzaBruta),
    construir_pasos(LatU, LonU, Orden, Pasos, KmTotal, KmRegreso),
    maplist(motivo_pendiente(Dia), Pendientes0, Pendientes),
    length(Grupos, NGrupos),
    Plan = plan(Pasos, Pendientes,
                resumen(KmTotal, KmRegreso, NombreVar),
                stats(NGrupos, K, NVariantes, NRutas, KmGreedy, FuerzaBruta)).

%  Compatibilidad con la entrega original:
%  plan_disposicion(+[residuo(Nombre,Tipo)], +Lat, +Lon, +Dia, -[paso/7]).
plan_disposicion(Residuos, LatU, LonU, Dia, PlanPasos) :-
    findall(item(N, N, T), member(residuo(N, T), Residuos), Items),
    plan_disposicion(Items, LatU, LonU, Dia, todo_el_dia, plan(Pasos, _, _, _)),
    Pasos \= [],
    findall(paso(T, N, Lat, Lon, De, Ha, Claves),
            ( member(paso(T, _, N, Lat, Lon, De, Ha, _, Its), Pasos),
              findall(C, member(item(C, _, _), Its), Claves) ),
            PlanPasos).

/* ---------------------------------------------------------------------
   1. Agrupamiento
   --------------------------------------------------------------------- */

%!  agrupar_items(+Items, -Grupos) is det.  Grupos = [Tipo-[item(...)]].
agrupar_items(Items, Grupos) :-
    findall(T-I, ( member(I, Items), I = item(_, _, T) ), Pares),
    keysort(Pares, Ordenados),
    group_pairs_by_key(Ordenados, Grupos).

%  Versión de la entrega original (se conserva para el informe).
agrupar_residuos_por_destino(Residuos, Grupos) :-
    findall(T-N, member(residuo(N, T), Residuos), Pares),
    keysort(Pares, Ordenados),
    group_pairs_by_key(Ordenados, G0),
    findall(grupo(T, Ns), member(T-Ns, G0), Grupos).

/* ---------------------------------------------------------------------
   2. Variantes de asignación
   --------------------------------------------------------------------- */

variante_grupos(Grupos, original, Grupos).
variante_grupos(Grupos, reciclables_al_punto_verde, [punto_verde-Fusion|Resto]) :-
    selectchk(contenedor_verde-IV, Grupos, R1),
    selectchk(punto_verde-IP, R1, Resto),
    append(IP, IV, Fusion).

/* ---------------------------------------------------------------------
   3 y 4. Evaluación exhaustiva de una variante
   eval(Clave, MejorOrden, Pendientes, RutasEvaluadas, KmGreedy, FuerzaBruta)
   --------------------------------------------------------------------- */

evaluar_variante(Grupos, LatU, LonU, Dia, Hora, K, Eval) :-
    candidatos_grupos(Grupos, LatU, LonU, Dia, Hora, K, Cands, Pendientes),
    items_pendientes(Pendientes, NPend),
    fuerza_bruta(Cands, Dia, Hora, FuerzaBruta),
    (   Cands == []
    ->  Eval = eval(k(NPend, 0, 0.0), [], Pendientes, 0, 0.0, 0)
    ;   findall(k(Inf, D)-Orden,
                ( combinar_facilities(Cands, Sel),
                  permutation(Sel, Orden),
                  longitud_tour(LatU, LonU, Orden, D),
                  ( factible(Hora, LatU, LonU, Orden) -> Inf = 0 ; Inf = 1 ) ),
                Rutas),
        length(Rutas, NRutas),
        keysort(Rutas, [k(Inf, DMin)-Mejor|_]),
        vecino_mas_cercano(LatU, LonU, Cands, KmGreedy),
        Eval = eval(k(NPend, Inf, DMin), Mejor, Pendientes, NRutas, KmGreedy, FuerzaBruta)
    ).

candidatos_grupos([], _, _, _, _, _, [], []).
candidatos_grupos([T-Is|R], LatU, LonU, Dia, Hora, K, Cands, Pend) :-
    mas_cercanas(T, Dia, Hora, LatU, LonU, K, Fs),
    (   Fs == []
    ->  Cands = Cands1, Pend = [pendiente(T, Is)|Pend1]
    ;   Cands = [cand(T, Is, Fs)|Cands1], Pend = Pend1
    ),
    candidatos_grupos(R, LatU, LonU, Dia, Hora, K, Cands1, Pend1).

items_pendientes(Pend, N) :-
    aggregate_all(sum(L), ( member(pendiente(_, Is), Pend), length(Is, L) ), N).

%!  combinar_facilities(+Cands, -Seleccion) is nondet.
%   Producto cartesiano: una facility candidata por grupo.
combinar_facilities([], []).
combinar_facilities([cand(T, Is, Fs)|R], [sel(T, Is, F)|RS]) :-
    member(F, Fs),
    combinar_facilities(R, RS).

%!  longitud_tour(+LatU, +LonU, +Seleccion, -Km) is det.
%   Recorrido cerrado: casa -> s1 -> ... -> sn -> casa.
longitud_tour(LatU, LonU, Sel, Km) :-
    foldl(tramo, Sel, LatU-LonU-0.0, LatF-LonF-Parcial),
    distancia_km(LatF, LonF, LatU, LonU, Vuelta),
    Km is Parcial + Vuelta.

tramo(sel(_, _, fac(_, _, _, Lat, Lon, _, _, _)), La0-Lo0-Acc, Lat-Lon-Acc1) :-
    distancia_km(La0, Lo0, Lat, Lon, D),
    Acc1 is Acc + D.

/* ---------------------------------------------------------------------
   Ventanas de tiempo
   --------------------------------------------------------------------- */

velocidad_kmh(4.5).
minutos_por_parada(5).

%!  factible(+Hora, +LatU, +LonU, +Orden) is semidet.
%   Sin hora indicada se asume que la persona sale cuando le convenga:
%   empezar a las 0 h con espera permitida es el caso más permisivo, y
%   descarta órdenes imposibles (p. ej. ir a las 19 h a un lugar y después
%   a otro que cerró a las 14 h).
factible(todo_el_dia, LatU, LonU, Orden) :- !,
    factible(0, LatU, LonU, Orden).
factible(Hora, LatU, LonU, Orden) :-
    foldl(llegar, Orden, LatU-LonU-Hora, _).

llegar(sel(_, _, fac(_, _, _, Lat, Lon, De, Ha, _)), La-Lo-T, Lat-Lon-TSale) :-
    llegada(La, Lo, Lat, Lon, T, De, Llegada),
    Llegada < Ha,
    minutos_por_parada(M),
    TSale is Llegada + M / 60.

llegada(La, Lo, Lat, Lon, T, De, Llegada) :-
    distancia_km(La, Lo, Lat, Lon, D),
    velocidad_kmh(V),
    Llegada is max(T + D / V, De).

%!  horas_llegada(+Hora, +LatU, +LonU, +Pasos, -Horas) is det.
%   Hora estimada (decimal) de llegada a cada paso; [] si no hay hora.
horas_llegada(todo_el_dia, _, _, _, []) :- !.
horas_llegada(Hora, LatU, LonU, Pasos, Horas) :-
    foldl(hora_paso, Pasos, Horas, LatU-LonU-Hora, _).

hora_paso(paso(_, _, _, Lat, Lon, De, _, _, _), Llegada, La-Lo-T, Lat-Lon-TSale) :-
    llegada(La, Lo, Lat, Lon, T, De, Llegada),
    minutos_por_parada(M),
    TSale is Llegada + M / 60.

/* ---------------------------------------------------------------------
   Heurística de comparación: vecino más cercano (greedy, O(d^2 K)).
   Sirve para mostrar en el front cuánto mejora la búsqueda exacta.
   --------------------------------------------------------------------- */

vecino_mas_cercano(LatU, LonU, Cands, Km) :-
    greedy(Cands, LatU, LonU, LatU, LonU, 0.0, Km).

greedy([], La, Lo, LatU, LonU, Acc, Km) :-
    distancia_km(La, Lo, LatU, LonU, V),
    Km is Acc + V.
greedy(Cands, La, Lo, LatU, LonU, Acc, Km) :-
    Cands \= [],
    findall(D-(C-Lat-Lon),
            ( member(C, Cands), C = cand(_, _, Fs),
              member(fac(_, _, _, Lat, Lon, _, _, _), Fs),
              distancia_km(La, Lo, Lat, Lon, D) ),
            Opciones),
    keysort(Opciones, [D-(Elegido-Lat1-Lon1)|_]),
    selectchk(Elegido, Cands, Resto),
    Acc1 is Acc + D,
    greedy(Resto, Lat1, Lon1, LatU, LonU, Acc1, Km).

%  Cantidad de recorridos que habría que evaluar SIN la poda de K
%  candidatos: (producto de |facilities del grupo|) x d!
fuerza_bruta(Cands, Dia, Hora, Total) :-
    length(Cands, D),
    factorial(D, F),
    foldl(prod_facilities(Dia, Hora), Cands, 1, P),
    Total is P * F.

prod_facilities(Dia, Hora, cand(T, _, _), Acc, Acc1) :-
    contar_facilities(T, Dia, Hora, N),
    Acc1 is Acc * N.

factorial(0, 1) :- !.
factorial(N, F) :- N1 is N - 1, factorial(N1, F1), F is N * F1.

/* ---------------------------------------------------------------------
   5. Pasos y pendientes
   paso(Tipo, Subtipo, Nombre, Lat, Lon, Desde, Hasta, TramoKm, Items)
   --------------------------------------------------------------------- */

construir_pasos(LatU, LonU, Orden, Pasos, KmTotal, KmRegreso) :-
    construir_pasos_(Orden, LatU, LonU, 0.0, Pasos, LatF, LonF, KmIda),
    distancia_km(LatF, LonF, LatU, LonU, KmRegreso),
    KmTotal is KmIda + KmRegreso.

construir_pasos_([], La, Lo, Acc, [], La, Lo, Acc).
construir_pasos_([sel(T, Is, fac(_, Sub, N, Lat, Lon, De, Ha, _))|R], La0, Lo0, Acc,
                 [paso(T, Sub, N, Lat, Lon, De, Ha, D, Is)|RP], LaF, LoF, Tot) :-
    distancia_km(La0, Lo0, Lat, Lon, D),
    Acc1 is Acc + D,
    construir_pasos_(R, Lat, Lon, Acc1, RP, LaF, LoF, Tot).

motivo_pendiente(Dia, pendiente(T, Is), pendiente(T, Is, Motivo)) :-
    (   proximo_dia_disponible(T, Dia, DiaProx, De, Ha)
    ->  Motivo = proximo(DiaProx, De, Ha)
    ;   Motivo = sin_servicio
    ).
