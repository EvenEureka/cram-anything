# Study notes

Lecture-by-lecture notes the student reads instead of 80 slides. Longer than a
cheatsheet, shorter than the lecture.

Write `cram_out/notes.md` in plain Markdown:

```markdown
# Course · Study notes

## Lecture 3. Divide and conquer

- **Master theorem**: compares f(n) with n^(log_b a). [L3 p5]
- ! Case 3 also needs the regularity condition. [L3 p6]
- Merge sort: T(n) = 2T(n/2) + Θ(n) = Θ(n log n). [L3 p4]

| Method | Time | Stable |
|---|---|---|
| Merge sort | n log n | yes |

> Worked example: sort [5, 2, 4] step by step … [L3 p4]
```

- One `##` section per lecture, in course order. In a large course, start from
  the digests in `cram_out/digest/` and tighten them.
- Every bullet ends with its source `[L3 p5]`. A bullet starting with `! `
  (exclamation mark, space) is a pitfall and prints in red. A line starting
  with `>` is a worked example; cite it too. Table rows need no citation if a
  bullet next to the table carries one.
- Per lecture: what it is about in one line, the definitions, the methods with
  one line each, the comparisons, the pitfalls. No motivation, no logistics.
- Formulas as plain text or in backticks. Markdown is converted for you, so
  the Typst traps do not apply here.

```bash
python SKILL/scripts/build.py notes cram_out/notes.md
```

Verdict `NOTES: OK` means every bullet is sourced and `notes.pdf` is built.
The student can also open `notes.md` directly in Obsidian or any editor.
