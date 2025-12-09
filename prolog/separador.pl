/*  separador.pl
    ----------------------------------------------------------------------
    MOTOR EXPERTO DE BASURÍN

      Base de conocimiento   residuo/3, prop/3, dato/2, pregunta/4
      Motor de inferencia    accion_regla/3 (regla base) +
                             refina_regla/5 (refinamiento por contexto)
      Explicación            explicar/4 (por qué se llegó a la decisión)
      Interfaz               front_* (API para el servidor web) y
                             basurin/0 (versión de consola)

    El contexto de cada consulta es una lista Atributo-Valor construida a
    partir de las respuestas (1 = sí, 2 = no), p. ej. [sucio-no, roto-si].
    Todas las reglas son deterministas: la primera que aplica gana.
*/

:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).

fix_io_encoding :-
    catch(set_stream(user_input,  encoding(utf8)), _, true),
    catch(set_stream(user_output, encoding(utf8)), _, true),
    catch(set_stream(user_error,  encoding(utf8)), _, true).

/* =====================================================================
   1. ENLACES OFICIALES (GCBA)
   ===================================================================== */

link(mapa_reciclado,  'Mapa de contenedores y Puntos Verdes (GCBA)',
     'https://epok.buenosaires.gob.ar/mapasadmin/mapa_embebido/ciudad_limpia_reciclado').
link(reciclado,       'Reciclado en la Ciudad (GCBA)',
     'https://buenosaires.gob.ar/reciclado').
link(puntos_verdes,   'Puntos Verdes: horarios y qué reciben',
     'https://buenosaires.gob.ar/reciclado/puntos-verdes').
link(pvm_info,        'Puntos Verdes Móviles',
     'https://buenosaires.gob.ar/residuos/puntos-verdes-moviles').
link(pvm_cronograma,  'Cronograma mensual de Puntos Verdes Móviles',
     'https://buenosaires.gob.ar/puntos-verdes-moviles/cronograma-de-puntos-verdes-moviles').
link(compost_guia,    'Guía de compostaje domiciliario (GCBA, PDF)',
     'https://buenosaires.gob.ar/sites/default/files/media/document/2022/06/27/8bdc7b94579399e3d9ea7bfc5c1de94009fb5ed3.pdf').
link(ba_colaborativa, 'BA Colaborativa: reclamos y retiro de voluminosos (o llamá al 147)',
     'https://bacolaborativa.buenosaires.gob.ar/').

%  Compatibilidad con la versión entregada (link_*_html/1).
link_html(URL, Texto, Html) :-
    format(atom(Html), '<a href="~w" target="_blank" rel="noopener">~w</a>', [URL, Texto]).

/* =====================================================================
   2. BASE DE CONOCIMIENTO: RESIDUOS
   residuo(Numero, Clave, Etiqueta)
   ===================================================================== */

residuo(1,  plastico,      'Plástico').
residuo(2,  vidrio,        'Vidrio').
residuo(3,  papel,         'Papel').
residuo(4,  carton,        'Cartón').
residuo(5,  metal,         'Metal / latas').
residuo(6,  organico,      'Orgánico / restos de comida').
residuo(7,  raee,          'Electrónicos (RAEE)').
residuo(8,  pilas,         'Pilas y baterías').
residuo(9,  textil,        'Textil / ropa').
residuo(10, madera,        'Madera / muebles').
residuo(11, caucho,        'Caucho / neumáticos').
residuo(12, ceramica,      'Cerámica / porcelana').
residuo(13, compuesto,     'Tetra Brik / multicapa').
residuo(14, aceite,        'Aceite usado').
residuo(15, telgopor,      'Telgopor (EPS)').
residuo(16, no_reciclable, 'Otros no reciclables').

residuo_por_num(N, R) :- residuo(N, R, _).

residuo_label(R, L) :- residuo(_, R, L), !.
residuo_label(_, 'residuo').

%  prop(Residuo, Propiedad, Valor)
%  reciclable: si | parcial | no      peligroso: si | no
%  t_degrad: tiempo de degradación aproximado en el ambiente
%  (estimaciones de referencia de NOAA / Mote Marine Laboratory).
prop(plastico,      reciclable, si).      prop(plastico,      peligroso, no).
prop(vidrio,        reciclable, si).      prop(vidrio,        peligroso, no).
prop(papel,         reciclable, si).      prop(papel,         peligroso, no).
prop(carton,        reciclable, si).      prop(carton,        peligroso, no).
prop(metal,         reciclable, si).      prop(metal,         peligroso, no).
prop(organico,      reciclable, parcial). prop(organico,      peligroso, no).
prop(raee,          reciclable, si).      prop(raee,          peligroso, si).
prop(pilas,         reciclable, no).      prop(pilas,         peligroso, si).
prop(textil,        reciclable, parcial). prop(textil,        peligroso, no).
prop(madera,        reciclable, parcial). prop(madera,        peligroso, no).
prop(caucho,        reciclable, parcial). prop(caucho,        peligroso, no).
prop(ceramica,      reciclable, no).      prop(ceramica,      peligroso, no).
prop(compuesto,     reciclable, si).      prop(compuesto,     peligroso, no).
prop(aceite,        reciclable, si).      prop(aceite,        peligroso, no).
prop(telgopor,      reciclable, si).      prop(telgopor,      peligroso, no).
prop(no_reciclable, reciclable, no).      prop(no_reciclable, peligroso, no).

prop(plastico,      t_degrad, 'unos 450 años (una botella)').
prop(vidrio,        t_degrad, 'alrededor de un millón de años').
prop(papel,         t_degrad, 'de 2 a 6 semanas').
prop(carton,        t_degrad, 'unos 2 meses').
prop(metal,         t_degrad, 'de 50 a 200 años (una lata)').
prop(organico,      t_degrad, 'pocos meses si se composta bien').
prop(raee,          t_degrad, 'cientos de años, liberando metales pesados').
prop(pilas,         t_degrad, 'cientos de años, liberando metales pesados').
prop(textil,        t_degrad, 'de 1 a 5 años (fibras naturales) y cientos (sintéticas)').
prop(madera,        t_degrad, 'de 1 a 3 años (madera terciada)').
prop(caucho,        t_degrad, 'de 50 a 80 años').
prop(ceramica,      t_degrad, 'miles de años (es prácticamente inerte)').
prop(compuesto,     t_degrad, 'cientos de años (capas de plástico y aluminio)').
prop(aceite,        t_degrad, 'muy alto: forma una película que impide la oxigenación del agua').
prop(telgopor,      t_degrad, 'cientos de años; se fragmenta en microplásticos').
prop(no_reciclable, t_degrad, 'variable: un pañal unos 450 años, una colilla de 1 a 5 años').

dato(plastico,  'Los envoltorios de un solo uso se pueden compactar en una ecobotella ("Botella de Amor") y llevar a un Punto Verde.').
dato(vidrio,    'El vidrio se puede reciclar infinitas veces sin perder calidad, si llega entero, limpio y separado.').
dato(papel,     'El papel se recicla entre 5 y 7 veces hasta que la fibra se vuelve demasiado corta. Mojado o con grasa ya no sirve.').
dato(carton,    'El cartón limpio es uno de los materiales más valiosos para las cooperativas de recuperadores urbanos.').
dato(metal,     'Reciclar aluminio ahorra cerca del 95 % de la energía necesaria para producirlo desde cero.').
dato(organico,  'Cerca de la mitad de la basura domiciliaria es orgánica: compostarla reduce lo que va a relleno sanitario.').
dato(raee,      'Los RAEE tienen metales valiosos (oro, cobre) y otros peligrosos (plomo, mercurio): por eso tienen un circuito propio.').
dato(pilas,     'Las pilas contienen metales pesados que contaminan agua y suelo si terminan en un relleno: se reciben aparte.').
dato(textil,    'Alargar la vida de la ropa (donar, reparar, intercambiar) es la opción con menor impacto ambiental.').
dato(madera,    'La Ciudad retira gratis muebles y objetos voluminosos si lo pedís al 147 o por BA Colaborativa.').
dato(caucho,    'Los neumáticos en desuso acumulan agua y favorecen la cría del mosquito Aedes aegypti (dengue).').
dato(ceramica,  'La cerámica no va con el vidrio: funde a otra temperatura y arruina el lote de reciclado.').
dato(compuesto, 'Los envases tipo Tetra Brik combinan cartón, plástico y aluminio, y se reciclan junto con papel y cartón.').
dato(aceite,    'El aceite vegetal usado que se entrega en los Puntos Verdes se transforma en biodiésel.').
dato(telgopor,  'El telgopor flota, tapa desagües y llega al río: limpio y seco se recicla con los plásticos.').
dato(no_reciclable, 'Sacar la basura en bolsa cerrada y en horario (19 a 21 h) mantiene limpia la vereda y facilita la recolección.').

dato_residuo(R, D) :- dato(R, D), !.
dato_residuo(_, 'Separar limpio, seco y por tipo de material mejora la recuperación de toda la Ciudad.').

peligroso(R)          :- prop(R, peligroso, si).
reciclable_si(R)      :- prop(R, reciclable, si).
reciclable_parcial(R) :- prop(R, reciclable, parcial).
reciclable_no(R)      :- prop(R, reciclable, no).

/* =====================================================================
   3. PREGUNTAS
   pregunta(Residuo, Atributo, Texto, Ayuda). El orden de las cláusulas
   es el orden en que se pregunta. Respuesta 1 = sí, 2 = no.
   ===================================================================== */

pregunta(plastico, sucio,
  '¿Tiene restos de comida o está sucio?',
  'Si se puede enjuagar, se sigue reciclando.').
pregunta(plastico, envoltorio,
  '¿Es un envoltorio o un plástico de un solo uso (paquete de snacks, sachet, film)?',
  'Botellas, bidones y envases rígidos responden "no".').
pregunta(vidrio, sucio,
  '¿Tiene restos o está sucio?', '').
pregunta(vidrio, roto,
  '¿Está roto o astillado?', '').
pregunta(papel, mojado,
  '¿Está mojado?', '').
pregunta(papel, grasa,
  '¿Tiene grasa o restos de comida (por ejemplo, servilletas usadas)?', '').
pregunta(carton, mojado,
  '¿Está mojado?', '').
pregunta(carton, grasa,
  '¿Tiene grasa o restos de comida (por ejemplo, una caja de pizza)?', '').
pregunta(metal, sucio,
  '¿Tiene restos de comida o está sucio?', '').
pregunta(telgopor, sucio,
  '¿Tiene restos de comida o está sucio?', '').
pregunta(compuesto, sucio,
  '¿Tiene restos del contenido (leche, jugo, salsa)?', '').
pregunta(raee, bateria,
  '¿Tiene pilas o una batería que se pueda sacar?', '').
pregunta(pilas, domiciliaria,
  '¿Son pilas o baterías de uso doméstico (AA, AAA, 9V, botón, de celular o notebook)?',
  'Las baterías de auto o moto responden "no".').
pregunta(madera, voluminoso,
  '¿Es un mueble o un objeto grande?', '').
pregunta(organico, vegetal,
  '¿Son principalmente restos vegetales (frutas, verduras, yerba, café, cáscaras de huevo)?', '').
pregunta(organico, carne,
  '¿Hay carne, huesos, lácteos o comida cocinada mezclada?', '').
pregunta(aceite, vegetal,
  '¿Es aceite vegetal de cocina (no de motor)?', '').
pregunta(aceite, envasado,
  '¿Ya está frío, en una botella plástica limpia y bien cerrada?', '').
pregunta(textil, buen_estado,
  '¿Está en buen estado para que alguien más lo use?', '').

preguntas_por_residuo(R, Textos) :-
    findall(T, pregunta(R, _, T, _), Textos).

atributos_por_residuo(R, Attrs) :-
    findall(A, pregunta(R, A, _, _), Attrs).

/* =====================================================================
   4. CONTEXTO A PARTIR DE LAS RESPUESTAS
   ===================================================================== */

num_to_bin(1, si) :- !.
num_to_bin(_, no).

%!  respuestas_a_ctx(+Residuo, +RespuestasNum, -Ctx) is det.
%   Empareja cada pregunta con su respuesta; las faltantes valen "no".
respuestas_a_ctx(R, Nums, Ctx) :-
    atributos_por_residuo(R, Attrs),
    emparejar(Attrs, Nums, Ctx).

emparejar([], _, []).
emparejar([A|As], [], [A-no|R]) :- !, emparejar(As, [], R).
emparejar([A|As], [N|Ns], [A-V|R]) :- num_to_bin(N, V), emparejar(As, Ns, R).

tiene(Ctx, A)    :- memberchk(A-si, Ctx).
no_tiene(Ctx, A) :- \+ tiene(Ctx, A).

/* =====================================================================
   5. MOTOR DE INFERENCIA
   ===================================================================== */

reciclable_contenedor_verde([plastico, vidrio, papel, carton, metal, telgopor, compuesto]).

%  5.1 Regla base: accion_regla(Residuo, Accion, Justificacion)
accion_regla(R, centro_especial,
  'Es un residuo especial (electrónico, pilas o aceite): tiene un circuito de recepción propio en los Puntos Verdes.') :-
    memberchk(R, [raee, pilas, aceite]).
accion_regla(R, disp_especial,
  'Es peligroso: requiere una disposición especial.') :-
    peligroso(R).
accion_regla(organico, compost_organico,
  'Los restos orgánicos se pueden compostar en vez de enterrarse en un relleno sanitario.').
accion_regla(R, reciclar_verde,
  'Es un material reciclable de la lista de la Ciudad (papel, cartón, plástico, metal, vidrio, telgopor o Tetra Brik): va limpio y seco al contenedor verde.') :-
    reciclable_si(R), \+ peligroso(R),
    reciclable_contenedor_verde(L), memberchk(R, L).
accion_regla(R, reutilizar,
  'Es reciclable sólo en parte: lo mejor es reutilizarlo o usar un circuito específico.') :-
    reciclable_parcial(R), \+ peligroso(R).
accion_regla(R, humedo_negrogris,
  'No es reciclable: va con los residuos húmedos al contenedor negro o gris.') :-
    reciclable_no(R), \+ peligroso(R).

accion(R, A) :- accion_regla(R, A, _), !.

%  5.2 Refinamiento: refina_regla(Residuo, AccionBase, Ctx, AccionFinal, Justificacion)
refina_regla(vidrio, _, C, humedo_negrogris,
  'Está roto: el vidrio roto no se recicla y puede lastimar a quien lo manipula; va envuelto con la basura.') :-
    tiene(C, roto).
refina_regla(plastico, reciclar_verde, C, ecobotella,
  'Es un envoltorio o plástico de un solo uso: se junta en una ecobotella que reciben los Puntos Verdes.') :-
    tiene(C, envoltorio).
refina_regla(R, reciclar_verde, C, humedo_negrogris,
  'Tiene grasa o restos de comida: el papel y el cartón así ya no se pueden reciclar.') :-
    memberchk(R, [papel, carton]), tiene(C, grasa).
refina_regla(R, reciclar_verde, C, limpiar_y_verde,
  'Está mojado: si se deja secar, se puede reciclar.') :-
    memberchk(R, [papel, carton]), tiene(C, mojado).
refina_regla(R, reciclar_verde, C, limpiar_y_verde,
  'Está sucio: los reciclables tienen que ir limpios y secos, así que primero hay que enjuagarlo.') :-
    memberchk(R, [plastico, vidrio, metal, telgopor, compuesto]), tiene(C, sucio).
refina_regla(organico, compost_organico, C, humedo_negrogris,
  'Tiene carne, huesos, lácteos o comida cocinada: eso no va al compost, va con la basura.') :-
    tiene(C, carne).
refina_regla(organico, compost_organico, C, humedo_negrogris,
  'No son restos vegetales: no son aptos para compostar.') :-
    no_tiene(C, vegetal).
refina_regla(aceite, centro_especial, C, disp_especial,
  'No es aceite vegetal: el aceite de motor es un residuo peligroso que los Puntos Verdes no reciben.') :-
    no_tiene(C, vegetal).
refina_regla(aceite, centro_especial, C, aceite_preparar_bien,
  'Todavía no está envasado: antes de llevarlo hay que pasarlo frío a una botella cerrada.') :-
    no_tiene(C, envasado).
refina_regla(pilas, centro_especial, C, disp_especial,
  'No es una pila doméstica: las baterías de auto o moto se entregan en las casas de baterías.') :-
    no_tiene(C, domiciliaria).
refina_regla(textil, reutilizar, C, donar,
  'Está en buen estado: la mejor opción es donarlo para que se siga usando.') :-
    tiene(C, buen_estado).
refina_regla(textil, reutilizar, _, textil_pvm,
  'Está en desuso: los Puntos Verdes Móviles reciben textiles (medias, bufandas, gorras) para reutilizar su material.').
refina_regla(madera, reutilizar, C, voluminoso,
  'Es voluminoso: la Ciudad lo retira gratis si pedís el servicio de voluminosos.') :-
    tiene(C, voluminoso).
refina_regla(madera, reutilizar, _, humedo_negrogris,
  'Es un resto chico de madera: va con los residuos húmedos (o se reutiliza).').
refina_regla(caucho, reutilizar, _, disp_especial,
  'Los neumáticos no se reciben en contenedores ni Puntos Verdes: se dejan en la gomería al cambiarlos.').
refina_regla(_, Base, _, Base,
  'Ninguna respuesta modifica la decisión: se mantiene la acción base.').

refina_accion(R, Base, Ctx, Final) :- refina_regla(R, Base, Ctx, Final, _), !.

%!  decidir(+Residuo, +RespuestasNum, -Decision) is det.
%   Decision = decision(Ctx, Base, JustBase, Final, JustFinal).
decidir(R, Nums, decision(Ctx, Base, JB, Final, JF)) :-
    respuestas_a_ctx(R, Nums, Ctx),
    once(accion_regla(R, Base, JB)),
    once(refina_regla(R, Base, Ctx, Final, JF)).

accion_final(R, Nums, Final) :- decidir(R, Nums, decision(_, _, _, Final, _)).

/* =====================================================================
   6. ACCIONES -> DESTINO FÍSICO
   accion_info(Accion, TipoDestino, Color, Titulo)
   TipoDestino = sin_ruta cuando no hay que ir a una instalación pública.
   ===================================================================== */

accion_info(reciclar_verde,       contenedor_verde,  verde,    'Va al contenedor verde').
accion_info(limpiar_y_verde,      contenedor_verde,  verde,    'Limpialo y va al contenedor verde').
accion_info(ecobotella,           punto_verde,       punto,    'Armá una ecobotella para el Punto Verde').
accion_info(humedo_negrogris,     contenedor_negro,  negro,    'Va al contenedor negro o gris').
accion_info(compost_organico,     punto_verde,       organico, 'Compostalo o llevalo a un Punto Verde').
accion_info(centro_especial,      punto_verde,       punto,    'Llevalo a un Punto Verde').
accion_info(aceite_preparar_bien, punto_verde,       punto,    'Envasalo y llevalo a un Punto Verde').
accion_info(textil_pvm,           punto_verde_movil, punto,    'Llevalo a un Punto Verde Móvil').
accion_info(donar,                sin_ruta,          reuso,    'Donalo o reutilizalo').
accion_info(voluminoso,           sin_ruta,          especial, 'Pedí el retiro de voluminosos').
accion_info(disp_especial,        sin_ruta,          especial, 'Requiere disposición especial').

accion_final_a_tipo_destino(A, T) :- accion_info(A, T, _, _).

destino_label(contenedor_verde,  'Contenedor verde').
destino_label(contenedor_negro,  'Contenedor negro / gris').
destino_label(punto_verde,       'Punto Verde').
destino_label(punto_verde_movil, 'Punto Verde Móvil').
destino_label(punto_verde_fijo,  'Punto Verde').
destino_label(sin_ruta,          'Sin traslado a un punto público').

etiqueta_cesto(verde, 'contenedor VERDE (reciclables limpios y secos)').
etiqueta_cesto(negro, 'contenedor NEGRO o GRIS (húmedos / no reciclables)').

/* =====================================================================
   7. TEXTOS DE LA RECOMENDACIÓN
   ===================================================================== */

%  prep(Residuo, Accion, Texto): cómo prepararlo. La primera que aplica gana.
prep(R, limpiar_y_verde, 'Dejalo secar bien antes de sacarlo: el papel mojado pierde valor.') :-
    memberchk(R, [papel, carton]), !.
prep(_, limpiar_y_verde, 'Enjuagalo o sacale los restos y dejalo secar. No hace falta que quede impecable.') :- !.
prep(vidrio, humedo_negrogris, 'Envolvelo en papel de diario o cartón y cerrá bien la bolsa para que nadie se lastime.') :- !.
prep(ceramica, humedo_negrogris, 'Si está rota, envolvela igual que un vidrio roto. Nunca la mezcles con el vidrio reciclable.') :- !.
prep(R, humedo_negrogris, 'Con grasa o restos de comida ya no se recicla: tiralo con los húmedos.') :-
    memberchk(R, [papel, carton]), !.
prep(organico, humedo_negrogris, 'Tiralo en una bolsa bien cerrada.') :- !.
prep(_, humedo_negrogris, 'Usá una bolsa bien cerrada y sacala de domingo a viernes entre las 19 y las 21 h.') :- !.
prep(_, reciclar_verde, 'Asegurate de que esté limpio y seco. Si podés, aplastalo para que ocupe menos lugar.') :- !.
prep(_, ecobotella, 'Juntá envoltorios limpios y secos y compactalos dentro de una botella plástica hasta que quede dura.') :- !.
prep(_, compost_organico, 'Separá sólo restos vegetales: frutas, verduras, yerba, café, té y cáscaras de huevo.') :- !.
prep(_, aceite_preparar_bien, 'Dejá enfriar el aceite y pasalo con un embudo a una botella plástica limpia; cerrala bien.') :- !.
prep(aceite, centro_especial, 'Llevá la botella bien cerrada. Se reciben botellas de aceite vegetal de cocina.') :- !.
prep(pilas, centro_especial, 'Guardalas en un frasco o caja seca hasta llevarlas. Nunca las tires a la basura.') :- !.
prep(raee, centro_especial, 'Entregalo limpio y, si podés, sacale las pilas o la batería para entregarlas aparte.') :- !.
prep(_, textil_pvm, 'Llevalo limpio y seco, en una bolsa.') :- !.
prep(_, donar, 'Lavalo y donalo a una organización, una feria americana o un ropero comunitario.') :- !.
prep(_, voluminoso, 'No lo dejes en la vereda sin coordinar: pedí el retiro gratuito al 147 o por BA Colaborativa.') :- !.
prep(aceite, disp_especial, 'Llevalo a un lubricentro o estación de servicio que reciba aceite usado. Nunca lo tires a la rejilla.') :- !.
prep(pilas, disp_especial, 'Entregala en una casa de baterías: suelen recibir la vieja al comprar una nueva.') :- !.
prep(caucho, disp_especial, 'Dejalos en la gomería al cambiarlos. No los abandones en la vía pública.') :- !.
prep(_, disp_especial, 'Consultá al 147 cómo disponerlo de forma segura.') :- !.
prep(_, _, '').

destino(reciclar_verde, S) :-
    etiqueta_cesto(verde, L),
    format(atom(S), 'Llevalo a un ~w o a cualquier Punto Verde (las bocas de reciclables funcionan las 24 h).', [L]).
destino(limpiar_y_verde, S) :-
    etiqueta_cesto(verde, L),
    format(atom(S), 'Una vez limpio y seco, va al ~w o a un Punto Verde.', [L]).
destino(humedo_negrogris, S) :-
    etiqueta_cesto(negro, L),
    format(atom(S), 'Va al ~w, de domingo a viernes entre las 19 y las 21 h (los sábados no hay recolección).', [L]).
destino(ecobotella,
  'Cuando la botella esté llena y dura, llevala a un Punto Verde en su horario de atención.').
destino(compost_organico,
  'Compostalo en casa, o llevalo a un Punto Verde que tenga compostera (conviene consultar antes).').
destino(centro_especial,
  'Llevalo a un Punto Verde o a un Punto Verde Móvil en su horario de atención.').
destino(aceite_preparar_bien,
  'Cuando esté frío y bien envasado, llevalo a un Punto Verde o a un Punto Verde Móvil.').
destino(textil_pvm,
  'Llevalo a un Punto Verde Móvil según el cronograma del mes.').
destino(donar,
  'No hace falta llevarlo a un punto de reciclado: dale una segunda vida.').
destino(voluminoso,
  'La Ciudad retira gratis muebles y objetos grandes: coordiná el retiro.').
destino(disp_especial,
  'No va a contenedores ni a Puntos Verdes: necesita un circuito especial.').

links_accion(reciclar_verde,       [mapa_reciclado, reciclado]).
links_accion(limpiar_y_verde,      [mapa_reciclado, reciclado]).
links_accion(humedo_negrogris,     [reciclado]).
links_accion(ecobotella,           [puntos_verdes]).
links_accion(compost_organico,     [compost_guia, puntos_verdes]).
links_accion(centro_especial,      [puntos_verdes, pvm_cronograma]).
links_accion(aceite_preparar_bien, [puntos_verdes, pvm_cronograma]).
links_accion(textil_pvm,           [pvm_info, pvm_cronograma]).
links_accion(donar,                [reciclado]).
links_accion(voluminoso,           [ba_colaborativa]).
links_accion(disp_especial,        [ba_colaborativa]).

degrad(R, S) :-
    once(prop(R, t_degrad, T)),
    format(atom(S), 'Si termina en el ambiente, tarda en degradarse ~w.', [T]).

curioso(R, S) :-
    dato_residuo(R, D),
    format(atom(S), 'Dato: ~w', [D]).

concat_esp('', B, B) :- !.
concat_esp(A, '', A) :- !.
concat_esp(A, B, Out) :- format(atom(Out), '~w ~w', [A, B]).

compose_texto_corto(R, Accion, Texto) :-
    prep(R, Accion, Prep),
    destino(Accion, Dest),
    degrad(R, Deg),
    curioso(R, Cur),
    concat_esp(Prep, Dest, Body),
    format(atom(Texto), '~w~n~w~n~w', [Body, Deg, Cur]).

compose_texto(R, Accion, Texto) :-
    compose_texto_corto(R, Accion, Corto),
    links_accion(Accion, Ls),
    findall(L, (member(K, Ls), link(K, T, U), format(atom(L), '- ~w: ~w', [T, U])), Lineas),
    atomic_list_concat(Lineas, '\n', LinksTxt),
    format(atom(Texto), '~w~nMás información:~n~w', [Corto, LinksTxt]).

%  Descripción corta del ítem para el plan (p. ej. "vidrio roto (envuelto)").
residuo_label_min(R, L) :- residuo_label(R, L0), downcase_atom(L0, L).

descripcion_item(plastico, ecobotella,        'ecobotella con envoltorios') :- !.
descripcion_item(R, limpiar_y_verde, L) :-
    memberchk(R, [papel, carton]), !,
    residuo_label_min(R, RL), format(atom(L), '~w (ya seco)', [RL]).
descripcion_item(R, limpiar_y_verde, L) :- !,
    residuo_label_min(R, RL), format(atom(L), '~w (enjuagado)', [RL]).
descripcion_item(vidrio, humedo_negrogris,    'vidrio roto (envuelto)') :- !.
descripcion_item(R, humedo_negrogris, L) :-
    memberchk(R, [papel, carton]), !,
    residuo_label_min(R, RL), format(atom(L), '~w con grasa', [RL]).
descripcion_item(organico, compost_organico,  'restos vegetales para compost') :- !.
descripcion_item(organico, humedo_negrogris,  'restos de comida') :- !.
descripcion_item(aceite, _,                   'aceite vegetal en botella cerrada') :- !.
descripcion_item(textil, textil_pvm,          'textiles en desuso') :- !.
descripcion_item(R, _, L) :- residuo_label_min(R, L).

/* =====================================================================
   8. EXPLICACIÓN (¿por qué?)
   ===================================================================== */

%!  explicar(+Residuo, +RespuestasNum, -Pasos, -Final) is det.
%   Pasos: lista de paso_exp(Etapa, Texto) con la cadena de inferencia.
explicar(R, Nums, Pasos, Final) :-
    decidir(R, Nums, decision(Ctx, Base, JB, Final, JF)),
    residuo_label(R, RL),
    once(prop(R, reciclable, Rec)), once(prop(R, peligroso, Pel)),
    format(atom(T1), '~w → reciclable: ~w · peligroso: ~w', [RL, Rec, Pel]),
    format(atom(T2), 'accion(~w) = ~w. ~w', [R, Base, JB]),
    ctx_texto(R, Ctx, TCtx),
    (   Final == Base
    ->  format(atom(T4), 'refina_accion = ~w (sin cambios). ~w', [Final, JF])
    ;   format(atom(T4), 'refina_accion: ~w ⇒ ~w. ~w', [Base, Final, JF])
    ),
    accion_info(Final, Tipo, _, _),
    destino_label(Tipo, DL),
    format(atom(T5), 'accion_final_a_tipo_destino(~w) = ~w (~w)', [Final, Tipo, DL]),
    Pasos = [ paso_exp(hechos, T1),
              paso_exp(regla_base, T2),
              paso_exp(contexto, TCtx),
              paso_exp(refinamiento, T4),
              paso_exp(destino, T5) ].

ctx_texto(_, [], 'Sin preguntas para este residuo: contexto vacío.') :- !.
ctx_texto(_, Ctx, T) :-
    findall(S, (member(A-V, Ctx), format(atom(S), '~w = ~w', [A, V])), Ss),
    atomic_list_concat(Ss, ', ', Lista),
    format(atom(T), 'Contexto a partir de tus respuestas: [~w]', [Lista]).

/* =====================================================================
   9. API PARA EL FRONT
   ===================================================================== */

front_lista_residuos([0-'Finalizar'|L]) :-
    findall(N-E, residuo(N, _, E), L).

front_lista_dias(L) :-
    findall(N-E, (dia_por_num(N, D), dia_label(D, E)), L).

front_preguntas_residuo(Nro, Preguntas) :-
    (   residuo_por_num(Nro, R) -> preguntas_por_residuo(R, Preguntas)
    ;   Preguntas = []
    ).

front_pregunta_siguiente(Nro, Ix, Pregunta, TieneMas) :-
    front_preguntas_residuo(Nro, Ps),
    length(Ps, Total),
    (   nth1(Ix, Ps, P)
    ->  Pregunta = P, ( Ix < Total -> TieneMas = si ; TieneMas = no )
    ;   Pregunta = '', TieneMas = no
    ).

front_validar_resp_binaria(X) :- memberchk(X, [0, 1, 2]).

front_resolver(Nro, Resps, Texto) :-
    (   residuo_por_num(Nro, R)
    ->  accion_final(R, Resps, Final), compose_texto(R, Final, Texto)
    ;   Texto = 'No pude identificar ese tipo de residuo.'
    ).

front_resolver_corto(Nro, Resps, Texto) :-
    (   residuo_por_num(Nro, R)
    ->  accion_final(R, Resps, Final), compose_texto_corto(R, Final, Texto)
    ;   Texto = 'No pude identificar ese tipo de residuo.'
    ).

/* =====================================================================
   10. INTERFAZ DE CONSOLA (basurin/0)
   ===================================================================== */

leer_numero(N) :-
    read_line_to_string(user_input, S0),
    (   S0 == end_of_file -> N = 0
    ;   split_string(S0, "", " \t\r", [S]),
        catch(number_string(N0, S), _, fail), number(N0)
    ->  N = N0
    ;   write('Ingresá un número: '), flush_output, leer_numero(N)
    ).

mostrar_opciones([]).
mostrar_opciones([N-Label|T]) :- format('  ~w) ~w~n', [N, Label]), mostrar_opciones(T).

basurin :-
    fix_io_encoding,
    nl, writeln('Hola, soy Basurín, el asistente de reciclaje de la Ciudad de Buenos Aires.'),
    loop_residuos([], Lista),
    (   Lista == []
    ->  nl, writeln('No cargaste residuos. ¡Hasta la próxima!')
    ;   nl, writeln('Resumen de lo que vas a desechar:'),
        forall(member(sel(R, Rs), Lista),
               ( accion_final(R, Rs, A), accion_info(A, _, _, Tit),
                 residuo_label(R, L), format('  • ~w → ~w~n', [L, Tit]) )),
        pedir_coordenadas(Lat, Lon),
        pedir_dia(DiaNum),
        dia_por_num(DiaNum, Dia),
        plan_desde_seleccion(Lista, Lat, Lon, Dia, todo_el_dia, Plan, SinRuta),
        nl, writeln('Plan sugerido:'), nl,
        imprimir_plan(Plan, SinRuta),
        nl, writeln('Gracias por separar. ¡Hasta la próxima!')
    ).

loop_residuos(Acc, Final) :-
    nl, writeln('Elegí el tipo de residuo (0 para terminar):'),
    front_lista_residuos(LR),
    mostrar_opciones(LR),
    write('> '), flush_output,
    leer_numero(N),
    (   N =:= 0
    ->  reverse(Acc, Final)
    ;   residuo_por_num(N, R)
    ->  preguntas_por_residuo(R, Ps),
        leer_preguntas(Ps, 1, [], Res),
        (   Res == volver
        ->  writeln('Volviendo a la lista...'), loop_residuos(Acc, Final)
        ;   accion_final(R, Res, A),
            compose_texto_corto(R, A, Texto),
            nl, writeln('Recomendación:'), writeln(Texto),
            loop_residuos([sel(R, Res)|Acc], Final)
        )
    ;   writeln('Opción inválida.'), loop_residuos(Acc, Final)
    ).

leer_preguntas([], _, Acc, Res) :- reverse(Acc, Res).
leer_preguntas([P|Ps], I, Acc, Res) :-
    format('~w) ~w~n   1) Sí  2) No  0) Volver~n> ', [I, P]), flush_output,
    leer_numero(X),
    (   X =:= 0 -> Res = volver
    ;   memberchk(X, [1, 2]) -> I1 is I + 1, leer_preguntas(Ps, I1, [X|Acc], Res)
    ;   writeln('Respondé 1, 2 o 0.'), leer_preguntas([P|Ps], I, Acc, Res)
    ).

pedir_coordenadas(Lat, Lon) :-
    nl, writeln('¿Dónde estás? Ingresá coordenadas decimales (ej.: -34.6037 y -58.3816 para el Obelisco).'),
    write('Latitud: '), flush_output, leer_numero(Lat),
    write('Longitud: '), flush_output, leer_numero(Lon).

pedir_dia(N) :-
    nl, writeln('¿Qué día vas a llevarlos?'),
    front_lista_dias(Ds), mostrar_opciones(Ds),
    write('> '), flush_output, leer_numero(N0),
    (   dia_por_num(N0, _) -> N = N0 ; writeln('Día inválido.'), pedir_dia(N) ).

%!  plan_desde_seleccion(+Sel, +Lat, +Lon, +Dia, +Hora, -Plan, -SinRuta) is det.
%   Sel = [sel(Residuo, Respuestas)]. Une el motor experto con el planificador.
plan_desde_seleccion(Sel, Lat, Lon, Dia, Hora, Plan, SinRuta) :-
    findall(I-item(I, Desc, Tipo)-sr(R, A),
            ( nth1(I, Sel, sel(R, Rs)),
              accion_final(R, Rs, A),
              accion_info(A, Tipo, _, _),
              descripcion_item(R, A, Desc) ),
            Todos),
    findall(It, (member(_-It-_, Todos), It = item(_, _, T), T \== sin_ruta), Items),
    findall(I-R-A, member(I-item(_, _, sin_ruta)-sr(R, A), Todos), SinRuta),
    plan_disposicion(Items, Lat, Lon, Dia, Hora, Plan).

imprimir_plan(plan(Pasos, Pend, resumen(Km, _, _), _), SinRuta) :-
    forall(nth1(I, Pasos, paso(_, Sub, N, _, _, De, Ha, D, Its)),
           ( destino_label(Sub, DL),
             findall(X, member(item(_, X, _), Its), Xs), atomic_list_concat(Xs, ', ', XS),
             format('~w) ~w – ~w (a ~2f km). Llevá: ~w. Horario: ~w a ~w h.~n',
                    [I, N, DL, D, XS, De, Ha]) )),
    (   Pasos \== [] -> format('Recorrido total (ida y vuelta): ~2f km.~n', [Km]) ; true ),
    forall(member(pendiente(T, Its, Motivo), Pend),
           ( destino_label(T, DL),
             findall(X, member(item(_, X, _), Its), Xs), atomic_list_concat(Xs, ', ', XS),
             (   Motivo = proximo(DP, De, Ha), dia_label(DP, DPL)
             ->  format('⚠ ~w: ese día no hay ~w disponible. Próximo: ~w de ~w a ~w h.~n', [XS, DL, DPL, De, Ha])
             ;   format('⚠ ~w: no hay ~w disponible.~n', [XS, DL])
             ) )),
    forall(member(_-R-A, SinRuta),
           ( residuo_label(R, L), prep(R, A, P),
             format('• ~w: ~w~n', [L, P]) )).

/* =====================================================================
   11. RESÚMENES TEÓRICOS (usados por el front)
   ===================================================================== */

complexity_summary(
'Motor experto: número fijo de reglas y un contexto acotado de atributos booleanos → O(1) por residuo (O(r + p) si se generaliza a r reglas y p preguntas). Selección de candidatas: O(F log F) por tipo de destino, con F facilities. Mini-TSP: K^d · d! recorridos con K = 3 candidatas y d ≤ 4 destinos → como mucho 81 · 24 = 1.944 rutas.').

np_tsp_summary(
'Clasificar un residuo es un problema en P. Elegir el orden y las instalaciones a visitar es una variante del Problema del Viajante Generalizado (GTSP), NP-difícil en general. Basurín lo vuelve tratable acotando d (tipos de destino) y K (candidatas por tipo), y resuelve la instancia reducida de forma exacta.').
