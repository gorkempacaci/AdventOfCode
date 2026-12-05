% runs on SWI-Prolog
:- use_module(library(dcg/basics)).
:- use_module(library(clpfd)).

file([L|Ls]) --> string_without("\n", Codes), "\n", {string_codes(S, Codes), string_chars(S, L)}, file(Ls).
file([]) --> eos.

q_to_var([], []).
q_to_var([C|Cs], [P|Ps]) :-
    (C=='?' -> P=_ ; P=C),
    q_to_var(Cs, Ps).

barcode_pattern(Bs, Pattern) :-
    barcode_pattern(Bs, Pattern, Pattern).
barcode_pattern([], _, _).
barcode_pattern([C|Bs], Pattern, [C]) :-
    barcode_pattern(Bs, Pattern, Pattern).
barcode_pattern([C|Bs], Pattern, [C,C2|Ps]) :-
    barcode_pattern(Bs, Pattern, [C2|Ps]).

line_patternlength(Line, Length) :-
    q_to_var(Line, VarLine),
    barcode_pattern(VarLine, Pattern), !,
    length(Pattern, Length).

main :-
    phrase_from_file(file(Lines), 'input.txt'), % needs \n at the end
    maplist(line_patternlength, Lines, Lengths),
    sumlist(Lengths, Sum),
    write(sum:Sum),nl,
    append(Lines, OneLine),
    line_patternlength(OneLine, OneLength),
    write(part2:OneLength), nl.

:- main, halt.

    
