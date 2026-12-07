# MIT 6.006 · Study notes (Lectures 1–5)

## Lecture 1. Introduction

- **Problem**: binary relation from inputs to correct outputs, given by a verifiable predicate; 6.006 studies arbitrarily large inputs. [L1 p1]
- **Algorithm**: deterministic procedure mapping each input to one output; it solves a problem if the output is correct for every input. [L1 p1]
- **Correctness**: arbitrary-size inputs need recursion or loops, so proofs use induction (e.g. induct on k students in the record). [L1 p2]
- **Efficiency**: count fixed-time operations, not seconds; efficient means polynomial in input size. [L1 p2]
- **Asymptotic notation**: O upper, Ω lower, Θ tight; drop constants and low-order terms. [L1 p2]
- **Word-RAM**: memory is addressable words of w bits; arithmetic, logic, bitwise ops and read/write by address take O(1); needs w ≥ log2 n. [L1 p3]
- **Data structure** stores non-constant data and supports an interface; interfaces are Sequence (extrinsic order) and Set (intrinsic order, by key). [L1 p3]
- **Static array**: StaticArray(n) costs Θ(n); get_at and set_at cost Θ(1). [L1 p3]
- ! Python list is a dynamic array, not a linked list. [L1 p3]
- Birthday matching with a record array: two nested loops give O(n^2), which is polynomial but improvable with a better data structure. [L1 p4]
- Solving an algorithms problem: reduce to a known data structure or algorithm, or design your own (brute force, decrease and conquer, divide and conquer, DP, greedy). [L1 p4]

## Lecture 2. Data Structures

- **Interface vs data structure**: interface is the specification (the problem); data structure is the representation (the solution). [L2 p1]
- **Sequence interface**: build, len, iter_seq, get_at, set_at, insert_at, delete_at, insert/delete first/last. [L2 p1]
- **Stack** = insert_last + delete_last; **queue** = insert_last + delete_first. [L2 p1]
- **Set interface**: unique keys; find, insert, delete, plus Order ops find_min, find_max, find_next, find_prev, iter_ord. [L2 p2]
- **Dictionary** = set without the Order operations. [L2 p2]
- **Array**: get_at and set_at Θ(1); insert/delete need reallocation and shifting, Θ(n). [L2 p2]
- **Linked list**: nodes with item and next, head pointer; insert/delete first Θ(1), get_at and set_at Θ(n). [L2 p3]
- **Dynamic array**: on full, allocate Θ(n) extra space (fill ratio r_i, e.g. 1/2); insert_last is Θ(1) amortized. [L2 p3]
- **Amortized cost** T(n): any k operations cost at most k T(n) in total. [L2 p4]
- **Dynamic array deletion**: resize when r < r_d with r_d < r_i (e.g. 1/4 and 1/2) to keep size Θ(n). [L2 p4]
- ! Alternating insert and delete under a naive resize-at-r=1 rule can thrash; that is why r_d < r_i. [L2 p4]
- Python list append and pop are amortized O(1); other operations can be O(n). [L2 p4]

| Structure | get_at / set_at | insert_first / delete_first | insert_last / delete_last |
|---|---|---|---|
| Array | 1 | n | n |
| Linked list | n | 1 | n |
| Dynamic array | 1 | n | 1 (amortized) |

## Lecture 3. Sorting

- **Why sort**: a sorted array gives find in O(log n) by binary search and find_min/max at the ends. [L3 p1]
- **Sort definition**: output B is a sorted permutation of A; **destructive** overwrites A; **in place** uses O(1) extra space. [L3 p2]
- **Permutation sort**: try all n! permutations, check sorted in Θ(n); Ω(n! · n), exponential. [L3 p2]
- **Solving recurrences**: substitution, recurrence tree, master theorem. [L3 p2]
- **Selection sort**: swap prefix max to the end, recurse on the prefix; T(n) = T(n-1) + Θ(n) = Θ(n^2). [L3 p3]
- **Insertion sort**: sort prefix A[:i], then swap the last item into place; T(n) = T(n-1) + Θ(n) = Θ(n^2). [L3 p4]
- **Merge sort**: sort both halves, merge with two fingers; T(n) = 2T(n/2) + Θ(n) = Θ(n log n). [L3 p5]
- **Merge** takes Θ(n): S(n) = S(n-1) + Θ(1). [L3 p5]
- Recurrence tree for merge sort: depth log2 n, work n per level, total Θ(n log n). [L3 p5]
- All three proofs are induction on the size of the (sub)array. [L3 p3]

| Sort | Time | Recurrence |
|---|---|---|
| Selection | n^2 | T(n-1) + Θ(n) |
| Insertion | n^2 | T(n-1) + Θ(n) |
| Merge | n log n | 2T(n/2) + Θ(n) |

> Worked example: sort [8, 2, 4, 9, 3] with insertion sort, swapping the new item left until it is in place: [2, 8, 4, 9, 3], [2, 4, 8, 9, 3], [2, 4, 8, 9, 3], [2, 3, 4, 8, 9]. [L3 p4]

## Lecture 4. Hashing

- **Comparison model**: items are black boxes that only support comparisons with binary outputs; running time ≥ number of comparisons. [L4 p1]
- **Decision tree**: internal node is a comparison, leaf is an output; search needs at least n+1 leaves. [L4 p1]
- **Search lower bound**: height ≥ ceil(lg(n+1)) - 1 = Ω(log n); sorted arrays achieve it. [L4 p2]
- To beat it we need super-constant branching, which random access indexing provides. [L4 p2]
- **Direct access array**: key k in {0..u-1} stored at index k; O(1) find and dynamic operations, but Θ(u) space. [L4 p2]
- **Hashing**: map keys to range m = Θ(n) with h(k); no hash function is injective if m ≪ u (pigeonhole), so collisions happen. [L4 p2]
- **Collision handling**: open addressing (store elsewhere in the array) or chaining (store in another set data structure). [L4 p3]
- **Chaining**: chain size n/m = O(1) if keys spread evenly. [L4 p3]
- ! Division hash h(k) = k mod m is only a heuristic; a bad hash such as a constant gives chains of size Θ(n). [L4 p3]
- **Universal hash**: h_ab(k) = ((ak + b) mod p) mod m with prime p > u, a ≠ 0; Pr[h(ki) = h(kj)] ≤ 1/m. [L4 p4]
- **Expected chain length** ≤ 1 + (n-1)/m, so O(1) when m = Ω(n). [L4 p4]
- **Dynamic hash table**: rebuild with a new random hash function when n/m drifts; expected amortized O(1) per dynamic operation. [L4 p4]

| Structure | build | find | insert | delete |
|---|---|---|---|---|
| Sorted array | n log n | log n | n | n |
| Direct access array | u | 1 | 1 | 1 |
| Hash table | n (expected) | 1 (expected) | 1 (amortized, expected) | 1 (amortized, expected) |

## Lecture 5. Linear Sorting

- **Comparison sort lower bound**: n! outputs means ≥ n! leaves, so height ≥ log(n!) = Ω(n log n); merge sort is optimal in the comparison model. [L5 p2]
- **Direct access array sort**: insert items by key in Θ(n), read out in Θ(u); Θ(n) if u = Θ(n); needs distinct keys. [L5 p2]
- For larger keys write k = an + b with (a, b) = divmod(k, n), a 2-digit base-n number. [L5 p2]
- **Tuple sort**: sort on each key with an auxiliary sort, from least significant to most significant. [L5 p3]
- **Stable sort**: equal keys keep their input order; tuple sort needs it. [L5 p3]
- **Counting sort**: direct access array of chains, insert_last to keep order, read chains in index order; stable, O(n + u). [L5 p3]
- **Radix sort**: tuple sort with counting sort on base-n digits; keys < n^c have c digits, total O(cn), linear for constant c. [L5 p4]
- ! Direct access array sort cannot handle repeated keys; counting sort can. [L5 p3]

| Algorithm | Time | In place | Stable |
|---|---|---|---|
| Insertion | n^2 | yes | yes |
| Selection | n^2 | yes | no |
| Merge | n log n | no | yes |
| Counting | n + u | no | yes |
| Radix | n + n log_n(u) | no | yes |

> Worked example: radix sort [17, 3, 24, 22, 12] with n = 5 gives digit pairs [32, 03, 44, 42, 22]; sort by low digit then high digit: [42, 22, 32, 03, 44], then [03, 22, 32, 42, 44]. [L5 p3]
