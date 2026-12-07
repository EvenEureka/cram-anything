#!/usr/bin/env python3
"""Remember what the student got right and wrong, and say what to restudy.

  python track.py add cram_out/graded.tsv --kind exam      # many answers at once
  python track.py log --out cram_out --q "Why divide by sqrt(d_k)?" --result wrong --src "L2 p2" --note "said it speeds up training"
  python track.py report --out cram_out

graded.tsv rows:  question<TAB>right|partial|wrong<TAB>sources<TAB>what went wrong
Every answer is appended to <out>/progress.jsonl. `report` prints accuracy per
lecture and the weakest pages, and rewrites <out>/mistakes.md: the open
mistakes, each with the page to reread. A question later answered right
leaves the list.
"""
import argparse
import csv
import datetime as dt
import json
import re
import sys
from pathlib import Path

REF = re.compile(r"^(L\d+)\s+p(\d+)(?:\s*-\s*(\d+))?$")
SCORE = {"right": 1.0, "partial": 0.5, "wrong": 0.0}


def manifest_of(out: Path):
    path = out / "sources" / "manifest.json"
    if not path.exists():
        sys.exit(f"{path} not found: run extract.py first.")
    return json.loads(path.read_text(encoding="utf-8"))


def parse_refs(text, manifest):
    refs = [r.strip() for r in re.split(r"[;,、]", text) if r.strip()]
    for r in refs:
        m = REF.match(r)
        if not m or m.group(1) not in manifest or not (1 <= int(m.group(2)) <= manifest[m.group(1)]["pages"]):
            sys.exit(f"TRACK: FAIL - source '{r}' is not a real page. Use the form L3 p2.")
    if not refs:
        sys.exit("TRACK: FAIL - every answer needs the source page it tests.")
    return refs


def append(out: Path, entries):
    with (out / "progress.jsonl").open("a", encoding="utf-8") as f:
        for e in entries:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
    print(f"TRACK: OK - logged {len(entries)} answers to {out / 'progress.jsonl'}")


def entry(q, result, refs, note, kind):
    if result not in SCORE:
        sys.exit(f"TRACK: FAIL - result must be right, partial or wrong, got '{result}'.")
    return {"time": dt.datetime.now().isoformat(timespec="seconds"), "kind": kind, "q": q.strip(), "result": result, "src": refs, "note": note.strip()}


def cmd_add(args):
    src = Path(args.file)
    out = Path(args.out) if args.out else src.parent
    manifest = manifest_of(out)
    rows = [r for r in csv.reader(src.open(encoding="utf-8", newline=""), delimiter="\t") if any(c.strip() for c in r)]
    entries = []
    for i, r in enumerate(rows, 1):
        if len(r) < 3:
            sys.exit(f"TRACK: FAIL - row {i} is not question<TAB>result<TAB>sources<TAB>note")
        entries.append(entry(r[0], r[1].strip().lower(), parse_refs(r[2], manifest), r[3] if len(r) > 3 else "", args.kind))
    append(out, entries)


def cmd_log(args):
    out = Path(args.out)
    append(out, [entry(args.q, args.result, parse_refs(args.src, manifest_of(out)), args.note, args.kind)])


def cmd_report(args):
    out = Path(args.out)
    manifest = manifest_of(out)
    path = out / "progress.jsonl"
    if not path.exists():
        sys.exit("TRACK: nothing logged yet.")
    log = [json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l.strip()]
    latest = {}
    for e in log:  # the latest attempt at a question is the one that counts
        latest[e["q"]] = e
    items = list(latest.values())
    by_tag, by_page = {}, {}
    for e in items:
        for tag in {r.split()[0] for r in e["src"]}:
            got, n = by_tag.get(tag, (0, 0))
            by_tag[tag] = (got + SCORE[e["result"]], n + 1)
        for r in e["src"]:
            got, n = by_page.get(r, (0, 0))
            by_page[r] = (got + SCORE[e["result"]], n + 1)
    total = sum(SCORE[e["result"]] for e in items)
    counts = {k: sum(1 for e in items if e["result"] == k) for k in SCORE}
    print(f"PROGRESS: {len(items)} questions ({len(log)} attempts): {counts['right']} right, {counts['partial']} partial, {counts['wrong']} wrong = {total / len(items):.0%}")
    order = sorted(manifest, key=lambda t: int(t[1:]))
    print("BY LECTURE: " + " · ".join(f"{t} {by_tag[t][0]:g}/{by_tag[t][1]}" if t in by_tag else f"{t} untested" for t in order))
    weak = sorted((p for p in by_page if by_page[p][0] < by_page[p][1]), key=lambda p: (by_page[p][0] / by_page[p][1], -by_page[p][1]))
    print("WEAK: " + (", ".join(f"{p} ({by_page[p][0]:g}/{by_page[p][1]})" for p in weak[:12]) or "none"))
    untested = [t for t in order if t not in by_tag]
    if untested:
        print("UNTESTED: " + ", ".join(untested))
    open_items = [e for e in items if e["result"] != "right"]
    zh = sum(1 for ch in " ".join(e["q"] for e in items) if "一" <= ch <= "鿿") > 0.2 * sum(len(e["q"]) for e in items)
    md = [f"# {'错题本' if zh else 'Mistakes'} · {dt.date.today()}", "",
          (f"共 {len(items)} 题，{len(open_items)} 题待重练。" if zh else f"{len(items)} questions, {len(open_items)} still open."), ""]
    for e in sorted(open_items, key=lambda e: e["src"][0]):
        mark = ("半对" if zh else "partial") if e["result"] == "partial" else ("错" if zh else "wrong")
        md.append(f"- [ ] **{e['q']}** ({mark}) [{', '.join(e['src'])}]")
        if e["note"]:
            md.append(f"  - {'错在' if zh else 'What went wrong'}: {e['note']}")
    (out / "mistakes.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print(f"MISTAKES: {out / 'mistakes.md'} ({len(open_items)} open)")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("add")
    a.add_argument("file")
    a.add_argument("--out")
    a.add_argument("--kind", default="exam")
    a.set_defaults(fn=cmd_add)
    l = sub.add_parser("log")
    l.add_argument("--out", default="cram_out")
    l.add_argument("--q", required=True)
    l.add_argument("--result", required=True)
    l.add_argument("--src", required=True)
    l.add_argument("--note", default="")
    l.add_argument("--kind", default="quiz")
    l.set_defaults(fn=cmd_log)
    r = sub.add_parser("report")
    r.add_argument("--out", default="cram_out")
    r.set_defaults(fn=cmd_report)
    args = ap.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
