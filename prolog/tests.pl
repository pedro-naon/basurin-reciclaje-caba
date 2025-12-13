/*  tests.pl – pruebas unitarias (plunit)
    Ejecutar desde la raíz:   swipl -g run_tests -t halt prolog/tests.pl
*/

:- encoding(utf8).
:- ensure_loaded(main).
:- use_module(library(plunit)).

/* ---------------------------------------------------------------------
   Motor experto: cada test verifica la ACCIÓN FINAL y que sea única
   (det), para que un test no pueda pasar "por backtracking".
   --------------------------------------------------------------------- */

:- begin_tests(motor_experto).

test(plastico_limpio, [true(A == reciclar_verde)])        :- accion_final(plastico, [2, 2], A).
test(plastico_sucio_se_limpia, [true(A == limpiar_y_verde)]) :- accion_final(plastico, [1, 2], A).
test(plastico_envoltorio_ecobotella, [true(A == ecobotella)]) :- accion_final(plastico, [2, 1], A).
test(vidrio_entero_limpio, [true(A == reciclar_verde)])   :- accion_final(vidrio, [2, 2], A).
test(vidrio_sucio_se_limpia, [true(A == limpiar_y_verde)]) :- accion_final(vidrio, [1, 2], A).
test(vidrio_roto_basura, [true(A == humedo_negrogris)])   :- accion_final(vidrio, [2, 1], A).
test(vidrio_roto_y_sucio_basura, [true(A == humedo_negrogris)]) :- accion_final(vidrio, [1, 1], A).
test(papel_grasa_basura, [true(A == humedo_negrogris)])   :- accion_final(papel, [2, 1], A).
test(papel_mojado_secar, [true(A == limpiar_y_verde)])    :- accion_final(papel, [1, 2], A).
test(carton_pizza_basura, [true(A == humedo_negrogris)])  :- accion_final(carton, [2, 1], A).
test(metal_limpio, [true(A == reciclar_verde)])           :- accion_final(metal, [2], A).
test(tetra_brik_verde, [true(A == reciclar_verde)])       :- accion_final(compuesto, [2], A).
test(organico_vegetal_compost, [true(A == compost_organico)]) :- accion_final(organico, [1, 2], A).
test(organico_con_carne_basura, [true(A == humedo_negrogris)]) :- accion_final(organico, [1, 1], A).
test(organico_no_vegetal_basura, [true(A == humedo_negrogris)]) :- accion_final(organico, [2, 2], A).
test(aceite_listo_punto_verde, [true(A == centro_especial)]) :- accion_final(aceite, [1, 1], A).
test(aceite_sin_envasar, [true(A == aceite_preparar_bien)]) :- accion_final(aceite, [1, 2], A).
test(aceite_motor_especial, [true(A == disp_especial)])   :- accion_final(aceite, [2, 1], A).
test(pilas_domesticas_punto_verde, [true(A == centro_especial)]) :- accion_final(pilas, [1], A).
test(bateria_auto_especial, [true(A == disp_especial)])   :- accion_final(pilas, [2], A).
test(raee_punto_verde, [true(A == centro_especial)])      :- accion_final(raee, [1], A).
test(ropa_buena_donar, [true(A == donar)])                :- accion_final(textil, [1], A).
test(ropa_rota_pvm, [true(A == textil_pvm)])              :- accion_final(textil, [2], A).
test(mueble_voluminoso, [true(A == voluminoso)])          :- accion_final(madera, [1], A).
test(neumatico_especial, [true(A == disp_especial)])      :- accion_final(caucho, [], A).
test(ceramica_basura, [true(A == humedo_negrogris)])      :- accion_final(ceramica, [], A).
test(panial_basura, [true(A == humedo_negrogris)])        :- accion_final(no_reciclable, [], A).

% La acción base "reutilizar" nunca es final: siempre la refina una regla.
test(accion_base_definida, [forall(residuo(_, R, _))]) :-
    accion(R, A),
    ( accion_info(A, _, _, _) -> true ; A == reutilizar ).
test(todas_las_finales_tienen_destino,
     [forall((residuo(_, R, _), atributos_por_residuo(R, As), length(As, N),
              length(Rs, N), maplist([X]>>member(X, [1, 2]), Rs)))]) :-
    accion_final(R, Rs, A), accion_info(A, _, _, _), destino(A, _), links_accion(A, _).
test(cada_residuo_tiene_propiedades, [forall(residuo(_, R, _))]) :-
    prop(R, reciclable, _), prop(R, peligroso, _), prop(R, t_degrad, _), dato(R, _).
test(objetos_respuestas_coherentes, [forall(objeto(Nom, R, Rs, _))]) :-
    atributos_por_residuo(R, As), length(As, N), length(Rs, N),
    ( accion_final(R, Rs, _) -> true ; throw(objeto_invalido(Nom)) ).

test(explicacion_tiene_5_pasos) :-
    explicar(vidrio, [2, 1], Pasos, humedo_negrogris),
    length(Pasos, 5).

test(compat_front_resolver) :-
    front_resolver(3, [2, 1], Txt),
    once(sub_atom(Txt, _, _, _, 'NEGRO')).

:- end_tests(motor_experto).

/* ---------------------------------------------------------------------
   Autómatas
   --------------------------------------------------------------------- */

:- begin_tests(automatas).

test(afd_acepta_dos_respuestas, [true(Ac-QF == si-ok)]) :-
    afd_simular(2, [r, 1, 2], T, Ac), last(T, t(_, _, QF)).
test(afd_volver, [true(Ac-QF == si-back)]) :-
    afd_simular(2, [r, 1, 0], T, Ac), last(T, t(_, _, QF)).
test(afd_simbolo_invalido, [true(Ac == no)]) :-
    afd_simular(2, [r, 7], _, Ac).
test(afd_incompleto_no_acepta, [true(Ac == no)]) :-
    afd_simular(2, [r, 1], _, Ac).
test(afd_sin_preguntas, [true(Ac == si)]) :-
    afd_simular(0, [r], _, Ac).
test(afd_entrada_de_mas, [true(Ac == no)]) :-
    afd_simular(1, [r, 1, 2], _, Ac).
test(mt_acepta, [true(QF == ok)])   :- mt_simular([1, 2, 1], _, QF).
test(mt_vuelve, [true(QF == back)]) :- mt_simular([1, 0, 2], _, QF).
test(mt_error, [true(QF == err)])   :- mt_simular([1, 5], _, QF).
test(mt_cinta_vacia, [true(QF == ok)]) :- mt_simular([], _, QF).

:- end_tests(automatas).

/* ---------------------------------------------------------------------
   Datos y planificación (requieren cargar los GeoJSON)
   --------------------------------------------------------------------- */

:- begin_tests(datos, [setup(cargar_todo)]).

test(hay_contenedores) :-
    aggregate_all(count, contenedor_verde(_, _, _, _), V), V > 1000,
    aggregate_all(count, contenedor_negro(_, _, _, _), N), N > 10000.
test(todo_punto_verde_tiene_horario, [forall(punto_verde(_, Nom, _, _))]) :-
    once(horario_punto_verde(Nom, _, _, _)).
test(todo_horario_pv_tiene_ubicacion, [forall(horario_punto_verde(Nom, _, _, _))]) :-
    once(punto_verde(_, Nom, _, _)).
test(todo_pvm_tiene_horario, [forall(punto_verde_movil_espacio(Nom, _, _, _))]) :-
    once(horario_punto_verde_movil(Nom, _, _, _)).
test(coordenadas_en_caba, [forall(punto_verde(_, _, Lat, Lon))]) :-
    Lat > -34.71, Lat < -34.52, Lon > -58.54, Lon < -58.33.
% Obelisco -> Congreso: ~1,2 km en línea recta.
test(haversine_obelisco_congreso, [true(abs(D - 1.21) < 0.05)]) :-
    distancia_km(-34.6037, -58.3816, -34.6097, -58.3926, D).

% La búsqueda con caja tiene que dar lo mismo que el recorrido completo.
test(caja_equivale_a_busqueda_completa,
     [forall(member(La-Lo, [-34.6037-(-58.3816), -34.55-(-58.47), -34.66-(-58.50), -34.70-(-58.53)]))]) :-
    forall(member(T, [contenedor_verde, contenedor_negro, punto_verde]),
           ( mas_cercanas(T, jueves, todo_el_dia, La, Lo, 3, A),
             cercanas_en_caja(T, jueves, todo_el_dia, La, Lo, inf, 3, B),
             A == B )).

test(conteo_rapido_igual_al_real, [forall(member(T-D, [contenedor_negro-lunes, contenedor_negro-sabado, contenedor_verde-sabado]))]) :-
    contar_facilities(T, D, todo_el_dia, N),
    aggregate_all(count, facility(T, _, _, _, _, D, _, _), N).

:- end_tests(datos).

:- begin_tests(plan, [setup(cargar_todo)]).

% Obelisco, miércoles a las 15 h.
obelisco(-34.6037, -58.3816).

test(plan_cada_item_va_a_su_destino) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(plastico, [2, 2]), sel(vidrio, [2, 1]), sel(aceite, [1, 1])],
                         La, Lo, miercoles, 15, plan(Pasos, Pend, _, _), []),
    Pend == [],
    forall(member(paso(T, _, _, _, _, _, _, _, Its), Pasos),
           forall(member(item(_, _, T0), Its),
                  ( T0 == T ; T0 == contenedor_verde, T == punto_verde ))),
    % el vidrio roto (ítem 2) tiene que terminar en un contenedor negro
    once(( member(paso(contenedor_negro, _, _, _, _, _, _, _, ItsN), Pasos),
           memberchk(item(2, _, _), ItsN) )).

test(sabado_basura_queda_pendiente_para_domingo) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(no_reciclable, [])], La, Lo, sabado, todo_el_dia,
                         plan([], [pendiente(contenedor_negro, _, proximo(domingo, 19, 21))], _, _), _).

test(despues_de_las_21_basura_pasa_al_dia_siguiente) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(no_reciclable, [])], La, Lo, lunes, 22,
                         plan([], [pendiente(_, _, proximo(martes, 19, 21))], _, _), _).

test(sin_ruta_no_genera_pasos) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(textil, [1])], La, Lo, lunes, todo_el_dia,
                         plan([], [], _, _), [1-textil-donar]).

test(ruta_optima_no_peor_que_greedy) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(plastico, [2, 2]), sel(ceramica, []), sel(pilas, [1])],
                         La, Lo, jueves, todo_el_dia,
                         plan(_, _, resumen(Km, _, _), stats(_, _, _, NR, KmG, _)), _),
    NR > 0, Km =< KmG + 1.0e-9.

test(compat_plan_disposicion_5) :-
    obelisco(La, Lo),
    plan_disposicion([residuo(plastico, contenedor_verde)], La, Lo, lunes, Pasos),
    Pasos = [paso(contenedor_verde, _, _, _, 0, 24, [plastico])].

% Ventanas de tiempo: a las 18:40 no se llega a un Punto Verde que cierra a
% las 19 y a la vez al contenedor negro; el plan debe ser factible.
test(ventanas_de_tiempo_llegadas_a_tiempo) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(no_reciclable, []), sel(pilas, [1])], La, Lo, miercoles, 14,
                         plan(Pasos, [], _, _), _),
    horas_llegada(14, La, Lo, Pasos, Hs),
    forall(nth1(I, Pasos, paso(_, _, _, _, _, _, Ha, _, _)),
           ( nth1(I, Hs, H), H < Ha )).

% Sin hora: el orden igual tiene que ser realizable (PVM de 10 a 14 h antes
% que el contenedor negro de 19 a 21 h).
test(sin_hora_orden_realizable) :-
    obelisco(La, Lo),
    plan_desde_seleccion([sel(vidrio, [2, 1]), sel(aceite, [1, 1])], La, Lo, miercoles,
                         todo_el_dia, plan(Pasos, [], _, _), []),
    horas_llegada(0, La, Lo, Pasos, Hs),
    forall(nth1(I, Pasos, paso(_, _, _, _, _, _, Ha, _, _)), ( nth1(I, Hs, H), H < Ha )).

:- end_tests(plan).
