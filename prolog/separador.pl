:- set_prolog_flag(encoding, utf8).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(plunit)).

fix_io_encoding :-
  catch(set_stream(user_input,  encoding(utf8)),  _, true),
  catch(set_stream(user_output, encoding(utf8)),  _, true),
  catch(set_stream(user_error,  encoding(utf8)),  _, true).

link_mapa_reciclado('https://epok.buenosaires.gob.ar/mapasadmin/mapa_embebido/ciudad_limpia_reciclado').
link_organicos_guia('https://buenosaires.gob.ar/sites/default/files/media/document/2022/06/27/8bdc7b94579399e3d9ea7bfc5c1de94009fb5ed3.pdf').
link_puntos_verdes('https://buenosaires.gob.ar/espaciopublicoehigieneurbana/ciudadlimpia/reciclado/puntos-verdes').
link_pv_report('https://bacolaborativa.buenosaires.gob.ar/encuesta?id=304&nombre=Limpieza%20y%20Reciclado').
link_pvm_info('https://buenosaires.gob.ar/vicejefatura/ambiente/residuos-especiales/puntos-verdes-moviles').
link_pvm_cronograma('https://buenosaires.gob.ar/vicejefatura/ambiente/agencia-de-proteccion-ambiental/cronograma-de-puntos-verdes-moviles').
link_pilas('https://buenosaires.gob.ar/vicejefatura/ambiente/residuos-especiales/pilas-en-desuso').
link_raee('https://buenosaires.gob.ar/vicejefatura/ambiente/residuos-de-aparatos-electricos-y-electronicos-raees').
link_organicos('https://buenosaires.gob.ar/vicejefatura/ambiente/residuos-organicos').

link_html(URL, TextoVisible, Html) :-
  format(atom(Html),
    '<a href="~w" target="_blank" style="color:#0066cc; text-decoration:underline;">~w</a>',
    [URL, TextoVisible]).

link_mapa_reciclado_html(Html) :- link_mapa_reciclado(URL), link_html(URL, 'Mapa de contenedores verdes y Puntos Verdes (GCBA)', Html).
link_organicos_guia_html(Html) :- link_organicos_guia(URL), link_html(URL, 'esta guía de compostaje domiciliario', Html).
link_puntos_verdes_html(Html)  :- link_puntos_verdes(URL), link_html(URL, 'Más información sobre Puntos Verdes', Html).
link_pv_report_html(Html)      :- link_pv_report(URL), link_html(URL, 'reportarlo acá', Html).
link_pvm_info_html(Html)       :- link_pvm_info(URL), link_html(URL, 'Más información sobre Puntos Verdes Móviles', Html).
link_pvm_cronograma_html(Html) :- link_pvm_cronograma(URL), link_html(URL, 'Ver cronograma del mes', Html).
link_pilas_html(Html)          :- link_pilas(URL), link_html(URL, 'Programa de pilas en desuso (CABA)', Html).
link_raee_html(Html)           :- link_raee(URL), link_html(URL, 'RAEE – residuos electrónicos (CABA)', Html).
link_organicos_html(Html)      :- link_organicos(URL), link_html(URL, 'Residuos orgánicos y compostaje en CABA', Html).

front_text_info(accion_sobre, Texto) :-
  format(atom(Texto),
'Soy Basurín, un asistente de reciclaje pensado para la Ciudad de Buenos Aires (CABA),
hecho como Trabajo Práctico final con un motor lógico en Prolog.

¿Qué hago?
- Te guío paso a paso: elegís un tipo de residuo, respondés algunas preguntas
  y te digo cómo prepararlo (limpiar, separar, envasar),
  en qué tacho va (VERDE / NEGRO-GRIS / programa especial)
  y cuándo conviene llevarlo a un Punto Verde o Punto Verde Móvil.
- Uso las categorías de CABA:
  reciclables limpios y secos (papel/cartón, plástico, metal, vidrio, telgopor),
  orgánicos compostables (restos vegetales, yerba, café, hojas),
  basura (húmedos/no reciclables: pañales, colillas, chicles, vidrios rotos)
  y residuos especiales (pilas, RAEE, aceite vegetal usado, etc.).
- Integro la red real de la Ciudad:
  contenedores verdes, contenedores negros/grises, Puntos Verdes fijos y móviles,
  y programas de residuos especiales.', []).

front_text_info(accion_info_pv, Texto) :-
  front_text_info_corto(accion_info_pv, Texto).

front_text_info_corto(accion_info_pv, Texto) :-
  link_mapa_reciclado_html(MapaHtml),
  link_organicos_guia_html(GuiaHtml),
  link_puntos_verdes_html(PVHtml),
  link_pv_report_html(ReportHtml),
  link_pvm_info_html(PVMHtml),
  link_pvm_cronograma_html(PVMCronoHtml),
  format(atom(Texto),
'En la Ciudad de Buenos Aires se separa así:

• Reciclables LIMPIOS Y SECOS (papel, cartón, plástico, metal, vidrio, telgopor)
  → van en los contenedores verdes o a los Puntos Verdes.
  Ver mapa: ~w

• Residuos orgánicos (restos de frutas y verduras, yerba, café, hojas, cáscaras de huevo)
  → se pueden compostar o llevar a puntos de orgánicos.
  Se pueden dejar en los Puntos Verdes o compostar en casa con ~w

• Basura (húmedos/no reciclables: pañales, colillas, chicles, vidrios rotos, etc.)
  → va a los contenedores negros o grises.

• PUNTOS VERDES (plazas y parques)
  Podés dejar reciclables las 24 h en los contenedores y, en los horarios de atención,
  también residuos especiales y orgánicos:
  - Miércoles a viernes: 14 a 19 h.
  - Sábados y domingos: 12 a 17 h.
  Ver mapa: ~w
  Más información: ~w
  Si encontrás un Punto Verde cerrado en esos horarios, o residuos por fuera,
  podés ~w

• PUNTOS VERDES MÓVILES
  Los Puntos Verdes Móviles son camionetas que recorren los barrios de la Ciudad.
  Además de reciclables y residuos especiales, podés dejar:
  - CDs, DVDs y cartuchos de tinta
  - Bufandas, gorras y medias rotas o en desuso
  - Lamparitas y ecobotellas
  - Ovillos de lana, botones y otros materiales de reutilización

  Más información: ~w
  ~w',
    [MapaHtml, GuiaHtml, MapaHtml, PVHtml, ReportHtml, PVMHtml, PVMCronoHtml]).

front_text_info_corto(accion_sobre, Texto) :-
  Texto = 'Soy Basurín, un asistente de reciclaje para CABA.
Te ayudo a decidir en qué tacho va cada residuo, si hace falta limpiarlo
y cuándo llevarlo a un Punto Verde o Punto Verde Móvil.'.

front_lista_residuos(Lista) :-
  Lista = [
    0-'Finalizar',
    1-'Plástico',
    2-'Vidrio',
    3-'Papel',
    4-'Cartón',
    5-'Metal',
    6-'Orgánico / restos de comida',
    7-'Electrónico (RAEE)',
    8-'Pilas/baterías domiciliarias',
    9-'Textil / ropa',
    10-'Madera',
    11-'Caucho (neumáticos)',
    12-'Cerámica/porcelana',
    13-'Compuesto/multimaterial',
    14-'Aceite vegetal usado',
    15-'Telgopor (EPS)'
  ].

residuo_por_num(1,  plastico).
residuo_por_num(2,  vidrio).
residuo_por_num(3,  papel).
residuo_por_num(4,  carton).
residuo_por_num(5,  metal).
residuo_por_num(6,  organico).
residuo_por_num(7,  raee).
residuo_por_num(8,  pilas).
residuo_por_num(9,  textil).
residuo_por_num(10, madera).
residuo_por_num(11, caucho).
residuo_por_num(12, ceramica).
residuo_por_num(13, compuesto).
residuo_por_num(14, aceite).
residuo_por_num(15, telgopor).

prop(plastico,  reciclable, si).        prop(plastico,  peligroso, no). prop(plastico,  t_degrad, 'aprox. 400–500 años').
prop(vidrio,    reciclable, si).        prop(vidrio,    peligroso, no). prop(vidrio,    t_degrad, 'cientos de miles de años').
prop(papel,     reciclable, si).        prop(papel,     peligroso, no). prop(papel,     t_degrad, '2–6 semanas').
prop(carton,    reciclable, si).        prop(carton,    peligroso, no). prop(carton,    t_degrad, '2–3 meses').
prop(metal,     reciclable, si).        prop(metal,     peligroso, no). prop(metal,     t_degrad, '50–500 años').
prop(organico,  reciclable, parcial).   prop(organico,  peligroso, no). prop(organico,  t_degrad, 'meses si se compuesta bien').
prop(raee,      reciclable, si).        prop(raee,      peligroso, si). prop(raee,      t_degrad, 'alto, con componentes peligrosos').
prop(peligroso, reciclable, no).        prop(peligroso, peligroso, si). prop(peligroso, t_degrad, 'variable').
prop(textil,    reciclable, parcial).   prop(textil,    peligroso, no). prop(textil,    t_degrad, '1–5 años').
prop(madera,    reciclable, parcial).   prop(madera,    peligroso, no). prop(madera,    t_degrad, '1–3 años').
prop(pilas,     reciclable, no).        prop(pilas,     peligroso, si). prop(pilas,     t_degrad, 'alto, con metales pesados').
prop(caucho,    reciclable, parcial).   prop(caucho,    peligroso, no). prop(caucho,    t_degrad, '50–80 años').
prop(ceramica,  reciclable, no).        prop(ceramica,  peligroso, no). prop(ceramica,  t_degrad, 'más de 1000 años').
prop(compuesto, reciclable, parcial).   prop(compuesto, peligroso, no). prop(compuesto, t_degrad, '200–500 años').
prop(aceite,    reciclable, si).        prop(aceite,    peligroso, no). prop(aceite,    t_degrad, 'muy alto si se vierte en agua o suelo').
prop(telgopor,  reciclable, si).        prop(telgopor,  peligroso, no). prop(telgopor,  t_degrad, 'muy largo, plástico expandido').

dato(plastico,
  'Muchos plásticos de un solo uso se pueden juntar como ecobotellas y llevar a Puntos Verdes.').
dato(vidrio,
  'El vidrio se puede reciclar muchas veces si llega limpio y separado por tipo.').
dato(papel,
  'El papel se puede reciclar varias veces hasta que la fibra pierde calidad. Mojado o muy grasoso deja de servir.').
dato(carton,
  'El cartón limpio es muy valioso; el de pizza con mucha grasa suele ir a basura.').
dato(metal,
  'Reciclar aluminio ahorra gran parte de la energía frente a producirlo desde cero.').
dato(organico,
  'Los restos vegetales se pueden convertir en compost y mejorar suelos en vez de ir a relleno sanitario.').
dato(raee,
  'Muchos RAEE contienen metales valiosos y plásticos reciclables, pero también partes peligrosas si se gestionan mal.').
dato(pilas,
  'Una pila mal gestionada puede contaminar grandes volúmenes de agua y suelo; por eso se reciben aparte.').
dato(textil,
  'La ropa en buen estado puede donarse o venderse, alargando su vida útil y disminuyendo residuos.').
dato(madera,
  'La madera sin tratar puede reutilizarse o compostarse; la tratada requiere gestión especial.').
dato(caucho,
  'Los neumáticos se pueden reciclar o coprocesar en industrias específicas, evitando quemas a cielo abierto.').
dato(ceramica,
  'La cerámica no va con el vidrio porque arruina su fusión en hornos de reciclado.').
dato(compuesto,
  'Separar envases multicapa cuando se pueda mejora mucho la recuperabilidad.').
dato(aceite,
  'El aceite vegetal usado se puede transformar en biodiésel si se entrega correctamente en Puntos Verdes.').
dato(telgopor,
  'El telgopor limpio se puede compactar y reciclar; su bajo peso y alto volumen lo vuelven complejo si está sucio.').
dato(_, 'Separar limpio, seco y por tipo de material mejora la recuperación de toda la ciudad.').

peligroso(R)           :- prop(R, peligroso, si).
reciclable_si(R)       :- prop(R, reciclable, si).
reciclable_parcial(R)  :- prop(R, reciclable, parcial).
reciclable_no(R)       :- prop(R, reciclable, no).

accion(raee,    centro_especial) :- !.
accion(pilas,   centro_especial) :- !.
accion(aceite,  centro_especial) :- !.
accion(R, disp_especial)         :- peligroso(R), !.
accion(organico, compost_organico) :- !.
accion(R, reciclar_verde) :-
  reciclable_si(R), \+ peligroso(R),
  member(R, [plastico, vidrio, papel, carton, metal, telgopor]), !.
accion(R, condicional_verdgris) :-
  reciclable_parcial(R), \+ peligroso(R), !.
accion(R, humedo_negrogris) :-
  reciclable_no(R), \+ peligroso(R).

refina_accion(vidrio, _Base, ctx(si,_,_,_,_), humedo_negrogris) :- !.
refina_accion(vidrio, _Base, ctx(_,_,si,_,_), humedo_negrogris) :- !.
refina_accion(plastico, Base, ctx(si,_,_,_,_), humedo_negrogris) :-
  Base = reciclar_verde, !.
refina_accion(R, Base, ctx(si,_,_,_,_), limpiar_y_verde) :-
  Base = reciclar_verde,
  member(R, [telgopor, metal, compuesto]), !.
refina_accion(R, Base, ctx(_,si,_,_,_), humedo_negrogris) :-
  member(R, [papel, carton]),
  (Base = reciclar_verde ; Base = condicional_verdgris), !.
refina_accion(madera, _, ctx(_,_,_,_,si), disp_especial) :- !.
refina_accion(organico, _, ctx(_,si,_,_,_), compost_organico) :- !.
refina_accion(organico, _, ctx(_,no,_,_,_), humedo_negrogris) :- !.
refina_accion(aceite, centro_especial, ctx(si,si,_,_,_), centro_especial) :- !.
refina_accion(aceite, centro_especial, _, aceite_preparar_bien) :- !.
refina_accion(raee, Base, ctx(_,_,_,si,_), Base) :- !.
refina_accion(_, Base, _, Base).

accion_final_a_tipo_destino(reciclar_verde,       contenedor_verde).
accion_final_a_tipo_destino(limpiar_y_verde,      contenedor_verde).
accion_final_a_tipo_destino(condicional_verdgris, contenedor_verde).
accion_final_a_tipo_destino(humedo_negrogris,     contenedor_negro).
accion_final_a_tipo_destino(compost_organico,     punto_verde).
accion_final_a_tipo_destino(centro_especial,      punto_verde).
accion_final_a_tipo_destino(disp_especial,        punto_verde).
accion_final_a_tipo_destino(aceite_preparar_bien, punto_verde).
accion_final_a_tipo_destino(_,                    contenedor_verde).

etiqueta_cesto(verde, 'tacho VERDE (reciclables limpios y secos: papel/cartón, plástico, metal, vidrio, telgopor)').
etiqueta_cesto(negro, 'tacho NEGRO (húmedos/no reciclables)').
etiqueta_cesto(gris,  'tacho GRIS (húmedos/no reciclables)').

concat_esp('', B, B) :- !.
concat_esp(A, '', A) :- !.
concat_esp(A, B, Out) :- format(atom(Out), '~w ~w', [A, B]).

prep(R, limpiar_y_verde, 'Está sucio: enjuagá o limpiá el envase antes de reciclar. ') :-
  member(R, [plastico, telgopor, metal, vidrio, compuesto]), !.
prep(papel, humedo_negrogris,
     'El papel muy mojado o con grasa (servilletas muy usadas, etc.) ya no se recicla. ') :- !.
prep(carton, humedo_negrogris,
     'El cartón con mucha grasa (por ejemplo de pizza) no se recicla; va con basura húmeda. ') :- !.
prep(organico, compost_organico,
     'Separá sólo restos vegetales (frutas, verduras, yerba, café, hojas, cáscaras de huevo). ') :- !.
prep(organico, humedo_negrogris,
     'Si tiene carne, huesos o comida muy procesada, no va a compost de la Ciudad: tiralo con los húmedos. ') :- !.
prep(aceite, aceite_preparar_bien,
     'Dejá enfriar el aceite y pasalo a una botella plástica limpia y bien cerrada. ') :- !.
prep(_, _, '').

destino(reciclar_verde, S) :-
  etiqueta_cesto(verde, L),
  format(atom(S),
    'Recomendación: llevalo a un ~w. Podés usar contenedores verdes en la vía pública o acercarlo a un Punto Verde.',
    [L]).
destino(limpiar_y_verde, S) :-
  etiqueta_cesto(verde, L),
  format(atom(S),
    'Recomendación: luego de limpiarlo, llevalo a un ~w. Mejor si lo llevás separado en una bolsa de reciclables.',
    [L]).
destino(humedo_negrogris, S) :-
  etiqueta_cesto(negro, L1),
  etiqueta_cesto(gris,  L2),
  format(atom(S),
    'Recomendación: en este caso va a residuos húmedos/no reciclables. Usá ~w o ~w, siempre en bolsa bien cerrada.',
    [L1,L2]).
destino(condicional_verdgris,
  'Recomendación: verificá en tu Punto Verde si lo reciben como reciclable. Si no lo aceptan, tiralo como húmedo (NEGRO o GRIS).').
destino(centro_especial,
  'Recomendación: llevá este residuo a un Punto Verde o Punto Verde Móvil dentro de los horarios de atención.').
destino(disp_especial,
  'Recomendación: requiere disposición especial autorizada. Consultá en la Ciudad o llamá al 147 para orientación.').
destino(compost_organico,
  'Recomendación: compostalo en casa si podés, o lleválo a un punto de orgánicos o centro de compostaje de CABA.').
destino(aceite_preparar_bien,
  'Recomendación: cuando esté frío y bien envasado en una botella plástica limpia y cerrada, lleválo a un Punto Verde o Punto Verde Móvil.').

degrad(R, S) :-
  prop(R, t_degrad, T),
  format(atom(S),
    'Si se maneja mal, su degradación o impacto ambiental puede tardar ~w.',
    [T]).

curioso(R, S) :-
  dato(R, D),
  format(atom(S),
    'Dato: ~w',
    [D]).

link_resumen_caba(Link) :-
  link_mapa_reciclado_html(M),
  link_organicos_html(O),
  format(atom(Link),
'Más información de la Ciudad:
- ~w
- ~w',
    [M,O]).

compose_texto(R, Accion, Texto) :-
  prep(R, Accion, Prep),
  destino(Accion, Dest),
  degrad(R, Deg),
  curioso(R, Cur),
  link_resumen_caba(Link),
  concat_esp(Prep, Dest, Body),
  format(atom(Texto),
'~w
~w
~w
~w',
    [Body, Deg, Cur, Link]).

compose_texto_corto(R, Accion, Texto) :-
  prep(R, Accion, Prep),
  destino(Accion, Dest),
  degrad(R, Deg),
  curioso(R, Cur),
  concat_esp(Prep, Dest, Body),
  format(atom(Texto),
'~w
~w
~w',
    [Body, Deg, Cur]).

preguntas_por_residuo(plastico,
  ['¿Está sucio?',
   '¿Es principalmente un plástico de un solo uso o envoltorio (snacks, sachets, bolsitas finas, etc.)?']).
preguntas_por_residuo(metal,
  ['¿Está sucio?']).
preguntas_por_residuo(vidrio,
  ['¿Está sucio?',
   '¿Está roto o astillado?']).
preguntas_por_residuo(papel,
  ['¿Está sucio?',
   '¿Tiene grasa o manchas importantes (por ejemplo, de comida o pizza)?']).
preguntas_por_residuo(carton,
  ['¿Está sucio?',
   '¿Tiene grasa o manchas importantes (por ejemplo, de comida o pizza)?']).
preguntas_por_residuo(telgopor,
  ['¿Está sucio?']).
preguntas_por_residuo(compuesto,
  ['¿Está sucio?']).
preguntas_por_residuo(raee,
  ['¿Tiene batería interna/adherida o pilas colocadas?']).
preguntas_por_residuo(pilas,
  ['¿Son pilas o baterías de uso domiciliario (AA, AAA, botón, 9V, etc.)?']).
preguntas_por_residuo(madera,
  ['¿La madera está tratada (pintada, barnizada o impregnada)?']).
preguntas_por_residuo(organico,
  ['¿Son principalmente restos vegetales (frutas, verduras, yerba, café, hojas, cáscaras de huevo)?',
   '¿Tienen carne, huesos o comida muy procesada mezclada?']).
preguntas_por_residuo(aceite,
  ['¿Es aceite vegetal de cocina usado?',
   '¿Lo tenés frío, en una botella plástica limpia y bien cerrada?']).
preguntas_por_residuo(textil,   []).
preguntas_por_residuo(caucho,   []).
preguntas_por_residuo(ceramica, []).
preguntas_por_residuo(_,        []).

front_preguntas_residuo(NroResiduo, Preguntas) :-
  ( residuo_por_num(NroResiduo, R) ->
      preguntas_por_residuo(R, Preguntas)
  ; Preguntas = []
  ).

front_pregunta_siguiente(NroResiduo, Ix, PregNumTexto) :-
  residuo_por_num(NroResiduo, R),
  preguntas_por_residuo(R, Ps),
  ( nth1(Ix, Ps, P) ->
      format(atom(PregNumTexto),
        '~w) ~w~nOpciones: 1) Sí  2) No  0) Volver al inicio',
        [Ix, P])
  ; PregNumTexto = 'Sin más preguntas para este residuo.'
  ).

front_pregunta_siguiente(NroResiduo, Ix, Pregunta, TieneMas) :-
  residuo_por_num(NroResiduo, R),
  preguntas_por_residuo(R, Ps),
  ( nth1(Ix, Ps, P) ->
      Pregunta = P,
      length(Ps, Total),
      ( Ix < Total -> TieneMas = 'si' ; TieneMas = 'no' )
  ; Pregunta = '',
    TieneMas = 'no'
  ).

front_validar_resp_binaria(0).
front_validar_resp_binaria(1).
front_validar_resp_binaria(2).

num_to_bin(1, si).
num_to_bin(2, no).
num_to_bin(_, no).

default_ctx(ctx(no,no,no,no,no)).

override(no,  D, D) :- !.
override(si,  _, si) :- !.
override(X,   _, X).

aplica_respuestas(plastico, [S,UsoUnico|_],
  ctx(S, UsoUnico, no, no, no)).
aplica_respuestas(metal,    [S|_],
  ctx(S, no, no, no, no)).
aplica_respuestas(vidrio,   [S,R|_],
  ctx(S, no, R,  no, no)).
aplica_respuestas(papel,    [S,G|_],
  ctx(S, G,  no, no, no)).
aplica_respuestas(carton,   [S,G|_],
  ctx(S, G,  no, no, no)).
aplica_respuestas(telgopor, [S|_],
  ctx(S, no, no, no, no)).
aplica_respuestas(compuesto,[S|_],
  ctx(S, no, no, no, no)).
aplica_respuestas(raee,     [B|_],
  ctx(no,no,no,B,  no)).
aplica_respuestas(pilas,    [_|_],
  ctx(no,no,no,si,  no)).
aplica_respuestas(madera,   [M|_],
  ctx(no,no,no,no, M)).
aplica_respuestas(organico, [AptoVegetal,_Carne|_],
  ctx(no, AptoVegetal, no, no, no)).
aplica_respuestas(aceite,   [EsAceite,EnBotella|_],
  ctx(EsAceite, EnBotella, no, no, no)).
aplica_respuestas(_,        _,
  ctx(no,no,no,no, no)).

respuestas_a_ctx(R, Ns, ctx(S,G,Ro,Ba,Ma)) :-
  default_ctx(ctx(S0,G0,Ro0,Ba0,Ma0)),
  maplist(num_to_bin, Ns, Bools),
  aplica_respuestas(R, Bools, ctx(S1,G1,Ro1,Ba1,Ma1)),
  override(S1,S0,S),
  override(G1,G0,G),
  override(Ro1,Ro0,Ro),
  override(Ba1,Ba0,Ba),
  override(Ma1,Ma0,Ma).

front_resolver(NroResiduo, RespuestasNums, TextoFinal) :-
  ( residuo_por_num(NroResiduo, R) ->
      respuestas_a_ctx(R, RespuestasNums, Ctx),
      accion(R, Base),
      refina_accion(R, Base, Ctx, Final),
      compose_texto(R, Final, TextoFinal)
  ; TextoFinal =
'No pude identificar ese tipo de residuo.
Volvé al inicio y elegí una opción válida de la lista.'
  ).

front_resolver_corto(NroResiduo, RespuestasNums, TextoFinal) :-
  ( residuo_por_num(NroResiduo, R) ->
      respuestas_a_ctx(R, RespuestasNums, Ctx),
      accion(R, Base),
      refina_accion(R, Base, Ctx, Final),
      compose_texto_corto(R, Final, TextoFinal)
  ; TextoFinal =
'No pude identificar ese tipo de residuo.
Volvé al inicio y elegí una opción válida de la lista.'
  ).

front_lista_dias(Lista) :-
  Lista = [
    1-'Lunes',
    2-'Martes',
    3-'Miércoles',
    4-'Jueves',
    5-'Viernes',
    6-'Sábado',
    7-'Domingo'
  ].

dia_por_num(1, lunes).
dia_por_num(2, martes).
dia_por_num(3, miercoles).
dia_por_num(4, jueves).
dia_por_num(5, viernes).
dia_por_num(6, sabado).
dia_por_num(7, domingo).

residuo_label(plastico, 'plástico').
residuo_label(vidrio,   'vidrio').
residuo_label(papel,    'papel').
residuo_label(carton,   'cartón').
residuo_label(metal,    'metal').
residuo_label(organico, 'orgánicos').
residuo_label(raee,     'RAEE').
residuo_label(pilas,    'pilas').
residuo_label(textil,   'textil/ropa').
residuo_label(madera,   'madera').
residuo_label(caucho,   'caucho/neumáticos').
residuo_label(ceramica, 'cerámica/porcelana').
residuo_label(compuesto,'multimaterial').
residuo_label(aceite,   'aceite vegetal usado').
residuo_label(telgopor, 'telgopor').
residuo_label(_,        'residuos correspondientes').

destino_label(contenedor_verde, 'contenedor verde').
destino_label(contenedor_negro, 'contenedor negro / gris').
destino_label(punto_verde,      'Punto Verde (fijo o móvil)').
destino_label(Otro,             Otro).

leer_numero(N) :-
  read_line_to_string(user_input, S),
  catch(number_string(N, S),
        _, (writeln('Ingresá un número.'), leer_numero(N))).

mostrar_opciones([]).
mostrar_opciones([N-Label|T]) :-
  format('~w) ~w~n', [N, Label]),
  mostrar_opciones(T).

mostrar_instrucciones([]).
mostrar_instrucciones([H|T]) :-
  writeln(H),
  mostrar_instrucciones(T).

pedir_coordenadas(Lat, Lon) :-
  nl,
  writeln('Ahora necesito tu ubicación aproximada en coordenadas.'),
  writeln('Usá formato decimal, por ejemplo: -34.60   -58.42'),
  write('Latitud: '), leer_numero(Lat),
  write('Longitud: '), leer_numero(Lon).

pedir_dia(DiaNum) :-
  nl,
  writeln('¿Qué día de la semana es hoy?'),
  front_lista_dias(Dias),
  mostrar_opciones(Dias),
  write('> '),
  leer_numero(N),
  ( dia_por_num(N, _) ->
      DiaNum = N
  ; writeln('Opción de día inválida.'), pedir_dia(DiaNum)
  ).

leer_preguntas_secuencial(_NRes, [], Acc, Acc).
leer_preguntas_secuencial(NRes, [P|PT], Acc, Out) :-
  length(Acc, L), Ix is L+1,
  format('~w) ~w~nOpciones: 1) Sí  2) No  0) Volver al inicio~n> ', [Ix, P]),
  leer_numero(X),
  ( X =:= 0 ->
      Out = volver
  ; front_validar_resp_binaria(X) ->
      append(Acc, [X], Acc1),
      leer_preguntas_secuencial(NRes, PT, Acc1, Out)
  ; writeln('Ingresá 1, 2 o 0.'),
    leer_preguntas_secuencial(NRes, [P|PT], Acc, Out)
  ).

mostrar_resumen_residuos([]).
mostrar_resumen_residuos([seleccionado(R, Resps)|T]) :-
  residuo_label(R, Label),
  format('Residuo ~w, respuestas = ~w~n', [Label, Resps]),
  mostrar_resumen_residuos(T).

build_residuos_plan(ListaFinal, ResiduosPlan) :-
  findall(residuo(R, TipoDest),
          ( member(seleccionado(R, Resps), ListaFinal),
            respuestas_a_ctx(R, Resps, Ctx),
            accion(R, Base),
            refina_accion(R, Base, Ctx, AccionFinal),
            accion_final_a_tipo_destino(AccionFinal, TipoDest)
          ),
          ResiduosPlan).

construir_linea_paso(I, paso(Dest,Nombre,_,_,Desde,Hasta,Residuos), ListaFinal, Linea) :-
  destino_label(Dest, DestLabel),
  maplist(residuo_detalle(ListaFinal, Dest), Residuos, DescLabels),
  sort(DescLabels, LabelsUnicos),
  atomic_list_concat(LabelsUnicos, ', ', ResStr),
  format(atom(Linea),
         '~w) Ir hacia ~w (~w) y depositar: ~w. Horario sugerido: ~w–~w.',
         [I, Nombre, DestLabel, ResStr, Desde, Hasta]).

residuo_detalle(ListaFinal, Dest, R, Label) :-
  member(seleccionado(R, Resps), ListaFinal),
  respuestas_a_ctx(R, Resps, Ctx),
  accion(R, Base),
  refina_accion(R, Base, Ctx, AccionFinal),
  descripcion_residuo(R, AccionFinal, Dest, Label).

descripcion_residuo(plastico, reciclar_verde, contenedor_verde, 'plástico limpio').
descripcion_residuo(plastico, limpiar_y_verde, contenedor_verde, 'plástico para reciclar (enjuagado)').
descripcion_residuo(plastico, humedo_negrogris, contenedor_negro, 'plástico muy sucio o no reciclable').
descripcion_residuo(vidrio, reciclar_verde, contenedor_verde, 'vidrio limpio y entero').
descripcion_residuo(vidrio, limpiar_y_verde, contenedor_verde, 'vidrio para reciclar (limpio y entero)').
descripcion_residuo(vidrio, humedo_negrogris, contenedor_negro, 'vidrio roto o sucio').
descripcion_residuo(papel, reciclar_verde, contenedor_verde, 'papel limpio').
descripcion_residuo(carton, reciclar_verde, contenedor_verde, 'cartón limpio').
descripcion_residuo(papel, humedo_negrogris, contenedor_negro, 'papel muy sucio o con grasa').
descripcion_residuo(carton, humedo_negrogris, contenedor_negro, 'cartón muy sucio o con grasa').
descripcion_residuo(organico, compost_organico, punto_verde, 'restos vegetales aptos para compost').
descripcion_residuo(organico, humedo_negrogris, contenedor_negro, 'restos de comida con carne o muy procesados').
descripcion_residuo(aceite, centro_especial, punto_verde, 'aceite vegetal usado en botella plástica cerrada').
descripcion_residuo(aceite, aceite_preparar_bien, punto_verde, 'aceite vegetal a pasar a botella plástica limpia y cerrada').
descripcion_residuo(raee, centro_especial, punto_verde, 'residuos electrónicos (RAEE) y sus partes').
descripcion_residuo(R, _, _, Label) :-
  residuo_label(R, Label).

plan_ordenado_a_instrucciones(PlanOrdenado, ListaFinal, Instrucciones) :-
  plan_ordenado_a_instrucciones_(PlanOrdenado, ListaFinal, 1, Instrucciones).

plan_ordenado_a_instrucciones_([], _, _, []).
plan_ordenado_a_instrucciones_([Paso|RestoPasos], ListaFinal, I, [Linea|RestoLineas]) :-
  construir_linea_paso(I, Paso, ListaFinal, Linea),
  I1 is I + 1,
  plan_ordenado_a_instrucciones_(RestoPasos, ListaFinal, I1, RestoLineas).

generar_plan_global(Lat, Lon, DiaNum, ListaFinal, Instrucciones) :-
  dia_por_num(DiaNum, DiaAtom),
  build_residuos_plan(ListaFinal, ResiduosPlan),
  ( catch(plan_disposicion(ResiduosPlan, Lat, Lon, DiaAtom, PlanOrdenado),
          _, fail)
  ; catch(plan_disposicion(ResiduosPlan, Lat, Lon, DiaNum, PlanOrdenado),
          _, fail)
  ),
  !,
  plan_ordenado_a_instrucciones(PlanOrdenado, ListaFinal, Instrucciones).
generar_plan_global(_, _, _, _, ['No pude calcular una ruta óptima con los datos actuales. Verificá que el módulo plan_disposicion esté cargado correctamente y que haya facilities disponibles para ese día.']).

front_plan_ruta(NroResiduo, Resps, Lat, Lon, DiaNum, Instrucciones) :-
  ( \+ residuo_por_num(NroResiduo, _) ->
      Instrucciones = ['No pude identificar ese tipo de residuo. Elegí una opción válida.']
  ; residuo_por_num(NroResiduo, R),
    ListaFinal = [seleccionado(R, Resps)],
    generar_plan_global(Lat, Lon, DiaNum, ListaFinal, Instrucciones)
  ).

basurin :-
  fix_io_encoding,
  loop_residuos([], ListaFinal),
  ( ListaFinal = [] ->
      nl, writeln('No cargaste residuos. Gracias por reciclar. ¡Hasta la próxima!'), nl
  ; nl, writeln('Resumen de residuos ingresados:'),
    mostrar_resumen_residuos(ListaFinal),
    pedir_coordenadas(Lat, Lon),
    pedir_dia(DiaNum),
    generar_plan_global(Lat, Lon, DiaNum, ListaFinal, Instrucciones),
    nl, writeln('Plan sugerido para tirar tus residuos:'), nl,
    mostrar_instrucciones(Instrucciones),
    nl, writeln('Gracias por reciclar. ¡Hasta la próxima!'), nl
  ).

loop_residuos(Acc, Final) :-
  nl, writeln('Hola, soy Basurín 👋'),
  writeln('Elegí el tipo de residuo que querés desechar (0 para finalizar):'),
  front_lista_residuos(LR),
  mostrar_opciones(LR),
  write('> '),
  leer_numero(NRes),
  handle_residuo_choice(NRes, Acc, Final).

handle_residuo_choice(0, Acc, Final) :-
  reverse(Acc, Final).
handle_residuo_choice(NRes, Acc, Final) :-
  \+ residuo_por_num(NRes, _),
  writeln('Opción inválida.'), nl,
  loop_residuos(Acc, Final).
handle_residuo_choice(NRes, Acc, Final) :-
  residuo_por_num(NRes, R),
  preguntas_por_residuo(R, Ps),
  ( Ps = [] ->
      RespsFinal = []
  ; leer_preguntas_secuencial(NRes, Ps, [], RespResult),
    ( RespResult = volver ->
        nl, writeln('Volviendo a la lista de residuos...'), nl,
        loop_residuos(Acc, Final)
    ; RespsFinal = RespResult
    )
  ),
  front_resolver_corto(NRes, RespsFinal, Texto),
  nl, writeln('Recomendación para este residuo:'), nl,
  writeln(Texto), nl,
  Acc1 = [seleccionado(R, RespsFinal)|Acc],
  loop_residuos(Acc1, Final).

complexity_summary(T) :-
  format(atom(T),
'Complejidad: la decisión por residuo se obtiene en dos pasos:
1) Una regla base accion/2 según el tipo de material (costo constante).
2) Un refinamiento refina_accion/4 con un contexto de pocas variables
   booleanas (sucio/limpio, roto, apto compost, etc.), también de costo constante.

La consulta no hace búsquedas profundas ni backtracking exponencial.
Para el conjunto actual de materiales y preguntas, el costo por caso es O(1).
Si se generalizara a m materiales y p preguntas por material y se recorrieran
listas, el costo sería O(m + p) por consulta. La composición del mensaje final
es O(k) con k la longitud del texto generado.').

np_tsp_summary(T) :-
  format(atom(T),
'NP/TSP: el problema que resuelve Basurín es una clasificación local de residuos
mediante reglas (problema en P). No es un problema NP-difícil.

Si se extendiera el sistema para planificar rutas óptimas de recolección por
Puntos Verdes y Puntos Verdes Móviles, con matriz de distancias y restricciones
de horarios/vehículos, el problema se parecería a un TSP/VRP (viajante de comercio
o ruteo de vehículos), que sí es NP-difícil. En ese contexto se justificarían
heurísticas, metaheurísticas o modelos de programación entera. Aquí se separa:
motor de reglas (P) vs. planificación logística (NP-difícil).').

dfa_dot(Dot) :-
  Dot = 'digraph DFA_Basurin {\n  rankdir=LR;\n  node [shape=circle];\n  S0 [label="S0 (inicio)"];\n  ERR [shape=doublecircle, label="ERR (invalido)"];\n  BACK [shape=doublecircle, label="BACK (volver)"];\n  OK [shape=doublecircle, label="OK (resolver)"];\n\n  S0 -> Q1 [label="selecciona residuo valido"];\n  S0 -> ERR [label="otro"];\n\n  Q1 [label="Q1 (preg 1)"];\n  Q2 [label="Q2 (preg 2)"];\n\n  Q1 -> Q2 [label="1|2 y hay mas"];\n  Q1 -> OK  [label="1|2 y no hay mas"];\n  Q1 -> BACK [label="0"];\n  Q1 -> ERR [label="otro"];\n\n  Q2 -> OK  [label="1|2"];\n  Q2 -> BACK [label="0"];\n  Q2 -> ERR [label="otro"];\n}\n'.

tm_dot(Dot) :-
  Dot = 'digraph TM_Basurin {\n  rankdir=LR;\n  node [shape=box];\n  START [label="START"];\n  READ [label="READ sigma in {1,2,0}"];\n  BACK [shape=doublecircle, label="BACK"];\n  OK [shape=doublecircle, label="OK"];\n  ERR [shape=doublecircle, label="ERR"];\n\n  START -> READ [label="#"];\n  READ -> READ [label="sigma=1|2, mover ->"];\n  READ -> BACK [label="sigma=0, mover ->"];\n  READ -> OK [label="# (fin)"];\n  READ -> ERR [label="otro simbolo"];\n}\n'.

write_dot(File, DotAtom) :-
  setup_call_cleanup(
    open(File, write, S, [encoding(utf8)]),
    write(S, DotAtom),
    close(S)).

:- begin_tests(basurin).

test(papel_grasa_va_humedo) :-
  front_resolver(3, [1,1], Txt),
  sub_atom(Txt, _, _, _, 'húmedos').

test(vidrio_sucio_no_roto_limpia_y_verde) :-
  front_resolver(2, [1,2], Txt),
  sub_atom(Txt, _, _, _, 'tacho VERDE').

test(pilas_siempre_especial) :-
  front_resolver(8, [2], Txt),
  sub_atom(Txt, _, _, _, 'Punto Verde').

test(raee_bateria_adentro_especial) :-
  front_resolver(7, [1], Txt),
  sub_atom(Txt, _, _, _, 'Punto Verde').

test(madera_tratada_disp_especial) :-
  front_resolver(10, [1], Txt),
  sub_atom(Txt, _, _, _, 'disposición especial').

:- end_tests(basurin).

run_all_tests :- run_tests.

