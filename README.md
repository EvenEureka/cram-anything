<div align="center">

<p align="center"><img src="docs/img/banner_en.png" alt="Cram-Anything" width="100%"></p>

<h1 align="center">Cram-Anything: The Exam-Prep Tutor in Your Coding Agent</h1>

<p align="center">
  <a href="README.md"><img alt="English" height="34" src="https://img.shields.io/badge/English-BCDCF7"></a>&nbsp;
  <a href="README_zh.md"><img alt="简体中文" height="34" src="https://img.shields.io/badge/简体中文-CDCFD4"></a>
</p>

[![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE) [![Stars](https://img.shields.io/github/stars/EvenEureka/cram-anything?style=flat-square&color=f59e0b)](https://github.com/EvenEureka/cram-anything/stargazers) [![Claude Code](https://img.shields.io/badge/Claude_Code-skill-8b5cf6?style=flat-square)](skills/cram-anything/SKILL.md) [![Typst](https://img.shields.io/badge/Layout-Typst-239dad?style=flat-square)](https://typst.app) [![No server](https://img.shields.io/badge/Server-none-10b981?style=flat-square)](#-how-it-works) [![No API key](https://img.shields.io/badge/Extra_API_key-none-10b981?style=flat-square)](#-how-it-works) [![Python](https://img.shields.io/badge/Python-3.9+-3776ab?style=flat-square&logo=python&logoColor=white)](requirements.txt)

[Features](#-key-features) · [Gallery](#-what-you-get) · [Fun Modes](#-make-it-fun) · [Oral Exam](#-oral-exam) · [Get Started](#-get-started) · [Ten Things to Say](#-ten-things-to-say) · [How It Works](#-how-it-works) · [Examples](#-examples) · [Roadmap](#%EF%B8%8F-roadmap)

</div>

<div align="center">
<img src="docs/img/hero_en.png" alt="A one-page cheatsheet, a mind map and a mock-exam answer key generated from five MIT 6.006 lectures" width="900">

<sub>Five MIT 6.006 lecture PDFs in. One page that fits the exam rule, a mind map and a mock exam with its answer key out.</sub>
</div>

---

### 📰 News

- **2026-12-07** 🎤 v1.2: mock oral exam with follow-up questions and spoken answers, in exam or practice mode.
- **2026-12-06** 🎮 v1.1: boss battle with a shareable card, panic mode, tutor personas, cheatsheet themes.
- **2026-12-06** 🎓 Cram-Anything is released: ten study tasks in one skill, with examples in English and Chinese.

## ✨ Key Features

Cram-Anything turns the coding agent you already run into a tutor that works only from your own course materials.

- **A cheatsheet that fits the rule** — "One sheet, both sides" means two full pages. The build picks the largest font that fits and tells the agent to cut or add until the last page is full.
- **Every line cited to the page** — Each block, question, card and map node carries a tag like `[L3 p2]`. The build fails on a citation that points at a page that does not exist.
- **Ten study tasks, one skill** — Cheatsheet, mock exam, flashcards, notes, mind map, study plan, grading, mistake log, quiz and tutoring share one set of page-tagged sources.
- **A loop that follows your mistakes** — Answers are graded and logged. The weakest pages drive the next re-drill sheet, and a mistake answered right leaves the log.
- **An examiner that listens** — A mock oral exam with follow-up questions. Answer by voice; speech is transcribed on your machine, and the report marks accuracy, depth and clarity.
- **Studying that is fun to finish** — A boss battle with hearts, combos and a card to share; a panic mode for the last hours; six tutor voices from gentle to roasting.
- **Whole courses, not just a chapter** — A 16-deck, 1,427-slide course becomes a two-page sheet through parallel per-lecture digests.
- **Nothing to host** — One folder of instructions and six small scripts. No server, no vector database, no extra API key: the model is the agent you already use.

## 🎬 What You Get

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/img/tile_cheatsheet_en.png" alt="Cheatsheet"><br><b>📄 Cheatsheet</b><br><sub>Fills exactly the pages your exam allows</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_exam_en.png" alt="Mock exam answer key"><br><b>📝 Mock exam + answer key</b><br><sub>Every answer names the page to reread</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_map_en.png" alt="Mind map"><br><b>🧠 Mind map</b><br><sub>The whole course on one printable page</sub></td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="docs/img/tile_notes_en.png" alt="Study notes"><br><b>📒 Study notes</b><br><sub>One section per lecture, every point sourced</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_plan_en.png" alt="Study plan"><br><b>📅 Study plan</b><br><sub>Day by day, imports into your calendar</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_mistakes_en.png" alt="Mistake log"><br><b>✅ Mistake log</b><br><sub>What went wrong, and where to look</sub></td>
  </tr>
</table>

## 🎮 Make It Fun

<div align="center">
<img src="docs/img/demo_battle_en.gif" alt="A boss battle on MIT 6.006 lecture 3: a hit, a miss that costs a heart, a refused request to be marked right, and the final card" width="780">
<br><sub>A boss battle played in Claude Code on MIT 6.006 lecture 3. Lines are shortened and translated from the Chinese session; the scores are the ones the script printed.</sub>
</div>

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/img/tile_battle_en.png" alt="⚔️ Boss battle"><br><b>⚔️ Boss battle</b><br><sub>Each lecture is a boss. Finish with a card to share</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_panic_en.png" alt="🚨 Panic mode"><br><b>🚨 Panic mode</b><br><sub>Hours left: memorise, glance, let go</sub></td>
    <td width="33%" align="center"><img src="docs/img/tile_dark_en.png" alt="🎨 Themes"><br><b>🎨 Themes</b><br><sub>Classic, pastel and dark</sub></td>
  </tr>
</table>

| You say | What happens |
|---|---|
| "Boss battle on lectures 3 and 5" | Each lecture is a boss with 100 HP and you have five hearts. Right answers hit, three in a row start critical hits, wrong answers cost a heart. A script keeps the score, and you finish with `battle_card.png`. |
| "Mock oral exam on lecture 5, I will answer by voice" | An examiner with follow-up questions, in exam or practice mode. See [Oral Exam](#-oral-exam). |
| "My exam is in 90 minutes" | One page in four zones: **memorise now**, **glance at**, **last check**, and **let go**: the topics you are told to stop worrying about. |
| "Roast me" / "Be strict" / "Be gentle" | Six tutor voices: strict professor, roasting senior, gentle TA, Socrates, hype coach, confused classmate. The facts and page citations stay the same. |
| "Dark theme" / "Add mnemonics" | `--theme dark` or `pastel` for the cheatsheet, and memory hooks for the lists that will not stay in your head. |

## 🎤 Oral Exam

<div align="center">
<img src="docs/img/oral_en.png" alt="Left: the examiner asks about the comparison-sort lower bound, follows up, and refuses a hint. Right: the report with marks for accuracy, depth and clarity" width="900">
<br><sub>From a mock oral exam on MIT 6.006 lecture 5 in Claude Code. Lines are shortened and translated from the Chinese session; the marks are the ones the script recorded.</sub>
</div>

Say **"Mock oral exam on lecture 5, ten minutes, I will answer by voice."** The agent becomes the examiner. It asks one question, then follows up on the weakest part of your answer: "why does that hold?", "what breaks if we drop that assumption?"

**Two modes.** Pick one at the start, or switch during the exam by saying "feedback after each question".

| Mode | During the exam | For |
|---|---|---|
| **Exam** | No hints, no "correct" or "wrong". All feedback after the last question. | A rehearsal of the real thing |
| **Practice** | After each question: the marks, the correct point, the page to reread. One hint if you ask, which caps the depth mark. | Learning while being examined |

**Three ways to answer by voice.** None needs an API key, and your speech stays on your machine.

| How | Install | Extra |
|---|---|---|
| Dictation in your app (the microphone button; macOS: Fn twice; Windows: Win+H) | Nothing | |
| `oral.py listen`: records until you pause for three seconds, then transcribes locally | `pip install faster-whisper sounddevice` | Pace, filler words, long pauses |
| A voice memo from your phone: `oral.py listen --file answer.m4a` | `pip install faster-whisper` | Pace, filler words, long pauses |

**The report.** `oral_report.md` gives a grade, three marks from 0 to 4 for accuracy, depth and clarity, the examiner's note on every question, your delivery numbers, and the pages to reread. A script keeps the marks, and every question also lands in the mistake log.

On an 11-second English recording the transcript was exact and took 4.8 seconds on a CPU. A real microphone and Chinese speech are not tested yet.

## 🚀 Get Started

### Let your agent set it up

Open your coding agent (Claude Code, Codex, ...) in the folder that holds your course materials and paste:

```text
Download https://github.com/EvenEureka/cram-anything and install the skill in skills/cram-anything.
Then make me a cheatsheet from the slides in this folder. My exam allows one letter sheet, both sides.
```

<details>
<summary><b>Install by hand</b></summary>

```bash
git clone https://github.com/EvenEureka/cram-anything
```

```bash
cp -r cram-anything/skills/cram-anything ~/.claude/skills/
```

```bash
pip install typst pymupdf python-pptx
```

Then open Claude Code in your course folder and say:

```text
/cram-anything  My midterm covers lectures 1–5. One letter sheet, both sides.
```

Other agents that read `SKILL.md` skills: copy `skills/cram-anything` into that agent's skills directory.

</details>

<details>
<summary><b>Requirements and fonts</b></summary>

- Spoken answers through the script are optional and need `pip install faster-whisper sounddevice`. Speech is transcribed on your machine.
- Python 3.9+ and the three packages above. No LaTeX: layout runs on [Typst](https://typst.app), which arrives with `pip install` and compiles a sheet in under a second.
- Input: PDF, PPTX, Markdown and plain text.
- Chinese, Japanese and Korean materials use the fonts on your machine. To use a font that is not installed system-wide, point `CRAM_FONTS` at its folder.

</details>

## 💬 Ten Things to Say

| | You say | You get |
|---|---|---|
| 📄 | "Make a cheatsheet, one sheet both sides" | `cheatsheet.pdf` at the largest font that fits the page limit |
| 📝 | "Write me a mock exam" | `exam.pdf` and `exam_answers.pdf`, new questions in the style of your course |
| 🃏 | "Flashcards" | `cards.tsv`, imports straight into Anki |
| 📒 | "Notes for these lectures" | `notes.md` and `notes.pdf` |
| 🧠 | "Show me the big picture" | `map.pdf` |
| 📅 | "Exam on the 15th, two hours a day, not Saturday" | `plan.md` and `plan.ics` for your calendar |
| ✅ | "Grade my answers" | A score, accuracy per lecture, and `mistakes.md` |
| 🎯 | "Drill what I got wrong" | `weak.pdf`: each mistake tested again with new numbers |
| 💬 | "Quiz me" | One question at a time in the chat; wrong answers come back reworded |
| 🧑‍🏫 | "Explain lecture 5" / "I'm stuck on this problem" | Explanations in your course's notation; for homework, the next hint and not the answer |

## 🔍 How It Works

<div align="center">
<img src="docs/img/pipeline_en.png" alt="Materials, extract.py, your agent, build.py, outputs, with track.py feeding mistakes back" width="900">
</div>

The agent does the reading, the writing and the teaching. Six small scripts do the parts an agent should not be trusted with: tagging pages, counting pages, checking citations and keeping score.

<details>
<summary><b>Every line is cited</b></summary>

`extract.py` writes each page of your materials under a tag: `=== L3 p2 ===` is lecture 3, page 2. Everything the agent writes afterwards must carry such a tag. `build.py` reports:

- `CITATIONS` — every tag points at a page that exists.
- `COVERAGE` — which lectures the output never touches.
- `FIT` — the cheatsheet uses exactly the allowed pages, at the largest font between 5.5 and 9 pt.
- `ANSWERS` — every exam question has an answer and a page to reread.

The agent keeps editing until each line says `OK`.

</details>

<details>
<summary><b>No vector database</b></summary>

To answer "where is this in my slides?", the agent runs `search.py`, a local keyword ranker over the page-tagged text.

Tested on a 1,427-slide course with 20 questions reworded away from the slides, 8 of them asked in Chinese against English slides:

| Query | Right slide in top 5 | Right lecture in top 5 |
|---|---|---|
| The student's question as typed | 13 / 20 | 19 / 20 |
| Three phrasings written by the agent | 17 / 20 | 20 / 20 |

The three misses each landed one to three slides from the answer. [Test set and details](examples/cs329z/retrieval_eval).

</details>

<details>
<summary><b>Large courses</b></summary>

Above about 150 pages, the agent first writes a digest per lecture, in parallel when it can start subagents: 350–500 words of exam-relevant points, each with its page tag. The outputs are written from the digests, with the source pages opened for anything needed verbatim. [How a 16-deck course was done](examples/cs329z).

</details>

## 🪶 Cram-Anything or a Full Tutoring App?

[DeepTutor](https://github.com/HKUDS/DeepTutor) is a complete learning workspace: desktop and web app, knowledge bases, memory, notebooks. Cram-Anything is one skill folder for the agent you already have open.

| | Cram-Anything | A full tutoring app |
|---|---|---|
| Runs in | Your coding agent's chat | Its own desktop or web app |
| Setup | Copy one folder | Install, then configure a model provider |
| Model | The agent's own | A provider and key you connect |
| Finds pages by | Local keyword search | Indexed knowledge bases |
| Output | Files in your folder: PDF, Anki, calendar | A workspace you return to |
| Best for | One course, one exam, this week | Many subjects over a long time |

## 📚 Examples

| Course | Materials | What is there |
|---|---|---|
| [MIT 6.006](examples/mit6006) | 5 lecture PDFs, English | Cheatsheet, mock exam, cards, notes, mind map, plan, mistake log |
| [Happy-LLM](examples/happy-llm) | 4 chapters in Markdown, Chinese | All outputs, plus a re-drill sheet |
| [Stanford CS 329Z](examples/cs329z) | 16 decks, 1,427 slides | How a whole course is done, and the search test |

The graded answers in the examples are simulated, to show the mistake log.

## 🗺️ Roadmap

- [x] Cheatsheet, mock exam, flashcards
- [x] Notes, mind map, study plan
- [x] Grading, mistake log, re-drill
- [x] Boss battle, panic mode, tutor personas, themes
- [x] Mock oral exam with spoken answers
- [ ] Past-paper mode: learn the question style from old exams
- [ ] Figures on the cheatsheet, cropped from the slides
- [ ] One-command install

## 🤝 Share Your Course

Made a sheet for a course with open materials? Add `examples/<school>-<course>/` with a short README naming the source and its licence, and open a pull request.

## 🙏 Acknowledgements

Layout by [Typst](https://typst.app), PDF handling by [PyMuPDF](https://pymupdf.readthedocs.io). Example materials from [MIT OpenCourseWare](https://ocw.mit.edu) and [Datawhale Happy-LLM](https://github.com/datawhalechina/happy-llm), both CC BY-NC-SA 4.0. The per-lecture parallel agents and the one-sentence install follow [AutoPku](https://github.com/WindGraham/AutoPku).

## 📄 Licence

Code: MIT. Example outputs follow the licence of their source materials.

<div align="center">

If Cram-Anything saved your exam week, a ⭐ helps the next student find it.

</div>
