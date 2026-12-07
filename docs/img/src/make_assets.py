#!/usr/bin/env python3
"""Rebuild the README images from the example outputs.

  CRAM_FONTS=/path/to/fonts python docs/img/src/make_assets.py

Needs the examples built (PDFs present) and typst + pymupdf installed.
"""
import os
import shutil
import tempfile
from pathlib import Path

import pymupdf
import typst

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "docs" / "img"
WORK = Path(tempfile.mkdtemp(prefix="cram_assets_"))
FONTS = [d for d in os.environ.get("CRAM_FONTS", "").split(os.pathsep) if d]
EX = {"en": ROOT / "examples" / "mit6006" / "cram_out", "zh": ROOT / "examples" / "happy-llm" / "cram_out"}
FONT = '("Libertinus Serif", "Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei", "Droid Sans Fallback")'
SANS = '("Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei", "DejaVu Sans", "Droid Sans Fallback")'


def shot(pdf: Path, name: str, page=0, clip_ratio=None, dpi=150, window=None):
    """Render one page to WORK/name. clip_ratio keeps the top part (height = width * ratio);
    window=(x0, y0, x1) as page fractions keeps a 4:3 region starting there."""
    with pymupdf.open(pdf) as doc:
        p = doc[page]
        r = p.rect
        clip = r
        if window:
            x0, y0, x1 = window
            clip = pymupdf.Rect(x0 * r.width, y0 * r.height, x1 * r.width, y0 * r.height + (x1 - x0) * r.width * 0.75)
        elif clip_ratio:
            clip = pymupdf.Rect(0, 0, r.width, min(r.height, r.width * clip_ratio))
        pix = p.get_pixmap(dpi=dpi, clip=clip)
        pix.save(WORK / name)
        return pix.width / pix.height


def render(name: str, source: str, ppi=144):
    src = WORK / (name + ".typ")
    src.write_text(source, encoding="utf-8")
    typst.compile(str(src), output=str(OUT / (name + ".png")), root=str(WORK), format="png", ppi=ppi, font_paths=FONTS)
    print("wrote", OUT / (name + ".png"))


def md_page(lang: str, md_name: str, out_name: str):
    """plan.md / mistakes.md have no PDF: typeset them with the notes layout for a screenshot."""
    import subprocess, sys
    d = WORK / f"md_{lang}" / "cram_out"
    d.mkdir(parents=True, exist_ok=True)
    if not (d / "sources").exists():
        shutil.copytree(EX[lang] / "sources", d / "sources")
        for t in (ROOT / "skills" / "cram-anything" / "templates").glob("*.typ"):
            shutil.copy(t, d)
    shutil.copy(EX[lang] / md_name, d / out_name)
    subprocess.run([sys.executable, "-I", str(ROOT / "skills/cram-anything/scripts/build.py"), "notes", str(d / out_name)],
                   capture_output=True, env={**os.environ})
    return d / out_name.replace(".md", ".pdf")


CHIPS = {
    "en": ["Cheatsheet", "Mock exam", "Flashcards", "Notes", "Mind map", "Study plan", "Grading", "Mistake log", "Quiz", "Tutor"],
    "zh": ["小抄", "模拟卷", "闪卡", "笔记", "思维导图", "复习计划", "批改", "错题本", "抽问", "讲解"],
}
COLORS = ["#3b82f6", "#ef4444", "#10b981", "#f59e0b", "#8b5cf6", "#06b6d4", "#3b82f6", "#ef4444", "#10b981", "#f59e0b"]
TAG = {"en": "The exam-prep tutor that lives in your coding agent", "zh": "住在你编程智能体里的备考老师"}
SUB = {"en": "Your slides in. Everything you need for the exam out. Every line cited to the page.",
       "zh": "课件丢进来，考试要用的全都拿走。每一行都标出处。"}


def banner(lang):
    chips = " ".join(
        f'#box(fill: rgb("{c}"), radius: 10pt, inset: (x: 9pt, y: 4.5pt), text(fill: white, size: 11.5pt, weight: "bold")[{t}]) #h(2pt)'
        for t, c in zip(CHIPS[lang], COLORS))
    render(f"banner_{lang}", f'''
#set page(width: 960pt, height: 212pt, margin: 0pt, fill: gradient.linear(rgb("#0b1026"), rgb("#1e1b4b"), rgb("#312e81"), angle: 25deg))
#set text(font: {SANS}, fill: white)
#place(top + right, dx: 60pt, dy: -90pt, circle(radius: 190pt, fill: rgb(99, 102, 241, 40)))
#place(bottom + right, dx: -120pt, dy: 120pt, circle(radius: 130pt, fill: rgb(236, 72, 153, 35)))
#place(top + left, dx: 56pt, dy: 30pt, stack(dir: ttb, spacing: 15pt,
  text(size: 58pt, weight: "bold")[Cram#text(fill: rgb("#a5b4fc"))[-]Anything],
  text(size: 21pt, weight: "bold", fill: rgb("#c7d2fe"))[{TAG[lang]}],
  text(size: 13.5pt, fill: rgb("#cbd5e1"))[{SUB[lang]}],
  v(6pt),
  [{chips}],
))
''')


def card(img, w, ratio, dx, dy, rot):
    h = w / ratio
    return f'''
#place(top + left, dx: {dx + 5}pt, dy: {dy + 7}pt, rotate({rot}deg, box(width: {w}pt, height: {h}pt, radius: 6pt, fill: rgb(15, 23, 42, 45))))
#place(top + left, dx: {dx}pt, dy: {dy}pt, rotate({rot}deg, box(width: {w}pt, height: {h}pt, radius: 6pt, clip: true, stroke: 0.7pt + rgb("#94a3b8"), fill: white, image("{img}", width: {w}pt))))'''


LABELS = {
    "en": ("Cheatsheet: fills exactly the pages you are allowed", "Mind map", "Answer key: every answer names the page to reread"),
    "zh": ("小抄：正好填满允许的页数", "思维导图", "答案：每题标出该回看哪一页"),
}


def hero(lang):
    ex = EX[lang]
    r1 = shot(ex / "cheatsheet.pdf", f"h_sheet_{lang}.png", dpi=170)
    r2 = shot(ex / "map.pdf", f"h_map_{lang}.png", dpi=150)
    r3 = shot(ex / "exam_answers.pdf", f"h_exam_{lang}.png", clip_ratio=0.80, dpi=150)
    a, b, c = LABELS[lang]
    label = lambda t, dx, dy, col: f'#place(top + left, dx: {dx}pt, dy: {dy}pt, box(fill: rgb("{col}"), radius: 9pt, inset: (x: 9pt, y: 4.5pt), text(fill: white, size: 11pt, weight: "bold", font: {SANS})[{t}]))'
    render(f"hero_{lang}", f'''
#set page(width: 960pt, height: 560pt, margin: 0pt, fill: gradient.linear(rgb("#eef2ff"), rgb("#fdf2f8"), rgb("#ecfeff"), angle: 30deg))
{card(f"h_sheet_{lang}.png", 620, r1, 28, 54, -2)}
{card(f"h_map_{lang}.png", 330, r2, 610, 22, 3)}
{card(f"h_exam_{lang}.png", 350, r3, 590, 300 if lang == "en" else 318, -2.5)}
{label(a, 40, 22, "#1d4ed8")}
{label(b, 842 if lang == "en" else 852, 10, "#047857")}
{label(c, 520 if lang == "en" else 640, 530, "#b45309")}
''', ppi=160)


TILES = [("cheatsheet", "cheatsheet.pdf", None), ("exam", "exam_answers.pdf", (0.07, 0.03, 0.93)), ("notes", "notes.pdf", (0.07, 0.03, 0.93)),
         ("map", "map.pdf", None), ("plan", "plan.md", (0.08, 0.04, 0.80)), ("mistakes", "mistakes.md", (0.08, 0.05, 0.70))]


def tiles(lang):
    for name, file, window in TILES:
        pdf = md_page(lang, file, f"{name}view.md") if file.endswith(".md") else EX[lang] / file
        r = shot(pdf, f"t_{name}_{lang}.png", dpi=170, window=window)
        w, h = 480, 360
        iw = w - 24 if r >= (w - 24) / (h - 24) else (h - 24) * r
        render(f"tile_{name}_{lang}", f'''
#set page(width: {w}pt, height: {h}pt, margin: 0pt, fill: rgb("#f1f5f9"))
#align(center + horizon, box(stroke: 0.6pt + rgb("#cbd5e1"), fill: white, clip: true, radius: 4pt, image("t_{name}_{lang}.png", width: {iw}pt)))
''', ppi=110)


def fun(lang):
    """Tiles for the fun modes: battle card (already a PNG), panic sheet, dark theme."""
    ex = EX[lang]
    shutil.copy(ex / "battle_card.png", WORK / f"t_battle_{lang}.png")
    pix = pymupdf.Pixmap(str(ex / "battle_card.png"))
    ratios = {"battle": pix.width / pix.height,
              "panic": shot(ex / "panic.pdf", f"t_panic_{lang}.png", dpi=170, window=(0.03, 0.02, 0.97)),
              "dark": shot(ex / "sheet_dark.pdf", f"t_dark_{lang}.png", dpi=170)}
    for name, r in ratios.items():
        w, h = 480, 360
        iw = w - 24 if r >= (w - 24) / (h - 24) else (h - 24) * r
        bg = "#0f172a" if name != "panic" else "#f1f5f9"
        render(f"tile_{name}_{lang}", f'''
#set page(width: {w}pt, height: {h}pt, margin: 0pt, fill: rgb("{bg}"))
#align(center + horizon, box(stroke: 0.6pt + rgb("#475569"), clip: true, radius: 4pt, image("t_{name}_{lang}.png", width: {iw}pt)))
''', ppi=110)


STEPS = {
    "en": [("Your materials", "PDF · PPTX · Markdown", "plain"), ("extract.py", "every page tagged\\ `L3 p2`", "script"),
           ("Your agent", "reads everything,\\ writes each output", "agent"), ("build.py", "citations · coverage\\ page fit · answers", "script"),
           ("You get", "cheatsheet · exam · cards\\ notes · map · plan", "out")],
    "zh": [("你的课件", "PDF · PPTX · Markdown", "plain"), ("extract.py", "每一页打上标记\\ `L3 p2`", "script"),
           ("你的智能体", "通读全部材料，\\ 写出每种产出", "agent"), ("build.py", "引用 · 覆盖\\ 版面 · 答案", "script"),
           ("你拿到", "小抄 · 试卷 · 闪卡\\ 笔记 · 导图 · 计划", "out")],
}
LOOP = {"en": ("track.py", "logs every answer, finds your weak pages", "not OK: the agent edits and rebuilds", "mistake log → re-drill sheet → adjusted plan"),
        "zh": ("track.py", "记录每次作答，找出薄弱页", "没通过：智能体修改后重新构建", "错题本 → 重练卷 → 调整后的计划")}
STYLE = {"plain": ("#ffffff", "#94a3b8", "#0f172a"), "script": ("#eff6ff", "#3b82f6", "#1e3a8a"),
         "agent": ("#4f46e5", "#4f46e5", "#ffffff"), "out": ("#ecfdf5", "#10b981", "#064e3b")}


def pipeline(lang):
    boxes = []
    for i, (title, body, kind) in enumerate(STEPS[lang]):
        fill, stroke, fg = STYLE[kind]
        x = 20 + i * 188
        boxes.append(f'''#place(top + left, dx: {x}pt, dy: 46pt, box(width: 160pt, height: 92pt, radius: 10pt, fill: rgb("{fill}"), stroke: 1.2pt + rgb("{stroke}"), inset: 9pt,
  align(center + horizon, text(fill: rgb("{fg}"))[#text(size: 14pt, weight: "bold")[{title}] \\ #v(-4pt) #text(size: 10pt)[{body}]])))''')
        if i < 4:
            boxes.append(f'#place(top + left, dx: {x + 163}pt, dy: 80pt, text(size: 20pt, fill: rgb("#64748b"))[→])')
    t, d, retry, chain = LOOP[lang]
    render(f"pipeline_{lang}", f'''
#set page(width: 960pt, height: 250pt, margin: 0pt, fill: white)
#set text(font: {SANS})
{chr(10).join(boxes)}
#place(top + left, dx: 396pt, dy: 14pt, box(width: 348pt, align(center, text(size: 10pt, fill: rgb("#b91c1c"))[↺ #h(2pt) {retry}])))
#place(top + left, dx: 396pt, dy: 30pt, line(length: 348pt, stroke: (paint: rgb("#fca5a5"), thickness: 1pt, dash: "dashed")))
#place(top + left, dx: 208pt, dy: 168pt, box(width: 536pt, height: 62pt, radius: 10pt, fill: rgb("#fff7ed"), stroke: 1.2pt + rgb("#f59e0b"), inset: 8pt,
  align(center + horizon, text(fill: rgb("#7c2d12"))[#text(size: 13pt, weight: "bold")[{t}] #h(6pt) #text(size: 10.5pt)[{d}] \\ #v(-4pt) #text(size: 10.5pt, weight: "bold")[{chain}]])))
#place(top + left, dx: 468pt, dy: 141pt, text(size: 16pt, fill: rgb("#64748b"))[↕])
''')


if __name__ == "__main__":
    import sys
    only = sys.argv[1:] or ["banner", "hero", "tiles", "pipeline", "fun"]
    for lang in ("en", "zh"):
        for name in only:
            globals()[name](lang)
    shutil.rmtree(WORK, ignore_errors=True)
