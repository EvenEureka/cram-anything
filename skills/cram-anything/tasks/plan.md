# Study plan

Ask, in one message, only what you do not know: the exam date, how many
minutes a day the student can give, and days they cannot study. Then write
`cram_out/plan.tsv`, one session per line, in date order:

```
2026-12-10<TAB>90<TAB>Lecture 3: redo the two recurrence examples by hand<TAB>L3 p4, L3 p5
```

- Every lecture in scope appears at least once. Weight time by how much of the
  exam a lecture is and by how weak the student is there: read
  `track.py report` first if `progress.jsonl` exists.
- A task is an action with an end: "redo", "write from memory", "explain
  aloud", "sit the mock exam timed". Never "review chapter 3".
- Hard lectures early. The mock exam two or three days before the exam, then a
  session for the mistakes. The last day is the cheatsheet and sleep, nothing
  new.
- Sessions of 45–120 minutes.

```bash
python SKILL/scripts/build.py plan cram_out/plan.tsv --exam-date 2026-12-18 --max-minutes 120 --skip 2026-12-14
```

- `--max-minutes`: the daily limit the student gave you (default 300).
- `--skip`: days they cannot study, comma-separated. Leave those dates out of
  `plan.tsv`; the script fails if a session lands on one.
- `--start`: first study day, default today.

When a blocked day falls where the mock exam belongs, move the mock exam
earlier, never later. "The last day" means the day before the exam.

The script writes `plan.md` (a checklist) and `plan.ics` (import into Google,
Apple or Outlook Calendar). `PLAN: FAIL` names the rows to fix.
