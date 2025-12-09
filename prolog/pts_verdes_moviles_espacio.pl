/*  pts_verdes_moviles_espacio.pl
    Puntos Verdes Móviles: camionetas que se instalan en plazas y parques
    según un cronograma mensual del GCBA. Ubicaciones de referencia
    (una por comuna) tomadas del cronograma publicado.
    Hecho:  punto_verde_movil_espacio(Nombre, Lat, Lon, Comuna).
*/
:- encoding(utf8).
:- dynamic punto_verde_movil_espacio/4.

cargar_pts_verdes_moviles :-
    retractall(punto_verde_movil_espacio(_, _, _, _)),
    forall(pvm_ubicacion(Nombre, Lat, Lon, Comuna),
           assertz(punto_verde_movil_espacio(Nombre, Lat, Lon, Comuna))).

pvm_ubicacion("PLAZA LIBERTAD",                    -34.596834, -58.382796,  1).
pvm_ubicacion("PARQUE VICENTE LÓPEZ Y PLANES",     -34.592812, -58.388855,  2).
pvm_ubicacion("PLAZA PRIMERO DE MAYO",             -34.610877, -58.398705,  3).
pvm_ubicacion("PARQUE PATRICIOS",                  -34.638341, -58.405485,  4).
pvm_ubicacion("PLAZA IRLANDA",                     -34.613186, -58.457401,  6).
pvm_ubicacion("PARQUE CHACABUCO",                  -34.635124, -58.439170,  7).
pvm_ubicacion("PLAZA SUDAMERICANA",                -34.687725, -58.475306,  8).
pvm_ubicacion("PARQUE AVELLANEDA",                 -34.641501, -58.479921,  9).
pvm_ubicacion("PLAZA EJÉRCITO DE LOS ANDES",       -34.639491, -58.509256, 10).
pvm_ubicacion("PARQUE TTE. GRAL. PABLO RICCHIERI", -34.610689, -58.517322, 11).
pvm_ubicacion("PARQUE SAAVEDRA",                   -34.550259, -58.477207, 12).
pvm_ubicacion("PLAZA BALCARCE",                    -34.546909, -58.468244, 13).
pvm_ubicacion("PLAZA ARMENIA",                     -34.588913, -58.424393, 14).
pvm_ubicacion("PLAZA DR. ALFREDO NOBEL",           -34.587643, -58.484529, 15).
