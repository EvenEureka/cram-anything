# Changelog

## 1.2.0 (2026-12-07)

Mock oral exam with spoken answers, and the fixes from the first boss battle played in a real Claude Code session.

- **Oral exam**: the agent examines you with follow-up questions, and runs in two modes: exam (no hints, feedback at the end) or practice (feedback after every question). `oral.py` keeps marks for accuracy, depth and clarity and writes `oral_report.md` with the pages to reread.
- **Spoken answers**: use your app's dictation, or `oral.py listen` to record from the microphone (or read a voice memo) and transcribe on your machine with faster-whisper. It reports pace, filler words and pauses.

- Defeating a boss gives one heart back. With the old rules a student who gets 70% right won a 10-lecture battle 38% of the time; now 94%. A student at 50% still loses most of them.
- Ranks are capped by accuracy, so the top rank needs 85% right and not just many bosses.
- `game.py start --lang zh|en` sets the language of ranks and the card when the student and the slides use different languages.
- A clear message when the card cannot be drawn because `typst` is missing.
- Demo animation in the README, made from the transcript of that session.

## 1.1.0 (2026-12-06)

Studying that is fun to finish.

- **Boss battle**: each lecture is a boss with 100 HP, you have five hearts. `game.py` keeps hearts, combos, critical hits and XP, and renders `battle_card.png` to share. Answers also land in the mistake log.
- **Panic mode**: a one-page sheet for the last hours in four zones: memorise now, glance at, last check, let go.
- **Tutor personas**: strict professor, roasting senior, gentle TA, Socrates, hype coach, confused classmate. Same facts and citations, another voice.
- **Cheatsheet themes**: `classic`, `pastel`, `dark` (`--theme`), and a `#mnemonic` block for memory hooks.
- **Fixes**: citations no longer break across lines; zone and topic headers stay with their first item; `CRAM_FONTS` adds font folders; clearer error when a file is not found.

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
