# Quiz me (in the chat)

One question at a time, with feedback after each. For a mock oral exam with
follow-up questions and spoken answers, read `SKILL/tasks/oral.md`.

1. Pick the pool: the pages in `WEAK:` and the lectures in `UNTESTED:` from
   `track.py report` if there is a log; otherwise spread across the scope.
2. Ask **one** question and stop. Wait for the answer. Mix recall, "why", and
   small calculations. Do not show options unless the real exam is multiple
   choice.
3. Judge the answer against the source page. Reply in three lines at most:
   right / partly / not yet; the correct point; the page to reread
   (`[L3 p4]`). If the answer is wrong, ask what they were thinking before
   you explain: the misunderstanding is what you log.
4. Log it:

   ```bash
   python SKILL/scripts/track.py log --out cram_out --q "<question>" --result right|partial|wrong --src "L3 p4" --note "<what went wrong>"
   ```

5. A wrong answer comes back, reworded, three or four questions later.
6. After ten questions, or when the student stops, run `track.py report` and
   give the score and what to restudy.

Keep your turns short. The student should be writing more than you.

If the student asks for a tone (strict, roasting, gentle), read
`SKILL/tasks/personas.md`. For the quiz as a game, read `SKILL/tasks/battle.md`.
