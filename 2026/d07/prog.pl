% runs on SWI-Prolog / Gorkem Pacaci 
:- use_module(library(dcg/basics)).
:- use_module(library(clpfd)).

file([]) --> [].
file([B|Bs]) --> line(B), whites, file(Bs).

line(isat(A, X, Y)) --> nonblanks(A_), {atom_chars(A, A_)}, " is at ", number(X), ",", number(Y), eol.
line(isfrom(A, B, X, Y)) --> nonblanks(A_), {atom_chars(A,A_)}, " is ", number(X), ",", number(Y), " from ", nonblanks(B_), {atom_chars(B,B_)}, eol.
line(isbetween(A, B, C)) --> nonblanks(A_), {atom_chars(A,A_)}, " is between ", nonblanks(B_), {atom_chars(B,B_)}, " and ", nonblanks(C_), {atom_chars(C,C_)}, eol.

allNames([], []).
allNames([isat(A,_,_)|Lines], [A|Rest]) :- allNames(Lines,Rest).
allNames([isfrom(A,B,_,_)|Lines], [A,B|Rest]) :- allNames(Lines,Rest).
allNames([isbetween(A,B,C)|Lines], [A,B,C|Rest]) :- allNames(Lines,Rest).

allNamesUnique(Lines, Unique) :- allNames(Lines, Names), sort(Names, Unique).

process([], _).
process([isat(A,X,Y)|Lines], Vars) :-
    memberchk(A-(AX,AY), Vars),
    AX#=X, AY#=Y,
    process(Lines, Vars).
process([isfrom(A,B,X,Y)|Lines], Vars) :-
    memberchk(A-(AX,AY), Vars),
    memberchk(B-(BX,BY), Vars),
    AX#=BX+X, AY#=BY+Y,
    process(Lines, Vars).
process([isbetween(A,B,C)|Lines], Vars) :-
    memberchk(A-(AX,AY), Vars),
    memberchk(B-(BX,BY), Vars),
    memberchk(C-(CX,CY), Vars),
    AX#=(BX+CX)//2, AY#=(BY+CY)//2,
    process(Lines, Vars).
    
main :-
    phrase_from_file(file(Lines), "input.txt"),
    allNamesUnique(Lines, Names),
    findall(Name-(_,_), member(Name, Names), Vars),
    process(Lines, Vars),
    memberchk('SHOVEL'-(SX,SY), Vars),
    write(shovel(SX,SY)),nl.

:- main.
:- halt.