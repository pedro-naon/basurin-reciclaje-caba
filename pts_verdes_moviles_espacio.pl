:- dynamic punto_verde_movil_espacio/4.
% punto_verde_movil_espacio(Nombre, Lat, Lon, Comuna).

cargar_pts_verdes_moviles :-
    retractall(punto_verde_movil_espacio(_,_,_,_)),
    assertz(punto_verde_movil_espacio("PLAZA LIBERTAD", -34.596834, -58.382796, 1)),
    assertz(punto_verde_movil_espacio("PARQUE VICENTE LÓPEZ Y PLANES", -34.592812, -58.388855, 2)),
    assertz(punto_verde_movil_espacio("PLAZA PRIMERO DE MAYO", -34.610877, -58.398705, 3)),
    assertz(punto_verde_movil_espacio("PARQUE PATRICIOS", -34.638341, -58.405485, 4)),
    assertz(punto_verde_movil_espacio("PLAZA IRLANDA", -34.613186, -58.457401, 6)),
    assertz(punto_verde_movil_espacio("PARQUE CHACABUCO", -34.635124, -58.439170, 7)),
    assertz(punto_verde_movil_espacio("PLAZA SUDAMERICANA", -34.687725, -58.475306, 8)),
    assertz(punto_verde_movil_espacio("PARQUE AVELLANEDA", -34.641501, -58.479921, 9)),
    assertz(punto_verde_movil_espacio("PLAZA EJÉRCITO DE LOS ANDES", -34.639491, -58.509256, 10)),
    assertz(punto_verde_movil_espacio("PARQUE TTE. GRAL. PABLO RICCHIERI", -34.610689, -58.517322, 11)),
    assertz(punto_verde_movil_espacio("PARQUE SAAVEDRA", -34.550259, -58.477207, 12)),
    assertz(punto_verde_movil_espacio("PLAZA BALCARCE", -34.546909, -58.468244, 13)),
    assertz(punto_verde_movil_espacio("PLAZA ARMENIA", -34.588913, -58.424393, 14)),
    assertz(punto_verde_movil_espacio("PLAZA DR. ALFREDO NOBEL", -34.587643, -58.484529, 15)).
