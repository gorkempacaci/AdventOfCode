:- module(helpers, [file_lines/2,
                    file_charlines/2]).


file_lines(Filename, Lines) :-
    read_file_to_string(Filename, S, []),
    string_lines(S, Lines).

file_charlines(Filename, CharLines) :-
    file_lines(Filename, Lines),
    maplist(string_chars, Lines, CharLines).