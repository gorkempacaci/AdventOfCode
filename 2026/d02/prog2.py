from itertools import pairwise
from collections import Counter
line = open("input.txt").read()
numString = line.translate(str.maketrans("roygbv", "012345"))
ints = list(map(int, numString))
counts = Counter(ints)
pos = 0
state = 0
while sum(counts.values())>0:
    if counts[state]>0:
        pos+=6
        counts[state]-=1
    else:
        for i in range(state, state-6, -1):
            ii = (i + 6) % 6
            if counts[ii] > 0:
                if ii>state:
                    pos += ii-state
                else:
                    pos += 6-(state-ii)
                state=ii
                break
print(pos)
