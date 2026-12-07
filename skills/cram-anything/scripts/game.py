#!/usr/bin/env python3
"""Boss battle: the quiz as a game. Each lecture is a boss; the script keeps
the score so nobody has to trust anybody's arithmetic.

  python game.py start --out cram_out                      # one boss per lecture
  python game.py start --out cram_out --bosses L2,L3       # only these
  python game.py start --out cram_out --names "L3=The Sorting Hydra;L5=Lord of Linear Time"
  python game.py hit   --out cram_out --boss L3 --q "..." --result right|partial|wrong --src "L3 p4" --note "..."
  python game.py status --out cram_out
  python game.py card  --out cram_out                      # battle_card.png to share

Rules: a boss has 100 HP. Right answer = 34 damage, partial = 17, wrong = you
lose a heart (5 hearts). Three right in a row is a combo: every further right
answer is a critical hit for 50. Each answer is also logged to progress.jsonl,
so mistakes made in battle land in the mistake log.
"""
import argparse
import datetime as dt
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import track  # noqa: E402

HEARTS, BOSS_HP = 5, 100
RANKS = [(0, "Lecture Tourist", "课堂游客"), (150, "Cram Apprentice", "抱佛脚学徒"), (400, "Night-Before Knight", "考前骑士"),
         (700, "Curve Wrecker", "卷王"), (1000, "Final Boss", "考神")]


def state_path(out: Path):
    return out / "battle.json"


def load(out: Path):
    if not state_path(out).exists():
        sys.exit("GAME: no battle yet. Run: game.py start --out " + str(out))
    return json.loads(state_path(out).read_text(encoding="utf-8"))


def save(out: Path, st):
    state_path(out).write_text(json.dumps(st, ensure_ascii=False, indent=1), encoding="utf-8")


def boss_name(tag, info):
    if info.get("sections"):
        return info["sections"][0]
    return Path(info["file"]).stem


ACC_CAP = [(0.85, 4), (0.70, 3), (0.50, 2), (0.0, 1)]  # accuracy needed for each top rank


def rank(st, zh):
    """Rank from XP, capped by accuracy: beating many bosses on lucky guesses does not make a Final Boss."""
    idx = max(i for i, r in enumerate(RANKS) if st["xp"] >= r[0])
    n = len(st["log"])
    if n:
        acc = sum(1 for h in st["log"] if h["result"] == "right") / n
        idx = min(idx, next(cap for need, cap in ACC_CAP if acc >= need))
    return RANKS[idx][2 if zh else 1]


def is_zh(st):
    if st.get("lang") in ("zh", "en"):
        return st["lang"] == "zh"
    text = " ".join(b["name"] for b in st["bosses"].values()) + " ".join(h["q"] for h in st["log"])
    return sum(1 for ch in text if "一" <= ch <= "鿿") > 0.15 * max(len(text), 1)


def line(st):
    zh = is_zh(st)
    alive = [t for t, b in st["bosses"].items() if b["hp"] > 0]
    hearts = "♥" * st["hearts"] + "♡" * (HEARTS - st["hearts"])
    bosses = " · ".join(f"{t} {'✔' if b['hp'] <= 0 else str(b['hp']) + '/' + str(BOSS_HP)}" for t, b in st["bosses"].items())
    print(f"BATTLE: {hearts} · combo {st['combo']} · XP {st['xp']} · {rank(st, zh)}")
    print(f"BOSSES: {bosses}")
    if st["hearts"] <= 0:
        print("RESULT: DEFEAT - out of hearts. Run `game.py card`, then offer a re-drill of the mistakes and a rematch.")
    elif not alive:
        print("RESULT: VICTORY - every boss is down. Run `game.py card` and show the card.")
    else:
        print(f"NEXT: ask one question from {alive[0]} (or let the student pick among {', '.join(alive)}).")


def cmd_start(args):
    out = Path(args.out)
    manifest = track.manifest_of(out)
    tags = [t.strip() for t in args.bosses.split(",")] if args.bosses else sorted(manifest, key=lambda t: int(t[1:]))
    unknown = [t for t in tags if t not in manifest]
    if unknown:
        sys.exit(f"GAME: FAIL - no such lecture: {unknown}")
    names = dict(pair.split("=", 1) for pair in args.names.split(";") if "=" in pair) if args.names else {}
    names = {k.strip(): v.strip() for k, v in names.items()}
    st = {"started": dt.datetime.now().isoformat(timespec="seconds"), "hearts": HEARTS, "combo": 0, "best_combo": 0, "xp": 0,
          "bosses": {t: {"name": names.get(t) or boss_name(t, manifest[t]), "hp": BOSS_HP} for t in tags}, "log": []}
    if args.lang:
        st["lang"] = args.lang
    save(out, st)
    print(f"GAME: OK - battle started against {len(tags)} bosses")
    line(st)


def cmd_hit(args):
    out = Path(args.out)
    st = load(out)
    if st["hearts"] <= 0:
        sys.exit("GAME: the battle is over (defeat). Start a new one with game.py start.")
    if args.boss not in st["bosses"]:
        sys.exit(f"GAME: FAIL - {args.boss} is not a boss in this battle: {list(st['bosses'])}")
    boss = st["bosses"][args.boss]
    if boss["hp"] <= 0:
        sys.exit(f"GAME: FAIL - {args.boss} is already defeated. Pick another boss.")
    refs = track.parse_refs(args.src, track.manifest_of(out))
    if refs[0].split()[0] != args.boss:
        sys.exit(f"GAME: FAIL - a question against {args.boss} must cite a page of {args.boss} first, got {refs}")
    if args.result not in track.SCORE:
        sys.exit("GAME: FAIL - result must be right, partial or wrong.")
    dmg, crit = 0, False
    if args.result == "right":
        st["combo"] += 1
        crit = st["combo"] > 3
        dmg = 50 if crit else 34
        st["xp"] += dmg
    elif args.result == "partial":
        st["combo"] = 0
        dmg = 17
        st["xp"] += dmg
    else:
        st["combo"] = 0
        st["hearts"] -= 1
    st["best_combo"] = max(st["best_combo"], st["combo"])
    boss["hp"] = max(boss["hp"] - dmg, 0)
    healed = False
    if boss["hp"] == 0 and dmg:
        st["xp"] += 100
        healed = st["hearts"] < HEARTS
        st["hearts"] = min(st["hearts"] + 1, HEARTS)
    st["log"].append({"boss": args.boss, "q": args.q, "result": args.result, "src": refs, "dmg": dmg, "crit": crit})
    save(out, st)
    track.append(out, [track.entry(args.q, args.result, refs, args.note, "battle")])
    what = {"right": f"{'CRITICAL ' if crit else ''}HIT -{dmg}", "partial": f"GLANCING HIT -{dmg}", "wrong": "MISS - you lose a heart"}[args.result]
    print(f"TURN: {what}" + (f" · {args.boss} DEFEATED +100 XP" + (" · +1 heart" if healed else "") if boss["hp"] == 0 and dmg else ""))
    if args.result != "right":
        print(f"TELL: the correct point in one line, and the page to reread ({', '.join(refs)}).")
    line(st)


def cmd_status(args):
    line(load(Path(args.out)))


def cmd_card(args):
    try:
        import typst
    except ImportError:
        sys.exit("GAME: FAIL - the card needs the typst package. Run: pip install typst")

    out = Path(args.out)
    st = load(out)
    zh = is_zh(st)
    n = len(st["log"])
    right = sum(1 for h in st["log"] if h["result"] == "right")
    acc = right / n if n else 0
    down = sum(1 for b in st["bosses"].values() if b["hp"] <= 0)
    won, lost = down == len(st["bosses"]), st["hearts"] <= 0
    verdict = ("胜利" if won else "战败" if lost else "战斗中") if zh else ("VICTORY" if won else "DEFEAT" if lost else "IN BATTLE")
    vcol = "#10b981" if won else "#ef4444" if lost else "#f59e0b"
    T = (lambda a, b: b) if zh else (lambda a, b: a)
    esc = lambda s: s.replace("\\", "\\\\").replace('"', '\\"')
    rows = []
    for t, b in st["bosses"].items():
        pct = b["hp"] / BOSS_HP
        bar = (f'box(width: 150pt, height: 9pt, radius: 4.5pt, fill: rgb("#1e293b"), align(left, box(width: {150 * pct:.1f}pt, height: 9pt, radius: 4.5pt, fill: rgb("#ef4444"))))'
               if pct > 0 else 'box(width: 150pt, height: 9pt, radius: 4.5pt, fill: rgb("#065f46"))')
        name = esc(b["name"])[:38]
        mark = f'text(fill: rgb("#34d399"), weight: "bold")[{T("DOWN", "已击败")}]' if b["hp"] <= 0 else f'text(fill: rgb("#fca5a5"))[{b["hp"]} HP]'
        rows.append(f'[#text(fill: rgb("#93c5fd"), weight: "bold")[{t}] #h(4pt) #text("{name}")], {bar}, {mark},')
    misses = [h for h in st["log"] if h["result"] != "right"]
    weak = ", ".join(dict.fromkeys(r for h in misses for r in h["src"])) or T("none", "无")
    hearts = "♥" * max(st["hearts"], 0) + "♡" * (HEARTS - max(st["hearts"], 0))
    stat = lambda v, l: f'box(width: 108pt, align(center)[#text(size: 24pt, weight: "bold", fill: white)[{v}] \\ #text(size: 9.5pt, fill: rgb("#94a3b8"))[{l}]])'
    src = f'''
#set page(width: 520pt, height: auto, margin: 26pt, fill: gradient.linear(rgb("#0b1026"), rgb("#1e1b4b"), rgb("#3b0764"), angle: 60deg))
#set text(font: ("Noto Sans SC", "Noto Sans CJK SC", "PingFang SC", "Microsoft YaHei", "DejaVu Sans", "Droid Sans Fallback"), fill: rgb("#e2e8f0"), size: 11pt, lang: "{'zh' if zh else 'en'}")
#grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
  [#text(size: 11pt, fill: rgb("#a5b4fc"), weight: "bold")[{T("BOSS BATTLE REPORT", "Boss 战 · 战报")}] \\ #text(size: 27pt, weight: "bold", fill: white)[{rank(st, zh)}]],
  box(fill: rgb("{vcol}"), radius: 8pt, inset: (x: 12pt, y: 7pt), text(fill: white, weight: "bold", size: 15pt)[{verdict}]))
#v(8pt)
#box(width: 100%, radius: 10pt, fill: rgb(255, 255, 255, 16), inset: 12pt, grid(columns: 4, {stat(st["xp"], "XP")}, {stat(f"{acc:.0%}", T("accuracy", "正确率"))}, {stat(st["best_combo"], T("best combo", "最高连击"))}, {stat(f"{down}/{len(st['bosses'])}", T("bosses down", "击败 Boss"))}))
#v(6pt)
#text(size: 15pt, fill: rgb("#f87171"))[{hearts}] #h(8pt) #text(size: 10pt, fill: rgb("#94a3b8"))[{n} {T("questions", "题")} · {dt.date.today()}]
#v(4pt)
#grid(columns: (1fr, auto, 52pt), row-gutter: 9pt, column-gutter: 10pt, align: (left + horizon, left + horizon, right + horizon),
  {" ".join(rows)}
)
#v(6pt)
#box(width: 100%, radius: 8pt, fill: rgb(255, 255, 255, 16), inset: 9pt)[#text(size: 9.5pt, fill: rgb("#fbbf24"), weight: "bold")[{T("REREAD BEFORE THE REMATCH", "重赛前回看")}] \\ #text(size: 10pt)[{weak}]]
#v(4pt)
#align(center, text(size: 8.5pt, fill: rgb("#64748b"))[github.com/EvenEureka/cram-anything])
'''
    typ = out / "battle_card.typ"
    typ.write_text(src, encoding="utf-8")
    png = out / "battle_card.png"
    fonts = [d for d in os.environ.get("CRAM_FONTS", "").split(os.pathsep) if d]
    typst.compile(str(typ), output=str(png), root=str(out), format="png", ppi=200, font_paths=fonts)
    typ.unlink()
    print(f"CARD: {png}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("start"); s.add_argument("--out", default="cram_out"); s.add_argument("--bosses"); s.add_argument("--names", help='boss names: "L3=Name;L5=Name"'); s.add_argument("--lang", choices=["zh", "en"], help="language of the status lines and the card (default: guessed from boss names)"); s.set_defaults(fn=cmd_start)
    h = sub.add_parser("hit"); h.add_argument("--out", default="cram_out"); h.add_argument("--boss", required=True)
    h.add_argument("--q", required=True); h.add_argument("--result", required=True); h.add_argument("--src", required=True)
    h.add_argument("--note", default=""); h.set_defaults(fn=cmd_hit)
    t = sub.add_parser("status"); t.add_argument("--out", default="cram_out"); t.set_defaults(fn=cmd_status)
    c = sub.add_parser("card"); c.add_argument("--out", default="cram_out"); c.set_defaults(fn=cmd_card)
    args = ap.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
