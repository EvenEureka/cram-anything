#import "cram-panic.typ": *
#show: panic.with(title: "MIT 6.006 · last 90 minutes (L1–5)", minutes: 90, lang: "en")

#must(minutes: 50)[
  - *Word-RAM*: machine word of $w$ bits; arithmetic, logic, read/write at an address all take $O(1)$; need $w >= log_2 n$ to address memory. #src("L1 p3")
  - *Interface vs data structure*: interface = specification (the problem); data structure = representation (the solution). Two interfaces: *Sequence* (extrinsic order: `get_at`, `insert_last`, ...) and *Set* (intrinsic order, keys: `find`, `insert`, `delete`, `find_min`, `find_next`...). #src("L2 p1") #src("L2 p2")
  - *Special cases*: stack = `insert_last` + `delete_last`; queue = `insert_last` + `delete_first`; dictionary = set without the Order operations. #src("L2 p1") #src("L2 p2")
  - *Sequence costs* (worst case): array `get_at` $1$, `insert_first`/`insert_last` $n$; linked list `insert_first`/`delete_first` $1$ but `get_at` $n$; dynamic array `insert_last` $1$ amortized, `insert_first` $n$. #src("L2 p4")
  - *Dynamic array*: when full, allocate $Theta(n)$ extra space; shrink when fill ratio $r < r_d$ to ratio $r_i$ with $r_d < r_i$ (e.g. $1\/4$ and $1\/2$) so alternating insert/delete cannot thrash. Python `list` `append`/`pop` are amortized $O(1)$. #src("L2 p3") #src("L2 p4")
  - *Amortized $T(n)$*: any $k$ operations cost at most $k T(n)$ in total. #src("L2 p4")
  - *Sorts*: insertion $Theta(n^2)$, in place, stable; selection $Theta(n^2)$, in place, $O(n)$ swaps; merge $Theta(n log n)$, not in place, stable. Recurrences: $T(n) = T(n-1) + Theta(n) => Theta(n^2)$; $T(n) = 2T(n\/2) + Theta(n) => Theta(n log n)$. #src("L3 p3") #src("L3 p4") #src("L3 p5") #src("L5 p4")
  - *Comparison lower bounds*: decision tree is binary, so height $>= log L$. Search: $L >= n+1$ leaves so $Omega(log n)$; sort: $L >= n!$ so $log(n!) = Omega(n log n)$. #src("L4 p2") #src("L5 p2")
  - *Direct access array*: key $k in {0..u-1}$ stored at index $k$; $O(1)$ find/insert if $u <= 2^w$, but space $O(u)$. *Hashing*: $h: {0..u-1} -> {0..m-1}$ with $m = Theta(n)$; collisions are unavoidable when $m << u$ (pigeonhole). #src("L4 p2") #src("L4 p3")
  - *Chaining*: collisions go in a chain; chain size $n\/m = O(1)$ if keys spread evenly. Division hash $h(k) = k mod m$ is a heuristic; universal hash $h_(a b)(k) = ((a k + b) mod p) mod m$ with prime $p > u$, $a != 0$. Universal means $Pr[h(k_i) = h(k_j)] <= 1\/m$, so expected chain $<= 1 + (n-1)\/m$. Hash table: expected amortized $O(1)$. #src("L4 p3") #src("L4 p4")
  - *Linear sorts*: counting sort $O(n+u)$, stable, uses chains at each index. Radix sort: write keys as base-$n$ digits ($k = a n + b$, `divmod(k, n)`), sort least significant digit first with a stable counting sort; keys $< n^c$ with constant $c$ give $O(c n) = O(n)$. Direct access array sort needs distinct keys. #src("L5 p2") #src("L5 p3") #src("L5 p4")
  - *Pitfall*: a hash table has no fast order operations (`find_min`, `find_next` cost $n$); only the sorted array gives $O(log n)$ `find` and order queries, and `insert` there costs $n$. #src("L4 p4")
  #mnemonic[Sort table: Insertion and Selection are Square; Merge Makes n log n; Counting Chains by u; Radix Runs Least-significant first. Stable = I, M, C, R (not selection). #src("L5 p4")]
]
#skim(minutes: 25)[
  - Problem = binary relation inputs to correct outputs; algorithm must be correct on every input; correctness of loops/recursion by induction. #src("L1 p1") #src("L1 p2")
  - Efficient = polynomial time; asymptotic notation drops constants: $O$ upper, $Omega$ lower, $Theta$ tight. #src("L1 p2")
  - Static array: `StaticArray(n)` $Theta(n)$, `get_at`/`set_at` $Theta(1)$. #src("L1 p3")
  - Birthday match with a static array record is $O(n^2)$ (nested loops); a better data structure fixes it. #src("L1 p4")
  - Permutation sort: $n!$ permutations times $Theta(n)$ check, $Omega(n! dot n)$, brute force. #src("L3 p2")
  - Sorted array: `find` by binary search $O(log n)$, `build` $n log n$, `insert` $n$. #src("L3 p1")
  - Definitions: *in place* = $O(1)$ extra space; *destructive* = overwrites $A$. #src("L3 p2")
  - Ways to solve recurrences: substitution, recurrence tree, Master theorem. #src("L3 p2")
  - Open addressing vs chaining: the two collision strategies. #src("L4 p3")
  - Table row: hash table `build` $n$(e), `find` $1$(e), `insert` $1$(a)(e); order operations cost $n$. #src("L4 p4")
  - Tuple sort: sort least significant key first, rely on stability. #src("L5 p3")
]
#check(minutes: 10)[
  - Word size needed to address $n$ memory cells? → $w >= log_2 n$. #src("L1 p3")
  - Stack operations? → `insert_last`, `delete_last`. #src("L2 p1")
  - Queue operations? → `insert_last`, `delete_first`. #src("L2 p1")
  - Linked list `get_at(i)`? → $O(n)$. #src("L2 p3")
  - Dynamic array `insert_last`? → $Theta(1)$ amortized. #src("L2 p4")
  - Merge sort recurrence and solution? → $T(n) = 2T(n\/2) + Theta(n) = Theta(n log n)$. #src("L3 p5")
  - Which quadratic sort is in place and stable? → Insertion sort. #src("L5 p4")
  - Lower bound for comparison search? → $Omega(log n)$. #src("L4 p2")
  - Lower bound for comparison sort? → $Omega(n log n)$, from $log(n!)$. #src("L5 p2")
  - Space of a direct access array? → $O(u)$. #src("L4 p2")
  - Expected chain length under universal hashing? → $<= 1 + (n-1)\/m$. #src("L4 p4")
  - Radix sort time for keys $< n^c$? → $O(c n)$. #src("L5 p4")
]
#skip[
  - Full proof of the universal hashing expectation: long, know only the result. #src("L4 p4")
  - Python code line by line (`merge`, `radix_sort`): know the idea, not the lines. #src("L3 p5")
  - Substitution details for each recurrence: remember the answers only. #src("L3 p3")
  - Preview of later lectures in the course map (BFS, Dijkstra, DP): outside L1–5. #src("L1 p4")
  - Time table of ns to millennia for $n = 1000$: orders of magnitude only. #src("L1 p2")
]
