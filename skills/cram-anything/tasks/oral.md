# Oral exam (viva), with spoken answers

A mock oral exam. You are the examiner. The student answers by voice or by
typing, and you probe each answer with follow-up questions. It has two modes:

| Mode | `--feedback` | During the exam | For |
|---|---|---|---|
| **Exam** | `end` | No hints, no "correct" or "wrong". All feedback after the last question. | A rehearsal of the real thing |
| **Practice** | `live` | After each question: the marks, the correct point, the page. One hint if asked. | Learning while being examined |

## Start

Ask if the student has not said: which lectures, and how long (default 15
minutes). If they did not name a mode, start in exam mode and tell them in
the opening line that both exist: "Exam mode: feedback at the end. Say
'feedback after each question' to switch." Then:

```bash
python SKILL/scripts/oral.py start --out cram_out --lectures L3,L5 --minutes 15 --lang en --feedback end
```

`MODE:` in the output is the mode you must keep. If the student asks to switch
during the exam ("tell me right away", "即时反馈", "stop telling me"), run
`oral.py mode --out cram_out --feedback live` (or `end`) and follow the new
`MODE:`; do not go back over questions already marked. `--lang` is the language the student answers in (`zh` or `en`).

## How the student answers by voice

Offer these in this order and use the first that works. Say it in one line.

1. **Dictation in the app.** The microphone button in the Claude app, or the
   system dictation key (macOS: press Fn twice; Windows: Win+H). The answer
   arrives as text. Nothing to install.
2. **The microphone through the script.** It records until the student pauses
   for three seconds, transcribes on this machine, and measures pace, filler
   words and pauses:

   ```bash
   python SKILL/scripts/oral.py listen --out cram_out
   ```

   Tell the student "speak when you are ready; I stop listening when you pause
   for three seconds", then run it. It needs `pip install faster-whisper
   sounddevice`; the first run downloads the speech model (about 150 MB).
   It cannot work when you run on a remote machine, which has no microphone.
3. **A voice memo.** The student records on their phone or laptop and gives
   you the file: `oral.py listen --out cram_out --file answer.m4a`.

`HEARD:` is the answer. Speech-to-text garbles technical terms ("big O of n
log n" may arrive as "big owe of and log in"): read a wrong-sounding word as
the course term it resembles, and ask the student to repeat only when the
meaning is unclear. Never mark an answer down for a transcription error.
`DELIVERY:` goes into the final report; do not comment on it during the exam.
Filler counts are estimates: "like" and "然后" are sometimes real words.

Typed answers are fine too. The exam and the marks are the same; only the
delivery section of the report is missing.

## Each question

1. Ask **one** question from the lectures and stop. Open with a warm-up
   ("walk me through ..."), then move to "why" and "what if". Prefer questions
   that need three or four sentences over one-word recall. Speak like an
   examiner: one or two lines, no bullet lists.
2. After the answer, ask **one or two follow-ups** that test the weakest part
   of what the student said: "why does that hold?", "what breaks if we drop
   that assumption?", "give me an example", "you said X; the slides say Y, how
   do they fit?". If the answer was complete, push one step further. If the
   student is stuck, say "let us move on" and move on.
3. **Exam mode: no hints and no verdict.** Do not say "correct" or "wrong".
   "Thank you" or "all right" is enough. If the student asks for a hint, say
   that the exam does not allow one and move on.
   **Practice mode:** hold the verdict until the follow-ups are done, so that
   they still test the student. If the student asks for a hint, give one, the
   smallest that unblocks them, and mark depth at 2 or lower for that
   question.
4. Mark the question when you leave it, against the source page:

   ```bash
   python SKILL/scripts/oral.py mark --out cram_out --q "<question>" --src "L3 p4" \
     --accuracy 3 --depth 2 --clarity 4 --followups 2 --note "<what was missing or wrong>"
   ```

   Each mark is 0 to 4:

   | | 0 | 2 | 4 |
   |---|---|---|---|
   | accuracy | wrong or no answer | right idea, an error or a gap | matches the page |
   | depth | repeats a definition, falls at the first follow-up | answers one follow-up | explains why, handles every follow-up |
   | clarity | cannot follow it | understandable, wanders or misuses terms | structured, right terms, to the point |

   Write `--q` and `--note` in the language the student answers in: they
   appear in the report. Mark what was said, not what the student probably meant. A generous
   examiner makes a worthless rehearsal.
5. Follow `NEXT:`. In practice mode it tells you to give the feedback now:
   the three marks, the correct point in one or two lines, the page to reread
   (`[L3 p4]`). Three or four lines, then the next question. In exam mode it
   tells you to keep the marks to yourself.
6. Read `CLOCK:`. When it says time is up, or after five or six questions,
   close the exam.

## Close

```bash
python SKILL/scripts/oral.py report --out cram_out
```

It writes `cram_out/oral_report.md`: grade, the three averages, a row per
question with your note, the delivery numbers for spoken answers, and the
pages to reread. Then give the closing feedback (in exam mode this is the
first feedback the student gets; in practice mode skip what you already said
and keep to the grade and the pattern across questions):

- the grade and the one thing that cost the most marks;
- for each weak question, the correct point in one line with its page;
- if there were spoken answers, one remark on delivery from the report (pace,
  fillers, long pauses) and one thing to try next time;
- offer a second round on the weak questions.

Every question was also logged for the mistake log (`SKILL/tasks/grade.md`).

If the student asks for a tone (strict professor, gentle TA), read
`SKILL/tasks/personas.md`. The rules of the chosen mode stay in every persona.
