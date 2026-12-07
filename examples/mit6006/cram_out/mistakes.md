# Mistakes · 2026-12-06

9 questions, 4 still open.

- [ ] **Amortized cost of dynamic array append** (partial) [L2 p4]
  - What went wrong: gave O(1) but called it worst-case instead of amortized
- [ ] **Expected chain length under universal hashing** (wrong) [L4 p4]
  - What went wrong: assumed keys are random instead of the hash function
- [ ] **Lower bound for comparison sorting** (partial) [L5 p2]
  - What went wrong: stated n log n but could not justify the n! leaves
- [ ] **Running time of radix sort on keys below n^c** (wrong) [L5 p4]
  - What went wrong: forgot the factor c: wrote O(n)
