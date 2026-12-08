"""Figure for the oral-exam section of the README: an excerpt of the exam and its report.

The dialogue and the marks come from a mock oral exam on MIT 6.006 lecture 5 run in a real
Claude Code session on 2026-12-07 (typed answers; shortened, English translated from Chinese).

Usage: python docs/img/src/make_oral.py   (fonts: CRAM_FONTS or .fonts)
"""
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
FONTS = Path(os.environ.get("CRAM_FONTS", ROOT / ".fonts"))
W, H = 1240, 600
BG, PANEL, CARD = "#0f172a", "#1e293b", "#f8fafc"
EXAM, STUD, DIM, CITE, INK, MUTE = "#e2e8f0", "#86efac", "#64748b", "#a5b4fc", "#0f172a", "#64748b"


def font(size, bold=False):
    return ImageFont.truetype(str(FONTS / ("NotoSansSC-Bold.otf" if bold else "NotoSansSC-Regular.otf")), size)


TEXT = {
    "en": {
        "title": "Mock oral exam · Lecture 5 · exam mode",
        "who": ("EXAMINER", "YOU"),
        "talk": [
            (0, "Where does the Ω(n log n) lower bound for comparison sorts come from? What does the decision tree do in the argument?"),
            (1, "Any comparison sort is a decision tree. Each comparison is a node, each leaf an output order. There are n! orders, so at least n! leaves."),
            (0, "Thank you. Finish the thought: how do the leaves give a bound on the running time? And why does it matter that the tree is binary?"),
            (1, "The height is at least log(n!). Why that is n log n, I do not remember. Can I have a hint?"),
            (0, "No hints during the exam. Let us move on; you will get this point in the feedback."),
        ],
        "voice": "Answer by voice: app dictation · microphone · voice memo",
        "report": "Oral exam report", "grade": "C", "pct": "71%", "sub": "2 questions · L5",
        "rows": [("Accuracy", 3.0, "matches the course pages"), ("Depth", 2.5, "holds up under follow-ups"), ("Clarity", 3.0, "structure and terms")],
        "lost": "Cost the most marks", "lost_text": "The step from log(n!) to n log n was missing.",
        "reread": "Reread", "page": "[L5 p2]",
    },
    "zh": {
        "title": "模拟口试 · 第 5 讲 · 考试模式",
        "who": ("考官", "你"),
        "talk": [
            (0, "比较排序的 Ω(n log n) 下界是怎么推出来的？决策树在这里起了什么作用？"),
            (1, "任何比较排序都可以看成一棵决策树，每次比较是一个节点，叶子是输出的排列。一共有 n! 种排列，所以至少要 n! 个叶子。"),
            (0, "谢谢。请把话说完：从叶子数怎么得到运行时间的下界？这棵树是二叉的，这一点为什么重要？"),
            (1, "高度是 log(n!)。至于 log(n!) 为什么是 n log n，我不太记得了，能提示一下吗？"),
            (0, "口试中不能给提示。我们先往下走，这一题的要点放到最后的反馈里讲。"),
        ],
        "voice": "语音回答：应用听写 · 麦克风 · 语音备忘录",
        "report": "口试成绩单", "grade": "中等", "pct": "71%", "sub": "2 题 · L5",
        "rows": [("准确", 3.0, "和课件是否一致"), ("深度", 2.5, "追问后是否站得住"), ("表达", 3.0, "条理和术语")],
        "lost": "丢分最多", "lost_text": "从 log(n!) 到 n log n 的那一步没有推出来。",
        "reread": "重读", "page": "[L5 p2]",
    },
}


def tokens(text):
    out, word = [], ""
    for ch in text:
        if ch == " " or ord(ch) > 0x2E7F:
            if word:
                out.append(word)
                word = ""
            out.append(ch)
        else:
            word += ch
    if word:
        out.append(word)
    return out


def wrap(text, f, width):
    rows, cur = [], ""
    for tok in tokens(text):
        if f.getlength(cur + tok) > width and cur.strip():
            rows.append(cur.rstrip())
            cur = "" if tok == " " else tok
        else:
            cur += tok
    if cur.strip():
        rows.append(cur.rstrip())
    return rows


def mic(d, x, y, c):
    d.rounded_rectangle((x + 5, y, x + 13, y + 14), 4, fill=c)
    d.arc((x, y + 4, x + 18, y + 20), 0, 180, fill=c, width=2)
    d.line((x + 9, y + 20, x + 9, y + 25), fill=c, width=2)
    d.line((x + 3, y + 25, x + 15, y + 25), fill=c, width=2)


def build(lang):
    t = TEXT[lang]
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    # left: the exam
    L = (16, 16, 760, H - 16)
    d.rounded_rectangle(L, 16, fill=PANEL)
    for i, c in enumerate(("#f87171", "#fbbf24", "#34d399")):
        d.ellipse((36 + 22 * i, 32, 48 + 22 * i, 44), fill=c)
    d.text(((L[0] + L[2]) / 2, 38), t["title"], font=font(15, True), fill=DIM, anchor="mm")
    y, f, fb = 70, font(18), font(18, True)
    for who, text in t["talk"]:
        d.text((40, y), t["who"][who], font=font(12, True), fill=CITE if who == 0 else STUD)
        y += 19
        for row in wrap(text, fb if who else f, L[2] - 40 - 44):
            d.text((40, y), row, font=fb if who else f, fill=STUD if who else EXAM)
            y += 26
        y += 12
    d.line((40, H - 66, L[2] - 24, H - 66), fill="#334155")
    mic(d, 42, H - 54, STUD)
    d.text((72, H - 42), t["voice"], font=font(15, True), fill=STUD, anchor="lm")
    # right: the report
    R = (784, 16, W - 16, H - 16)
    d.rounded_rectangle(R, 16, fill=CARD)
    x0 = R[0] + 30
    d.text((x0, 40), t["report"].upper(), font=font(14, True), fill="#6366f1")
    d.text((x0, 62), t["grade"], font=font(54, True), fill=INK)
    gw = font(54, True).getlength(t["grade"])
    d.text((x0 + gw + 16, 84), t["pct"], font=font(26, True), fill="#6366f1")
    d.text((x0 + gw + 16, 120), t["sub"], font=font(14), fill=MUTE)
    y = 172
    for name, val, what in t["rows"]:
        d.text((x0, y), name, font=font(17, True), fill=INK)
        d.text((R[2] - 30, y), f"{val:.1f} / 4", font=font(17, True), fill=INK, anchor="ra")
        bar = (x0, y + 30, R[2] - 30, y + 40)
        d.rounded_rectangle(bar, 5, fill="#e2e8f0")
        d.rounded_rectangle((bar[0], bar[1], bar[0] + (bar[2] - bar[0]) * val / 4, bar[3]), 5, fill="#6366f1" if val >= 3 else "#f59e0b")
        d.text((x0, y + 46), what, font=font(13), fill=MUTE)
        y += 86
    d.line((x0, y + 2, R[2] - 30, y + 2), fill="#e2e8f0")
    y += 16
    d.text((x0, y), t["lost"].upper(), font=font(12, True), fill="#b45309")
    y += 20
    for row in wrap(t["lost_text"], font(15), R[2] - R[0] - 60):
        d.text((x0, y), row, font=font(15), fill=INK)
        y += 22
    y += 8
    d.text((x0, y), t["reread"].upper(), font=font(12, True), fill="#b45309")
    d.text((x0 + font(12, True).getlength(t["reread"].upper()) + 12, y - 4), t["page"], font=font(16, True), fill="#6366f1")
    out = ROOT / "docs" / "img" / f"oral_{lang}.png"
    im.save(out, optimize=True)
    print(out, f"{out.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    for lang in ("en", "zh"):
        build(lang)
