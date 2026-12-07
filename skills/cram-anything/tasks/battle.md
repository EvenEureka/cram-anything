# Boss battle (the quiz as a game)

Each lecture is a boss with 100 HP. The student has 5 hearts. You are the
game master; `game.py` is the referee and keeps every number.

```bash
python SKILL/scripts/game.py start --out cram_out              # all lectures
python SKILL/scripts/game.py start --out cram_out --bosses L2,L3
```

Give each boss a name that fits its lecture; it appears on the card:

```bash
python SKILL/scripts/game.py start --out cram_out --names "L3=The Sorting Hydra;L5=Lord of Linear Time"
```

Add `--lang zh` or `--lang en` to match the language the student writes in, and
name the bosses in that language. Ranks and the card follow it, even when the
slides are in another language.

Fight one boss until it falls, in lecture order, unless the student picks.

Each turn:

1. Announce the boss in one line, in character (see `SKILL/tasks/personas.md`
   if the student picked a persona). Ask **one** question from that lecture
   and stop. Start easy; make it harder as the boss's HP drops. The last blow
   should be a "why" or a small calculation, not recall.
2. Judge the answer against the source page: `right`, `partial` or `wrong`.
   Judge honestly. A generous referee makes a worthless card.
3. Report it. The first source must be a page of that boss's lecture; a
   question that spans two pages cites both (`--src "L3 p2, L5 p4"`):

   ```bash
   python SKILL/scripts/game.py hit --out cram_out --boss L3 --q "<question>" --result right --src "L3 p4" --note "<what went wrong>"
   ```

4. Read the output and narrate it in one or two lines: `TURN:` is what
   happened (hit, critical hit, miss), `BATTLE:` is hearts, combo, XP and
   rank. After a miss, give the correct point and the page to reread, in one
   line. Then follow `NEXT:`.

Rules the script applies: right = 34 damage, partial = 17, wrong = lose a
heart. Three right in a row starts a combo: every further right answer is a
critical hit for 50. Defeating a boss gives 100 XP. It also gives one heart back,
up to five. Ranks come from XP, capped by accuracy: the top rank needs 85%
right, the one below 70%, the one below that 50%.

The battle ends on `RESULT: VICTORY` or `RESULT: DEFEAT`. Then:

```bash
python SKILL/scripts/game.py card --out cram_out
```

Show the student `cram_out/battle_card.png` (a card they can share) and name
the pages under "reread before the rematch". Every answer was also logged for
the mistake log: offer a re-drill (`SKILL/tasks/grade.md`, from step 4) or a
rematch against the bosses that survived.

Keep your turns to a few lines. Never invent HP, XP or hearts: only repeat
what the script printed.
