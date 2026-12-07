#!/usr/bin/env python3
"""Compile and check Cram-Anything outputs.

  python build.py cheatsheet cram_out/cheatsheet.typ --pages 2
  python build.py exam       cram_out/exam.typ
  python build.py cards      cram_out/cards.tsv
  python build.py notes      cram_out/notes.md
  python build.py map        cram_out/map.md
  python build.py plan       cram_out/plan.tsv --exam-date 2026-12-18

Each command prints a verdict the agent acts on:
  CITATIONS  every #src("L3 p2") must point at a page that exists
  COVERAGE   which source files are never cited
  FIT        cheatsheet only: picks the largest font that fits the page limit,
             then reports OVER / UNDER / OK
Exit code is 0 only when everything passes.
"""
import argparse
import csv
import json
import re
import sys
from pathlib import Path

REF = re.compile(r"^(L\d+)\s+p(\d+)(?:\s*-\s*(\d+))?$")
UNDER_FILL = 0.88
MIN_SIZE, MAX_SIZE = 5.5, 9.0  # pt


def load_manifest(out_dir: Path):
    path = out_dir / "sources" / "manifest.json"
    if not path.exists():
        sys.exit(f"{path} not found: run extract.py first.")
    return json.loads(path.read_text(encoding="utf-8"))


def refs_in_typ(text: str):
    refs = []
    for call in re.finditer(r"\bsrc\s*:?\s*\(?\s*((?:\"[^\"]*\"\s*,?\s*)+)", text):
        refs += re.findall(r"\"([^\"]*)\"", call.group(1))
    return refs


def check_refs(refs, manifest):
    bad, cited = [], set()
    for r in refs:
        m = REF.match(r.strip())
        if not m or m.group(1) not in manifest:
            bad.append(r)
            continue
        tag, lo, hi = m.group(1), int(m.group(2)), int(m.group(3) or m.group(2))
        if not (1 <= lo <= hi <= manifest[tag]["pages"]):
            bad.append(r)
            continue
        cited.add(tag)
    ok = True
    if not refs:
        print("CITATIONS: FAIL - nothing is cited. Every block needs a #src(\"L1 p3\").")
        ok = False
    elif bad:
        print(f"CITATIONS: FAIL - {len(bad)} of {len(refs)} do not point at a real page: {sorted(set(bad))[:10]}")
        ok = False
    else:
        print(f"CITATIONS: OK - {len(refs)} citations, all point at real pages")
    missing = [t for t in manifest if t not in cited]
    if missing:
        names = ", ".join(f"{t} ({Path(manifest[t]['file']).name})" for t in missing)
        print(f"COVERAGE: never cited: {names}. Fine only if out of exam scope.")
    else:
        print("COVERAGE: OK - every source file is cited")
    return ok


def font_dirs():
    """Extra font folders: set CRAM_FONTS=/path/to/fonts to use fonts that are not installed system-wide."""
    import os

    return [d for d in os.environ.get("CRAM_FONTS", "").split(os.pathsep) if d]


def compile_typ(src: Path, pdf: Path, inputs=None):
    import typst

    try:
        typst.compile(str(src), output=str(pdf), root=str(src.parent), sys_inputs=inputs or {}, font_paths=font_dirs())
    except Exception as e:
        print(f"COMPILE: FAIL\n{e}")
        sys.exit(1)


def page_fill(page, strips=24):
    """Mean over vertical strips of how far down the content reaches."""
    r = page.rect
    blocks = [b for b in page.get_text("blocks") if b[4].strip()] if page.get_text("blocks") else []
    # A drawing that covers the page is its background (dark and pastel themes), not content.
    blocks += [(d["rect"].x0, d["rect"].y0, d["rect"].x1, d["rect"].y1, "x") for d in page.get_drawings()
               if d["rect"].height < 0.9 * r.height]
    if not blocks:
        return 0.0
    top = min(b[1] for b in blocks)
    span = max(r.height - 2 * top, 1)
    w = r.width / strips
    total = 0.0
    for i in range(strips):
        x0, x1 = i * w, (i + 1) * w
        ys = [b[3] for b in blocks if b[0] < x1 and b[2] > x0]
        total += min(max((max(ys) - top) / span, 0), 1) if ys else 0
    return total / strips


def preview(pdf: Path, dpi=110):
    import pymupdf

    out = pdf.parent / "preview"
    out.mkdir(exist_ok=True)
    paths = []
    with pymupdf.open(pdf) as doc:
        for i, page in enumerate(doc, 1):
            p = out / f"{pdf.stem}_p{i}.png"
            page.get_pixmap(dpi=dpi).save(p)
            paths.append(str(p))
    return paths


def cmd_cheatsheet(args):
    import pymupdf

    src = Path(args.file)
    ok = check_refs(refs_in_typ(src.read_text(encoding="utf-8")), load_manifest(src.parent))
    pdf = src.with_suffix(".pdf")

    def measure(size):
        compile_typ(src, pdf, {"size": f"{size:.2f}", **({"theme": args.theme} if args.theme else {})})
        with pymupdf.open(pdf) as doc:
            return len(doc), page_fill(doc[-1])

    # Largest font size that still fits the page limit.
    lo, hi = MIN_SIZE, args.max_size
    n, fill = measure(hi)
    if n > args.pages:
        n_lo, _ = measure(lo)
        if n_lo > args.pages:
            print(f"FIT: OVER - {n_lo} pages at the {lo}pt minimum, limit {args.pages}. Cut the lowest-value blocks or tighten wording.")
            print("PDF:", pdf)
            sys.exit(1)
        for _ in range(7):
            mid = (lo + hi) / 2
            if measure(mid)[0] <= args.pages:
                lo = mid
            else:
                hi = mid
        size = lo
        n, fill = measure(size)
    else:
        size = hi
    if n < args.pages or fill < UNDER_FILL:
        print(f"FIT: UNDER - {n}/{args.pages} pages, last page {fill:.0%} full at the {size:.1f}pt maximum. Add worked examples and pitfalls from the sources.")
        ok = False
    else:
        print(f"FIT: OK - {n}/{args.pages} pages at {size:.1f}pt, last page {fill:.0%} full")
    print("PDF:", pdf)
    print("PREVIEW:", *preview(pdf))
    sys.exit(0 if ok else 1)


def cmd_exam(args):
    src = Path(args.file)
    text = src.read_text(encoding="utf-8")
    ok = check_refs(refs_in_typ(text), load_manifest(src.parent))
    nq = len(re.findall(r"#question\s*\(", text))
    na = len(re.findall(r"answer\s*:", text))
    if nq == 0 or na < nq:
        print(f"ANSWERS: FAIL - {nq} questions but {na} answers. Every question needs answer: [...].")
        ok = False
    else:
        print(f"ANSWERS: OK - {nq} questions, all answered")
    pdf = src.with_suffix(".pdf")
    key = src.with_name(src.stem + "_answers.pdf")
    compile_typ(src, pdf, {"answers": "false"})
    compile_typ(src, key, {"answers": "true"})
    print("PDF:", pdf, key)
    print("PREVIEW:", *preview(pdf), *preview(key))
    sys.exit(0 if ok else 1)


def cmd_cards(args):
    src = Path(args.file)
    rows = list(csv.reader(src.open(encoding="utf-8", newline=""), delimiter="\t"))
    malformed = [i for i, r in enumerate(rows, 1) if len(r) != 3 or not r[0].strip() or not r[1].strip()]
    refs = [x for r in rows if len(r) == 3 for x in re.split(r"\s*[;,]\s*", r[2].strip()) if x]
    ok = check_refs(refs, load_manifest(src.parent))
    fronts = [r[0].strip().lower() for r in rows if r]
    dups = len(fronts) - len(set(fronts))
    if malformed or dups:
        print(f"CARDS: FAIL - {len(malformed)} malformed rows {malformed[:8]}, {dups} duplicate fronts. Format: front<TAB>back<TAB>L1 p3")
        ok = False
    else:
        print(f"CARDS: OK - {len(rows)} cards. Anki: File > Import > {src.name} (tab-separated, field 3 = source)")
    sys.exit(0 if ok else 1)


# ---------- Markdown inputs: notes and mind map ----------

MD_CITE = re.compile(r"\[((?:L\d+\s+p\d+(?:\s*-\s*\d+)?)(?:\s*[,、;]\s*L\d+\s+p\d+(?:\s*-\s*\d+)?)*)\]")
TYP_SPECIAL = re.compile(r"([\\*_#$@<>~\[\]`])")


def refs_in_md(text: str):
    return [r.strip() for m in MD_CITE.finditer(text) for r in re.split(r"[,、;]", m.group(1))]


def is_cjk(text: str):
    cjk = sum(1 for ch in text if "一" <= ch <= "鿿")
    return cjk > 0.2 * max(len(re.sub(r"\s", "", text)), 1)


def typ_escape(s: str):
    return TYP_SPECIAL.sub(r"\\\1", s).replace("//", r"\/\/")


def md_inline(s: str):
    """Markdown inline -> Typst. Every call ends in ';' so the next character
    can never be read as part of it."""
    out, pos = [], 0
    for m in re.finditer(r"`([^`]+)`|\*\*(.+?)\*\*|" + MD_CITE.pattern, s):
        out.append(typ_escape(s[pos:m.start()]))
        if m.group(1) is not None:
            out.append('#raw("' + m.group(1).replace("\\", "\\\\").replace('"', '\\"') + '");')
        elif m.group(2) is not None:
            out.append("#strong[" + md_inline(m.group(2)) + "];")
        else:
            refs = ", ".join(f'"{r.strip()}"' for r in re.split(r"[,、;]", m.group(3)))
            out.append(f"#src({refs});")
        pos = m.end()
    out.append(typ_escape(s[pos:]))
    return "".join(out)


def md_to_typ(text: str):
    lines, out, title, table, in_code = text.splitlines(), [], "", [], False

    def flush_table():
        if table:
            n = max(len(r) for r in table)
            cells = ", ".join("[" + md_inline(c) + "]" for r in table for c in r + [""] * (n - len(r)))
            out.append(f"#table(columns: {n}, {cells})")
            table.clear()

    for line in lines:
        if line.lstrip().startswith("```"):
            in_code = not in_code
            out.append(line.strip())
            continue
        if in_code:
            out.append(line)
            continue
        if line.strip().startswith("|"):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if not all(re.fullmatch(r":?-{2,}:?", c) for c in cells):
                table.append(cells)
            continue
        flush_table()
        h = re.match(r"(#{1,4})\s+(.*)", line)
        b = re.match(r"(\s*)[-*+]\s+(.*)", line)
        if h and len(h.group(1)) == 1 and not title:
            title = h.group(2).strip()
        elif h:
            out.append("=" * max(len(h.group(1)) - 1, 1) + " " + md_inline(h.group(2)))
        elif b:
            body = b.group(2)
            warn = re.match(r"(?:!|⚠️?|注意[:：])\s*(.*)", body)
            item = f"#warn[{md_inline(warn.group(1))}];" if warn else md_inline(body)
            out.append("  " * (len(b.group(1)) // 2) + "- " + item)
        elif line.startswith(">"):
            out.append(f"#example[{md_inline(line.lstrip('> '))}]")
        else:
            out.append(md_inline(line))
    flush_table()
    lang = "zh" if is_cjk(text) else "en"
    head = f'#import "cram-notes.typ": *\n#show: notes.with(title: "{title}", lang: "{lang}")\n\n'
    return head + "\n".join(out) + "\n"


def cmd_notes(args):
    import pymupdf

    src = Path(args.file)
    text = src.read_text(encoding="utf-8")
    manifest = load_manifest(src.parent)
    ok = check_refs(refs_in_md(text), manifest)
    bullets = [l for l in text.splitlines() if re.match(r"\s*[-*+]\s+\S", l)]
    bare = [l.strip()[:40] for l in bullets if not MD_CITE.search(l)]
    if bare:
        print(f"NOTES: FAIL - {len(bare)} of {len(bullets)} bullets carry no [L3 p2] source, e.g. {bare[:3]}")
        ok = False
    typ = src.with_suffix(".typ")
    typ.write_text(md_to_typ(text), encoding="utf-8")
    pdf = src.with_suffix(".pdf")
    compile_typ(typ, pdf)
    with pymupdf.open(pdf) as doc:
        pages = len(doc)
    if not bare:
        print(f"NOTES: OK - {len(bullets)} sourced bullets, {pages} pages")
    print("PDF:", pdf)
    print("PREVIEW:", *preview(pdf)[:3])
    sys.exit(0 if ok else 1)


MAP_COLORS = [(0.11, 0.31, 0.85), (0.73, 0.11, 0.11), (0.02, 0.47, 0.34), (0.71, 0.33, 0.04), (0.43, 0.16, 0.85), (0.05, 0.45, 0.56)]
MAP_MAX_LABEL = 26  # width units: a CJK character counts 2, a Latin one 1


def label_units(s: str):
    return sum(2 if ord(ch) > 0x2E7F else 1 for ch in s)


def parse_map(text: str):
    """'# Root' then an indented '- ' outline -> nested dict nodes."""
    root = {"label": "", "cite": "", "children": [], "depth": 0}
    stack = [root]
    for line in text.splitlines():
        if line.startswith("# ") and not root["label"]:
            root["label"] = line[2:].strip()
            continue
        m = re.match(r"(\s*)[-*+]\s+(.*)", line)
        if not m:
            continue
        depth = len(m.group(1).replace("\t", "  ")) // 2 + 1
        cites = refs_in_md(m.group(2))
        node = {"label": MD_CITE.sub("", m.group(2)).strip().replace("**", ""), "cite": ", ".join(cites), "children": [], "depth": depth}
        del stack[depth:]
        if depth > len(stack):
            sys.exit(f"MAP: FAIL - indentation jumps a level at: {line.strip()[:40]}")
        stack[-1]["children"].append(node)
        stack.append(node)
    return root


def cmd_map(args):
    import pymupdf

    src = Path(args.file)
    text = src.read_text(encoding="utf-8")
    ok = check_refs(refs_in_md(text), load_manifest(src.parent))
    root = parse_map(text)
    nodes = []

    def walk(n, branch):
        n["branch"] = branch
        nodes.append(n)
        for i, c in enumerate(n["children"]):
            walk(c, i if n["depth"] == 0 else branch)

    walk(root, 0)
    leaves = [n for n in nodes if not n["children"]]
    bare = [n["label"] for n in leaves if not n["cite"]]
    long = [n["label"] for n in nodes if label_units(n["label"]) > MAP_MAX_LABEL]
    if len(nodes) < 2 or bare or long:
        if bare:
            print(f"MAP: FAIL - {len(bare)} leaves carry no source, e.g. {bare[:3]}")
        if long:
            listed = "; ".join(f"'{l}' ({label_units(l)})" for l in long)
            print(f"MAP: FAIL - {len(long)} labels are over {MAP_MAX_LABEL} width units (a letter, space or digit counts 1, a Chinese character 2): {listed}")
        if len(nodes) < 2:
            print("MAP: FAIL - no outline found. Write '# Root' then '- node [L1 p2]' lines, two spaces per level.")
        ok = False

    font = pymupdf.Font("cjk")  # built in and subsets well; an external CJK font would add megabytes
    size = lambda n: 13 if n["depth"] == 0 else 10 if n["depth"] == 1 else 8.5
    for n in nodes:
        n["w"] = font.text_length(n["label"], size(n)) + (font.text_length(" " + n["cite"], 6) if n["cite"] else 0) + (12 if n["depth"] <= 1 else 2)
    depth_w = {}
    for n in nodes:
        depth_w[n["depth"]] = max(depth_w.get(n["depth"], 0), n["w"])
    x_of, x = {}, 24.0
    for d in sorted(depth_w):
        x_of[d] = x
        x += depth_w[d] + 30
    row = [22.0]

    def place(n):
        n["x"] = x_of[n["depth"]]
        if n["children"]:
            for c in n["children"]:
                place(c)
            n["y"] = (n["children"][0]["y"] + n["children"][-1]["y"]) / 2
        else:
            n["y"] = row[0]
            row[0] += 15
        if n["depth"] == 1:
            row[0] += 7

    place(root)
    doc = pymupdf.open()
    page = doc.new_page(width=x - 6, height=row[0] + 10)
    shape = page.new_shape()
    for n in nodes:
        for c in n["children"]:
            a, b = pymupdf.Point(n["x"] + n["w"], n["y"]), pymupdf.Point(c["x"], c["y"])
            mid = (a.x + b.x) / 2
            shape.draw_bezier(a, pymupdf.Point(mid, a.y), pymupdf.Point(mid, b.y), b)
            shape.finish(color=MAP_COLORS[c["branch"] % len(MAP_COLORS)], width=0.9, closePath=False)
    for n in nodes:
        col = (0.12, 0.12, 0.12) if n["depth"] == 0 else MAP_COLORS[n["branch"] % len(MAP_COLORS)]
        if n["depth"] <= 1:
            h = size(n) + 7
            shape.draw_rect(pymupdf.Rect(n["x"], n["y"] - h / 2, n["x"] + n["w"], n["y"] + h / 2), radius=0.3)
            shape.finish(color=col, fill=col, width=0.5)
        else:
            shape.draw_line(pymupdf.Point(n["x"], n["y"] + 5), pymupdf.Point(n["x"] + n["w"], n["y"] + 5))
            shape.finish(color=col, width=0.9)
    shape.commit()
    white, dark, grey = pymupdf.TextWriter(page.rect, color=(1, 1, 1)), pymupdf.TextWriter(page.rect, color=(0.1, 0.1, 0.1)), pymupdf.TextWriter(page.rect, color=(0.45, 0.45, 0.45))
    for n in nodes:
        s, pad = size(n), (6 if n["depth"] <= 1 else 1)
        tw = white if n["depth"] <= 1 else dark
        tw.append((n["x"] + pad, n["y"] + s * 0.36), n["label"], font=font, fontsize=s)
        if n["cite"]:
            (white if n["depth"] <= 1 else grey).append((n["x"] + pad + font.text_length(n["label"] + " ", s), n["y"] + s * 0.36), n["cite"], font=font, fontsize=6)
    for tw in (white, dark, grey):
        tw.write_text(page)
    pdf = src.with_suffix(".pdf")
    doc.subset_fonts()  # keep only the glyphs used, or the whole CJK font is embedded
    doc.save(pdf, garbage=4, deflate=True)
    doc.close()
    if ok:
        print(f"MAP: OK - {len(nodes)} nodes, {len(leaves)} leaves, depth {max(n['depth'] for n in nodes)}")
    print("PDF:", pdf)
    print("PREVIEW:", *preview(pdf, dpi=130))
    sys.exit(0 if ok else 1)


# ---------- Study plan ----------

def cmd_plan(args):
    import datetime as dt
    import hashlib

    src = Path(args.file)
    rows = [r for r in csv.reader(src.open(encoding="utf-8", newline=""), delimiter="\t") if any(c.strip() for c in r)]
    exam = dt.date.fromisoformat(args.exam_date)
    start = dt.date.fromisoformat(args.start) if args.start else dt.date.today()
    skip = {d.strip() for d in (args.skip or "").split(",") if d.strip()}
    problems, sessions, refs = [], [], []
    for i, r in enumerate(rows, 1):
        try:
            day, minutes, task, cites = dt.date.fromisoformat(r[0].strip()), int(r[1]), r[2].strip(), r[3].strip()
            assert minutes > 0 and task
        except Exception:
            problems.append(f"row {i} is not date<TAB>minutes<TAB>task<TAB>sources")
            continue
        if not (start <= day <= exam):
            problems.append(f"row {i}: {day} is outside {start} .. {exam}")
        if day.isoformat() in skip:
            problems.append(f"row {i}: {day} is a day the student cannot study")
        sessions.append((day, minutes, task, cites))
        refs += [x for x in re.split(r"\s*[;,、]\s*", cites) if x]
    ok = check_refs(refs, load_manifest(src.parent))
    per_day = {}
    for day, minutes, _, _ in sessions:
        per_day[day] = per_day.get(day, 0) + minutes
    heavy = [f"{d} ({m} min)" for d, m in sorted(per_day.items()) if m > args.max_minutes]
    if heavy:
        problems.append(f"over {args.max_minutes} min on: {', '.join(heavy)}")
    if sessions and sorted(sessions, key=lambda s: s[0]) != sessions:
        problems.append("rows are not in date order")
    if problems or not sessions:
        print("PLAN: FAIL - " + ("; ".join(problems[:6]) or "no sessions"))
        sys.exit(1)

    zh = is_cjk(" ".join(s[2] for s in sessions))
    md = [f"# {'复习计划' if zh else 'Study plan'} · {'考试' if zh else 'exam'} {exam}", ""]
    ics = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//cram-anything//plan//EN"]
    for day in sorted(per_day):
        left = (exam - day).days
        md.append(f"## {day} · {f'距考试 {left} 天' if zh else f'T-{left}'} · {per_day[day]} min")
        for d, minutes, task, cites in sessions:
            if d != day:
                continue
            md.append(f"- [ ] {task} ({minutes} min) [{cites}]")
            uid = hashlib.sha1(f"{d}{task}".encode()).hexdigest()[:16]
            esc = lambda s: re.sub(r"([\\,;])", r"\\\1", s)
            ics += ["BEGIN:VEVENT", f"UID:{uid}@cram-anything", f"DTSTAMP:{start:%Y%m%d}T000000Z",
                    f"DTSTART;VALUE=DATE:{d:%Y%m%d}", f"DTEND;VALUE=DATE:{d + dt.timedelta(days=1):%Y%m%d}",
                    f"SUMMARY:{esc(task)} ({minutes} min)", f"DESCRIPTION:{esc(cites)}", "END:VEVENT"]
        md.append("")
    ics.append("END:VCALENDAR")
    src.with_suffix(".md").write_text("\n".join(md), encoding="utf-8")
    src.with_suffix(".ics").write_text("\r\n".join(ics) + "\r\n", encoding="utf-8")
    total = sum(per_day.values())
    print(f"PLAN: OK - {len(sessions)} sessions on {len(per_day)} days, {total / 60:.1f} h in total, heaviest day {max(per_day.values())} min")
    print("FILES:", src.with_suffix(".md"), src.with_suffix(".ics"))
    sys.exit(0 if ok else 1)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("cheatsheet")
    c.add_argument("file")
    c.add_argument("--pages", type=int, default=2, help="page limit (2 = one sheet, both sides)")
    c.add_argument("--max-size", type=float, default=MAX_SIZE, help="largest font size to try, in pt")
    c.add_argument("--theme", choices=["classic", "pastel", "dark"], help="colour theme; overrides the one in the file")
    c.set_defaults(fn=cmd_cheatsheet)
    e = sub.add_parser("exam")
    e.add_argument("file")
    e.set_defaults(fn=cmd_exam)
    k = sub.add_parser("cards")
    k.add_argument("file")
    k.set_defaults(fn=cmd_cards)
    n = sub.add_parser("notes")
    n.add_argument("file")
    n.set_defaults(fn=cmd_notes)
    m = sub.add_parser("map")
    m.add_argument("file")
    m.set_defaults(fn=cmd_map)
    pl = sub.add_parser("plan")
    pl.add_argument("file")
    pl.add_argument("--exam-date", required=True, help="YYYY-MM-DD")
    pl.add_argument("--start", help="first study day, default today")
    pl.add_argument("--skip", help="comma-separated dates with no study, e.g. 2026-12-12,2026-12-13")
    pl.add_argument("--max-minutes", type=int, default=300, help="most study minutes allowed on one day")
    pl.set_defaults(fn=cmd_plan)
    args = ap.parse_args()
    if not Path(args.file).exists():
        sys.exit(f"{args.file} not found. Run this from the folder that holds cram_out/, or give the full path.")
    args.fn(args)


if __name__ == "__main__":
    main()
