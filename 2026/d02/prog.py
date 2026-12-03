from itertools import pairwise
line = open("input.txt").read()
numString = line.translate(str.maketrans("roygbv", "123456"))
ints = list(map(int, numString))
pos = 0
for a, b in pairwise([1]+ints):
    if a==b:
        pos += 6
    else:
        if b>a:
            pos += b-a
        else:
            pos += (6-(a-b))
print(pos)

