/*  horarios_puntos_verdes.pl
    horario_punto_verde(Nombre, Dia, Desde, Hasta).

    Horario general de atención de los Puntos Verdes (GCBA):
      miércoles a viernes de 14 a 19 h · sábados y domingos de 12 a 17 h.
    Algunos puntos tienen días reducidos. Las bocas de reciclables
    (papel, cartón, plástico, metal) funcionan las 24 h.

    IMPORTANTE: el Nombre debe coincidir exactamente con la propiedad
    "Nombre" de datos/puntos_verdes.geojson (hay un test que lo verifica).
*/
:- encoding(utf8).
:- dynamic horario_punto_verde/4.

horario_punto_verde("PLAZA VERA PEÑALOZZA", miercoles, 14, 19).
horario_punto_verde("PLAZA VERA PEÑALOZZA", jueves,   14, 19).
horario_punto_verde("PLAZA VERA PEÑALOZZA", viernes,  14, 19).
horario_punto_verde("PLAZA VERA PEÑALOZZA", sabado,   12, 17).
horario_punto_verde("PLAZA VERA PEÑALOZZA", domingo,  12, 17).

horario_punto_verde("PLAZA MONSEÑOR DE ANDREA", miercoles, 14, 19).
horario_punto_verde("PLAZA MONSEÑOR DE ANDREA", jueves,   14, 19).
horario_punto_verde("PLAZA MONSEÑOR DE ANDREA", viernes,  14, 19).
horario_punto_verde("PLAZA MONSEÑOR DE ANDREA", sabado,   12, 17).
horario_punto_verde("PLAZA MONSEÑOR DE ANDREA", domingo,  12, 17).

horario_punto_verde("PLAZA 1º DE MAYO", miercoles, 14, 19).
horario_punto_verde("PLAZA 1º DE MAYO", jueves,   14, 19).
horario_punto_verde("PLAZA 1º DE MAYO", viernes,  14, 19).
horario_punto_verde("PLAZA 1º DE MAYO", sabado,   12, 17).
horario_punto_verde("PLAZA 1º DE MAYO", domingo,  12, 17).

horario_punto_verde("PLAZA COLOMBIA", miercoles, 14, 19).
horario_punto_verde("PLAZA COLOMBIA", jueves,   14, 19).
horario_punto_verde("PLAZA COLOMBIA", viernes,  14, 19).
horario_punto_verde("PLAZA COLOMBIA", sabado,   12, 17).
horario_punto_verde("PLAZA COLOMBIA", domingo,  12, 17).

horario_punto_verde("PLAZA ALMAGRO", miercoles, 14, 19).
horario_punto_verde("PLAZA ALMAGRO", viernes,   14, 19).

horario_punto_verde("PARQUE RIVADAVIA", miercoles, 14, 19).
horario_punto_verde("PARQUE RIVADAVIA", viernes,   14, 19).

horario_punto_verde("PLAZA DE LA MISERICORDIA", miercoles, 14, 19).
horario_punto_verde("PLAZA DE LA MISERICORDIA", jueves,   14, 19).
horario_punto_verde("PLAZA DE LA MISERICORDIA", viernes,  14, 19).
horario_punto_verde("PLAZA DE LA MISERICORDIA", sabado,   12, 17).
horario_punto_verde("PLAZA DE LA MISERICORDIA", domingo,  12, 17).

horario_punto_verde("ESTACIÓN LUGANO", miercoles, 14, 19).
horario_punto_verde("ESTACIÓN LUGANO", jueves,   14, 19).
horario_punto_verde("ESTACIÓN LUGANO", viernes,  14, 19).
horario_punto_verde("ESTACIÓN LUGANO", sabado,   12, 17).
horario_punto_verde("ESTACIÓN LUGANO", domingo,  12, 17).

horario_punto_verde("PARQUE SANTOJANNI", miercoles, 14, 19).
horario_punto_verde("PARQUE SANTOJANNI", jueves,   14, 19).
horario_punto_verde("PARQUE SANTOJANNI", viernes,  14, 19).
horario_punto_verde("PARQUE SANTOJANNI", sabado,   12, 17).
horario_punto_verde("PARQUE SANTOJANNI", domingo,  12, 17).

horario_punto_verde("PLAZA VELEZ SARSFIELD", miercoles, 14, 19).
horario_punto_verde("PLAZA VELEZ SARSFIELD", jueves,   14, 19).
horario_punto_verde("PLAZA VELEZ SARSFIELD", viernes,  14, 19).
horario_punto_verde("PLAZA VELEZ SARSFIELD", sabado,   12, 17).
horario_punto_verde("PLAZA VELEZ SARSFIELD", domingo,  12, 17).

horario_punto_verde("PLAZA DON BOSCO", miercoles, 14, 19).
horario_punto_verde("PLAZA DON BOSCO", jueves,   14, 19).
horario_punto_verde("PLAZA DON BOSCO", viernes,  14, 19).
horario_punto_verde("PLAZA DON BOSCO", sabado,   12, 17).
horario_punto_verde("PLAZA DON BOSCO", domingo,  12, 17).

horario_punto_verde("PLAZA ARISTÓBULO DEL VALLE", miercoles, 14, 19).
horario_punto_verde("PLAZA ARISTÓBULO DEL VALLE", jueves,   14, 19).
horario_punto_verde("PLAZA ARISTÓBULO DEL VALLE", viernes,  14, 19).
horario_punto_verde("PLAZA ARISTÓBULO DEL VALLE", sabado,   12, 17).
horario_punto_verde("PLAZA ARISTÓBULO DEL VALLE", domingo,  12, 17).

horario_punto_verde("PARQUE SAAVEDRA", miercoles, 14, 19).
horario_punto_verde("PARQUE SAAVEDRA", jueves,   14, 19).
horario_punto_verde("PARQUE SAAVEDRA", viernes,  14, 19).
horario_punto_verde("PARQUE SAAVEDRA", sabado,   12, 17).
horario_punto_verde("PARQUE SAAVEDRA", domingo,  12, 17).

horario_punto_verde("PLAZA ECHEVERRÍA", miercoles, 14, 19).
horario_punto_verde("PLAZA ECHEVERRÍA", jueves,   14, 19).
horario_punto_verde("PLAZA ECHEVERRÍA", viernes,  14, 19).
horario_punto_verde("PLAZA ECHEVERRÍA", sabado,   12, 17).
horario_punto_verde("PLAZA ECHEVERRÍA", domingo,  12, 17).

horario_punto_verde("PLAZA CASTELLI", martes,  14, 19).
horario_punto_verde("PLAZA CASTELLI", viernes, 14, 19).

horario_punto_verde("PLAZA MANUEL BELGRANO", lunes,  14, 19).
horario_punto_verde("PLAZA MANUEL BELGRANO", jueves, 14, 19).

horario_punto_verde("PARQUE LAS HERAS", miercoles, 14, 19).
horario_punto_verde("PARQUE LAS HERAS", jueves,   14, 19).
horario_punto_verde("PARQUE LAS HERAS", viernes,  14, 19).
horario_punto_verde("PARQUE LAS HERAS", sabado,   12, 17).
horario_punto_verde("PARQUE LAS HERAS", domingo,  12, 17).

horario_punto_verde("PLAZA BENITO NAZAR", miercoles, 14, 19).
horario_punto_verde("PLAZA BENITO NAZAR", jueves,   14, 19).
horario_punto_verde("PLAZA BENITO NAZAR", viernes,  14, 19).
horario_punto_verde("PLAZA BENITO NAZAR", sabado,   12, 17).
horario_punto_verde("PLAZA BENITO NAZAR", domingo,  12, 17).

horario_punto_verde("PLAZA ARENALES", miercoles,  13, 18).
horario_punto_verde("PLAZA ARENALES", jueves,  13, 18).
horario_punto_verde("PLAZA ARENALES", viernes,  13, 18).
horario_punto_verde("PLAZA ARENALES", sabado,  12, 17).
horario_punto_verde("PLAZA ARENALES", domingo,  12, 17).
