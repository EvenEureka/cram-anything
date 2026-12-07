# Changelog

## 1.0.0 (2026-12-06)

First release. One agent skill, ten study tasks, all working from your own course materials and cited to the page.

**Outputs**

- Cheatsheet that fills exactly the allowed pages, at the largest font that fits
- Mock exam with answer key; every answer names the page to reread
- Anki flashcards
- Lecture notes (Markdown and PDF)
- Mind map (one-page PDF)
- Day-by-day study plan (checklist and calendar file)

**Tutoring**

- Grading with a mistake log and accuracy per lecture
- Re-drill sheets aimed at open mistakes
- Chat quiz, topic explanations, and homework hints that stop short of the answer

**Under the hood**

- `extract.py` tags every page of PDF, PPTX, Markdown and text files; `build.py` checks citations, coverage, page fit and answers
- `search.py` finds the right page by local keyword ranking, with no vector database: on a 1,427-slide course the right slide is in the top five for 17 of 20 reworded questions
- Large courses go through parallel per-lecture digests
- Chinese materials supported, including Chinese-numbered files and Chinese exam labels

**Install**

Download `cram-anything-skill-1.0.0.zip` below, unzip it into `~/.claude/skills/`, and run `pip install typst pymupdf python-pptx`. Or tell your agent to install it from this repository.

Examples: MIT 6.006 (English), Datawhale Happy-LLM (Chinese), Stanford CS 329Z (whole-course walkthrough).
