% runs on SWI-Prolog / Gorkem Pacaci AoC2025 Day 9 part 1
:- use_module(library(dcg/basics)).
:- use_module(library(clpfd)).
:- consult('../helpers.pl').

file([]) --> [].
file([(X,Y)|Ls]) --> number(X), ",", number(Y), eol, file(Ls).

part1(Coords, LargestRectangle) :- 
    maplist([(X1,Y1), MaxPerPoint]>>
            (maplist([(X2,Y2), Area]>>(Area is abs(X2 - X1 + 1) * abs(Y2 - Y1 + 1)), Coords, Areas), max_list(Areas, MaxPerPoint)),
            Coords,
            AllMaxes),
        max_list(AllMaxes, LargestRectangle).

% reds_to_blocked((X1,Y)-(X2,Y), Blocked) :- !,
%     findall((X,Y), between_ag(X1, X2, X), Blocked).
% reds_to_blocked((X,Y1)-(X,Y2), Blocked) :- !,
%     findall((X,Y), between_ag(Y1, Y2, Y), Blocked).
% reds_to_blocked((X1,Y1)-(X2,Y2), _) :- X1 \= X2, Y1 \= Y2,
%     throw('unexpected data to reds_to_blocked:':[(X1,Y1)-(X2,Y2)]).

% rect_excludes_blocked((X1,Y1)-(X2,Y2), BlockedCoords) :-
%     member((Xb,Yb), BlockedCoords),
%     \+ (between_ag(X1, X2, Xb), between_ag(Y1, Y2, Yb)).

find_largest_rectangle_without_blocked([(X1,Y1)-(X2,Y2)|Rects], AllCoords, LargestSoFar, Largest) :-
    Area is abs(X2 - X1 + 1) * abs(Y2 - Y1 + 1),
    (Area =< LargestSoFar -> 
        find_largest_rectangle_without_blocked(Rects, AllCoords, LargestSoFar, Largest)
    ;   
        find_largest_rectangle_without_blocked(Rects, AllCoords, Area, Largest)
    ).

part2(Coords, LargestWithoutAnything) :-
    pairwise_looping(Coords, Pairs),
    %maplist(reds_to_blocked, Pairs, BlockedLists),
    % append(BlockedLists, AllBlocked),
    product(Coords, Coords, Rectangles),
    include([Rect]>>(forall(member(B, AllBlocked), rect_excludes_blocked(Rect, B))), Rectangles, ValidRectangles),
    maplist([(X1,Y1)-(X2,Y2), Area]>>(Area is abs(X2 - X1 + 1) * abs(Y2 - Y1 + 1)), ValidRectangles, Areas),
    max_list(Areas, LargestWithoutAnything).


main :-
    phrase_from_file(file(Coords), 'input.txt'),
    part1(Coords, Largest),
    write(part1:Largest),
    part2(Coords, LargestWithoutAnything),
    write(part2:LargestWithoutAnything), nl.

:- main.