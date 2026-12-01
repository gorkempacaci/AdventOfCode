% runs on Scryer / Gorkem Pacaci AoC2024 Day 13

% === DCG STUFF FOR Scryer

:- use_module(library(clpz)).
:- use_module(library(lists)).
:- use_module(library(dcgs)).
:- use_module(library(pio)).

digit(D) --> [D], {D >= 48, D =< 57}.

natural_string([Ni|NRest]) --> digit(Ni), natural_string(NRest).
natural_string([Nz]) --> digit(Nz).

natural_number(Number) --> natural_string(NString), {number_codes(Number, NString)}.

string([]) --> [].
string([C|Rest]) --> [C], string(Rest).

white --> [C], {memberchk(C, [9,11,12,32])}.
whites --> [].
whites --> white, whites.

blank --> [C], {memberchk(C, [9,10,11,12,13,32])}.
blanks --> [].
blanks --> blank, blanks.

buttona(X,Y) --> "Button A: X+", natural_number(X), ", Y+", natural_number(Y).
buttonb(X,Y) --> "Button B: X+", natural_number(X), ", Y+", natural_number(Y).
prize(X,Y) --> "Prize: X=", natural_number(X), ", Y=", natural_number(Y).
machine(a(Xa,Ya), b(Xb,Yb), prize(Xp, Yp)) --> buttona(Xa,Ya), blanks,
                                               buttonb(Xb,Yb), blanks,
                                               prize(Xp,Yp).
file([]) --> [].
file([machine(A,B,P)|Ms]) --> machine(A,B,P), blanks, file(Ms).

% === MODEL

minCost(PrizeOffset, machine(a(Xa,Ya),b(Xb,Yb),prize(Xp,Yp)), Cost) :-
    A in 0..sup, B in 0..sup,
    Xp + PrizeOffset #= A*Xa + B*Xb,
    Yp + PrizeOffset #= A*Ya + B*Yb,
    Cost #= A*3 + B,
    labeling([minimize(Cost)], [A,B,Cost]) -> true; Cost=0.

main :- 
    phrase_from_file(file(X), 'input.txt'),
    format("Done reading from the file.~N", []),
    maplist(minCost(0), X, MinCosts),
    sumlist(MinCosts, TotCost),
    format("Part 1, Total Cost: ~p~N", TotCost),
    maplist(minCost(10000000), X, MinCosts2),
    sumlist(MinCosts2, TotCost2),
    format("Part 2, Total Cost: ~p~N", TotCost2),
    fd_statistics,
    halt.
