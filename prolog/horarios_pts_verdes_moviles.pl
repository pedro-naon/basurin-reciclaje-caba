/*  horarios_pts_verdes_moviles.pl
    horario_punto_verde_movil(Nombre, Dia, Desde, Hasta).

    Cronograma de REFERENCIA (noviembre 2025). El GCBA publica un cronograma
    nuevo cada mes: el front muestra el enlace oficial para verificarlo.
*/
:- encoding(utf8).
:- dynamic horario_punto_verde_movil/4.

horario_punto_verde_movil("PLAZA LIBERTAD",                    miercoles, 10, 14).
horario_punto_verde_movil("PARQUE VICENTE LÓPEZ Y PLANES",     jueves,    14, 19).
horario_punto_verde_movil("PLAZA PRIMERO DE MAYO",             sabado,    10, 13).
horario_punto_verde_movil("PARQUE PATRICIOS",                  miercoles, 10, 14).
horario_punto_verde_movil("PLAZA IRLANDA",                     martes,    10, 14).
horario_punto_verde_movil("PARQUE CHACABUCO",                  domingo,   10, 17).
horario_punto_verde_movil("PLAZA SUDAMERICANA",                viernes,   10, 14).
horario_punto_verde_movil("PARQUE AVELLANEDA",                 martes,    10, 14).
horario_punto_verde_movil("PLAZA EJÉRCITO DE LOS ANDES",       jueves,    10, 14).
horario_punto_verde_movil("PARQUE TTE. GRAL. PABLO RICCHIERI", sabado,    14, 17).
horario_punto_verde_movil("PARQUE SAAVEDRA",                   domingo,   14, 17).
horario_punto_verde_movil("PLAZA BALCARCE",                    domingo,   10, 13).
horario_punto_verde_movil("PLAZA ARMENIA",                     domingo,   10, 17).
horario_punto_verde_movil("PLAZA DR. ALFREDO NOBEL",           viernes,   10, 14).
