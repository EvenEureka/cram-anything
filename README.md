<div align="center">

# Cram-Anything

### Drop in your lecture slides. Get a cheatsheet, mock exam, notes, mind map, study plan and a mistake log.

An agent skill for Claude Code and other coding agents.

English · [简体中文](README_zh.md)

<img src="docs/img/cheatsheet.png" width="92%" alt="One-page cheatsheet generated from five MIT 6.006 lectures">

<sub>Five MIT 6.006 lecture PDFs → one page. 16 topics, 65 page citations, font size chosen automatically to fill the sheet.</sub>

</div>

## What it does

A tutor that reads only your own course materials, from the first week to the night before the exam.

| | You say | You get |
|---|---|---|
| 📄 | "Make a cheatsheet, one sheet both sides" | **Cheatsheet** `cheatsheet.pdf`: fills exactly the pages your exam allows, at the largest font that fits |
| 📝 | "Write me a mock exam" | **Mock exam + answer key** `exam.pdf` `exam_answers.pdf`: new questions in the style of your course; every answer names the page to reread |
| 🃏 | "Flashcards" | **Flashcards** `cards.tsv`: imports straight into Anki |
| 📒 | "Notes for these lectures" | **Study notes** `notes.md` `notes.pdf`: one section per lecture, every point sourced |
| 🧠 | "Show me the big picture" | **Mind map** `map.pdf`: the whole course on one printable page |
| 📅 | "Exam on the 15th, two hours a day" | **Study plan** `plan.md` `plan.ics`: day by day, imports into your calendar |
| ✅ | "Grade my answers" | **Grading + mistake log** `mistakes.md`: what went wrong in each answer, accuracy per lecture |
| 🎯 | "Drill what I got wrong" | **Re-drill sheet** `weak.pdf`: each mistake tested again with new numbers; a mistake answered right leaves the log |
| 💬 | "Quiz me" | One question at a time in the chat; wrong answers come back reworded |
| 🧑‍🏫 | "Explain lecture 5" / "I'm stuck on this problem" | Explanations in your course's notation with a check question after each step; for homework, the next hint and not the answer |

**Every line is cited.** Each block, question, card and map node carries a tag like `[L3 p2]`: lecture 3, page 2. The build fails on any citation that does not point at a real page in your materials, and lists lectures the output never touches.

<div align="center">
<img src="docs/img/exam_answers.png" width="60%" alt="Mock exam answer key with review pointers">
</div>

## Quick start

Tell your coding agent (Claude Code, Codex, ...):

```
Download https://github.com/EvenEureka/cram-anything, install the skill, and make me a cheatsheet from the slides in this folder. My exam allows one letter sheet, both sides.
```

Or install by hand:

```bash
git clone https://github.com/EvenEureka/cram-anything
```

```bash
cp -r cram-anything/skills/cram-anything ~/.claude/skills/
```

```bash
pip install typst pymupdf python-pptx
```

Then open Claude Code in the folder that holds your course materials and say:

```
/cram-anything  My midterm covers lectures 1–5. One letter sheet, both sides.
```

Other agents that read `SKILL.md` skills: copy `skills/cram-anything` into that agent's skills directory.

No LaTeX install. Layout runs on [Typst](https://typst.app), which arrives with the `pip install` and compiles a sheet in under a second. Chinese, Japanese and Korean materials work with the fonts already on your machine.

## How it works

```
your PDFs / PPTX / notes
        │  extract.py      every page tagged  === L3 p2 ===
        ▼
   the agent reads everything and writes the sheet, exam, notes, map, plan
        │  build.py        CITATIONS · COVERAGE · FIT · ANSWERS
        ▼
   verdict not OK → the agent edits and rebuilds
        ▼
   PDFs, Anki cards, calendar file
        │  track.py        logs every answer, finds the weak pages
        ▼
   mistake log → re-drill sheet → adjusted plan
```

The agent does the reading, the writing and the teaching. Three small scripts do the parts an agent should not be trusted with: counting pages, checking citations and keeping score. No server, no extra API key.

## No vector database

To answer "where is this in my slides?", the agent runs a local keyword search over the page-tagged text. On a 1,427-slide course, with 20 questions reworded away from the slides (8 of them in Chinese against English slides), the right slide was in the top five for 17 of 20 and the right lecture for 20 of 20. [Details](examples/cs329z/retrieval_eval).

## Example

- [`examples/mit6006`](examples/mit6006): full output for Lectures 1–5 of MIT 6.006 (lecture notes © MIT OpenCourseWare, CC BY-NC-SA 4.0).
- [`examples/happy-llm`](examples/happy-llm): a Chinese example with all ten outputs, chapters 1–4 of Datawhale's Happy-LLM (CC BY-NC-SA 4.0).
- [`examples/cs329z`](examples/cs329z): how a whole course (16 decks, 1,427 slides) becomes a two-page sheet.

## Share your course

Made a sheet for a course with open materials? Add `examples/<school>-<course>/` with a short README naming the source and its licence, and open a pull request.

## Roadmap

- [ ] Past-paper mode: learn the question style from old exams
- [x] Weak-spot loop: grade answers, keep a mistake log, re-drill
- [ ] Figures on the cheatsheet, cropped from the slides
- [ ] One-command install

## Licence

Code: MIT. Example outputs follow the licence of their source materials.
