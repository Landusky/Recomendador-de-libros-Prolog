 
% Hecho dinámico para almacenar la información del usuario
:- dynamic usuario/6.
:- consult('Libros.pl').
:- consult('usuarios.pl').

:- initialization(iniciar_programa).
iniciar_programa :-
writeln("Benvingut al millor recomanador de llibres, entrenat amb mes d'un centenar de llibres de diferents generes que estan esperant a ser llegits."),
writeln("Primer ha de saber que aquest recomanador compta amb 2 formats molt innovadors, amb els quals podras buscar els llibres que millor s'adequin als teus gustos gracies a la nostra innovadora forma de creacio d'usuari, amb el qual podras estar al dia amb els llibres que mes s'adequin a tu i se't recomanessin nous llibres a mesura que vagi actualitzant-se el nostre coneixement."),
writeln('El segon format es fomenta en la velocitat per a trobar llibres del teu encant, amb una cerca completament anonima i veloc,.'),
writeln('Si el que desitja es crear un usuari, escrigui : crear_usuari , i segueixi els passos que se li indiquin.'),
writeln('Una vegada hagi creat el seu usuari vaig poder escriure: millors_recomanacions , perque se li recomanin 5 llibres concordes als seus gustos. Si desitja mes llibres, nomes ha de tornar a escriure-ho.'),
writeln('En canvi, si desitja una cerca anonima o vol buscar llibres de generes en concret, te un gran ventall de possibilitats.'),
writeln('Si el que desitja es buscar llibres per genere en concret, autor/a, editorial, idioma... El que ha d.escriure es: obtener_libros_por_genero("Genere", Titol), el genere ha d.anar entre cometes dobles i ha de posar Titol.'),
writeln('Si desitja una cerca mes precisa, pot escriure: obtener_dos_generos_exclusivo("PrimerGenere","SegonGenere", Titol), amb aquesta cerca, se li buscaran llibres que siguin d.aquests dos generes a la vegada.'),
writeln('Si en canvi desitja ampliar el ventall de llibres pot usar: obtener_suma_libros("PrimerGenere","SegonGenere", Titol), amb el qual se li donaran tots els llibres que siguin de cada genere.'),
writeln('Finalment i no menys important, si desitja llibres que no continguin algun genere en concret, pot usar: obtener_libros_con_filtro("GenereDesitjat","GenereNoDesitjat", Titols).'),
writeln('Els generes siponibles son: ["ficcio", "novel.la", "fantasia", "realisme_magic", "distopia", "epica", "romantic", "terror", "ciencia-ficcio", "poesia", "filosofica", "humor", "infantil", "romantic_erotic", "detectiu", "misteri", "historic", "no-ficcio", "aventura", "filosofia", "recull_de_contes", "poema_narratiu", "mitologia", "comic", "manga", "accio", "tractat_filosofic","vampirs"].').



% Verificar si el usuario ya está creado

verificar_usuario(Nombre, Apellido, _, _, _, _) :-
    usuario(Nombre, Apellido, _, _, _, _),
    writeln('El usuari ya existeix al arxiu.'),
    abort.

verificar_usuario(_, _, _, _, _, _) :-
    writeln('El usuari no existeix al arxiu.').

% Predicado para hacer preguntas e insertar la informacion del usuario en la base de hechos
crear_usuari :-
    write('Escriu el teu nom (entre cometes): '),
    read(Nombre),
    write('Escriu el teu cognom (entre cometes): '),
    read(Apellido),
    write('Escriu la teva edad: '),
    read(Edad),
    write('Escriu els generes que vulguis com una llista []:'),
    read(GeneresP),
    write('Esciu els generes que no vulguis com una altre llista []: '),
    read(GeneresN),
    Recomendados = [],

    % Verificar usuario después de preguntar
    verificar_usuario(Nombre, Apellido, _, _, _, _),
    % Si llegamos aquí, el usuario no existe, entonces lo guardamos
    assertz(usuario(Nombre, Apellido, Edad, GeneresP, GeneresN, Recomendados)),
    guardar_usuario.

guardar_usuario :-
    tell('C:/Users/marc2/OneDrive/Escritorio/Cosas/cole/Uni/CRA/trabajo/usuarios.pl'),
    listing(usuario),
    told.

% Consultar el archivo al inicio del programa
:- consult('C:/Users/marc2/OneDrive/Escritorio/Cosas/cole/Uni/CRA/trabajo/usuarios.pl').

millors_recomanacions:-
    write('Escriu el teu nom (entre cometes): '),
    read(Nombre),
    write('Escriu el teu cognom (entre cometes): '),
    read(Apellido),
    obtener_recomendaciones5(Nombre, Apellido, _, _),
    !.



% recomendador por generos
buscar_libro_por_genero(_, [], []).
buscar_libro_por_genero(Genero, [[Titulo | Generos] | RestoLibros], [Titulo | LibrosRestantes]) :-
    member(Genero, Generos),
    buscar_libro_por_genero(Genero, RestoLibros, LibrosRestantes).
buscar_libro_por_genero(Genero, [_ | RestoLibros], Libros) :-
    buscar_libro_por_genero(Genero, RestoLibros, Libros).

obtener_libros_por_genero(Genero, Titulos) :-
    libros(Libros),
    buscar_libro_por_genero(Genero, Libros, Titulos).



% busca libros que contengan los 2 generos a la vez.
obtener_dos_generos_exclusivo(Genero, SegundoGenero, Titulos):-
    libros(Libros),
    buscar_libro_por_genero(Genero, Libros, Titulos),
    buscar_libro_por_genero(SegundoGenero, Libros, Titulos).



eliminar_coincidentes([], _, []).

eliminar_coincidentes([X | Resto], Lista2, Resultado) :-
    member(X, Lista2), % Verifica si X está en la segunda lista
    eliminar_coincidentes(Resto, Lista2, Resultado).

eliminar_coincidentes([X | Resto], Lista2, [X | Resultado]) :-
    \+ member(X, Lista2), % Si X no está en la segunda lista, se conserva
    eliminar_coincidentes(Resto, Lista2, Resultado).

% Te da la lista de los libros que tienen 1 genero o el otro
obtener_suma_libros(Genero1,Genero2,Titulos) :-
   libros(Libros),
   buscar_libro_por_genero(Genero1, Libros, Titulos1),
   buscar_libro_por_genero(Genero2, Libros, Titulos2),
   append(Titulos1,Titulos2,Titulos12),
   list_to_set(Titulos12, Titulos).

% busca los libros que contengan el primer genero y no contengan el segundo.
obtener_libros_con_filtro(Genero, ExGenero, TitulosFiltrados):-
    libros(Libros),
    buscar_libro_por_genero(Genero, Libros, Titulos1),
    buscar_libro_por_genero(ExGenero, Libros, Titulos2),
    eliminar_coincidentes(Titulos1, Titulos2, TitulosFiltrados).

obtener_recomendaciones(Nombre, Apellido, Genero1, Genero2, Lista) :-
    usuario(Nombre, Apellido, _, Genero1, Genero2, _),
    procesar_generos(Genero1, Lista1),
    procesar_generos(Genero2, Lista2),
    eliminar_coincidentes(Lista1, Lista2, Lista).

procesar_generos([], []).
procesar_generos([Primero | Resta], Resultado) :-
    obtener_libros_por_genero(Primero, Titulos),
    procesar_generos(Resta, RestoResultados),
    append(Titulos, RestoResultados, Resultado).


obtener_recomendaciones5(Nombre, Apellido, GeneroP, GeneroN) :-
    usuario(Nombre, Apellido, Edat, GeneroP, GeneroN, Recomendados),
    procesar_generos(GeneroP, Lista1),
    procesar_generos(GeneroN, Lista2),
    eliminar_coincidentes(Lista1, Lista2, Lista),
    flatten(Recomendados, TarifaPlana),
    eliminar_coincidentes(Lista, TarifaPlana, ListaRestante),
    imprimir_5_primers_nombres(ListaRestante,5, Primeros),

    retractall(usuario(Nombre, Apellido, Edat, GeneroP, GeneroN, Recomendados)),
    assertz(usuario(Nombre, Apellido, Edat, GeneroP, GeneroN, [Primeros|Recomendados])),
    tell('C:/Users/marc2/OneDrive/Escritorio/Cosas/cole/Uni/CRA/trabajo/usuarios.pl'),
    listing(usuario),
    told.



% Regla para obtener los primeros N títulos de una lista
obtener_primeros_nombres([], _, []).
obtener_primeros_nombres(_, 0, []).
obtener_primeros_nombres([Libro|Resto], N, [Libro|Resultados]) :-
    N > 0,
    N1 is N - 1,
    obtener_primeros_nombres(Resto, N1, Resultados).

% Regla para imprimir los primeros N títulos de una lista
imprimir_5_primers_nombres(Lista, N, Primeros) :-
    obtener_primeros_nombres(Lista, N, Primeros),
    imprimir_lista_titulos(Primeros).

% Regla auxiliar para imprimir una lista de títulos
imprimir_lista_titulos([]).
imprimir_lista_titulos([Titulo|Resto]) :-
    writeln(Titulo),
    imprimir_lista_titulos(Resto).