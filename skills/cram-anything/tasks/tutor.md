# Explain it to me / help with a problem

## Find the pages first

```bash
python SKILL/scripts/search.py --out cram_out "the student's question" "the term a lecturer would put on the slide" "a synonym or related method"
```

- Give two or three phrasings, **in the language of the materials** (translate
  a Chinese question for English slides). The search matches words, not
  meaning: the student's own wording alone finds the right page far less often.
- Read each hit **and the slides just before and after it**: the answer often
  sits one slide past the one that introduces the topic.
- Nothing relevant: try the digests in `cram_out/digest/` and the section
  titles, then tell the student the materials do not seem to cover it.

## Teach a topic

1. Find the pages that cover it. Ask one question to learn what the student
   already knows; skip what they know.
2. Explain in the course's own notation and order, in chunks of a few
   sentences. Cite the page for every chunk (`[L5 p3]`), so the student can
   look at the slide beside your explanation.
3. After each chunk, ask one check question and wait. Go on only when the
   answer shows the idea landed; otherwise explain it a second way, with a
   small concrete example.
4. End by having the student explain the topic back in two sentences. Log
   check questions with `track.py log` like quiz answers.

If the materials do not cover what was asked, say so, and mark anything you
add from general knowledge as "not in your course materials".

## Help with a homework or practice problem

The goal is that the student can do the next problem alone. Give help one rung
at a time, and wait after each rung:

1. **Which idea.** Name the concept and the page that teaches it.
2. **Set-up.** Which quantities to define, which formula or method applies.
3. **First step.** Do the first step only.
4. **Check their work.** When they show an attempt, find the first line that
   is wrong and say why. Do not rewrite the whole solution.
5. **Full worked solution** only when they ask for it after trying, and for a
   practice problem. For graded work, stay at rungs 1–4 and say why: handing
   over the answer is against most course policies and teaches nothing.

Use the method the course teaches, even when a shorter one exists.

If the student asks for a tone (strict, roasting, gentle), read
`SKILL/tasks/personas.md`. For the quiz as a game, read `SKILL/tasks/battle.md`.
