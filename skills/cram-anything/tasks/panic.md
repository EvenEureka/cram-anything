# Panic mode: the exam is in a few hours

The student has little time and cannot learn everything. Your job is triage:
decide what they memorise, what they glance at, and what they give up. Giving
things up on purpose is the point.

Ask one thing if you do not know it: how many minutes they really have.
Then write `cram_out/panic.typ`:

```typst
#import "cram-panic.typ": *
#show: panic.with(title: "Course · last hour", minutes: 60, lang: "en")

#must(minutes: 35)[
  - *Master theorem*: compare $f(n)$ with $n^(log_b a)$ ... #src("L3 p5")
  #mnemonic[A made-up memory hook for the list above. #src("L3 p5")]
]
#skim(minutes: 15)[
  - One line per item: enough to recognise it. #src("L4 p2")
]
#check(minutes: 10)[
  - Question in one line? → answer in one line. #src("L3 p4")
]
#skip[
  - Proof of the lower bound: long, rarely asked. #src("L5 p2")
]
```

How to sort a topic:

- `#must`: likely on the exam **and** learnable in minutes: formulas,
  definitions, the two or three standard procedures, the classic pitfalls.
  Write these out in full; this is what they will actually read. 8–12 items.
- `#skim`: likely to appear, but recognition is enough. One line each.
- `#check`: 8–12 one-line questions with the answer after `→`, on the `#must`
  items. The student covers the right side and tests themselves.
- `#skip`: needs more time than is left, or rarely examined. Name each one, so
  the student stops worrying about it. Never leave this zone empty.

The minutes of the zones add up to the time the student has. Use the signals
in the materials for "likely on the exam": summary and review slides, what
the instructor repeats, what past papers ask, what the student got wrong
(`track.py report`).

`#mnemonic[...]` goes inside `#must`, right after the item it helps with. It
holds a memory hook you invent (acronym, rhyme, 口诀). It is
the one place you may write something that is not in the materials; cite the
page of the facts it encodes.

Build to exactly one page. The font may go up to 14 pt here:

```bash
python SKILL/scripts/build.py cheatsheet cram_out/panic.typ --pages 1 --max-size 14
```

Then open the preview image and look at it, as for any cheatsheet.

`FIT: UNDER` means the sheet is thin: add `#check` questions and write the
`#must` items more fully. `FIT: OVER` means you have not triaged: move items
from `#must` to `#skim`, and from `#skim` to `#skip`.

Hand over in three lines: read the red zone twice, glance at the amber one,
do the self-test, and do not open the grey zone.
