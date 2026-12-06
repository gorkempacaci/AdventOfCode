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

% pressN(Initial, Buttons, N, Final)
pressN(S, _, 0, S) :- nl, !.
pressN(S0, Buttons, N, S2) :-
    member(Button, Buttons),
    write(Button), write(' -'), write(N), write('- '),
    press(S0, Button, S1),
    Nm is N-1,
    pressN(S1, Buttons, Nm, S2).


main :-
    phrase_from_file(file(Buttons), "input.txt"),
    write(Buttons), nl,
    
    aggregate_all(set(N), (between(1, 3, Times), pressN(0, Buttons, Times, N)), Nums),
    sum_list(Nums, Sum),
    write(sum:Sum),
    nl.

:- initialization(main, main).
    