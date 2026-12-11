% runs on SWI-Prolog / Gorkem Pacaci 
:- use_module(library(dcg/basics)).

file([]) --> [].
file([B|Bs]) --> line(B), whites, file(Bs).

line(From-Tos) --> number(From), "-", numbers(Tos), eol.

numbers([]) --> [].
numbers([N]) --> number(N).
numbers([N|Ns]) --> number(N), ",", numbers(Ns).

unpack_edges(Clumps, Edges) :-
    findall(C-N, (member(C-Ns, Clumps), member(N, Ns)), Edges1),
    maplist([C-N,Flip]>>(Flip=N-C), Edges1, Edges2),
    append(Edges1, Edges2, Edges).

graph_corners(Graph, Corners) :-
    vertices(Graph, Vertices),
    findall(V, (member(V, Vertices), neighbors(V, Graph, Neighbours), length(Neighbours, N), N==2), Vs),
    Corners=Vs.


corner_line_corner(Graph, L0-(L0x,L0y), L1-(L1x,L1y), CornerOutIdCoords, LineCoords) :-
    neighbors(L1, Graph, Neighs),
    member(L2, Neighs), 
    L2\==L0,
    neighbors(L2, Graph, NL2),
    length(NL2, L2Degree),
    L2x is L1x + (L1x-L0x),
    L2y is L1y + (L1y-L0y),
    (
      L2Degree==3
      -> % line continues
        LineCoords=[L1-(L1x,L1y)|LineCoordsRest],
        corner_line_corner(Graph, L1-(L1x,L1y), L2-(L2x,L2y), CornerOutIdCoords, LineCoordsRest)
      ;
        (
            L2Degree==2 % found corner
        ->
            CornerOutIdCoords=L2-(L2x,L2y),
            LineCoords=[L1-(L1x,L1y)]
        ;
            false
        )
    ).

find_a_neighbour_except(Graph, from:From, except:Except, Found) :-
    neighbors(From, Graph, Neighbours),
    member(Found, Neighbours),
    Found\==Except,
    !.
    
        
make_coords(Graph, Offset, Coords) :-
    length(Graph, 1),
    !,
    Graph=[Middle-[]],
    Coords=[[Middle-(Offset-Offset)]].
make_coords(Graph, Cornerid-(Offset,Offset), Coords) :-
    neighbors(Cornerid, Graph, Neighbours),
    nth0(0, Neighbours, Xid),
    nth0(1, Neighbours, Yid),
    neighbors(Xid, Graph, XidNeighbours),
    neighbors(Yid, Graph, YidNeighbours),
    member(NextCornerid, XidNeighbours),
    member(NextCornerid, YidNeighbours),
    NextCornerid\==Cornerid,
    NextCorner=NextCornerid-(OffsetPlusOne,OffsetPlusOne),
    Corner=Cornerid-(Offset,Offset),
    OffsetPlusOne is Offset+1,
    X0=Xid-(OffsetPlusOne,Offset),
    Y0=Yid-(Offset,OffsetPlusOne),
    corner_line_corner(Graph, Corner, X0, TopR-(XU, YL), Top),
    corner_line_corner(Graph, Corner, Y0, BottomL-(XL, YU), Left),
    last(Top, TopLastId-_),
    find_a_neighbour_except(Graph, from:TopR, except:TopLastId, RightEdgeFirst),
    YLPlusOne is YL+1,
    corner_line_corner(Graph, TopR-(XU, YL), RightEdgeFirst-(XU, YLPlusOne), BottomR-(XU,YU), Right),
    last(Right, RightLastId-_),
    find_a_neighbour_except(Graph, from:BottomR, except:RightLastId, BottomEdgeFirst),
    XUMinusOne is XU-1,
    corner_line_corner(Graph, BottomR-(XU, YU), BottomEdgeFirst-(XUMinusOne, YU), BottomL-(XL,YU), Bottom),
    append([[Corner], Top, [TopR-(XU,YL)], Right, [BottomR-(XU,YU)], Bottom, [BottomL-(XL,YU)], Left], ContourCoords),
    pairs_keys(ContourCoords, ContourIds),
    del_vertices(Graph, ContourIds, NewGraph),
    Coords=[ContourCoords|RestCoords],
    make_coords(NewGraph, NextCorner, RestCoords).

print_coord_offset(Coords, Id, (XOff,YOff)) :-
    member(Id-(X1,Y1), Coords),
    X1_ is X1+XOff,
    Y1_ is Y1+YOff,
    write(Id-(X1_-Y1_)),
    nl.

main :-
    phrase_from_file(file(Clumps), "input.txt"),
    unpack_edges(Clumps, Edges),
    vertices_edges_to_ugraph(_, Edges, Graph),
    graph_corners(Graph, Corners),
    !,
    member(Cornerid, Corners),
    write(corner:Cornerid), nl,
    make_coords(Graph, Cornerid-(0,0), Coordss),
    append(Coordss, Coords),
    print_coord_offset(Coords, 1, (20, 26)),
    print_coord_offset(Coords, 2, (20, 26)),
    print_coord_offset(Coords, 3, (20, 26)),
    print_coord_offset(Coords, 2026, (20, 26)),
    nl,
    false.

:- main.
:- halt.

% 34,3 is not right answer



% The light with ID 1 goes at coordinates 47,30.
% The light with ID 2 goes at coordinates 29,59.
% The light with ID 3 goes at coordinates 56,35.
% After flipping and rotating the grid appropriately to line up those lights at the necessary positions, the lighting system is correctly oriented.

% In the above example, if you were to instead place the light with ID 1 at 11,20, place the light with ID 2 at 10,22, and place the light with ID 3 at 12,20, then the light with ID 7 would end up at coordinates 12,22. (This example uses much smaller coordinates for light IDs 1, 2, and 3 because it unfolds into a much smaller shape than your actual input. Your actual input should use the three coordinates in the list above.)

% Once the lighting system is correctly positioned, what are the coordinates of the light with ID 2026?
    