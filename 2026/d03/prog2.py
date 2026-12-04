import copy

def solve():
    lines = open("input.txt").read().splitlines()
    h = len(lines)
    w = len(lines[0])
    squares = 0
    doneSquares = set() # ones counted as a third corner of a square, so we don't use them as a second corner again
    for li in range(0, len(lines)):
        for ci in range(0, w):
            if lines[li][ci]=='#': # first
                for lj in range(li, li+int((h-li)/2)+1): # because if the second is. more than half way away, the other corners will not fit
                    for cj in range(0 if lj>li else ci+1, w):
                        if (lines[lj][cj]=='#'): # second
                            dx=cj-ci
                            dy=lj-li
                            ccwx=dy # clockwise vector
                            ccwy=-dx
                            cwx=-dy # counter clockwise
                            cwy=dx
                            third = [ci+cwx, li+cwy] if cj>ci else [ci+ccwx, li+ccwy]
                            fourth = [third[0]+dx, third[1]+dy]
                            if (max(third[0], fourth[0]) < w and
                                max(third[1], fourth[1]) < h and
                                min(third[0], fourth[0], third[1], fourth[1])>=0 and
                                lines[third[1]][third[0]] == '#' and
                                lines[fourth[1]][fourth[0]] == '#'):
                                sq = frozenset({(ci,li), (cj,lj), (third[0], third[1]), (fourth[0], fourth[1])})
                                if not sq in doneSquares:
                                    doneSquares.add(sq)
                                    squares+=1
    print(squares)

solve()

# 1478 too high
