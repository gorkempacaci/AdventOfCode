import heapq, math
from collections import defaultdict
lines = open("input.txt").read().split()
ints = list(map(int, lines))
counts = defaultdict(int)
for i in ints:
    counts[i] += 1
top3 = heapq.nsmallest(3, counts.items(), lambda kv: kv[1]) # nlargest for part 1
mul = math.prod(k for k, _ in top3)
print(mul)