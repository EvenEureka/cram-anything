#import "cram.typ": *
#show: cheatsheet.with(title: "6.006 Algorithms · Lectures 1–5", cols: 4, size: 8.6pt)

#topic[Problem, algorithm, correctness][
  - #term[Problem]: binary relation from inputs to correct outputs, given as a verifiable predicate. General = arbitrarily large inputs. #src("L1 p1")
  - #term[Algorithm]: deterministic procedure, one output per input. It *solves* the problem if the output is correct for *every* input. #src("L1 p1")
  - Fixed-size code, unbounded input ⇒ must loop or recurse ⇒ prove by #term[induction]: hypothesis, base case, inductive step. #src("L1 p2")
  #example[Birthday match. Hypothesis: if the first $k$ students contain a match, it is returned before student $k+1$. Base $k=0$. Step: any new match must involve student $k_0+1$, which the algorithm checks directly. #src("L1 p2")]
]

#topic[Efficiency and asymptotics][
  - Count fixed-time operations as a function of input size $n$; machine independent. #term[Efficient] = polynomial in $n$. #src("L1 p2")
  - $O$ upper, $Omega$ lower, $Theta$ tight. Drop constants and low-order terms. #src("L1 p2")
  #table(columns: (1fr, 1fr, 1fr), align: center,
    [*class*], [*ops, $n=1000$*], [*at 1 GHz*],
    [$Theta(1)$], [1], [1 ns],
    [$Theta(log n)$], [≈ 10], [10 ns],
    [$Theta(n)$], [1000], [1 µs],
    [$Theta(n log n)$], [≈ 10,000], [10 µs],
    [$Theta(n^2)$], [$10^6$], [1 ms],
    [$2^(Theta(n^c))$], [$2^1000 approx 10^301$], [$10^281$ millennia],
  )
  #src("L1 p2")
  #example[Two nested loops, inner runs $k$ times: $O(n) + sum_(k=0)^(n-1) (O(1) + k dot O(1)) = O(n^2)$. #src("L1 p4")]
]

#topic[Word-RAM model][
  - #term[Word]: block of $w$ bits. Memory: addressable sequence of words. #src("L1 p3")
  - $O(1)$ on $O(1)$ words: integer arithmetic (`+ - * // %`), comparisons and logic, bitwise ops, read/write the word at address $a$. #src("L1 p3")
  - #warn[Need $w >= log_2 n$ so an address fits in a word.] 32-bit ⇒ about 4 GB. #src("L1 p3")
  - 6.006 default: input numbers and strings fit in one word unless length is a stated parameter. #src("L4 p2")
  - #term[Static array]: `StaticArray(n)` $Theta(n)$; `get_at`, `set_at` $Theta(1)$. #src("L1 p3")
]

#topic[Interfaces: Sequence vs Set][
  #term[Interface] (API, ADT) = *what* operations exist: the problem. #term[Data structure] = *how* they are done: the solution. #src("L2 p1")

  *Sequence*: extrinsic order (first, last, $i$th). #src("L2 p1")
  - Container: `build(X)`, `len()`
  - Static: `iter_seq()`, `get_at(i)`, `set_at(i,x)`
  - Dynamic: `insert_at(i,x)`, `delete_at(i)`, and the `_first` / `_last` variants
  - Stack = `insert_last` + `delete_last`. Queue = `insert_last` + `delete_first`.

  *Set*: intrinsic order by unique key `x.key`. #src("L2 p2")
  - Static: `find(k)`. Dynamic: `insert(x)` (replaces same key), `delete(k)`
  - Order: `iter_ord()`, `find_min()`, `find_max()`, `find_next(k)` (smallest key > k), `find_prev(k)`
  - Dictionary = Set without the Order operations.
]

#topic[Sequence data structures (worst case $O(dot)$)][
  #table(columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr), align: center,
    [], [build], [get/set at], [ins/del first], [ins/del last], [ins/del at],
    [Array], [$n$], [1], [$n$], [$n$], [$n$],
    [Linked list], [$n$], [$n$], [1], [$n$], [$n$],
    [Dynamic array], [$n$], [1], [$n$], [1 (a)], [$n$],
  )
  (a) = amortized. #src("L2 p4")
  - Array insert/delete: reallocate and shift everything after the change. #src("L2 p2")
  - Linked list: node = `item` + `next`, keep a `head`; relinking pointers gives $Theta(1)$ at the front. #src("L2 p3")
  - #warn[Python `list` is a dynamic array, not a linked list:] `append`/`pop` amortized $O(1)$, other operations can be $O(n)$. #src("L2 p4")
]

#topic[Dynamic arrays and amortization][
  - Fill ratio $r$ = items / space. When full ($r=1$), reallocate with $Theta(n)$ extra space down to ratio $r_i$ (e.g. $1/2$) ⇒ $Theta(n)$ inserts before the next reallocation. #src("L2 p3")
  - #term[Amortized cost] $T(n)$: any $k$ operations cost at most $k T(n)$. One operation may still cost $Theta(n)$. #src("L2 p4")
  - Deletion: shrink when $r < r_d$ to ratio $r_i$ with $r_d < r_i$ (e.g. $1/4$, $1/2$). #warn[Shrinking as soon as it is "very empty" back to $r=1$ makes alternating insert/delete expensive.] #src("L2 p4")
  - Space can be held to $(1+epsilon) n$ with $r_d = 1/(1+epsilon)$, $r_i = (r_d+1)/2$. #src("L2 p4")
]

#topic[Sorting: definitions][
  - Output $B$ is a #term[sorted permutation] of $A$: $B[i-1] <= B[i]$. #src("L3 p2")
  - #term[Destructive]: overwrites $A$. #term[In place]: $O(1)$ extra space. In place ⊆ destructive. #src("L3 p2")
  - #term[Stable]: equal keys keep their input order. #src("L5 p3")
  - Permutation sort: try all $n!$ orders, check each in $Theta(n)$ ⇒ $Omega(n! dot n)$. #src("L3 p2")
  - Sorted array as a Set: `find` by binary search $O(log n)$, min/max $O(1)$, but insert/delete $O(n)$. #src("L3 p1")
]

#topic[Solving recurrences][
  Three tools: #term[substitution] (guess, plug in), #term[recurrence tree] (sum the work at all nodes), Master Theorem. #src("L3 p2")
  #table(columns: (1.5fr, 1fr, 1.3fr), align: center,
    [*recurrence*], [*solution*], [*seen in*],
    [$S(n)=S(n-1)+Theta(1)$], [$Theta(n)$], [`prefix_max`, `insert_last`, `merge`],
    [$T(n)=T(n-1)+Theta(n)$], [$Theta(n^2)$], [selection, insertion sort],
    [$T(n)=2T(n\/2)+Theta(n)$], [$Theta(n log n)$], [merge sort],
  )
  #src("L3 p3-5")
  #example[Merge sort tree: depth $log_2 n$, level $i$ has $2^i$ nodes doing $O(n\/2^i)$ each ⇒ $sum_(i=0)^(log_2 n) 2^i dot n\/2^i = Theta(n log n)$. Substitution check: $c n log n = Theta(n) + 2c(n\/2) log(n\/2)$ ⇒ $c n log 2 = Theta(n)$. #src("L3 p5")]
]

#topic[Three comparison sorts][
  *Selection*: find the largest in prefix `A[:i+1]`, swap it to `A[i]`, recurse on `A[:i]`. $Theta(n^2)$, in place, #warn[not stable], only $O(n)$ swaps. #src("L3 p3", "L5 p4")
  #example[`[8,2,4,9,3]` → `[8,2,4,3,9]` → `[3,2,4,8,9]` → `[2,3,4,8,9]` #src("L3 p3")]
  *Insertion*: sort `A[:i]`, then swap `A[i]` leftward until in place. $Theta(n^2)$, in place, stable; $O(n k)$ when every item is within $k$ of its final position. #src("L3 p4", "L5 p4")
  #example[`[8,2,4,9,3]` → `[2,8,4,9,3]` → `[2,4,8,9,3]` → `[2,3,4,8,9]` #src("L3 p4")]
  *Merge*: sort each half, then two-finger merge taking the larger of the two last items. $Theta(n log n)$, stable, #warn[not in place] ($O(n)$ copies of `L`, `R`). #src("L3 p5", "L5 p4")
]

#topic[Comparison-model lower bounds][
  - Items are black boxes; only pairwise comparisons, each True/False ⇒ the algorithm is a #term[binary decision tree]. Worst-case time ≥ tree height. #src("L4 p1-2")
  - Need one leaf per possible output.
  - *Search*: ≥ $n+1$ leaves ⇒ height ≥ $ceil(lg(n+1)) - 1 = Omega(log n)$. Sorted array + binary search is optimal. #src("L4 p1-2")
  - *Sort*: $n!$ outputs ⇒ height ≥ $log(n!) >= log((n\/2)^(n\/2)) = Omega(n log n)$. Merge sort is optimal. #src("L5 p2")
  - Branching factor $b$ with $Theta(n)$ leaves ⇒ height $Omega(log_b n)$. To beat it you need $omega(1)$ branching: random access. #src("L4 p2")
]

#topic[Direct access array → hashing][
  - #term[Direct access array]: key $k in {0..u-1}$ stored at index $k$. Find/insert/delete worst-case $O(1)$ if $u <= 2^w$. #warn[Space $O(u)$]; order operations cost $O(u)$. #src("L4 p2", "L4 p4")
  - #term[Hashing]: when $n ≪ u$, map keys with $h: {0..u-1} -> {0..m-1}$, $m = Theta(n)$. #src("L4 p2")
  - $m < u$ ⇒ no $h$ is injective (pigeonhole) ⇒ #term[collisions]. Fix by open addressing, or #term[chaining]: each slot holds a small dynamic set. #src("L4 p2-3")
  - Evenly spread keys ⇒ chain length $n\/m = O(1)$. Bad $h$ (e.g. constant) ⇒ chain $Theta(n)$. #src("L4 p3")
]

#topic[Hash functions][
  - *Division*: $h(k) = k mod m$. Heuristic; fine for uniformly distributed keys; pick $m$ a large prime far from powers of 2 and 10. #src("L4 p3")
  - #warn[If $u ≫ n$, every fixed $h$ has an input set that builds an $O(n)$ chain] ⇒ choose $h$ at random. #src("L4 p3")
  - *Universal*: $h_(a b)(k) = ((a k + b) mod p) mod m$, fixed prime $p > u$, $a, b in {0..p-1}$, $a != 0$. #src("L4 p4")
  - Universal family: $Pr_(h in H){h(k_i) = h(k_j)} <= 1\/m$ for all $k_i != k_j$. #src("L4 p4")
  - Expected chain length ≤ $1 + (n-1)\/m$; with $m = Omega(n)$ the load factor $alpha = n\/m = O(1)$. #src("L4 p4")
  - If $n\/m$ drifts far from 1, rebuild with a new random $h$ ⇒ expected amortized $O(1)$. #src("L4 p4")
]

#topic[Set data structures ($O(dot)$)][
  #table(columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr), align: center,
    [], [build], [find], [ins/del], [min/max], [prev/next],
    [Array], [$n$], [$n$], [$n$], [$n$], [$n$],
    [Sorted array], [$n log n$], [$log n$], [$n$], [1], [$log n$],
    [Direct access], [$u$], [1], [1], [$u$], [$u$],
    [Hash table], [$n$ (e)], [1 (e)], [1 (a)(e)], [$n$], [$n$],
  )
  (e) expected, (a) amortized. #warn[Hash tables are bad at order queries.] #src("L4 p4")
]

#topic[Linear-time sorting][
  - *Direct access sort*: distinct keys in ${0..u-1}$; place each item at its key, read out in order. $Theta(n + u)$. #warn[Cannot handle repeated keys.] #src("L5 p2-3")
  - *Counting sort*: each slot holds a chain kept in insertion order (`append`) ⇒ repeated keys allowed and #term[stable]. $O(n + u)$. #src("L5 p3-4")
  - *Tuple sort*: sort by each key with a stable auxiliary sort, #warn[least significant key first]. #src("L5 p3")
  - *Radix sort*: write each key as $c = log_n u$ digits in base $n$ (`divmod(k, n)`), counting-sort each digit. $O(n c) = O(n + n log_n u)$; linear when $u = O(n^c)$ for constant $c$. #src("L5 p4")
  #example[$n=5$: `[17,3,24,22,12]` → base-5 `[32,03,44,42,22]` → by low digit `[42,22,32,03,44]` → by high digit `[03,22,32,42,44]`. #src("L5 p2-3")]
]

#topic[Sorting summary][
  #table(columns: (auto, 1.2fr, auto, auto, 2fr), align: center,
    [], [*time*], [*in pl.*], [*stable*], [*note*],
    [Insertion], [$n^2$], [Y], [Y], [$O(n k)$ if $k$-proximate],
    [Selection], [$n^2$], [Y], [N], [$O(n)$ swaps],
    [Merge], [$n log n$], [N], [Y], [optimal comparison sort],
    [Counting], [$n + u$], [N], [Y], [$O(n)$ when $u = O(n)$],
    [Radix], [$n + n log_n u$], [N], [Y], [$O(n)$ when $u = O(n^c)$],
  )
  #src("L5 p4")
]

#topic[How to attack a problem][
  + *Reduce* to something you know: a search structure (array, linked list, dynamic array, sorted array, direct access array, hash table) or a sort. #src("L1 p4")
  + *Design* a recursive algorithm: brute force, decrease and conquer, divide and conquer, dynamic programming, greedy. #src("L1 p4")
  Then argue correctness (induction) and running time (recurrence). #src("L1 p2")
]
