#!/usr/bin/env python3
"""Find the pages that answer a question. Local keyword ranking (BM25), no
model and no network.

  python search.py --out cram_out "why divide attention scores by sqrt(d_k)"
  python search.py --out cram_out "prompt injection" "indirect injection defense" -k 8

Give several phrasings as separate arguments: results are merged. Prints
`L3 p12  score  first words of the page`, best first.
"""
import argparse
import json
import math
import re
import sys
from collections import Counter
from pathlib import Path

STOP = set("a an the of to in on for and or is are was were be by with as at from that this it its what why how which "
           "when does do did can could should would not no vs into than then there their they you your we our if so "
           "about between used use using one two also more most such these those have has had will may each other".split())
PAGE = re.compile(r"^=== (L\d+ p\d+) ===$", re.M)


def tokens(text: str):
    out = []
    for w in re.findall(r"[a-z0-9]+(?:[-'][a-z0-9]+)*|[一-鿿]+", text.lower()):
        if "一" <= w[0] <= "鿿":  # Chinese: overlapping two-character pieces
            out += [w[i:i + 2] for i in range(len(w) - 1)] or [w]
            continue
        for part in [w] + (w.replace("'", "-").split("-") if re.search(r"[-']", w) else []):
            if part in STOP or len(part) < 2:
                continue
            for suffix in ("ies", "ing", "ed", "es", "s"):  # crude stemming is enough for ranking
                if part.endswith(suffix) and len(part) - len(suffix) >= 3:
                    part = part[: -len(suffix)] + ("y" if suffix == "ies" else "")
                    break
            out.append(part)
    return out


def load_pages(out: Path):
    pages = {}
    for f in sorted((out / "sources").glob("L*.txt")):
        parts = PAGE.split(f.read_text(encoding="utf-8"))
        for tag, body in zip(parts[1::2], parts[2::2]):
            pages[tag] = body.strip()
    if not pages:
        sys.exit(f"No sources in {out / 'sources'}: run extract.py first.")
    return pages


class Index:
    def __init__(self, pages, k1=1.4, b=0.6):
        self.tags = list(pages)
        self.tf = [Counter(tokens(pages[t])) for t in self.tags]
        self.len = [sum(c.values()) for c in self.tf]
        self.avg = sum(self.len) / len(self.len)
        df = Counter(w for c in self.tf for w in c)
        n = len(self.tags)
        self.idf = {w: math.log(1 + (n - d + 0.5) / (d + 0.5)) for w, d in df.items()}
        self.k1, self.b = k1, b

    def rank(self, query):
        q = [w for w in dict.fromkeys(tokens(query)) if w in self.idf]
        scores = []
        for i, c in enumerate(self.tf):
            s = 0.0
            for w in q:
                f = c.get(w, 0)
                if f:
                    s += self.idf[w] * f * (self.k1 + 1) / (f + self.k1 * (1 - self.b + self.b * self.len[i] / self.avg))
            scores.append(s)
        return scores


def search(index, queries, k=5):
    """Each phrasing ranks the pages; a page keeps its best normalised score."""
    best = [0.0] * len(index.tags)
    for q in queries:
        s = index.rank(q)
        top = max(s) or 1.0
        best = [max(a, b / top) for a, b in zip(best, s)]
    order = sorted(range(len(best)), key=lambda i: -best[i])[:k]
    return [(index.tags[i], best[i]) for i in order if best[i] > 0]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("queries", nargs="+")
    ap.add_argument("--out", default="cram_out")
    ap.add_argument("-k", type=int, default=5)
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()
    pages = load_pages(Path(args.out))
    hits = search(Index(pages), args.queries, args.k)
    if args.json:
        print(json.dumps([t for t, _ in hits]))
        return
    if not hits:
        print("SEARCH: nothing matched. Try other words: the materials may use different terms, or another language.")
    for tag, score in hits:
        print(f"{tag:<9}{score:5.2f}  {' '.join(pages[tag].split())[:110]}")


if __name__ == "__main__":
    main()
