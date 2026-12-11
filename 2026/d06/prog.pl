% runs on SWI-Prolog / Gorkem Pacaci 
:- use_module(library(dcg/basics)).


file([]) --> [].
file([B|Bs]) --> line(B), whites, file(Bs).

line(From-Tos) --> number(From), "-", numbers(Tos), eol.

numbers([]) --> [].
numbers([N]) --> number(N).
numbers([N|Ns]) --> number(N), ",", numbers(Ns).

% unpack_edges(Clumps, Edges)
unpack_edges(Clumps, Edges) :-
    findall(C-N, (member(C-Ns, Clumps), member(N, Ns)), Edges1),
    maplist([C-N,Flip]>>(Flip=N-C), Edges1, Edges2),
    append(Edges1, Edges2, Edges).

remove_contour([C-[]], [C-[]]) :- !.
remove_contour(Graph, Graph2) :-
    vertices(Graph, Vertices),
    findall(V, (member(V, Vertices), neighbors(V, Graph, Neighbours), length(Neighbours, N), N=<3), Vs),
    del_vertices(Graph, Vs, Graph1),
    remove_contour(Graph1, Graph2).
    
main :-
    phrase_from_file(file(Clumps), "input.txt"),
    unpack_edges(Clumps, Edges),
    vertices_edges_to_ugraph(_, Edges, Graph),
    remove_contour(Graph, Graph1),
    write(Graph1).

:- main, nl, halt.
