# Flashcards

Write `cram_out/cards.tsv`: one card per line, `front<TAB>back<TAB>sources`,
plain text, no header. One fact per card; the front is a question the back
answers in under two lines. 20–40 cards for a midterm's worth of material.

```bash
python SKILL/scripts/build.py cards cram_out/cards.tsv
```
