% runs on SWI-Prolog / Gorkem Pacaci 
:- use_module(library(dcg/basics)).
:- op(200, fy, *).
:- op(200, fy, /).

file([]) --> [].
file([B|Bs]) --> "[", string_without("]", S), {atom_codes(A,S), term_to_atom(B,A)}, "]", whites, file(Bs).

dec_to_oct(Dec, Oct) :-
    format(atom(OctAtom), "~8r", [Dec]),
    atom_number(OctAtom, Oct).

% press((StateNum, Base), ButtonAtom, (NewStateNum, Base))
press(0, I, I) :-
    number(I).
press(S, I, S1) :-
    number(I),
    S1 is S*10 + I.
press(S, *I, S1) :-
    S1 is S*I.
press(S, /I, S1) :-
    S1 is floor(S/I).
press(S, A->C, S1) :-
    atom_number(SAtom, S),
    atomic_list_concat(Rest, A, SAtom),
    atomic_list_concat(Rest, C, S1Atom),
    atom_number(S1Atom, S1).
press(S, oct, S1) :-
    dec_to_oct(S, S1).
press(S, bksp, S1) :-
    atom_number(SAtom, S),
    atom_length(SAtom, SLength),
    (
      SLength==1
    ->
      S1=0
    ;
      atom_number(SAtom, S),
      sub_atom(SAtom, 0, _, 1, S1Atom),
      atom_number(S1Atom, S1)
    ).

pressSafe(S, Button, S1) :-
    press(S, Button, S1maybe),
    atom_number(S1maybeAtom, S1maybe),
    atom_length(S1maybeAtom, L),
    (L > 4 -> S1=S ; S1=S1maybe).

pressAll(Slist, Buttons, Snext) :-
    aggregate_all(set(S1), (member(S, Slist), member(B, Buttons), pressSafe(S, B, S1)), Snext).

pressFixed(SList, Buttons, SFixed) :-
    pressAll(SList, Buttons, Snext),
    length(SList, L0),
    length(Snext, L1),
    (L0==L1 -> SFixed=SList ; pressFixed(Snext, Buttons, SFixed)).

main :-
    phrase_from_file(file(Buttons), "input.txt"),
    write(Buttons), nl,
    pressFixed([0], Buttons, SFixed),
    sum_list(SFixed, Sum),
    write(sum:Sum),
    nl.

:- initialization(main, main).
    