#!/usr/bin/env python3
"""Every shipped voice line checked by machine against its own words (v2.9.3, the release-candidate run).

Flags only, never verdicts: it orders the owner's listening, worst first. Nothing is replaced or regenerated.

  python3 tools/voice_audit.py audit              every line in game/data/lines.json that has a voice file:
                                                  docs/v29/voice-audit.md and docs/v29/voice-audit.json
  python3 tools/voice_audit.py proof DIR          the checker's proof: twenty lines and five copies damaged on
                                                  purpose in DIR (a scratch folder); it must flag the five and at
                                                  most two of the twenty
  --local                                         the signal checks only (no listening model, no calls)

The checks, each against the line's script (its words as Lines.text() gives them: the *stars* stripped):
  words    a listening model's transcript (Gemini flash, through generativelanguage.googleapis.com's OpenAI-compatible
           endpoint; the key is the environment's, sent by its proxy as a Bearer token) against the script, word by word
  clip     samples at full scale (three or more in a run)
  head     silence before the first word; tail: after the last
  loud     the line's speaking loudness against its voice's median
  pace     words a second of speech against its voice's median
Transcripts are cached in the json beside the report (a second run makes no call for a file it has heard, unless the
file changed). Linux or Mac with ffmpeg on the PATH.
"""
import base64
import difflib
import hashlib
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LINES = os.path.join(ROOT, "game", "data", "lines.json")
VOICE = os.path.join(ROOT, "assets", "voice")
OUT_MD = os.path.join(ROOT, "docs", "v29", "voice-audit.md")
OUT_JSON = os.path.join(ROOT, "docs", "v29", "voice-audit.json")
MODEL = os.environ.get("AUDIT_MODEL", "gemini-3.5-flash")
PACE = float(os.environ.get("AUDIT_PACE", "4"))  # seconds between calls at least: a free-tier key (0.6 met 429s)
MAX_CALLS = 2000
SR = 16000

# the bars (set on the proof's twenty clean lines: see docs/v29/voice-audit.md, "The checker's proof")
WORDS_BAR = 0.20     # word error rate over which the words are flagged
CLIP_RUN = 3         # samples in a row at full scale
CLIP_BAR = 1         # runs that flag a line
HEAD_BAR = 0.75      # seconds of silence before the first word
TAIL_BAR = 1.25      # seconds after the last
LOUD_BAR = 6.0       # dB from the voice's median
PACE_LOW, PACE_HIGH = 0.55, 1.7  # words a second, as a share of the voice's median
SILENT_DB = -42.0    # a 20 ms window quieter than this (dBFS) is silence

calls = 0
_last = 0.0


def script_of(raw):
    """Lines.subtitle(): the words, with the voice's *stars* taken out."""
    return raw.replace("*", "")


def inventory():
    data = json.load(open(LINES, encoding="utf-8"))
    unvoiced = data.get("unvoiced", {})
    out = []
    for who, keys in data["lines"].items():
        for key, v in keys.items():
            takes = v if isinstance(v, list) else [v]
            for i, raw in enumerate(takes):
                if not str(raw).strip():
                    continue
                name = key if i == 0 else "%s_v%d" % (key, i + 1)
                path = os.path.join(VOICE, who, name + ".mp3")
                if not os.path.exists(path):
                    continue
                out.append({"who": who, "key": key, "take": i + 1, "path": os.path.relpath(path, ROOT),
                            "script": script_of(str(raw)), "unvoiced_listed": key in unvoiced.get(who, [])})
    return out


def decode(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def decode_full(path):
    """At the file's own rate (clipping is judged on the samples as shipped, not resampled)."""
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def signal(path):
    x = decode(path)
    dur = len(x) / SR
    win = int(SR * 0.02)
    n = max(1, len(x) // win)
    frames = x[: n * win].reshape(n, win) if len(x) >= win else x.reshape(1, -1)
    rms = np.sqrt(np.mean(frames.astype(np.float64) ** 2, axis=1) + 1e-12)
    db = 20 * np.log10(rms + 1e-12)
    loud = np.where(db > SILENT_DB)[0]
    if len(loud) == 0:
        return {"dur": dur, "head": dur, "tail": 0.0, "speech": 0.0, "loud_db": -120.0, "peak_db": -120.0, "clip_runs": 0}
    head = loud[0] * 0.02
    tail = max(0.0, dur - (loud[-1] + 1) * 0.02)
    active = rms[db > SILENT_DB]
    loud_db = float(20 * np.log10(np.sqrt(np.mean(active.astype(np.float64) ** 2))))
    full = decode_full(path)
    peak = float(np.max(np.abs(full))) if len(full) else 0.0
    at = np.abs(full) >= 0.999
    runs = 0
    if at.any():
        # runs of CLIP_RUN or more samples in a row at full scale
        d = np.diff(np.concatenate([[0], at.astype(np.int8), [0]]))
        starts, ends = np.where(d == 1)[0], np.where(d == -1)[0]
        runs = int(np.sum((ends - starts) >= CLIP_RUN))
    return {"dur": round(dur, 3), "head": round(head, 3), "tail": round(tail, 3), "speech": round(dur - head - tail, 3),
            "loud_db": round(loud_db, 2), "peak_db": round(20 * np.log10(peak + 1e-12), 2), "clip_runs": runs}


def words_of(s):
    s = s.lower().replace("’", "'").replace("—", " ").replace("–", " ").replace("-", " ")
    s = re.sub(r"[^a-z0-9' ]+", " ", s)
    return [w.strip("'") for w in s.split() if w.strip("'")]


def wer(script, heard):
    a, b = words_of(script), words_of(heard)
    if not a:
        return 0.0, ""
    sm = difflib.SequenceMatcher(a=a, b=b, autojunk=False)
    errs, diff = 0, []
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == "equal":
            continue
        errs += max(i2 - i1, j2 - j1)
        diff.append("%s [%s] → [%s]" % (op, " ".join(a[i1:i2]), " ".join(b[j1:j2])))
    return errs / len(a), "; ".join(diff)


def transcribe(path):
    """The listener: Gemini flash through Google's OpenAI-compatible endpoint, which takes the environment's key as the
    Bearer token its proxy sends (the native endpoint wants x-goog-api-key and refuses it). Run 1's lessons: 120 s and
    more a call, retries with a backoff on 429/500/503, no small max_tokens (the model thinks first), and paced calls
    (a free-tier key)."""
    global calls, _last
    if calls >= MAX_CALLS:
        raise RuntimeError("the %d-call budget is spent" % MAX_CALLS)
    audio = base64.b64encode(open(path, "rb").read()).decode()
    fmt = "wav" if path.lower().endswith(".wav") else "mp3"
    body = {"model": MODEL, "messages": [{"role": "user", "content": [
        {"type": "text", "text": "Transcribe exactly the words spoken in this audio clip, in English, as written words. "
                                 "Output only the transcript, with no commentary, no speaker labels and no timestamps. If "
                                 "nothing is spoken, output [silence]."},
        {"type": "input_audio", "input_audio": {"data": audio, "format": fmt}}]}]}
    url = "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
    data = json.dumps(body).encode()
    for attempt in range(9):
        wait = PACE - (time.time() - _last)
        if wait > 0:
            time.sleep(wait)
        _last = time.time()
        req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json", "Authorization": "Bearer proxy-injected"})
        try:
            calls += 1
            with urllib.request.urlopen(req, timeout=150) as r:
                d = json.load(r)
            text = (d["choices"][0]["message"].get("content") or "").strip()
            u = d.get("usage", {})
            return text, {"promptTokenCount": u.get("prompt_tokens", 0), "candidatesTokenCount": u.get("completion_tokens", 0)}
        except urllib.error.HTTPError as e:
            if e.code in (429, 500, 503) and attempt < 8:
                time.sleep(min(120, 10 * (2 ** attempt)))
                continue
            raise
        except Exception:
            if attempt < 8:
                time.sleep(10 * (attempt + 1))
                continue
            raise


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()[:16]


def check(items, cache, local=False, log=print):
    """Each item gains its signal, its transcript and its flags. The voice medians come from the items themselves
    (a whole voice in the audit; in the proof, its own lines plus the whole voice's medians passed in)."""
    usage_tok = 0
    for it in items:
        p = it["abs"] if "abs" in it else os.path.join(ROOT, it["path"])
        it["signal"] = signal(p)
        if not local:
            h = sha(p)
            c = cache.get(it["path"])
            if c and c.get("sha") == h and c.get("model") == MODEL:
                it["heard"] = c["heard"]
            else:
                text, usage = transcribe(p)
                usage_tok += int(usage.get("promptTokenCount", 0)) + int(usage.get("candidatesTokenCount", 0))
                it["heard"] = text
                cache[it["path"]] = {"sha": h, "heard": text, "model": MODEL}
            it["wer"], it["diff"] = wer(it["script"], it["heard"])
    return usage_tok


def medians(items):
    by = {}
    for it in items:
        s = it["signal"]
        if s["speech"] <= 0.2:
            continue
        b = by.setdefault(it["who"], {"loud": [], "pace": []})
        b["loud"].append(s["loud_db"])
        b["pace"].append(len(words_of(it["script"])) / s["speech"])
    return {w: {"loud": float(np.median(v["loud"])), "pace": float(np.median(v["pace"]))} for w, v in by.items()}


def flag(items, med):
    for it in items:
        s = it["signal"]
        f = []
        score = 0.0
        if "wer" in it and it["wer"] > WORDS_BAR:
            f.append("words")
            score += 3 + 5 * it["wer"]
        if s["clip_runs"] >= CLIP_BAR:
            f.append("clip")
            score += 2 + min(3, s["clip_runs"] / 20)
        if s["head"] > HEAD_BAR:
            f.append("head")
            score += 1 + s["head"]
        if s["tail"] > TAIL_BAR:
            f.append("tail")
            score += 1 + s["tail"] / 2
        m = med.get(it["who"])
        pace = len(words_of(it["script"])) / s["speech"] if s["speech"] > 0.2 else 0.0
        it["pace"] = round(pace, 2)
        if m:
            off = s["loud_db"] - m["loud"]
            it["loud_off"] = round(off, 1)
            if abs(off) > LOUD_BAR:
                f.append("loud")
                score += 1 + abs(off) / 6
            r = pace / m["pace"] if m["pace"] else 1.0
            it["pace_ratio"] = round(r, 2)
            if r < PACE_LOW or r > PACE_HIGH:
                f.append("pace")
                score += 1 + abs(np.log(max(r, 0.01)))
        it["flags"] = f
        it["score"] = round(score, 2)


def load_cache():
    if os.path.exists(OUT_JSON):
        try:
            d = json.load(open(OUT_JSON, encoding="utf-8"))
            return {x["path"]: {"sha": x.get("sha", ""), "heard": x["heard"], "model": d.get("model", "")}
                    for x in d.get("lines", []) if "heard" in x}
        except Exception:
            pass
    return {}


def audit(local):
    items = inventory()
    cache = load_cache()
    tok = check(items, cache, local)
    med = medians(items)
    flag(items, med)
    for it in items:
        it["sha"] = sha(os.path.join(ROOT, it["path"]))
    items.sort(key=lambda x: (-x["score"], x["path"]))
    write(items, med, tok, local)
    print("audit: %d lines, %d flagged, %d calls this run, %d tokens" % (len(items), sum(1 for x in items if x["flags"]), calls, tok))


def cost(tok):
    # flash's audio input is the dear part: $1.00 a million tokens (32 tokens a second of audio); text out $2.50
    return tok / 1e6 * 1.0


def write(items, med, tok, local):
    os.makedirs(os.path.dirname(OUT_MD), exist_ok=True)
    json.dump({"model": None if local else MODEL, "bars": {"words": WORDS_BAR, "clip_runs": CLIP_BAR, "head": HEAD_BAR,
               "tail": TAIL_BAR, "loud_db": LOUD_BAR, "pace": [PACE_LOW, PACE_HIGH]}, "medians": med, "lines": items},
              open(OUT_JSON, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    flagged = [x for x in items if x["flags"]]
    L = ["# Voice audit: every shipped line against its own words", "",
         "Made by `python3 tools/voice_audit.py audit` (v2.9.3). **Flags only, no verdicts:** a flag says where to listen "
         "first, not that a line is bad. Nothing was replaced or regenerated. Worst first; each path plays from the repo.",
         "", "%d lines with a voice file, %d flagged. The json beside this file (`voice-audit.json`) holds every line, its "
         "numbers and its transcript." % (len(items), len(flagged)), ""] + ([
         "**The words were not heard in this pass** (`--local`): only the signal checks ran (clipping, edge silence, "
         "loudness, pace). A line with the wrong words, cut short or spliced is NOT caught without the listening pass: "
         "the checker's proof shows the signal checks alone catch 3 of the 5 damaged copies (clipped, silence added, another "
         "voice's line) and miss the truncated and spliced ones. Run `python3 tools/voice_audit.py audit` with a working "
         "Gemini key for the words.", ""] if local else []) + [
         "| # | File | Flags | Written | Heard | Numbers |", "|---|---|---|---|---|---|"]
    for i, x in enumerate(flagged, 1):
        s = x["signal"]
        nums = "%.1f s; head %.2f, tail %.2f; %+.1f dB; pace ×%.2f; clip runs %d" % (
            s["dur"], s["head"], s["tail"], x.get("loud_off", 0), x.get("pace_ratio", 1), s["clip_runs"])
        heard = x.get("heard", "(not heard)")
        if x.get("diff"):
            heard += " <br>*(%s)*" % x["diff"]
        L.append("| %d | `%s` | %s | %s | %s | %s |" % (i, x["path"], ", ".join(x["flags"]), x["script"].replace("|", "/"),
                                                      heard.replace("|", "/"), nums))
    L += ["", "## The checks and their bars", "",
          "- **words:** the transcript's word error rate against the script over %.0f%% (punctuation, case and the voice's "
          "`*stars*` ignored)." % (WORDS_BAR * 100),
          "- **clip:** %d or more runs of %d samples in a row at full scale." % (CLIP_BAR, CLIP_RUN),
          "- **head / tail:** more than %.2f s of silence before the first word, or %.2f s after the last (a 20 ms window "
          "under %.0f dBFS is silence)." % (HEAD_BAR, TAIL_BAR, SILENT_DB),
          "- **loud:** speaking loudness more than %.0f dB from the voice's median." % LOUD_BAR,
          "- **pace:** words a second of speech under ×%.2f or over ×%.2f the voice's median." % (PACE_LOW, PACE_HIGH), "",
          "Voice medians: " + ", ".join("%s %.1f dBFS, %.2f words/s" % (w, m["loud"], m["pace"]) for w, m in sorted(med.items())), ""]
    open(OUT_MD, "w", encoding="utf-8").write("\n".join(L))


# ------------------------------------------------------------------ the proof

def ff(args):
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)


def proof(folder, local):
    os.makedirs(folder, exist_ok=True)
    allitems = inventory()
    # twenty lines with no reason to doubt: spread over the voices, takes of one sentence or more, in a fixed order
    pool = sorted([x for x in allitems if len(words_of(x["script"])) >= 6], key=lambda x: hashlib.md5(x["path"].encode()).hexdigest())
    clean, seen = [], {}
    for x in pool:
        if seen.get(x["who"], 0) < 4 and len(clean) < 20:
            clean.append(dict(x))
            seen[x["who"]] = seen.get(x["who"], 0) + 1
    for x in pool:
        if len(clean) >= 20:
            break
        if x not in clean:
            clean.append(dict(x))
    # five copies damaged on purpose, from five other lines (so a damaged one is never one of the twenty)
    rest = [x for x in pool if x["path"] not in {c["path"] for c in clean}]
    src = rest[:5]
    other = next(x for x in rest[5:] if x["who"] != src[4]["who"])
    splice_from = next(x for x in rest[5:] if x["who"] == src[2]["who"] and x["path"] != src[2]["path"])
    dmg = []
    def item(base, name, how):
        d = dict(base)
        d["abs"] = os.path.join(folder, name)
        d["path"] = "proof/" + name
        d["damage"] = how
        dmg.append(d)
        return d["abs"]
    a = os.path.join(ROOT, src[0]["path"])
    ff(["-i", a, "-af", "volume=18dB,aformat=sample_fmts=s16", item(src[0], "clipped.mp3", "clipped: +18 dB, cut off at full scale")])
    b = os.path.join(ROOT, src[1]["path"])
    db = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", b],
                              capture_output=True, text=True).stdout)
    ff(["-i", b, "-t", "%.2f" % (db * 0.5), item(src[1], "truncated.mp3", "truncated: cut at half its length")])
    c = os.path.join(ROOT, src[2]["path"])
    s2 = os.path.join(ROOT, splice_from["path"])
    dc = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", c],
                              capture_output=True, text=True).stdout)
    ds = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", s2],
                              capture_output=True, text=True).stdout)
    ff(["-i", c, "-i", s2, "-filter_complex",
        "[0]atrim=0:%.2f,asetpts=N/SR/TB[a];[1]atrim=%.2f:%.2f,asetpts=N/SR/TB[b];[0]atrim=%.2f,asetpts=N/SR/TB[c];"
        "[a][b][c]concat=n=3:v=0:a=1" % (dc * 0.35, ds * 0.25, ds * 0.75, dc * 0.65),
        item(src[2], "spliced.mp3", "wrong words spliced: its middle third replaced by half of %s" % splice_from["path"])])
    d = os.path.join(ROOT, src[3]["path"])
    ff(["-f", "lavfi", "-t", "2.5", "-i", "anullsrc=r=44100:cl=mono", "-i", d, "-filter_complex", "[0][1]concat=n=2:v=0:a=1",
        item(src[3], "silence.mp3", "silence added: 2.5 s before the first word")])
    e = os.path.join(ROOT, other["path"])
    ff(["-i", e, "-c", "copy", item(src[4], "other.mp3", "another character's line: %s's %s under %s's script" % (
        other["who"], other["path"], src[4]["who"]))])
    med = medians([dict(x, signal=signal(os.path.join(ROOT, x["path"]))) for x in allitems])
    for x in clean:
        x["abs"] = os.path.join(ROOT, x["path"])
    every = clean + dmg
    cpath = os.path.join(folder, "proof_cache.json")
    cache = json.load(open(cpath)) if os.path.exists(cpath) else {}
    try:
        tok = check(every, cache, local)
    finally:
        json.dump(cache, open(cpath, "w"), indent=1)
    flag(every, med)
    caught = [x for x in dmg if x["flags"]]
    false = [x for x in clean if x["flags"]]
    print("PROOF damaged: %d of 5 flagged; clean: %d of 20 flagged; %d calls, %d tokens" % (len(caught), len(false), calls, tok))
    for x in dmg + clean:
        print("PROOF %-7s %-48s %-18s wer %.2f  %s" % ("DAMAGED" if "damage" in x else "clean", x["path"][-48:],
              ",".join(x["flags"]) or "-", x.get("wer", 0), x.get("damage", "")))
        if x.get("flags") and x.get("heard") is not None:
            print("        written: %s\n        heard:   %s" % (x["script"], x["heard"]))
    json.dump([{k: v for k, v in x.items() if k != "abs"} for x in every],
              open(os.path.join(folder, "proof.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    ok = len(caught) == 5 and len(false) <= 2
    print("PROOF %s" % ("passed: the five flagged, %d of the twenty" % len(false) if ok else "FAILED"))
    return 0 if ok else 1


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    local = "--local" in sys.argv
    if not args:
        print(__doc__)
        sys.exit(2)
    if args[0] == "audit":
        audit(local)
    elif args[0] == "proof" and len(args) > 1:
        sys.exit(proof(args[1], local))
    else:
        print(__doc__)
        sys.exit(2)
