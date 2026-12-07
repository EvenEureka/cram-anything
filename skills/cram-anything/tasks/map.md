# Mind map

One picture of how the course fits together. Useful first (orientation) and
last (self-test: cover the leaves and recall them).

Write `cram_out/map.md` as an outline, two spaces per level:

```markdown
# Course name
- Sorting [L3 p1]
  - Comparison sorts [L3 p2]
    - Merge sort: n log n [L3 p4]
    - Heap sort [L4 p7]
  - Linear-time sorts [L5 p1]
```

- 3–6 main branches, depth 3 at most, 30–60 nodes for a midterm's worth.
- A node is a name or a four-word fact, not a sentence: at most 26 width
  units, where a letter, digit or space counts 1 and a Chinese character 2.
- Every leaf carries its source. Branch nodes should too.
- Group by idea, not by lecture, when the course allows it.

```bash
python SKILL/scripts/build.py map cram_out/map.md
```

It writes `map.pdf` (vector, prints on one page). Open the preview and check
that no branch is lopsided: one branch with 20 leaves and another with 2 means
the split is wrong.
