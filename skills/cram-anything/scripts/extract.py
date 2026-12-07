#!/usr/bin/env python3
"""Extract course materials into page-tagged text the agent can cite.

Usage:  python extract.py <materials_dir_or_files...> [--out cram_out]

Every file gets a tag: the number in its filename (lecture11.pdf -> L11), or
L1, L2, ... in filename order when the names carry no usable number. Every page or
slide becomes a block headed `=== L3 p2 ===`. The tags are the only citation
format the build step accepts, so every line on the cheatsheet can be traced
back to a page the student can open.

Writes:
  <out>/sources/L<n>.txt      page-tagged text
  <out>/sources/manifest.json tag -> file, page count, pages with little text
  <out>/cram*.typ             layout library (copied from templates/)
"""
import argparse
import json
import re
import shutil
import sys
from pathlib import Path

SUPPORTED = {".pdf", ".pptx", ".md", ".txt"}
LOW_TEXT_CHARS = 80  # pages below this are probably figures or scans


CN_DIGITS = {c: i for i, c in enumerate("零一二三四五六七八九")} | {"〇": 0, "两": 2}


def cn_to_int(text: str) -> int:
    """Chinese numeral up to 999: 三 -> 3, 十二 -> 12, 二十一 -> 21, 一百零五 -> 105."""
    total, digit = 0, 0
    for ch in text:
        if ch in CN_DIGITS:
            digit = CN_DIGITS[ch]
        else:
            total += (digit or 1) * {"十": 10, "百": 100}[ch]
            digit = 0
    return total + digit


def arabic(name: str) -> str:
    """第三章 -> 第3章, so Chinese-numbered files sort and tag like lecture3.pdf."""
    return re.sub(r"第([零〇一二两三四五六七八九十百]+)", lambda m: f"第{cn_to_int(m.group(1))}", name)


def natural_key(p: Path):
    return [int(t) if t.isdigit() else t.lower() for t in re.split(r"(\d+)", arabic(p.name))]


def assign_tags(files):
    """lecture11.pdf -> L11 when every filename carries its own distinct number;
    otherwise number the files in order."""
    nums = [re.findall(r"\d+", arabic(f.stem)) for f in files]
    if all(nums):
        own = [int(n[-1]) for n in nums]
        if len(set(own)) == len(own) and max(own) < 1000:
            return [f"L{n}" for n in own]
    return [f"L{i}" for i in range(1, len(files) + 1)]


def pdf_pages(path: Path):
    import pymupdf

    with pymupdf.open(path) as doc:
        return [page.get_text().strip() for page in doc]


def pptx_pages(path: Path):
    from pptx import Presentation

    pages = []
    for slide in Presentation(str(path)).slides:
        lines = []
        for shape in slide.shapes:
            if shape.has_text_frame:
                lines += [p.text.strip() for p in shape.text_frame.paragraphs if p.text.strip()]
            if getattr(shape, "has_table", False) and shape.has_table:
                for row in shape.table.rows:
                    lines.append(" | ".join(c.text.strip() for c in row.cells))
        if slide.has_notes_slide and slide.notes_slide.notes_text_frame:
            notes = slide.notes_slide.notes_text_frame.text.strip()
            if notes:
                lines.append(f"[notes] {notes}")
        pages.append("\n".join(lines))
    return pages


MIN_SECTION_CHARS = 300  # shorter sections join the next one


def text_pages(path: Path):
    return [path.read_text(encoding="utf-8", errors="replace").strip()]


def markdown_pages(path: Path):
    """A Markdown file has no pages, so each section (heading of level 1-3)
    becomes one. A citation then points at a section the student can find."""
    sections, current, in_code = [], [], False
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        if line.lstrip().startswith("```"):
            in_code = not in_code
        if not in_code and re.match(r"#{1,3}\s", line) and len("\n".join(current).strip()) >= MIN_SECTION_CHARS:
            sections.append("\n".join(current).strip())
            current = []
        current.append(line)
    tail = "\n".join(current).strip()
    if tail:
        if sections and len(tail) < MIN_SECTION_CHARS:
            sections[-1] += "\n\n" + tail
        else:
            sections.append(tail)
    return sections or [""]


READERS = {".pdf": pdf_pages, ".pptx": pptx_pages, ".md": markdown_pages, ".txt": text_pages}


def collect(inputs):
    files = []
    for item in inputs:
        p = Path(item)
        if p.is_dir():
            files += [f for f in p.rglob("*") if f.suffix.lower() in SUPPORTED and not f.name.startswith(".")]
        elif p.suffix.lower() in SUPPORTED:
            files.append(p)
        else:
            print(f"skip (unsupported): {p}", file=sys.stderr)
    return sorted(set(files), key=natural_key)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("inputs", nargs="+")
    ap.add_argument("--out", default="cram_out")
    args = ap.parse_args()

    out = Path(args.out)
    files = [f for f in collect(args.inputs) if out.resolve() not in f.resolve().parents]
    if not files:
        sys.exit("No PDF / PPTX / MD / TXT files found.")

    src_dir = out / "sources"
    src_dir.mkdir(parents=True, exist_ok=True)
    manifest = {}
    print(f"{'tag':<5}{'pages':>6}{'chars':>9}  file")
    for tag, f in zip(assign_tags(files), files):
        try:
            pages = READERS[f.suffix.lower()](f)
        except Exception as e:  # one broken file must not stop the rest
            print(f"{tag:<5}  FAILED  {f.name}: {e}", file=sys.stderr)
            continue
        low = [n for n, t in enumerate(pages, 1) if len(t) < LOW_TEXT_CHARS]
        body = "\n\n".join(f"=== {tag} p{n} ===\n{t}" for n, t in enumerate(pages, 1))
        (src_dir / f"{tag}.txt").write_text(body + "\n", encoding="utf-8")
        manifest[tag] = {"file": str(f), "pages": len(pages), "low_text_pages": low}
        if f.suffix.lower() == ".md":  # section titles, so "L3 p5" can be found in the file
            manifest[tag]["sections"] = [t.splitlines()[0].lstrip("# ").strip() if t else "" for t in pages]
        print(f"{tag:<5}{len(pages):>6}{sum(map(len, pages)):>9}  {f.name}")
        if low and f.suffix.lower() == ".pdf":
            shown = ", ".join(map(str, low[:12])) + (" ..." if len(low) > 12 else "")
            print(f"       little text on p{shown}: look at these pages as images")

    (src_dir / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    tpl = Path(__file__).resolve().parent.parent / "templates"
    for name in sorted(f.name for f in tpl.glob("*.typ")):
        shutil.copy(tpl / name, out / name)
    print(f"\nWrote {len(manifest)} sources to {src_dir}/ and layout files to {out}/")


if __name__ == "__main__":
    main()
