:- module(helpers, [
    between_ag/3,
    pairwise_looping/2,
    list_upto_last/3,
    str/3,
    file_lines/2,
    product/3
]).

:- use_module(library(dcg/basics)).

%% like between/3 but works regardless of order of bounds
between_ag(BoundA, BoundB, Value) :-
    BoundMin is min(BoundA, BoundB),
    BoundMax is max(BoundA, BoundB),
    between(BoundMin, BoundMax, Value).

%% Succeeds when first is a list (like [a,b,c]) and second is a looping list of pairs like [a-b, b-c, c-a].
pairwise_looping([X|Xtail], Pairs) :-
    append(Xtail, [X], XsRotated),
    pairs_keys_values(Pairs, [X|Xtail], XsRotated).

%% Succeeds when third is cartesian product (as pairs A-B) of first and second lis
product([], _, []).
product([Head|Tail], Second, Product)  :-
    product(Head, Second, Product, Rest),
    product(Tail, Second, Rest).
%% product(Head, List, Product, Rest) where Rest is final tail of Product
product(_, [], Rest, Rest).
product(X, [Head|Tail], [X-Head|TailX], Tl) :-
    product(X, Tail, TailX, Tl).

%% Succeeds when first is a list, second is all elements up to last, and third is the last element.
list_upto_last([X], [], X).
list_upto_last([X|Xs], [X|List], Last) :- 
    list_upto_last(Xs, List, Last).

%% DCG rule to read a string as string (not codes)
str(S) --> string(Codes), { string_codes(S, Codes) }.

%% Succeeds when Lines is a list of lines read from a text file.
file_lines(File, Lines) :-
    phrase_from_file(file_lines(Lines), File).
file_lines([]) --> [].
file_lines([L|Ls]) --> string_without("\n", LineCodes), { string_codes(L, LineCodes) }, eol, !, file_lines(Ls).
