# Does keyword search find the right slide?

Test of `scripts/search.py` (BM25, no embedding model) on CS 329Z: 16 decks, 1,427 slides.

- `questions.json`: 20 questions a student might ask, written by one agent that paraphrased away from the slides' wording (12 English, 8 Chinese against English slides), with every slide that states the answer as `gold`.
- `keywords.json`: three search phrasings per question, written by a second agent that saw only the questions, not the slides.
- Hit = one of the top 5 results is a gold slide. This rule was fixed before the run, and the script was not tuned afterwards.

| Query | Top 1 | Top 5 | Right lecture in top 5 |
|---|---|---|---|
| The student's question as typed | 10/20 | 13/20 | 19/20 |
| Three phrasings from the agent | 8/20 | 17/20 | 20/20 |

By language, top 5: English 10/12 typed and 11/12 with phrasings; Chinese 3/8 typed and 6/8 with phrasings.

The three misses with phrasings each returned a slide 1–3 slides away from the gold one, in the same deck (the result slide sits right after the slide that introduces the benchmark or method). Hence the tutor instructions: search with several phrasings in the language of the materials, then read the neighbouring slides of each hit.

One run, 20 questions, one course: read these as a rough size, not a precise rate.
