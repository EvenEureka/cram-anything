#import "cram-exam.typ": *
#show: exam.with(title: "Mock Exam", course: "6.006 Algorithms · Lectures 1–5", minutes: 50)

#section[Part A. Multiple choice (3 pts each)]

#question(points: 3, src: "L2 p4",
  answer: [*C.* A Python `list` is a dynamic array: only the last-position operations are amortized $O(1)$. Inserting at the front shifts every item, $Theta(n)$.],
)[
  Which Python `list` operation is *not* amortized $O(1)$?
  #choices[`A.append(x)`][`A.pop()`][`A.insert(0, x)`][`A[i] = x`]
]

#question(points: 3, src: ("L3 p3", "L5 p4"),
  answer: [*B.* Selection sort swaps the prefix maximum into the last slot, which can jump an item over an equal key. Insertion, merge and counting sort are stable.],
)[
  Which sort is *not* stable?
  #choices[Insertion sort][Selection sort][Merge sort][Counting sort]
]

#question(points: 3, src: "L4 p4",
  answer: [*D.* A hash table stores keys in no particular order, so `find_min` must scan everything: $O(n)$. `find`, `insert` and `delete` are expected (amortized) $O(1)$.],
)[
  A hash table with chaining stores $n$ items. Which operation takes $Theta(n)$ time?
  #choices[`find(k)`][`insert(x)`][`delete(k)`][`find_min()`]
]

#question(points: 3, src: "L5 p3",
  answer: [*A.* Tuple sort runs a stable sort on each key from least significant to most significant; stability keeps the earlier passes in order.],
)[
  Tuple sort on keys $(a, b)$, with $a$ most significant, must
  #choices[sort by $b$ first, then stably by $a$][sort by $a$ first, then stably by $b$][sort by $a$ and $b$ in either order][use a comparison sort for $a$]
]

#section[Part B. Short answer]

#question(points: 8, src: ("L3 p4", "L3 p5"), space: 3.5cm,
  answer: [
    Insertion: `[8,2,4,9,3]` → `[2,8,4,9,3]` → `[2,4,8,9,3]` → `[2,4,8,9,3]` → `[2,3,4,8,9]`. \
    Recurrences: insertion sort $T(n) = T(n-1) + Theta(n) = Theta(n^2)$; merge sort $T(n) = 2T(n\/2) + Theta(n) = Theta(n log n)$.
  ],
)[
  (a) Show the array after each step of insertion sort on `[8, 2, 4, 9, 3]`. \
  (b) Write the running-time recurrence and its solution for insertion sort and for merge sort.
]

#question(points: 8, src: "L5 p2", space: 3.5cm,
  answer: [
    A comparison algorithm is a binary decision tree with one leaf per possible output. Sorting has $n!$ possible outputs, so the tree has at least $n!$ leaves and height at least $log(n!) >= log((n\/2)^(n\/2)) = Omega(n log n)$. Worst-case time is at least the height. Merge sort runs in $Theta(n log n)$, so it is optimal in this model.
  ],
)[
  Prove that every comparison sort takes $Omega(n log n)$ time in the worst case. Which algorithm from lecture meets this bound?
]

#question(points: 8, src: ("L5 p2-3", "L5 p4"), space: 3.5cm,
  answer: [
    $n = 5$, so write each key in base 5 with `divmod(k, 5)`: `[32, 03, 44, 42, 22]`. \
    Counting sort on the low digit: `[42, 22, 32, 03, 44]`. \
    Counting sort on the high digit: `[03, 22, 32, 42, 44]` = `[3, 12, 17, 22, 24]`. \
    Two passes of $O(n)$ each: $O(n)$ total, because every key is below $n^2$.
  ],
)[
  Sort `[17, 3, 24, 22, 12]` with radix sort. Show the base-$n$ digits and the array after each pass, and state the running time.
]

#question(points: 8, src: "L4 p4", space: 3.5cm,
  answer: [
    Let $X_(i j) = 1$ if $h(k_i) = h(k_j)$. The chain at $h(k_i)$ has size $X_i = sum_j X_(i j)$, so
    $ "E"[X_i] = 1 + sum_(j != i) Pr{h(k_i) = h(k_j)} <= 1 + (n-1)\/m. $
    With $m = Omega(n)$ this is $O(1)$.
  ],
)[
  $H$ is a universal hash family mapping to ${0, ..., m-1}$ and $h$ is chosen uniformly from $H$. Show that the expected length of the chain containing a key $k_i$ is at most $1 + (n-1)\/m$.
]

#question(points: 6, src: ("L2 p3", "L2 p4"), space: 3cm,
  answer: [
    Shrinking to $r = 1$ leaves no free slot, so the next insert reallocates, and the delete after it shrinks again: alternating insert and delete costs $Theta(n)$ each. Fix: shrink only when $r < r_d$ and resize to a ratio $r_i > r_d$ (e.g. $r_d = 1\/4$, $r_i = 1\/2$), so $Theta(n)$ cheap operations separate any two resizes.
  ],
)[
  A dynamic array shrinks to exactly fit its items whenever it becomes less than half full. Describe a sequence of operations that makes this expensive, and give the fix from lecture.
]
