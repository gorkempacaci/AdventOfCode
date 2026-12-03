main :-
  read_file_to_string('input.txt', S, []),
  string_chars(S, Cs),
  maplist([C, K]>>occurrences_of_term(C, Cs, K), [r, o, y, g, b, v], Counts),
  walk(0, Counts, 0, Pos),
  format("~d~n", [Pos]).

walk(S, Counts0, P0, P) :-
  (
    between(0, 5, D),
    S1 is (S - D) mod 6,
    nth0(S1, Counts0, K, Rest),
    succ(K1, K)
  ->
    nth0(S1, Counts, K1, Rest),
    P1 is P0 + 6 + (-D) mod 6,
    walk(S1, Counts, P1, P)
  ;
    P = P0
  ).

:- main, halt.
