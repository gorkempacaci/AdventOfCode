% runs on SWI-Prolog - Görkem Paçacı

file_charlines(Filename, CharLines) :-
    read_file_to_string(Filename, S, []),
    string_lines(S, Lines),
    maplist(string_chars, Lines, CharLines).

q_to_var([], []).
q_to_var([C|Cs], [P|Ps]) :-
    (C=='?' -> P=_ ; P=C),
    q_to_var(Cs, Ps).

barcode_pattern([], _, _).
barcode_pattern([C|Bs], Pattern, [C]) :-
    barcode_pattern(Bs, Pattern, Pattern).
barcode_pattern([C|Bs], Pattern, [C,C2|Ps]) :-
    barcode_pattern(Bs, Pattern, [C2|Ps]).

line_patternlength(Line, Length) :-
    q_to_var(Line, VarLine),
    barcode_pattern(VarLine, Pattern, Pattern), !,
    length(Pattern, Length).

main :-
    file_charlines('input.txt', Lines),
    maplist(line_patternlength, Lines, Lengths),
    sumlist(Lengths, Sum),
    write(sum:Sum),nl,
    append(Lines, OneLine),
    line_patternlength(OneLine, OneLength),
    write(part2:OneLength), nl.

:- initialization(main, main).

    
