#!/usr/bin/env python3
"""Oral exam: the agent is the examiner, this script keeps the marks and hears spoken answers.

  python oral.py start  --out cram_out --lectures L3,L5 --minutes 15 --lang en --feedback end|live
  python oral.py mode   --out cram_out --feedback live # switch mode during the exam
  python oral.py listen --out cram_out                 # record from the microphone until a pause, transcribe locally
  python oral.py listen --out cram_out --file a.m4a    # or transcribe a voice memo
  python oral.py mark   --out cram_out --q "..." --src "L3 p4" --accuracy 3 --depth 2 --clarity 4 --note "..."
  python oral.py report --out cram_out                 # writes oral_report.md

`listen` needs `pip install faster-whisper` (and `sounddevice` for the microphone). Speech is
transcribed on this machine; no audio leaves it and no API key is used.
"""
import argparse
import datetime as dt
import json
import re
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import track  # noqa: E402

CRITERIA = ("accuracy", "depth", "clarity")
GRADES = [(90, "A", "优秀"), (80, "B", "良好"), (70, "C", "中等"), (60, "D", "及格"), (0, "F", "不及格")]
FILLERS = {
    "en": ["um", "umm", "uh", "uhh", "er", "erm", "hmm", "like", "you know", "i mean", "basically", "sort of", "kind of", "actually"],
    "zh": ["嗯", "呃", "额", "那个", "就是说", "就是", "然后", "这个", "怎么说"],
}
PACE = {"en": (110, 175, "words/min"), "zh": (170, 290, "字/分钟")}  # comfortable range for an exam answer
# Whisper drops hesitations unless the prompt shows that this transcript keeps them.
PROMPT = {"en": "Umm, let me think. So, uh, like, it is, you know, basically...", "zh": "嗯，让我想一下。呃，那个，就是说，然后……"}


def state_path(out: Path):
    return out / "oral.json"


def load(out: Path):
    if not state_path(out).exists():
        sys.exit("ORAL: no exam yet. Run: oral.py start --out " + str(out))
    return json.loads(state_path(out).read_text(encoding="utf-8"))


def save(out: Path, st):
    state_path(out).write_text(json.dumps(st, ensure_ascii=False, indent=1), encoding="utf-8")


def is_cjk(text):
    return sum(1 for ch in text if "\u4e00" <= ch <= "\u9fff") > 0.3 * max(len(text.replace(" ", "")), 1)


def elapsed_min(st):
    return (dt.datetime.now() - dt.datetime.fromisoformat(st["started"])).total_seconds() / 60


def clock(st):
    used = elapsed_min(st)
    left = st["minutes"] - used
    n = len(st["items"])
    if left <= 0:
        return f"CLOCK: time is up ({used:.0f} of {st['minutes']} min, {n} questions marked). Close the exam and run oral.py report."
    return f"CLOCK: {used:.0f} of {st['minutes']} min used · {n} questions marked"


# ---------------------------------------------------------------- start

def cmd_start(args):
    out = Path(args.out)
    manifest = track.manifest_of(out)
    tags = [t.strip() for t in args.lectures.split(",")] if args.lectures else sorted(manifest, key=lambda t: int(t[1:]))
    unknown = [t for t in tags if t not in manifest]
    if unknown:
        sys.exit(f"ORAL: FAIL - no such lecture: {unknown}")
    st = {"started": dt.datetime.now().isoformat(timespec="seconds"), "minutes": args.minutes, "lang": args.lang,
          "lectures": tags, "feedback": args.feedback, "items": [], "heard": []}
    save(out, st)
    print(f"ORAL: OK - exam started on {', '.join(tags)} · {args.minutes} min")
    if args.feedback == "live":
        print("MODE: practice - feedback after every question.")
        print("NEXT: ask the first question and stop. Give the verdict only after the follow-ups, when you have marked the question.")
    else:
        print("MODE: exam - no hints and no verdicts until the exam is over.")
        print("NEXT: ask the first question and stop.")


def cmd_mode(args):
    out = Path(args.out)
    st = load(out)
    st["feedback"] = args.feedback
    save(out, st)
    if args.feedback == "live":
        print("MODE: practice - feedback after every question, from the next question you mark.")
    else:
        print("MODE: exam - no hints and no verdicts until the exam is over.")


# ---------------------------------------------------------------- listen

def record(path: Path, max_seconds, silence, device=None):
    """Record mono 16 kHz from the microphone until `silence` seconds of quiet after speech."""
    try:
        import numpy as np
        import sounddevice as sd
    except (ImportError, OSError) as e:
        sys.exit(f"ORAL: FAIL - cannot use the microphone ({e}). Run: pip install sounddevice numpy  "
                 "Or let the student dictate into the chat, or record a voice memo and pass it with --file.")
    import wave

    rate, block = 16000, 1600  # 0.1 s blocks
    chunks, quiet, spoke, noise = [], 0.0, False, None
    print(f"LISTENING: speak now. Stops after {silence:g} s of silence (limit {max_seconds} s).", file=sys.stderr, flush=True)
    try:
        with sd.InputStream(samplerate=rate, channels=1, dtype="int16", blocksize=block, device=device) as stream:
            t0 = time.time()
            while time.time() - t0 < max_seconds:
                data, _ = stream.read(block)
                chunks.append(data.copy())
                level = float(np.sqrt(np.mean(data.astype("float32") ** 2)))
                if noise is None or len(chunks) <= 3:  # first 0.3 s sets the room noise
                    noise = level if noise is None else max(noise, level)
                    continue
                if level > max(noise * 3, 300):
                    spoke, quiet = True, 0.0
                else:
                    quiet += block / rate
                if spoke and quiet >= silence:
                    break
                if not spoke and time.time() - t0 > 15:
                    break
    except Exception as e:  # no input device, permission denied, ...
        sys.exit(f"ORAL: FAIL - no microphone available ({e}). Let the student dictate into the chat, "
                 "or record a voice memo and pass it with --file.")
    if not spoke:
        sys.exit("ORAL: FAIL - heard nothing in 15 s. Check the microphone, or use dictation / --file.")
    audio = np.concatenate(chunks)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(audio.tobytes())
    return path


def load_audio(path: Path):
    """Decode any audio file to mono 16 kHz float32. Done here, not by faster-whisper, whose own
    decoder breaks with some PyAV versions."""
    import av  # installed with faster-whisper
    import numpy as np

    resampler = av.AudioResampler(format="s16", layout="mono", rate=16000)
    parts = []
    with av.open(str(path)) as container:
        for frame in container.decode(audio=0):
            for out in resampler.resample(frame):
                parts.append(out.to_ndarray().reshape(-1))
        for out in resampler.resample(None):  # flush
            parts.append(out.to_ndarray().reshape(-1))
    if not parts:
        sys.exit(f"ORAL: FAIL - no audio in {path}.")
    return np.concatenate(parts).astype("float32") / 32768.0


def count_fillers(text, lang):
    found = {}
    low = text.lower()
    for f in FILLERS[lang]:
        n = low.count(f) if lang == "zh" else len(re.findall(r"(?<![a-z])" + re.escape(f) + r"(?![a-z])", low))
        if lang == "zh" and f == "就是":
            n -= low.count("就是说")
        if n > 0:
            found[f] = n
    return found


def delivery(text, words, lang):
    """words: [(start, end)] of each spoken word. Returns pace, fillers and pauses."""
    if not words:
        return None
    speaking = words[-1][1] - words[0][0]
    units = sum(1 for ch in text if "\u4e00" <= ch <= "\u9fff") if lang == "zh" else len(re.findall(r"[A-Za-z0-9']+", text))
    gaps = [b[0] - a[1] for a, b in zip(words, words[1:])]
    fillers = count_fillers(text, lang)
    return {"seconds": round(speaking, 1), "units": units, "pace": round(units / speaking * 60) if speaking > 1 else 0,
            "fillers": fillers, "longest_pause": round(max(gaps, default=0.0), 1), "long_pauses": sum(1 for g in gaps if g >= 2.0)}


def delivery_line(d, lang):
    lo, hi, unit = PACE[lang]
    pace = "steady" if lo <= d["pace"] <= hi else "fast" if d["pace"] > hi else "slow"
    fill = ", ".join(f"{k} ×{v}" for k, v in sorted(d["fillers"].items(), key=lambda kv: -kv[1])) or "none"
    return (f"DELIVERY: {d['seconds']:.0f} s · {d['pace']} {unit} ({pace}) · fillers {sum(d['fillers'].values())} ({fill}) · "
            f"longest pause {d['longest_pause']:.1f} s")


def cmd_listen(args):
    out = Path(args.out)
    st = load(out)
    if args.file:
        audio = Path(args.file)
        if not audio.exists():
            sys.exit(f"ORAL: FAIL - {audio} not found.")
    else:
        (out / "oral_audio").mkdir(exist_ok=True)
        audio = record(out / "oral_audio" / f"answer_{len(st['heard']) + 1:02d}.wav", args.max_seconds, args.silence, args.device)
    try:
        from faster_whisper import WhisperModel
    except ImportError:
        sys.exit("ORAL: FAIL - transcription needs faster-whisper. Run: pip install faster-whisper  "
                 "Or let the student dictate into the chat (the app's microphone button or the system's dictation key).")
    lang = st.get("lang") or None
    model = WhisperModel(args.model, device=args.compute, compute_type="int8")  # cpu by default: a GPU needs extra CUDA libraries
    segments, info = model.transcribe(load_audio(audio), language=lang, word_timestamps=True, vad_filter=True,
                                      initial_prompt=PROMPT.get(lang or "en"))
    text, words = "", []
    for seg in segments:
        text += seg.text
        words += [(w.start, w.end) for w in (seg.words or [])]
    text = text.strip()
    if not text:
        sys.exit("ORAL: FAIL - no speech found in the recording.")
    lang = lang or ("zh" if info.language == "zh" or is_cjk(text) else "en")
    lang = lang if lang in FILLERS else "en"
    d = delivery(text, words, lang)
    st["heard"].append({"audio": str(audio), "text": text, "delivery": d, "lang": lang})
    save(out, st)
    print(f"HEARD: {text}")
    if d:
        print(delivery_line(d, lang))
    print("NEXT: treat HEARD as the student's answer. Speech-to-text garbles terms: read a wrong-sounding word as the "
          "course term it resembles, and ask the student to repeat only if the meaning is unclear.")


# ---------------------------------------------------------------- mark

def cmd_mark(args):
    out = Path(args.out)
    st = load(out)
    refs = track.parse_refs(args.src, track.manifest_of(out))
    if refs[0].split()[0] not in st["lectures"]:
        sys.exit(f"ORAL: FAIL - this exam covers {st['lectures']}; the first source must be one of them, got {refs}")
    scores = {c: getattr(args, c) for c in CRITERIA}
    if any(not 0 <= v <= 4 for v in scores.values()):
        sys.exit("ORAL: FAIL - each mark is a whole number from 0 to 4.")
    used = {h for it in st["items"] for h in it.get("heard", [])}
    heard = [i for i in range(len(st["heard"])) if i not in used]  # spoken answers since the last mark belong to this question
    st["items"].append({"q": args.q.strip(), "src": refs, "scores": scores, "followups": args.followups, "note": args.note.strip(), "heard": heard})
    save(out, st)
    mean = sum(scores.values()) / len(scores)
    result = "right" if mean >= 3 else "partial" if mean >= 1.5 else "wrong"
    track.append(out, [track.entry(args.q, result, refs, args.note, "oral")])
    print(f"MARKED: accuracy {scores['accuracy']}/4 · depth {scores['depth']}/4 · clarity {scores['clarity']}/4")
    print(clock(st))
    if elapsed_min(st) < st["minutes"]:
        if st.get("feedback") == "live":
            print("NEXT: tell the student these three marks, the correct point in one or two lines and the page to reread. Then ask the next question.")
        else:
            print("NEXT: ask the next question. Keep the marks to yourself until the exam is over.")


# ---------------------------------------------------------------- report

def cmd_report(args):
    out = Path(args.out)
    st = load(out)
    items = st["items"]
    if not items:
        sys.exit("ORAL: FAIL - no question has been marked yet.")
    zh = st.get("lang") == "zh" or (st.get("lang") is None and is_cjk(" ".join(it["q"] for it in items)))
    T = (lambda a, b: b) if zh else (lambda a, b: a)
    avg = {c: sum(it["scores"][c] for it in items) / len(items) for c in CRITERIA}
    pct = round(sum(avg.values()) / (4 * len(CRITERIA)) * 100)
    grade = next(g for g in GRADES if pct >= g[0])
    names = {"accuracy": T("Accuracy", "准确"), "depth": T("Depth", "深度"), "clarity": T("Clarity", "表达")}
    L = [f"# {T('Oral exam report', '口试成绩单')}", "",
         f"**{T('Grade', '成绩')}: {grade[2] if zh else grade[1]} ({pct}%)** · {len(items)} {T('questions', '题')} · "
         f"{', '.join(st['lectures'])} · {min(elapsed_min(st), 999):.0f} / {st['minutes']} {T('min', '分钟')}", "",
         f"| {T('Criterion', '评分项')} | {T('Average', '平均')} | {T('What it measures', '看什么')} |", "|---|---|---|",
         f"| {names['accuracy']} | {avg['accuracy']:.1f} / 4 | {T('Does the answer match the course pages', '答案和课件是否一致')} |",
         f"| {names['depth']} | {avg['depth']:.1f} / 4 | {T('Does it hold up under the follow-up questions', '追问之后还站不站得住')} |",
         f"| {names['clarity']} | {avg['clarity']:.1f} / 4 | {T('Structure, right terms, getting to the point', '有没有条理、术语对不对、是否切题')} |", "",
         f"## {T('Question by question', '逐题')}", "",
         f"| # | {T('Question', '问题')} | {names['accuracy']} | {names['depth']} | {names['clarity']} | {T('Pages', '页码')} | {T('Examiner note', '考官评语')} |",
         "|---|---|---|---|---|---|---|"]
    for i, it in enumerate(items, 1):
        s = it["scores"]
        cell = lambda t: t.replace("|", "\\|").replace("\n", " ")
        L.append(f"| {i} | {cell(it['q'])} | {s['accuracy']} | {s['depth']} | {s['clarity']} | {' '.join('[' + r + ']' for r in it['src'])} | {cell(it['note'])} |")
    spoken = [h["delivery"] | {"lang": h["lang"]} for h in st["heard"] if h.get("delivery")]
    if spoken:
        lang = spoken[0]["lang"]
        lo, hi, unit = PACE[lang]
        secs = sum(d["seconds"] for d in spoken)
        pace = round(sum(d["units"] for d in spoken) / secs * 60) if secs else 0
        fillers = {}
        for d in spoken:
            for k, v in d["fillers"].items():
                fillers[k] = fillers.get(k, 0) + v
        total = sum(fillers.values())
        top = ", ".join(f"{k} ×{v}" for k, v in sorted(fillers.items(), key=lambda kv: -kv[1])[:4]) or T("none", "无")
        verdict = T("steady", "适中") if lo <= pace <= hi else T("fast", "偏快") if pace > hi else T("slow", "偏慢")
        L += ["", f"## {T('Delivery', '表达与节奏')}", "",
              f"- {T('Spoken answers', '语音回答')}: {len(spoken)} · {secs:.0f} s",
              f"- {T('Pace', '语速')}: {pace} {unit} ({verdict}; {T('comfortable range', '舒适区间')} {lo}–{hi})",
              f"- {T('Fillers', '口头禅')}: {total} ({total / secs * 60:.1f} / {T('min', '分钟')}) · {top}",
              f"- {T('Pauses of 2 s or more', '2 秒以上的停顿')}: {sum(d['long_pauses'] for d in spoken)} · "
              f"{T('longest', '最长')} {max(d['longest_pause'] for d in spoken):.1f} s"]
    weak = sorted((it for it in items if sum(it["scores"].values()) < 9), key=lambda it: sum(it["scores"].values()))
    if weak:
        L += ["", f"## {T('Reread before the real exam', '正式考试前重读')}", ""]
        L += [f"- {' '.join('[' + r + ']' for r in it['src'])} — {it['q']}" for it in weak]
    (out / "oral_report.md").write_text("\n".join(L) + "\n", encoding="utf-8")
    print(f"ORAL: OK - {len(items)} questions · {pct}% · {grade[2] if zh else grade[1]} · report in {out / 'oral_report.md'}")
    print(f"MARKS: accuracy {avg['accuracy']:.1f} · depth {avg['depth']:.1f} · clarity {avg['clarity']:.1f} (of 4)")
    if weak:
        print("REREAD: " + ", ".join(dict.fromkeys(r for it in weak for r in it["src"])))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("start"); s.add_argument("--out", default="cram_out"); s.add_argument("--lectures")
    s.add_argument("--minutes", type=int, default=15); s.add_argument("--lang", choices=["zh", "en"], help="language the student answers in")
    s.add_argument("--feedback", choices=["end", "live"], default="end", help="end: exam mode, feedback after the last question; live: practice mode, feedback after every question")
    s.set_defaults(fn=cmd_start)
    l = sub.add_parser("listen"); l.add_argument("--out", default="cram_out"); l.add_argument("--file", help="an audio file instead of the microphone")
    l.add_argument("--max-seconds", type=int, default=120); l.add_argument("--silence", type=float, default=3.0, help="seconds of quiet that end the recording")
    l.add_argument("--model", default="base", help="faster-whisper model: tiny, base, small, medium, large-v3"); l.add_argument("--device", help="input device name or index")
    l.add_argument("--compute", default="cpu", choices=["cpu", "cuda", "auto"], help="where the speech model runs")
    l.set_defaults(fn=cmd_listen)
    m = sub.add_parser("mark"); m.add_argument("--out", default="cram_out"); m.add_argument("--q", required=True); m.add_argument("--src", required=True)
    for c in CRITERIA:
        m.add_argument("--" + c, type=int, required=True, help="0-4")
    m.add_argument("--followups", type=int, default=0); m.add_argument("--note", default=""); m.set_defaults(fn=cmd_mark)
    o = sub.add_parser("mode"); o.add_argument("--out", default="cram_out"); o.add_argument("--feedback", choices=["end", "live"], required=True); o.set_defaults(fn=cmd_mode)
    r = sub.add_parser("report"); r.add_argument("--out", default="cram_out"); r.set_defaults(fn=cmd_report)
    args = ap.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
