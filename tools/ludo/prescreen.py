#!/usr/bin/env python3
"""Pre-screen voice takes before the owner hears them: the broken-file checks, so review time goes to
judgment. It flags and orders (flagged takes last); it never gives a verdict and never drops a take.

    python3 tools/ludo/prescreen.py take.mp3 [more.mp3 ...] --text "The written line."   # by hand
    python3 tools/ludo/prescreen.py --batch review/<batch> [--words]   # flags onto the batch's take chips
    python3 tools/ludo/prescreen.py --shipped [--words-on-flagged] [--json out.json]     # every line in assets/voice

    import prescreen
    prescreen.screen("take.mp3", text="Hold the line.")   # {"file", "flags": [...], "chip", "measures", ...}
    prescreen.annotate_batch(BATCH_DIR)                     # after a generator writes batch.json

What it measures (the 9 Dec audio eval, coter-kit docs/evals/2026-12-09-gemini-audio-video: the free
measurement caught 21 of 26 planted defects with these rules and flagged no clean take; a listening model
added only "does it say the written words", which is a transcript match):
  clipping      more than 0.01% of samples above 0.9 of full scale, or a peak at 0.97 or more
  loud start    the file's first 30 ms above -23.4 dB of the line's level (the shipped library's 98th
                percentile): the first sound may be cut
  loud end      the file's last 30 ms above -20 dB of the line's level: the last sound may be cut off
  pauses        on a line of several sentences, the longest pause (frames 30 dB under the line, between
                15% and 90% of the speech) under 0.2 s, or over 0.73 s (the library's 98th percentile)
  click         a frame 50 dB under the line with speech on both sides within 20 ms, or a sample-to-sample
                jump over 3.7 times the line's 99th-percentile jump
  ending        voice_measure's end_tail_st (the last 300 ms of voice, its quiet last syllable included,
                against the line's median pitch) above -0.8 st on a line written to end with a full stop:
                "doesn't fall at the end". A line ending "!" or "?" may end high.
  words (opt-in, --words; one ElevenLabs speech-to-text call per new file, cached by the file's hash):
                the transcript against the written line, *stars* and "..." stripped as Lines.text()
                does, compared without case or punctuation; the differing words are named (one word
                heard as another spelt nearly alike, a name like "Isolde" for "Ysolde", is not a difference).
"""
import array
import difflib
import hashlib
import json
import math
import os
import re
import subprocess
import sys
import uuid

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import voice_measure as vm  # noqa: E402

FLAG = "⚑"
HOP_S = 0.01
RULES = {
    "frac_hot": 1e-4, "peak": 0.97, "start_level": -23.4, "end_level": -20.0,
    "gap_lo": 0.2, "gap_hi": 0.73, "click_ratio": 3.715, "end_tail_st": -0.8,
}
CONTRACTIONS = [(r"won't", "will not"), (r"can't", "cannot"), (r"(\w+)n't", r"\1 not"), (r"i'm", "i am"),
                (r"(\w+)'re", r"\1 are"), (r"(\w+)'ll", r"\1 will"), (r"(\w+)'ve", r"\1 have")]
STT_URL = "https://api.elevenlabs.io/v1/speech-to-text"
CACHE_DIR = os.path.join(os.path.expanduser("~"), ".cache", "concurrent", "stt")


# ---------------------------------------------------------------- the line's words

def written(text):
    """The words of a written line as the player reads them: *stars* (stress, for the voice) and "..."
    (a pause, for the voice) are direction, not words (Lines.text())."""
    return (text or "").replace("*", "").replace("...", " ").replace("…", " ")


def words(text):
    t = (text or "").lower().replace("’", "'").replace("‘", "'")
    t = re.sub(r"[\(\[][^\)\]]*[\)\]]", " ", t)  ## (audio-event tags in a transcript: "(laughs)")
    for a, b in CONTRACTIONS:  ## "I'm" heard for "I am" is the same words
        t = re.sub(r"\b" + a, b, t)
    return [w.strip("'") for w in re.findall(r"[a-z0-9']+", t) if w.strip("'")]


def word_diff(said, text):
    """[] when the transcript says the line's words; else the differences in plain words."""
    a, b = words(written(text)), words(said)
    out = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(a=a, b=b, autojunk=False).get_opcodes():
        if op == "replace":
            if i2 - i1 == 1 and j2 - j1 == 1 and difflib.SequenceMatcher(a=a[i1], b=b[j1]).ratio() >= 0.75:
                continue  ## a name spelt as heard ("Isolde" for "Ysolde"): the same word to the ear
            out.append("said \"%s\" for \"%s\"" % (" ".join(b[j1:j2]), " ".join(a[i1:i2])))
        elif op == "delete":
            out.append("missing \"%s\"" % " ".join(a[i1:i2]))
        elif op == "insert":
            out.append("added \"%s\"" % " ".join(b[j1:j2]))
    return out


def sentences(text):
    return len([s for s in re.split(r"[.!?]+", written(text)) if s.strip()])


# ---------------------------------------------------------------- levels

def _samples(path):
    """Mono float samples at the file's own rate (no resampling, so a peak is the file's)."""
    raw = subprocess.run([vm.FFMPEG, "-v", "error", "-nostdin", "-i", path, "-ac", "1", "-f", "f32le", "-"],
                         capture_output=True, check=True, timeout=60).stdout
    a = array.array("f")
    a.frombytes(raw[: len(raw) // 4 * 4])
    if sys.byteorder == "big":
        a.byteswap()
    r = subprocess.run([vm.FFMPEG, "-hide_banner", "-nostdin", "-i", path], capture_output=True, text=True, timeout=60)
    m = re.search(r"(\d+) Hz", r.stderr)
    return a, int(m.group(1)) if m else 44100


def levels(path):
    """start_level, end_level (dB of the first / last 30 ms of the file against the line's 90th-percentile
    10 ms frame), gap (s), hole (0/1), click_ratio, peak, frac_hot."""
    x, sr = _samples(path)
    hop = max(1, int(sr * HOP_S))
    n = len(x) // hop
    if n < 10:
        raise ValueError("too short")
    db = []
    for i in range(n):
        seg = x[i * hop:(i + 1) * hop]
        e = sum(v * v for v in seg) / hop + 1e-12
        db.append(10 * math.log10(e))
    ref = sorted(db)[int(0.9 * (n - 1))]
    rel = [d - ref for d in db]
    loud = [i for i, r in enumerate(rel) if r > -35]
    s0, s1 = loud[0], loud[-1] + 1
    best = run = 0
    for i in range(s0, s1):
        if rel[i] < -30 and s0 + 0.15 * (s1 - s0) < i < s0 + 0.9 * (s1 - s0):
            run += 1
            best = max(best, run)
        else:
            run = 0
    hole = 0
    for i in range(s0 + 2, s1 - 2):
        if rel[i] < -50 and max(rel[i - 2:i]) > -20 and max(rel[i + 1:i + 3]) > -20:
            hole = 1
    sp = x[s0 * hop:s1 * hop]
    d = sorted(abs(sp[i + 1] - sp[i]) for i in range(len(sp) - 1))
    p99 = d[int(0.99 * (len(d) - 1))] if d else 0.0
    peak = max(abs(v) for v in x)
    return {"start_level": round(max(rel[:3]), 1), "end_level": round(max(rel[-3:]), 1), "gap": round(best * HOP_S, 2),
            "hole": hole, "click_ratio": round((d[-1] if d else 0.0) / (p99 + 1e-9), 2), "peak": round(peak, 3),
            "frac_hot": sum(1 for v in x if abs(v) > 0.9) / float(len(x)), "speech_s": round((s1 - s0) * HOP_S, 2)}


# ---------------------------------------------------------------- the words heard (opt-in)

def file_hash(path):
    h = hashlib.sha1()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def _api_key():
    ## the environment's, else ElevenLabs' own lookup (el.py reads the environment first, then .env.local)
    if os.environ.get("ELEVENLABS_API_KEY"):
        return os.environ["ELEVENLABS_API_KEY"]
    sys.path.insert(0, os.path.join(ROOT, "tools", "elevenlabs"))
    import el  # noqa: E402
    return el.key()


def transcript(path, cache_dir=CACHE_DIR, post=None):
    """ElevenLabs speech-to-text (scribe_v1) of a file, cached by the file's hash: a file already heard
    costs nothing. `post(path) -> text` replaces the call (tests)."""
    key = file_hash(path)
    cp = os.path.join(cache_dir, key + ".json")
    if os.path.exists(cp):
        try:
            with open(cp, encoding="utf-8") as f:
                return json.load(f)["text"]
        except (OSError, ValueError, KeyError):
            pass
    text = post(path) if post else _stt(path)
    os.makedirs(cache_dir, exist_ok=True)
    with open(cp, "w", encoding="utf-8") as f:
        json.dump({"text": text, "file": os.path.basename(path)}, f, ensure_ascii=False)
    return text


def _stt(path):
    import urllib.request
    b = "----prescreen" + uuid.uuid4().hex
    body = ("--%s\r\nContent-Disposition: form-data; name=\"model_id\"\r\n\r\nscribe_v1\r\n" % b).encode()
    body += ("--%s\r\nContent-Disposition: form-data; name=\"file\"; filename=\"%s\"\r\nContent-Type: audio/mpeg\r\n\r\n"
             % (b, os.path.basename(path))).encode() + open(path, "rb").read() + ("\r\n--%s--\r\n" % b).encode()
    req = urllib.request.Request(STT_URL, data=body, method="POST", headers={
        "xi-api-key": _api_key(), "Content-Type": "multipart/form-data; boundary=" + b, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read().decode("utf-8")).get("text", "")


# ---------------------------------------------------------------- the screen

def flags_of(lv, tail, text):
    """[(short, plain)] for a take's measures. Never a verdict: each is something to listen for."""
    out = []
    if lv["frac_hot"] > RULES["frac_hot"] or lv["peak"] >= RULES["peak"]:
        out.append(("clips", "clips: %.2f%% of samples near full scale, peak %.2f" % (100 * lv["frac_hot"], lv["peak"])))
    if lv["start_level"] > RULES["start_level"]:
        out.append(("loud start", "starts loud (%.0f dB in the first 30 ms): the first sound may be cut" % lv["start_level"]))
    if lv["end_level"] > RULES["end_level"]:
        out.append(("loud end", "still loud at the end (%.0f dB in the last 30 ms): the last sound may be cut off" % lv["end_level"]))
    if text is not None and sentences(text) > 1:
        if lv["gap"] < RULES["gap_lo"]:
            out.append(("no pause", "no pause between the sentences (%.2f s)" % lv["gap"]))
        elif lv["gap"] > RULES["gap_hi"]:
            out.append(("long pause", "a long pause (%.2f s)" % lv["gap"]))
    if lv["hole"] or lv["click_ratio"] > RULES["click_ratio"]:
        out.append(("click", "a click or a dropout (%s)" % ("a hole in the sound" if lv["hole"] else "a jump %.1fx the line's" % lv["click_ratio"])))
    ends = written(text).strip()[-1:] if text else "."
    if tail is not None and tail > RULES["end_tail_st"] and ends not in ("!", "?"):
        out.append(("no fall", "doesn't fall at the end (its last 300 ms %+.1f st against the line)" % tail))
    return out


def screen(path, text=None, check_words=False, cache_dir=CACHE_DIR, post=None):
    """One take: {"file", "flags": [plain words], "short": [...], "chip": "⚑ ..." or "", "measures",
    "transcript", "word_diff"}. A file that can't be read is flagged as such."""
    res = {"file": path, "flags": [], "short": [], "chip": "", "measures": {}, "transcript": None, "word_diff": []}
    try:
        lv = levels(path)
        m = vm.measure(path, detail=True)
        m.pop("_frames", None)
        res["measures"] = dict(lv, end_slope_st=m.get("end_slope_st"), end_tail_st=m.get("end_tail_st"))
        fl = flags_of(lv, m.get("end_tail_st"), text)
    except Exception as e:  # noqa: BLE001 (a broken file is a flag, not a crash)
        fl = [("unreadable", "could not be measured: %s" % str(e)[:80])]
    if check_words and text and not any(s == "unreadable" for s, _ in fl):
        try:
            said = transcript(path, cache_dir, post)
            res["transcript"] = said
            res["word_diff"] = word_diff(said, text)
            if res["word_diff"]:
                fl.append(("words", "the words differ: " + "; ".join(res["word_diff"])))
        except Exception as e:  # noqa: BLE001
            fl.append(("words?", "the words could not be checked: %s" % str(e)[:80]))
    res["short"] = [s for s, _ in fl]
    res["flags"] = [p for _, p in fl]
    if fl:
        words_bit = [s for s in res["short"] if s != "words"]
        if res["word_diff"]:
            words_bit.append("words: " + res["word_diff"][0])
        res["chip"] = FLAG + " " + ", ".join(words_bit)
    return res


def order(results):
    """The takes, flagged last, otherwise in their own order (never dropped)."""
    return [r for r in results if not r["flags"]] + [r for r in results if r["flags"]]


# ---------------------------------------------------------------- a review batch

def _strip_flag(s):
    """A chip's words without the pre-screen's own (they come first: "⚑ clips · falls 3.1 st")."""
    s = s or ""
    if s.startswith(FLAG):
        return s.split(" · ", 1)[1] if " · " in s else ""
    return s


def annotate_batch(batch_dir, check_words=False, post=None, cache_dir=CACHE_DIR):
    """Screen every audio take of a review batch and put its flags on its chip (meta.take_info, as
    "falls N st" is) and in meta.prescreen ({file: [plain words]}); a batch that lists its takes gets them
    ordered flagged last (the item's own file stays first: it is what install takes with no pick). Run again
    and it replaces its own words. Returns {item id: {file: flags}}."""
    sys.path.insert(0, os.path.join(ROOT, "tools", "review"))
    from pathlib import Path
    import review  # noqa: E402
    d = Path(batch_dir)
    bj = d / "batch.json"
    with open(bj, encoding="utf-8") as f:
        batch = json.load(f)
    seen = {}
    for item in batch.get("items", []):
        if review.item_kind(item) != "audio":
            continue
        meta = item.setdefault("meta", {})
        info = meta.get("take_info") if isinstance(meta.get("take_info"), dict) else {}
        text = item.get("text")
        res = {}
        for t in review._item_takes(d, item):
            if t["path"] is None:
                continue
            r = screen(str(t["path"]), text, check_words, cache_dir, post)
            res[t["file"]] = r
            base = _strip_flag(info.get(t["file"], ""))
            info[t["file"]] = (r["chip"] + (" · " + base if base else "")) if r["chip"] else base
        meta["take_info"] = {k: v for k, v in info.items() if v}
        meta["prescreen"] = {f: r["flags"] for f, r in res.items()}
        if isinstance(item.get("takes"), list):
            def flagged(t):
                rel = t.get("file") if isinstance(t, dict) else t
                return bool(res.get(rel, {}).get("flags"))
            item["takes"] = [t for t in item["takes"] if not flagged(t)] + [t for t in item["takes"] if flagged(t)]
        seen[str(item.get("id"))] = meta["prescreen"]
    tmp = str(bj) + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1, ensure_ascii=False)
    os.replace(tmp, bj)
    return seen


# ---------------------------------------------------------------- the shipped lines

def shipped_lines(root=ROOT):
    """[(path, who, key, text)] for every take in assets/voice, its text from game/data/lines.json
    (<key>.mp3 is take 1, <key>_v<n>.mp3 take n); text None when the table has no such line."""
    lines = json.load(open(os.path.join(root, "game", "data", "lines.json"), encoding="utf-8")).get("lines", {})
    out = []
    vdir = os.path.join(root, "assets", "voice")
    for who in sorted(os.listdir(vdir)):
        if not os.path.isdir(os.path.join(vdir, who)):
            continue
        for f in sorted(os.listdir(os.path.join(vdir, who))):
            if not f.endswith((".mp3", ".wav", ".ogg")) or f.startswith("_"):
                continue
            stem = os.path.splitext(f)[0]
            m = re.match(r"^(.*)_v(\d+)$", stem)
            key, i = (m.group(1), int(m.group(2)) - 1) if m else (stem, 0)
            v = lines.get(who, {}).get(key)
            takes = v if isinstance(v, list) else ([v] if v else [])
            text = takes[i] if i < len(takes) else None
            out.append((os.path.join(vdir, who, f), who, key, text))
    return out


def main(argv):
    import argparse
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("files", nargs="*")
    ap.add_argument("--text", help="the written line, for the files given")
    ap.add_argument("--words", action="store_true", help="check the words too (one speech-to-text call a new file)")
    ap.add_argument("--batch", help="a review batch folder: put the flags on its takes' chips")
    ap.add_argument("--shipped", action="store_true", help="every line in assets/voice")
    ap.add_argument("--words-on-flagged", action="store_true", help="with --shipped: check the words of flagged files only")
    ap.add_argument("--json", help="write the results here")
    a = ap.parse_args(argv)
    if a.batch:
        got = annotate_batch(a.batch, a.words)
        n = sum(1 for it in got.values() for f in it.values() if f)
        print("%d takes screened in %d items, %d flagged (flags are on their chips; nothing was dropped)"
              % (sum(len(it) for it in got.values()), len(got), n))
        return 0
    rows = []
    if a.shipped:
        for p, who, key, text in shipped_lines():
            r = screen(p, text, a.words)
            if a.words_on_flagged and r["flags"] and text:
                r = screen(p, text, True)
            r.update(who=who, key=key, text=text)
            rows.append(r)
    else:
        rows = [screen(p, a.text, a.words) for p in a.files]
    for r in order(rows):
        print("%-48s %s" % (os.path.relpath(r["file"], ROOT) if r["file"].startswith(ROOT) else r["file"],
                            "pass" if not r["flags"] else "; ".join(r["flags"])))
    if a.json:
        json.dump(rows, open(a.json, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
