# Example: Stanford CS 329Z, the whole course on one sheet

Input: the 16 lecture slide decks (1,427 slides) of
[CS 329Z Engineering AI Agents, Fall 2026](https://cs329z.stanford.edu/)
by Diyi Yang, Michael Ryan and John Yang.

Output: `cram_out/cheatsheet.pdf`, one letter sheet, both sides, 19 topic
blocks, 133 page citations.

Because the course is large, the run used the digest step: four subagents
each condensed four lectures into cited bullets (`cram_out/digest/`), and the
cheatsheet was written from those digests.

The slides carry no open licence, so neither the slides nor the generated
files are stored in this repository. Download the decks from the course site
into `materials/` and run the skill to reproduce.
