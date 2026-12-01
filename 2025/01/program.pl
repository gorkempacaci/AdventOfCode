% runs on SWI-Prolog / Gorkem Pacaci AoC2025 Day 7 part 1
:- use_module(library(dcg/basics)).
:- use_module(library(clpfd)).

file([]) --> [].
file([Nm|Ls]) --> "L", number(N), {Nm is -N}, eol, file(Ls).
file([N|Ls]) --> "R", number(N), eol, file(Ls).

reduceAndCount([], Value, Value, 0).
reduceAndCount([N|Ns], Value, ValueOut, Count0) :-
    NewValue is (Value + N) mod 100,
    ( NewValue =:= 0
    -> reduceAndCount(Ns, NewValue, ValueOut, Count0Sub), Count0 is Count0Sub + 1
    ; reduceAndCount(Ns, NewValue, ValueOut, Count0)
    ).

reduceAndCount_2([], Value, Value, 0).
reduceAndCount_2([N|Ns], Value, ValueOut, Count0) :-
    (N>=200 -> Tours is (N div 100)-1 ; (N=< -200 -> Tours is (-N div 100)-1 ; Tours = 0)),
    NewValue is Value + N,
    NewValueModed is NewValue mod 100,
    ((NewValueModed =:= 0 ; (NewValue =\= NewValueModed, Value =\= 0)) -> ThisCount = 1 ; ThisCount = 0),
    write(Value:N:NewValueModed:ThisCount), nl,
    reduceAndCount_2(Ns, NewValueModed, ValueOut, Count0Sub),
    Count0 is Count0Sub + ThisCount + Tours.

main :-
    phrase_from_file(file(Ns), 'input.txt'),
    reduceAndCount(Ns, 50, _, Part1),
    write(part1:Part1), nl,
    reduceAndCount_2(Ns, 50, _, Part2),
    write(part2:Part2), nl.

:- main.


% 2848 4197 4808 5325 5932 6313 6735