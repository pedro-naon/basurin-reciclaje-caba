/*  horarios_contenedores.pl
    horario_contenedor(Tipo, Dia, Desde, Hasta).

    - Negros/grises (húmedos): de domingo a viernes de 19 a 21 h. Los sábados
      no hay recolección de húmedos (Res. 91/2020 MEPHU, GCBA).
    - Verdes (reciclables limpios y secos): las 24 h, todos los días.
*/
:- encoding(utf8).
:- dynamic horario_contenedor/4.

horario_contenedor(negro, domingo,   19, 21).
horario_contenedor(negro, lunes,     19, 21).
horario_contenedor(negro, martes,    19, 21).
horario_contenedor(negro, miercoles, 19, 21).
horario_contenedor(negro, jueves,    19, 21).
horario_contenedor(negro, viernes,   19, 21).

horario_contenedor(verde, lunes,      0, 24).
horario_contenedor(verde, martes,     0, 24).
horario_contenedor(verde, miercoles,  0, 24).
horario_contenedor(verde, jueves,     0, 24).
horario_contenedor(verde, viernes,    0, 24).
horario_contenedor(verde, sabado,     0, 24).
horario_contenedor(verde, domingo,    0, 24).
