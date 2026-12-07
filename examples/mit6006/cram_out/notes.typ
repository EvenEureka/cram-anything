#import "cram-notes.typ": *
#show: notes.with(title: "MIT 6.006 · Study notes (Lectures 1–5)", lang: "en")


= Lecture 1. Introduction

- #strong[Problem];: binary relation from inputs to correct outputs, given by a verifiable predicate; 6.006 studies arbitrarily large inputs. #src("L1 p1");
- #strong[Algorithm];: deterministic procedure mapping each input to one output; it solves a problem if the output is correct for every input. #src("L1 p1");
- #strong[Correctness];: arbitrary-size inputs need recursion or loops, so proofs use induction (e.g. induct on k students in the record). #src("L1 p2");
- #strong[Efficiency];: count fixed-time operations, not seconds; efficient means polynomial in input size. #src("L1 p2");
- #strong[Asymptotic notation];: O upper, Ω lower, Θ tight; drop constants and low-order terms. #src("L1 p2");
- #strong[Word-RAM];: memory is addressable words of w bits; arithmetic, logic, bitwise ops and read/write by address take O(1); needs w ≥ log2 n. #src("L1 p3");
- #strong[Data structure]; stores non-constant data and supports an interface; interfaces are Sequence (extrinsic order) and Set (intrinsic order, by key). #src("L1 p3");
- #strong[Static array];: StaticArray(n) costs Θ(n); get\_at and set\_at cost Θ(1). #src("L1 p3");
- #warn[Python list is a dynamic array, not a linked list. #src("L1 p3");];
- Birthday matching with a record array: two nested loops give O(n^2), which is polynomial but improvable with a better data structure. #src("L1 p4");
- Solving an algorithms problem: reduce to a known data structure or algorithm, or design your own (brute force, decrease and conquer, divide and conquer, DP, greedy). #src("L1 p4");

= Lecture 2. Data Structures

- #strong[Interface vs data structure];: interface is the specification (the problem); data structure is the representation (the solution). #src("L2 p1");
- #strong[Sequence interface];: build, len, iter\_seq, get\_at, set\_at, insert\_at, delete\_at, insert/delete first/last. #src("L2 p1");
- #strong[Stack]; = insert\_last + delete\_last; #strong[queue]; = insert\_last + delete\_first. #src("L2 p1");
- #strong[Set interface];: unique keys; find, insert, delete, plus Order ops find\_min, find\_max, find\_next, find\_prev, iter\_ord. #src("L2 p2");
- #strong[Dictionary]; = set without the Order operations. #src("L2 p2");
- #strong[Array];: get\_at and set\_at Θ(1); insert/delete need reallocation and shifting, Θ(n). #src("L2 p2");
- #strong[Linked list];: nodes with item and next, head pointer; insert/delete first Θ(1), get\_at and set\_at Θ(n). #src("L2 p3");
- #strong[Dynamic array];: on full, allocate Θ(n) extra space (fill ratio r\_i, e.g. 1/2); insert\_last is Θ(1) amortized. #src("L2 p3");
- #strong[Amortized cost]; T(n): any k operations cost at most k T(n) in total. #src("L2 p4");
- #strong[Dynamic array deletion];: resize when r \< r\_d with r\_d \< r\_i (e.g. 1/4 and 1/2) to keep size Θ(n). #src("L2 p4");
- #warn[Alternating insert and delete under a naive resize-at-r=1 rule can thrash; that is why r\_d \< r\_i. #src("L2 p4");];
- Python list append and pop are amortized O(1); other operations can be O(n). #src("L2 p4");

#table(columns: 4, [Structure], [get\_at / set\_at], [insert\_first / delete\_first], [insert\_last / delete\_last], [Array], [1], [n], [n], [Linked list], [n], [1], [n], [Dynamic array], [1], [n], [1 (amortized)])

= Lecture 3. Sorting

- #strong[Why sort];: a sorted array gives find in O(log n) by binary search and find\_min/max at the ends. #src("L3 p1");
- #strong[Sort definition];: output B is a sorted permutation of A; #strong[destructive]; overwrites A; #strong[in place]; uses O(1) extra space. #src("L3 p2");
- #strong[Permutation sort];: try all n! permutations, check sorted in Θ(n); Ω(n! · n), exponential. #src("L3 p2");
- #strong[Solving recurrences];: substitution, recurrence tree, master theorem. #src("L3 p2");
- #strong[Selection sort];: swap prefix max to the end, recurse on the prefix; T(n) = T(n-1) + Θ(n) = Θ(n^2). #src("L3 p3");
- #strong[Insertion sort];: sort prefix A\[:i\], then swap the last item into place; T(n) = T(n-1) + Θ(n) = Θ(n^2). #src("L3 p4");
- #strong[Merge sort];: sort both halves, merge with two fingers; T(n) = 2T(n/2) + Θ(n) = Θ(n log n). #src("L3 p5");
- #strong[Merge]; takes Θ(n): S(n) = S(n-1) + Θ(1). #src("L3 p5");
- Recurrence tree for merge sort: depth log2 n, work n per level, total Θ(n log n). #src("L3 p5");
- All three proofs are induction on the size of the (sub)array. #src("L3 p3");

#table(columns: 3, [Sort], [Time], [Recurrence], [Selection], [n^2], [T(n-1) + Θ(n)], [Insertion], [n^2], [T(n-1) + Θ(n)], [Merge], [n log n], [2T(n/2) + Θ(n)])

#example[Worked example: sort \[8, 2, 4, 9, 3\] with insertion sort, swapping the new item left until it is in place: \[2, 8, 4, 9, 3\], \[2, 4, 8, 9, 3\], \[2, 4, 8, 9, 3\], \[2, 3, 4, 8, 9\]. #src("L3 p4");]

= Lecture 4. Hashing

- #strong[Comparison model];: items are black boxes that only support comparisons with binary outputs; running time ≥ number of comparisons. #src("L4 p1");
- #strong[Decision tree];: internal node is a comparison, leaf is an output; search needs at least n+1 leaves. #src("L4 p1");
- #strong[Search lower bound];: height ≥ ceil(lg(n+1)) - 1 = Ω(log n); sorted arrays achieve it. #src("L4 p2");
- To beat it we need super-constant branching, which random access indexing provides. #src("L4 p2");
- #strong[Direct access array];: key k in {0..u-1} stored at index k; O(1) find and dynamic operations, but Θ(u) space. #src("L4 p2");
- #strong[Hashing];: map keys to range m = Θ(n) with h(k); no hash function is injective if m ≪ u (pigeonhole), so collisions happen. #src("L4 p2");
- #strong[Collision handling];: open addressing (store elsewhere in the array) or chaining (store in another set data structure). #src("L4 p3");
- #strong[Chaining];: chain size n/m = O(1) if keys spread evenly. #src("L4 p3");
- #warn[Division hash h(k) = k mod m is only a heuristic; a bad hash such as a constant gives chains of size Θ(n). #src("L4 p3");];
- #strong[Universal hash];: h\_ab(k) = ((ak + b) mod p) mod m with prime p \> u, a ≠ 0; Pr\[h(ki) = h(kj)\] ≤ 1/m. #src("L4 p4");
- #strong[Expected chain length]; ≤ 1 + (n-1)/m, so O(1) when m = Ω(n). #src("L4 p4");
- #strong[Dynamic hash table];: rebuild with a new random hash function when n/m drifts; expected amortized O(1) per dynamic operation. #src("L4 p4");

#table(columns: 5, [Structure], [build], [find], [insert], [delete], [Sorted array], [n log n], [log n], [n], [n], [Direct access array], [u], [1], [1], [1], [Hash table], [n (expected)], [1 (expected)], [1 (amortized, expected)], [1 (amortized, expected)])

= Lecture 5. Linear Sorting

- #strong[Comparison sort lower bound];: n! outputs means ≥ n! leaves, so height ≥ log(n!) = Ω(n log n); merge sort is optimal in the comparison model. #src("L5 p2");
- #strong[Direct access array sort];: insert items by key in Θ(n), read out in Θ(u); Θ(n) if u = Θ(n); needs distinct keys. #src("L5 p2");
- For larger keys write k = an + b with (a, b) = divmod(k, n), a 2-digit base-n number. #src("L5 p2");
- #strong[Tuple sort];: sort on each key with an auxiliary sort, from least significant to most significant. #src("L5 p3");
- #strong[Stable sort];: equal keys keep their input order; tuple sort needs it. #src("L5 p3");
- #strong[Counting sort];: direct access array of chains, insert\_last to keep order, read chains in index order; stable, O(n + u). #src("L5 p3");
- #strong[Radix sort];: tuple sort with counting sort on base-n digits; keys \< n^c have c digits, total O(cn), linear for constant c. #src("L5 p4");
- #warn[Direct access array sort cannot handle repeated keys; counting sort can. #src("L5 p3");];

#table(columns: 4, [Algorithm], [Time], [In place], [Stable], [Insertion], [n^2], [yes], [yes], [Selection], [n^2], [yes], [no], [Merge], [n log n], [no], [yes], [Counting], [n + u], [no], [yes], [Radix], [n + n log\_n(u)], [no], [yes])

#example[Worked example: radix sort \[17, 3, 24, 22, 12\] with n = 5 gives digit pairs \[32, 03, 44, 42, 22\]; sort by low digit then high digit: \[42, 22, 32, 03, 44\], then \[03, 22, 32, 42, 44\]. #src("L5 p3");]
