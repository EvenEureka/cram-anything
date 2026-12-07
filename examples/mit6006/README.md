# Example: MIT 6.006, Lectures 1–5

Input: the five lecture-note PDFs for Lectures 1–5 of
[6.006 Introduction to Algorithms, Spring 2020](https://ocw.mit.edu/courses/6-006-introduction-to-algorithms-spring-2020/)
by Erik Demaine, Jason Ku and Justin Solomon, MIT OpenCourseWare.

Output, in `cram_out/`:

| File | What |
|---|---|
| `cheatsheet.pdf` | one landscape page, 16 topic blocks, 65 page citations |
| `exam.pdf`, `exam_answers.pdf` | 9-question mock exam and its answer key |
| `cards.tsv` | 22 Anki flashcards |

The lecture PDFs are not stored in this repository. Download them from the
course page into `materials/` to rebuild.

The lecture notes are licensed CC BY-NC-SA 4.0 by MIT OpenCourseWare. The
files in `cram_out/` are derived from them and are shared under the same
licence.

Also here: `cram_out/notes.md` + `notes.pdf` (study notes), `map.pdf` (mind map) and `plan.md` + `plan.ics` (a study plan for an exam on 2026-12-15 with one blocked day). These three were produced by a fresh agent that read only `SKILL.md`, as a test of the instructions.

`cram_out/graded.tsv`, `progress.jsonl` and `mistakes.md` hold a **simulated** set of student answers (9 questions, 4 still open), there to show the mistake log.

Fun modes: `cram_out/battle_card.png` is the card from a **simulated** boss battle on lectures 3 and 5 (state in `battle.json`), `cram_out/panic.pdf` is a last-90-minutes sheet, and `sheet_dark.pdf` is the cheatsheet in the dark theme. The panic sheet and the battle were produced by a fresh agent that read only `SKILL.md`.

## Oral exam

`cram_out/oral_report.md` and `oral.json` come from a mock oral exam on lecture 5 run in a real Claude Code session on 2026-12-07. The answers were typed by a test student and the exam was closed after two questions, so the report has no delivery section.
