# Cheatsheet

Write `cram_out/cheatsheet.typ` in Typst:

```typst
#import "cram.typ": *
#show: cheatsheet.with(title: "Course · Midterm", cols: 4, paper: "us-letter")

#topic[Topic name][
  - #term[Defined term]: what it is. #src("L2 p3")
  - Formula: $T(n) = 2 T(n\/2) + Theta(n) = Theta(n log n)$ #src("L3 p5")
  - #warn[The condition people forget.] #src("L3 p2")
  #example[A two-line worked example with real numbers. #src("L3 p4")]
]
```

What earns space, in this order:

1. Formulas, definitions and theorem statements with their conditions.
2. Comparison tables (methods × properties). One table replaces a page of prose.
3. Pitfalls and conditions (`#warn`): what the exam punishes.
4. One short worked example per procedure (`#example`), with real numbers.
5. Step lists for algorithms and proof templates.

Two extras:

- `#mnemonic[...]`: a memory hook you invent for a list that is hard to hold
  (acronym, rhyme, 口诀). At most one per topic; cite the page of the facts.
- Themes: add `theme: "pastel"` or `theme: "dark"` to `cheatsheet.with(...)`,
  or pass `--theme dark` to the build. Default `classic` prints best.

Leave out motivation, history, derivations the student will not reproduce, and
anything they already know cold. Write fragments, not sentences. Order topics
the way the course does. Use the language of the materials (`lang: "zh"` for
Chinese).

Read the Typst traps in `SKILL.md` before you write.

Build and read the verdict:

```bash
python SKILL/scripts/build.py cheatsheet cram_out/cheatsheet.typ --pages 2
```

The script finds the largest font size (5.5–9 pt) that fits the page limit, so
never set `size` yourself.

- `FIT: OVER`: too much even at 5.5 pt. Cut the lowest-value blocks.
- `FIT: UNDER`: space left even at 9 pt. Add worked examples and pitfalls
  from the sources. Do not pad with filler.
- `CITATIONS: FAIL`: fix or delete the uncited or wrongly cited items.
- `COVERAGE`: a source file is never cited. Fine only if it is out of scope.

Then open the preview PNG and look at it: no overflowing tables, no block
split awkwardly, formulas readable. Fix and rebuild.
