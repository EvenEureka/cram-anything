# Grade answers, keep the mistakes, re-drill the weak spots

Use this after the student sits the mock exam, or hands you any answers
(typed, a photo, a scan).

1. **Grade** each answer against the answer key and the source pages:
   `right`, `partial` or `wrong`. Be exact about what went wrong: "forgot the
   E×H term", not "calculation error". Do not mark an answer wrong for using
   different words from the key.
2. **Record** the result. Write `cram_out/graded.tsv`, one line per question:
   `question<TAB>right|partial|wrong<TAB>sources<TAB>what went wrong`, then

   ```bash
   python SKILL/scripts/track.py add cram_out/graded.tsv --kind exam
   python SKILL/scripts/track.py report --out cram_out
   ```

   The report prints the score, accuracy per lecture, the weakest pages
   (`WEAK:`) and lectures never tested (`UNTESTED:`), and rewrites
   `cram_out/mistakes.md`.
3. **Tell the student** the score, the two or three weakest pages, and for
   each mistake one sentence on the misunderstanding behind it.
4. **Re-drill.** Write `cram_out/weak.typ` with the exam template: one new
   question per open mistake, aimed at the exact misunderstanding in the note,
   with different numbers. Build it with `build.py exam cram_out/weak.typ`.
5. When the student answers the re-drill, record those results too, using the
   **same question text** as the original mistake. A mistake answered right
   leaves `mistakes.md`.

If the weak pages cluster in one lecture, offer to rebuild the cheatsheet with
more space for it.
