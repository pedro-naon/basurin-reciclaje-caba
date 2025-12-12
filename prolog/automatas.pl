/*  automatas.pl
    ----------------------------------------------------------------------
    Modelos formales del diálogo de Basurín, implementados y ejecutables
    (en la entrega original sólo estaban dibujados como .dot fijos).

    AFD  A = (Q, Σ, δ, q0, F) parametrizado por N = cantidad de preguntas
         Q  = {s0, q1..qN, ok, back, err}
         Σ  = {r, 1, 2, 0, x}   r = residuo válido, x = cualquier otro símbolo
         q0 = s0                F = {ok, back}

    MT   M = (Q, Σ, Γ, δ, start, ok, err) que recorre la cinta de respuestas
         Q = {start, read, ok, back, err},  Γ = {1, 2, 0, x, b}  (b = blanco)
*/

:- encoding(utf8).
:- use_module(library(lists)).

/* ---------------------------------------------------------------------
   AFD
   --------------------------------------------------------------------- */

afd_inicial(s0).
afd_final(ok).
afd_final(back).

%!  afd_delta(+N, +Estado, +Simbolo, -Siguiente) is det.
afd_delta(N, s0, r, Sig) :- !, ( N =:= 0 -> Sig = ok ; Sig = q(1) ).
afd_delta(_, s0, _, err) :- !.
afd_delta(N, q(I), S, Sig) :- memberchk(S, [1, 2]), !,
    ( I < N -> I1 is I + 1, Sig = q(I1) ; Sig = ok ).
afd_delta(_, q(_), 0, back) :- !.
afd_delta(_, _, _, err).          % ok/back/err con más entrada, o símbolo inválido

%!  afd_simular(+N, +Simbolos, -Traza, -Acepta) is det.
%   Traza = [t(Estado, Simbolo, Siguiente)], Acepta = si | no.
afd_simular(N, Simbolos, Traza, Acepta) :-
    afd_inicial(Q0),
    afd_correr(Simbolos, N, Q0, Traza, QF),
    ( afd_final(QF) -> Acepta = si ; Acepta = no ).

afd_correr([], _, Q, [], Q).
afd_correr([S|Ss], N, Q, [t(Q, S, Q1)|T], QF) :-
    afd_delta(N, Q, S, Q1),
    afd_correr(Ss, N, Q1, T, QF).

estado_nombre(s0,   'S0').
estado_nombre(q(I), N) :- format(atom(N), 'Q~w', [I]).
estado_nombre(ok,   'OK').
estado_nombre(back, 'BACK').
estado_nombre(err,  'ERR').

%!  afd_dot(+N, -Dot) is det.  Diagrama Graphviz generado desde afd_delta/4.
afd_dot(N, Dot) :-
    findall(Q, ( Q = s0 ; between(1, N, I), Q = q(I) ), Activos),
    findall(L,
            ( member(Q, Activos), member(S-Et, [r-'residuo válido', 1-'1', 2-'2', 0-'0', x-'otro']),
              \+ (Q == s0, memberchk(S, [1, 2, 0])),
              \+ (Q \== s0, S == r),
              afd_delta(N, Q, S, Q1),
              estado_nombre(Q, A), estado_nombre(Q1, B),
              format(atom(L), '  ~w -> ~w [label="~w"];', [A, B, Et]) ),
            Lineas0),
    sort(Lineas0, Lineas),
    atomic_list_concat(Lineas, '\n', Cuerpo),
    format(atom(Dot),
'digraph AFD_Basurin {
  rankdir=LR;
  node [shape=circle, fontname="Helvetica"];
  OK [shape=doublecircle]; BACK [shape=doublecircle]; ERR [shape=circle, style=dashed];
  inicio [shape=point]; inicio -> S0;
~w
}
', [Cuerpo]).

/* ---------------------------------------------------------------------
   Máquina de Turing (decisora, sólo lectura con movimiento a derecha)
   mt_delta(Estado, Leido, Nuevo, Escribe, Mov)
   --------------------------------------------------------------------- */

mt_delta(start, X, read, X, s).
mt_delta(read, 1, read, 1, r).
mt_delta(read, 2, read, 2, r).
mt_delta(read, 0, back, 0, r).
mt_delta(read, b, ok,   b, s).
mt_delta(read, x, err,  x, s).

mt_final(ok). mt_final(back). mt_final(err).

%!  mt_simular(+Cinta, -Traza, -EstadoFinal) is det.
%   Traza = [conf(Estado, PosCabezal, Cinta)]. Cada símbolo fuera de
%   {1,2,0} se normaliza a x; al final de la cinta se agrega un blanco b.
mt_simular(Entrada, Traza, QF) :-
    maplist(simbolo_cinta, Entrada, C0),
    append(C0, [b], Cinta),
    once(mt_paso(start, 0, Cinta, Traza, QF, 50)).

mt_paso(Q, P, Cinta, [conf(Q, P, Cinta)], Q, _) :- mt_final(Q), !.
mt_paso(Q, P, Cinta, [conf(Q, P, Cinta)], err, 0) :- !.
mt_paso(Q, P, Cinta, [conf(Q, P, Cinta)|T], QF, Fuel) :-
    leer_cinta(Cinta, P, X),
    mt_delta(Q, X, Q1, W, Mov),
    escribir_cinta(Cinta, P, W, Cinta1),
    ( Mov == r -> P1 is P + 1 ; P1 = P ),
    Fuel1 is Fuel - 1,
    mt_paso(Q1, P1, Cinta1, T, QF, Fuel1).

leer_cinta(C, P, X) :- nth0(P, C, X), !.
leer_cinta(_, _, b).

escribir_cinta(C, P, W, C1) :-
    length(C, L),
    (   P < L
    ->  nth0(P, C, _, Resto), nth0(P, C1, W, Resto)
    ;   append(C, [W], C1)
    ).

simbolo_cinta(S, S) :- memberchk(S, [0, 1, 2]), !.
simbolo_cinta(_, x).

mt_dot(Dot) :-
    Dot =
'digraph MT_Basurin {
  rankdir=LR;
  node [shape=box, fontname="Helvetica"];
  OK [peripheries=2]; BACK [peripheries=2]; ERR [peripheries=2];
  START -> READ [label="inicio (S)"];
  READ -> READ  [label="1/1, R  ·  2/2, R"];
  READ -> BACK  [label="0/0, R"];
  READ -> OK    [label="b/b, S (fin de cinta)"];
  READ -> ERR   [label="otro símbolo"];
}
'.

%  Compatibilidad con la entrega original (dfa_dot/1 para 2 preguntas).
dfa_dot(Dot) :- afd_dot(2, Dot).
tm_dot(Dot)  :- mt_dot(Dot).

write_dot(File, DotAtom) :-
    setup_call_cleanup(open(File, write, S, [encoding(utf8)]),
                       write(S, DotAtom),
                       close(S)).

%!  generar_automatas is det.  Escribe docs/automatas/*.dot
:- dynamic automatas_dir/1.
:- prolog_load_context(directory, D), retractall(automatas_dir(_)), asserta(automatas_dir(D)).

generar_automatas :-
    automatas_dir(D),
    directory_file_path(D, '../docs/automatas', Out0),
    absolute_file_name(Out0, Out),
    make_directory_path(Out),
    generar_automatas_en(Out),
    format('Diagramas generados en ~w~n', [Out]).

generar_automatas_en(Dir) :-
    forall(between(0, 2, N),
           ( afd_dot(N, D),
             format(atom(F), '~w/afd_~w_preguntas.dot', [Dir, N]),
             write_dot(F, D) )),
    mt_dot(M), format(atom(FM), '~w/maquina_turing.dot', [Dir]), write_dot(FM, M).
