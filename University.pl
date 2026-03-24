:- dynamic estudiante/3.
:- dynamic ruta_archivo/1.

inicializar_ruta :-
    source_file(start, File),
    file_directory_name(File, Dir),
    atomic_list_concat([Dir, '/University.txt'], R),
    retractall(ruta_archivo(_)),
    assertz(ruta_archivo(R)).

start :-
    inicializar_ruta,
    load_students,
    menu.

menu :-
    repeat,
    nl,
    write('SISTEMA DE REGISTRO DE ESTUDIANTES'), nl,
    write('1. Check in'), nl,
    write('2. Buscar estudiante por ID'), nl,
    write('3. Calcular tiempo de permanencia'), nl,
    write('4. Listar estudiantes (cargar desde archivo)'), nl,
    write('5. Check out'), nl,
    write('0. Salir'), nl,
    write('Seleccione una opcion: '),
    read(O),
    opcion(O),
    O = 0, !.

opcion(1) :- !, pedir_id(ID), pedir_hora(H), check_in(ID,H).
opcion(2) :- !, pedir_id(ID), search_student(ID).
opcion(3) :- !, pedir_id(ID), calculate_time(ID).
opcion(4) :- !, load_students, list_students.
opcion(5) :- !, pedir_id(ID), pedir_hora(H), check_out(ID,H).
opcion(0) :- !, write('Saliendo del sistema...'), nl.
opcion(_) :- write('Opcion invalida.'), nl, fail.

load_students :-
    ruta_archivo(A),
    retractall(estudiante(_,_,_)),
    ( exists_file(A) ->
        open(A, read, S),
        leer_estudiantes(S),
        close(S),
        write('Datos cargados desde University.txt'), nl
    ;   write('University.txt no existe. Se iniciara con base vacia.'), nl ).

leer_estudiantes(S) :-
    read(S, T),
    ( T == end_of_file -> true
    ; (T = estudiante(ID,E,Sa) -> assertz(estudiante(ID,E,Sa)) ; true),
      leer_estudiantes(S)
    ).

save_students :-
    ruta_archivo(A),
    open(A, write, S),
    forall(estudiante(ID,E,Sa), (writeq(S, estudiante(ID,E,Sa)), write(S, '.'), nl(S))),
    close(S).

list_students :-
    ( estudiante(_,_,_) ->
        forall(estudiante(ID,E,Sa), mostrar_estudiante(ID,E,Sa))
    ; write('No hay estudiantes registrados.'), nl ).

mostrar_estudiante(ID,E,Sa) :-
    write('ID: '), write(ID),
    write(' | Entrada: '), mostrar_hora(E),
    write(' | Salida: '), mostrar_salida(Sa), nl.

search_student(ID) :-
    ( estudiante(ID,E,0) ->
        write('Estudiante encontrado dentro de la universidad.'), nl,
        write('ID: '), write(ID),
        write(' | Entrada: '), mostrar_hora(E), nl
    ; write('El estudiante no esta dentro o no existe.'), nl ).

calculate_time(ID) :-
    ( estudiante(ID,E,Sa) ->
        ( Sa =:= 0 ->
            write('El estudiante sigue dentro. Aun no se puede calcular el tiempo final.'), nl
        ; T is Sa - E,
          write('Tiempo total dentro de la universidad: '),
          write(T), write(' minutos ('), mostrar_hora(T), write(')'), nl )
    ; write('Estudiante no encontrado.'), nl ).

check_in(ID,H) :-
    ( estudiante(ID,_,0) ->
        write('El estudiante ya esta dentro.'), nl
    ; estudiante(ID,_,Sa), Sa =\= 0 ->
        retract(estudiante(ID,_,Sa)),
        assertz(estudiante(ID,H,0)),
        save_students,
        write('Check in registrado correctamente.'), nl
    ; assertz(estudiante(ID,H,0)),
      save_students,
      write('Estudiante creado y check in registrado.'), nl ).

check_out(ID,H) :-
    ( estudiante(ID,E,0), H >= E ->
        retract(estudiante(ID,E,0)),
        assertz(estudiante(ID,E,H)),
        save_students,
        write('Check out registrado correctamente.'), nl
    ; estudiante(ID,E,0), H < E ->
        write('La hora de salida no puede ser menor que la hora de entrada.'), nl
    ; estudiante(ID,_,Sa), Sa =\= 0 ->
        write('El estudiante ya estaba fuera.'), nl
    ; write('Estudiante no encontrado.'), nl ).

pedir_id(ID) :-
    write('Ingrese el ID del estudiante: '),
    read(ID).

pedir_hora(M) :-
    write('Ingrese la hora en formato HHMM: '),
    read(H),
    hhmm_a_minutos(H,M).

hhmm_a_minutos(HHMM,M) :-
    integer(HHMM),
    H is HHMM // 100,
    Mi is HHMM mod 100,
    H >= 0, H =< 23,
    Mi >= 0, Mi =< 59,
    M is H*60 + Mi, !.
hhmm_a_minutos(_,_) :-
    write('Hora invalida.'), nl, fail.

mostrar_hora(M) :-
    H is M // 60,
    Mi is M mod 60,
    dos(H), write(':'), dos(Mi).

mostrar_salida(0) :- write('N/A').
mostrar_salida(M) :- mostrar_hora(M).

dos(N) :- N < 10, write('0'), write(N).
dos(N) :- N >= 10, write(N).