/*  servidor.pl
    ----------------------------------------------------------------------
    Servidor HTTP de Basurín (SWI-Prolog puro, sin Python).
    Sirve el front (carpeta ../web) y una API JSON:

      GET  /api/info                      metadatos, conteos, enlaces, teoría
      GET  /api/residuos                  categorías + preguntas + propiedades
      GET  /api/objetos                   diccionario de objetos cotidianos
      POST /api/resolver   {residuo, respuestas}
      POST /api/plan       {items:[{residuo,respuestas}], lat, lon, dia, hora}
      GET  /api/puntos                    Puntos Verdes fijos y móviles
      GET  /api/cercanos?lat&lon&tipo=verde|negro&n=40
      GET  /api/automata?n=2&entrada=r,1,2
      GET  /api/matriz                    decisión para TODAS las combinaciones
*/

:- encoding(utf8).
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_parameters)).

:- dynamic web_dir/1.
:- discontiguous api_/3.
:- prolog_load_context(directory, D),
   directory_file_path(D, '../web', W0),
   absolute_file_name(W0, W),
   retractall(web_dir(_)),
   asserta(web_dir(W)).

:- http_handler(root(api/info),     api(info),     [method(get)]).
:- http_handler(root(api/residuos), api(residuos), [method(get)]).
:- http_handler(root(api/objetos),  api(objetos),  [method(get)]).
:- http_handler(root(api/resolver), api(resolver), [method(post)]).
:- http_handler(root(api/plan),     api(plan),     [method(post)]).
:- http_handler(root(api/puntos),   api(puntos),   [method(get)]).
:- http_handler(root(api/cercanos), api(cercanos), [method(get)]).
:- http_handler(root(api/automata), api(automata), [method(get)]).
:- http_handler(root(api/matriz),   api(matriz),   [method(get)]).
:- http_handler(root(.),            servir_web,    [prefix]).

%!  servidor_iniciar(+Puerto) is det.  Escucha sólo en localhost.
servidor_iniciar(Puerto) :-
    http_server(http_dispatch, [port(localhost:Puerto)]).

servidor_detener(Puerto) :-
    catch(http_stop_server(localhost:Puerto, []), _, true).

%  Ojo: las carpetas del front se llaman estilos/ y scripts/ porque SWI-Prolog
%  ya reserva /css/ y /js/ para los recursos de sus propias librerías HTTP.
servir_web(Request) :-
    web_dir(Dir),
    http_reply_from_files(Dir, [indexes(['index.html'])], Request).
servir_web(Request) :-
    http_404([], Request).

/* ---------------------------------------------------------------------
   Envoltorio común: errores -> JSON
   --------------------------------------------------------------------- */

api(Accion, Request) :-
    catch(( api_(Accion, Request, Respuesta)
          -> reply_json_dict(Respuesta)
          ;  reply_json_dict(_{error: "No se pudo procesar la consulta."}, [status(400)])
          ),
          E,
          ( message_to_codes_safe(E, Msg),
            print_message(warning, format("Basurín API ~w: ~s", [Accion, Msg])),
            reply_json_dict(_{error: Msg}, [status(400)]) )).

message_to_codes_safe(error(domain_error(Que, Valor), _), Msg) :- !,
    format(string(Msg), "Valor inválido para ~w: ~w", [Que, Valor]).
message_to_codes_safe(error(existence_error(Que, Valor), _), Msg) :- !,
    format(string(Msg), "Falta el dato ~w (~w)", [Valor, Que]).
message_to_codes_safe(E, Msg) :-
    catch(message_to_codes(E, _, Codes), _, fail), !,
    string_codes(Msg, Codes).
message_to_codes_safe(E, Msg) :- format(string(Msg), "~q", [E]).

leer_json(Request, Dict) :- http_read_json_dict(Request, Dict, [value_string_as(atom)]).

r2(X, Y) :- Y is round(X * 100) / 100.

/* ---------------------------------------------------------------------
   /api/info
   --------------------------------------------------------------------- */

api_(info, _, _{ nombre: "Basurín",
                 conteos: _{ contenedores_verdes: CV, contenedores_negros: CN,
                             puntos_verdes: PV, puntos_verdes_moviles: PVM,
                             residuos: NR, objetos: NO, reglas_base: RB,
                             reglas_refinamiento: RR },
                 links: Links,
                 complejidad: Comp,
                 np_tsp: NP,
                 dias: Dias }) :-
    aggregate_all(count, contenedor_verde(_, _, _, _), CV),
    aggregate_all(count, contenedor_negro(_, _, _, _), CN),
    aggregate_all(count, punto_verde(_, _, _, _), PV),
    aggregate_all(count, punto_verde_movil_espacio(_, _, _, _), PVM),
    aggregate_all(count, residuo(_, _, _), NR),
    aggregate_all(count, objeto(_, _, _, _), NO),
    predicate_property(accion_regla(_, _, _), number_of_clauses(RB)),
    predicate_property(refina_regla(_, _, _, _, _), number_of_clauses(RR)),
    findall(_{clave: K, texto: T, url: U}, link(K, T, U), Links),
    complexity_summary(Comp),
    np_tsp_summary(NP),
    findall(_{id: N, clave: D, label: L}, (dia_por_num(N, D), dia_label(D, L)), Dias).

/* ---------------------------------------------------------------------
   /api/residuos y /api/objetos
   --------------------------------------------------------------------- */

api_(residuos, _, _{residuos: Lista}) :-
    findall(_{ id: N, clave: R, label: L, preguntas: Ps,
               reciclable: Rec, peligroso: Pel, degradacion: Deg, dato: Dato },
            ( residuo(N, R, L),
              findall(_{atributo: A, texto: T, ayuda: Ay}, pregunta(R, A, T, Ay), Ps),
              prop(R, reciclable, Rec), prop(R, peligroso, Pel),
              prop(R, t_degrad, Deg), dato_residuo(R, Dato) ),
            Lista).

api_(objetos, _, _{objetos: Lista}) :-
    findall(_{ nombre: Nom, residuo: N, clave: R, respuestas: Rs, sinonimos: Sin },
            ( objeto(Nom, R, Rs, Sin), residuo(N, R, _) ),
            Lista).

/* ---------------------------------------------------------------------
   /api/resolver
   --------------------------------------------------------------------- */

api_(resolver, Request, Out) :-
    leer_json(Request, In),
    get_dict(residuo, In, N0), entero(N0, N),
    ( get_dict(respuestas, In, Rs0) -> true ; Rs0 = [] ),
    maplist(entero, Rs0, Rs),
    resolver_dict(N, Rs, Out).

entero(X, X) :- integer(X), !.
entero(X, N) :- number(X), !, N is truncate(X).
entero(X, N) :- atom(X), atom_number(X, N0), !, N is truncate(N0).
entero(X, _) :- domain_error(entero, X).

resolver_dict(N, Rs, _{ residuo: N, clave: R, label: L, accion: Final, titulo: Tit,
                        color: Color, tipo_destino: Tipo, destino_label: DL,
                        preparacion: Prep, recomendacion: Dest, degradacion: Deg,
                        dato: Dato, descripcion: Desc, links: Links,
                        explicacion: Exp, afd: AFD }) :-
    (   residuo(N, R, L) -> true
    ;   domain_error(residuo, N)
    ),
    explicar(R, Rs, Pasos, Final),
    accion_info(Final, Tipo, Color, Tit),
    destino_label(Tipo, DL),
    prep(R, Final, Prep), destino(Final, Dest),
    prop(R, t_degrad, Deg), dato_residuo(R, Dato),
    descripcion_item(R, Final, Desc),
    links_accion(Final, Ks),
    findall(_{texto: T, url: U}, (member(K, Ks), link(K, T, U)), Links),
    findall(_{etapa: E, texto: T}, member(paso_exp(E, T), Pasos), Exp),
    atributos_por_residuo(R, Attrs), length(Attrs, NP),
    afd_dict(NP, [r|Rs], AFD).

/* ---------------------------------------------------------------------
   /api/plan
   --------------------------------------------------------------------- */

api_(plan, Request, Out) :-
    leer_json(Request, In),
    get_dict(items, In, ItemsIn),
    get_dict(lat, In, Lat), number(Lat),
    get_dict(lon, In, Lon), number(Lon),
    get_dict(dia, In, Dia0), entero(Dia0, DiaN),
    (   dia_por_num(DiaN, Dia) -> true ; domain_error(dia_1_a_7, DiaN) ),
    hora_param(In, Hora),
    findall(sel(R, Rs),
            ( member(It, ItemsIn),
              get_dict(residuo, It, N0), entero(N0, N), residuo(N, R, _),
              ( get_dict(respuestas, It, Rs0) -> true ; Rs0 = [] ),
              maplist(entero, Rs0, Rs) ),
            Sel),
    get_time(T0),
    plan_desde_seleccion(Sel, Lat, Lon, Dia, Hora, Plan, SinRuta),
    get_time(T1),
    Ms is round((T1 - T0) * 1000),
    plan_dict(Plan, SinRuta, Lat, Lon, Hora, Ms, Out).

hora_param(In, Hora) :-
    (   get_dict(hora, In, H0), number(H0)
    ->  Hora is truncate(H0)
    ;   Hora = todo_el_dia
    ).

plan_dict(plan(Pasos, Pend, resumen(Km, KmReg, Var), stats(D, K, NV, NR, KmG, FB)),
          SinRuta, Lat, Lon, Hora, Ms,
          _{ pasos: PasosJ, pendientes: PendJ, sin_ruta: SinJ,
             resumen: _{ km_total: KmR, km_regreso: KmRegR, minutos_total: Min,
                         variante: Var, hora: HoraJ },
             stats: _{ destinos: D, candidatos_por_destino: K, variantes: NV,
                       rutas_evaluadas: NR, km_greedy: KmGR, fuerza_bruta: FB,
                       ms: Ms } }) :-
    horas_llegada(Hora, Lat, Lon, Pasos, Llegadas),
    findall(J, ( nth1(I, Pasos, P), llegada_i(I, Llegadas, Ll),
                 paso_dict(I, Hora, Ll, P, J) ), PasosJ),
    findall(J, ( member(Pe, Pend), pendiente_dict(Pe, J) ), PendJ),
    findall(_{ indice: Ix, clave: R, label: L, accion: A, titulo: Tit, preparacion: Prep },
            ( member(Ix-R-A, SinRuta), residuo_label(R, L),
              accion_info(A, _, _, Tit), prep(R, A, Prep) ),
            SinJ),
    r2(Km, KmR), r2(KmReg, KmRegR), r2(KmG, KmGR),
    minutos_caminando(Km, Min0), ( Pasos == [] -> Min = 0 ; Min = Min0 ),
    ( Hora == todo_el_dia -> HoraJ = null ; HoraJ = Hora ).

llegada_i(I, Llegadas, Ll) :- nth1(I, Llegadas, Ll), !.
llegada_i(_, _, null).

paso_dict(I, Hora, Llegada, paso(T, Sub, N, Lat, Lon, De, Ha, D, Its),
          _{ orden: I, tipo: T, subtipo: Sub, tipo_label: TL, nombre: N,
             lat: Lat, lon: Lon, desde: De, hasta: Ha, estado: Est,
             llegada: LlJ, a_tiempo: ATiempo,
             tramo_km: DR, minutos: Min, items: ItsJ }) :-
    destino_label(Sub, TL),
    estado_horario(De, Ha, Hora, Est),
    (   number(Llegada)
    ->  LlJ is round(Llegada * 60),
        ( Llegada < Ha -> ATiempo = true ; ATiempo = false )
    ;   LlJ = null, ATiempo = true
    ),
    r2(D, DR), minutos_caminando(D, Min),
    items_json(Its, ItsJ).

pendiente_dict(pendiente(T, Its, Motivo), _{ tipo: T, tipo_label: TL, items: ItsJ, proximo: P }) :-
    destino_label(T, TL),
    items_json(Its, ItsJ),
    (   Motivo = proximo(Dia, De, Ha)
    ->  dia_label(Dia, DL), P = _{ dia: Dia, dia_label: DL, desde: De, hasta: Ha }
    ;   P = null
    ).

items_json(Its, J) :-
    findall(_{ indice: I, descripcion: Desc, tipo_original: T },
            member(item(I, Desc, T), Its), J).

/* ---------------------------------------------------------------------
   /api/puntos y /api/cercanos
   --------------------------------------------------------------------- */

api_(puntos, _, _{ fijos: Fijos, moviles: Moviles }) :-
    findall(_{ nombre: N, lat: Lat, lon: Lon, horarios: Hs },
            ( punto_verde(_, N, Lat, Lon),
              findall(H, (horario_punto_verde(N, D, De, Ha), horario_dict(D, De, Ha, H)), Hs) ),
            Fijos),
    findall(_{ nombre: N, lat: Lat, lon: Lon, comuna: C, horarios: Hs },
            ( punto_verde_movil_espacio(N, Lat, Lon, C),
              findall(H, (horario_punto_verde_movil(N, D, De, Ha), horario_dict(D, De, Ha, H)), Hs) ),
            Moviles).

horario_dict(D, De, Ha, _{ dia: D, num: Num, dia_label: L, desde: De, hasta: Ha }) :-
    dia_por_num(Num, D), dia_label(D, L).

api_(cercanos, Request, _{ tipo: Tipo, puntos: Ps }) :-
    http_parameters(Request,
        [ lat(Lat,   [number]),
          lon(Lon,   [number]),
          tipo(Tipo, [oneof([verde, negro])]),
          n(N0,      [integer, default(40)]) ]),
    N is max(1, min(N0, 300)),
    findall(D-p(Dir, La, Lo),
            ( contenedor_de(Tipo, Dir, La, Lo),
              abs(La - Lat) < 0.03, abs(Lo - Lon) < 0.035,      % prefiltro ~3 km
              distancia_km(Lat, Lon, La, Lo, D) ),
            Pares),
    keysort(Pares, Ord),
    tomar_k(N, Ord, Sel),
    findall(_{ nombre: Dir, lat: La, lon: Lo, km: DR },
            ( member(D-p(Dir, La, Lo), Sel), r2(D, DR) ),
            Ps).

contenedor_de(verde, Dir, La, Lo) :- contenedor_verde(_, Dir, La, Lo).
contenedor_de(negro, Dir, La, Lo) :- contenedor_negro(_, Dir, La, Lo).

/* ---------------------------------------------------------------------
   /api/automata
   --------------------------------------------------------------------- */

api_(automata, Request, _{ n: N, afd: AFD, mt: MT }) :-
    http_parameters(Request,
        [ n(N0, [integer, default(2)]),
          entrada(E, [atom, default('')]) ]),
    N is max(0, min(N0, 5)),
    atomic_list_concat(Toks0, ',', E),
    exclude(==(''), Toks0, Toks),
    maplist(token_simbolo, Toks, Simbolos),
    afd_dict(N, Simbolos, AFD),
    (   Simbolos = [r|Resp] -> true ; Resp = Simbolos ),
    mt_dict(Resp, MT).

token_simbolo(r, r) :- !.
token_simbolo(T, S) :- atom_number(T, S), memberchk(S, [0, 1, 2]), !.
token_simbolo(_, x).

afd_dict(N, Simbolos, _{ traza: T, estado_final: QFN, acepta: Ac }) :-
    afd_simular(N, Simbolos, Traza, Ac),
    findall(_{ desde: A, simbolo: S, hacia: B },
            ( member(t(Q, S0, Q1), Traza), estado_nombre(Q, A), estado_nombre(Q1, B),
              simbolo_json(S0, S) ),
            T),
    (   last(Traza, t(_, _, QF)) -> true ; afd_inicial(QF) ),
    estado_nombre(QF, QFN).

mt_dict(Entrada, _{ traza: T, estado_final: QF }) :-
    mt_simular(Entrada, Traza, QF),
    findall(_{ estado: Q, cabezal: P, cinta: C },
            ( member(conf(Q, P, C0), Traza), maplist(simbolo_json, C0, C) ),
            T).

simbolo_json(S, J) :- format(atom(J), '~w', [S]).

/* ---------------------------------------------------------------------
   /api/matriz: tabla de decisión completa (residuo x respuestas)
   --------------------------------------------------------------------- */

api_(matriz, _, _{ filas: Filas }) :-
    findall(_{ residuo: N, clave: R, label: L, preguntas: Ps, casos: Casos },
            ( residuo(N, R, L),
              findall(_{ atributo: A, texto: T }, pregunta(R, A, T, _), Ps),
              length(Ps, NP),
              findall(_{ respuestas: Rs, accion: Ac, color: C, titulo: Ti },
                      ( length(Rs, NP), maplist(binaria, Rs),
                        accion_final(R, Rs, Ac), accion_info(Ac, _, C, Ti) ),
                      Casos) ),
            Filas).

binaria(1).
binaria(2).
