#!/usr/bin/env python3
"""v2.8 The Far Postings (the Road's second leg): the advisor reads each new posting's briefing (batch
`v28t_far_briefings`). Made by the voices lane for the tour lane, on tools/ludo/v27t_content.py (the same table,
buttons and finishing); only the five LEG2 postings, and a few words of direction in `speak` (SPEAK).

The owner's word comes first here: the Road's spoken briefings wait on Alex, so nothing is installed until he
accepts a take (Claude's picks are written to the batch's claude_picks.json as advice, never as verdicts).

The words are the Road's own (`Tour.POSTINGS[i]["brief"]` in game/tour/tour.gd, read from that file, so
the subtitle and the voice can't drift apart). They are spoken in the advisor's own voice: his ElevenLabs
v4 clone from the cast (tools/elevenlabs/cast.json), the voice every other line of his is in now. Never a
designed or Ludo voice (CLAUDE.md). Three takes a line, each loudness-matched to his welcome line.

Nothing is installed until Alex accepts a take in the review table. An accepted take goes to
assets/voice/advisor/tour_<posting>.mp3, which the Road plays when a posting's dispatch is opened
(game/ui/tour_screen.gd `_speak`); until then the briefing is words alone.

    python3 tools/ludo/v28t_content.py --plan      # the lines, the characters, the cost; no calls
    python3 tools/ludo/v28t_content.py             # make what's missing (resumable), write the batch
    python3 tools/ludo/v28t_content.py --batch     # write the batch again from what's on disk
    python3 tools/ludo/v28t_content.py --install   # the table's button: accepted takes into the game
    python3 tools/ludo/v28t_content.py --regen     # re-roll the rejected; a note steers the words

On the PC `python3` is the Store's stub: use `python`.
"""
import json
import os
import re
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "elevenlabs"))
sys.path.insert(0, os.path.join(ROOT, "tools", "voicestudio"))

BATCH = "v28t_far_briefings"
IDS = ["quarrel", "treaty", "crown_retaken", "long_retreat", "ocean_road"] ## LEG2, in the Road's order
## direction for the voice, never the words (docs/PROMPTING.md rule 4): an ellipsis is the one mark that adds air
## (rule 1), here before the verdict that closes a briefing
SPEAK = {
    "quarrel": "The Commodore and the Admiral have hated each other since before either had a ship, and both want the crowns. Let them go at each other first, Commander... the crowns will keep.",
    "long_retreat": "The army is spread across half the world, and the Grand Marshal is coming for all of it. We cannot hold everything, Commander... choose what matters, and keep it until the season ends.",
}
BATCH_DIR = os.path.join(ROOT, "review", BATCH)
TOUR = os.path.join(ROOT, "game", "tour", "tour.gd")
MATCH = os.path.join(ROOT, "assets", "voice", "advisor", "welcome.mp3") ## his level
TAKES = 3
WORKERS = 3
WHO = "advisor"
_lock = threading.Lock()


def plan():
    """[(posting id, name, briefing)] in the Road's order, read from game/tour/tour.gd."""
    src = open(TOUR, encoding="utf-8").read()
    out = []
    for m in re.finditer(r'"id": "(\w+)", "name": "([^"]+)"', src):
        rest = src[m.end():]
        nxt = rest.find('"id": "')
        b = re.search(r'"brief": "([^"]+)"', rest[: nxt if nxt > 0 else len(rest)])
        if b and m.group(1) in IDS:
            out.append((m.group(1), m.group(2), b.group(1)))
    return out


def name_of(pid):
    return "tour_" + pid


def take_path(pid, k):
    return os.path.join(BATCH_DIR, name_of(pid) + ".mp3") if k == 1 else os.path.join(BATCH_DIR, ".takes", "%s.t%d.mp3" % (name_of(pid), k))


def game_path(pid):
    return os.path.join(ROOT, "assets", "voice", WHO, name_of(pid) + ".mp3")


def state():
    try:
        return json.load(open(os.path.join(BATCH_DIR, "state.json"), encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def save(st):
    with _lock:
        os.makedirs(BATCH_DIR, exist_ok=True)
        p = os.path.join(BATCH_DIR, "state.json")
        json.dump(st, open(p + ".tmp", "w", encoding="utf-8"), indent=1, ensure_ascii=False)
        os.replace(p + ".tmp", p)


def words(pid, text, st):
    """What he is asked to say: a note's direction if a redo has one, else the words without stress marks."""
    return st.get(pid, {}).get("speak") or SPEAK.get(pid) or text.replace("*", "")


def one_take(voice_id, pid, text, k, st):
    import el
    import vs_samples as base
    out = take_path(pid, k)
    if os.path.exists(out):
        return 0
    say = words(pid, text, st)
    seed = base.seed_of(BATCH + "." + pid, int(st.get(pid, {}).get("round", 1)), k)
    audio = None
    for attempt in range(4):
        try:
            audio = el.speak(voice_id, say, seed=seed)
            break
        except el.Error as e:
            if "429" in str(e) or "rate" in str(e).lower() or "busy" in str(e).lower():
                time.sleep(3 * (attempt + 1))
                continue
            raise
    if audio is None:
        raise RuntimeError("the service stayed busy")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    raw = out + ".raw.mp3"
    with open(raw, "wb") as f:
        f.write(audio)
    target = base.lufs(MATCH) if os.path.exists(MATCH) else -18.0
    base.run("-i", raw, "-af", "loudnorm=I=%.1f:TP=-1.5:LRA=11" % target, "-ar", 44100, "-ac", 1, "-c:a", "libmp3lame", "-q:a", 2, out)
    os.remove(raw)
    return len(say)


def voice_id():
    import el_cast
    v = el_cast.load().get(WHO, {}).get("voice_id")
    if not v:
        sys.exit("no voice for the advisor in tools/elevenlabs/cast.json")
    return v


def generate(takes=TAKES, only=None):
    import el
    vid = voice_id()
    st = state()
    jobs = [(pid, text, k) for pid, _, text in plan() if only is None or pid in only
            for k in range(1, takes + 1) if not os.path.exists(take_path(pid, k))]
    if not jobs:
        print("nothing to make")
        write_batch()
        return 0
    print("making %d takes, %d at a time…" % (len(jobs), WORKERS), flush=True)
    t0, chars, failed = time.time(), 0, []
    with ThreadPoolExecutor(WORKERS) as pool:
        futs = {pool.submit(one_take, vid, pid, text, k, st): (pid, k) for pid, text, k in jobs}
        for f in futs:
            pid, k = futs[f]
            try:
                chars += f.result()
            except Exception as e:  # one bad take doesn't stop the rest
                failed.append("%s t%d: %s" % (pid, k, str(e)[:160]))
    write_batch()
    for f in failed:
        print("  FAILED " + f)
    print("made %d takes, %d characters (about $%.2f at $%.2f per 1k) in %.0f s"
          % (len(jobs) - len(failed), chars, chars / 1000.0 * el.PRICE_PER_1K, el.PRICE_PER_1K, time.time() - t0))
    return len(failed)


def chip(path):
    """A take's ending in a few words for its chip (docs/PROMPTING.md: the advisor's lines want a falling end):
    "falls 3.6 st" (the last 350 ms against the line), and ", lifts on the last word" when its last few voiced
    frames climb 2 semitones or more off the low of that tail (the rising end the cast table keeps away from)."""
    import math
    import statistics
    import voice_measure as vm
    m = vm.measure(path, detail=True)
    end = m.get("end_slope_st")
    if end is None:
        return ""
    words = ("falls %.1f st" % -end) if end <= -0.5 else (("rises %.1f st" % end) if end >= 0.5 else "level")
    v = [(t, f) for t, f, _ in m.get("_frames") or [] if f]
    if len(v) >= 10:
        med = statistics.median(f for _, f in v)
        tail = [12 * math.log2(f / med) for t, f in v if t >= v[-1][0] - 0.35]
        if len(tail) >= 6:  ## (a last word's voiced frames can be few: 7 in one of the Third's takes)
            low = min(statistics.median(tail[i:i + 5]) for i in range(len(tail) - 4))
            if statistics.median(tail[-4:]) - low >= 2.0:
                words += ", lifts on the last word"
    return words


def picks():
    """Claude's picks, advice only (review/<batch>/claude_picks.json: {item id: {take, why}}): shown in the chips"""
    try:
        return json.load(open(os.path.join(BATCH_DIR, "claude_picks.json"), encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def write_batch():
    st = state()
    pk = picks()
    items = []
    for i, (pid, name, text) in enumerate(plan()):
        if not os.path.exists(take_path(pid, 1)):
            continue
        info = {}
        for k in range(1, 10):
            p = take_path(pid, k)
            if os.path.exists(p):
                rel = os.path.relpath(p, BATCH_DIR).replace(os.sep, "/")
                info[rel] = ("Claude's pick · " if pk.get("%s.%s" % (WHO, name_of(pid)), {}).get("take") == rel else "") + chip(p)
        tdir = os.path.join(BATCH_DIR, ".takes")
        if os.path.isdir(tdir):
            for f in sorted(os.listdir(tdir)):
                if f.startswith(name_of(pid) + ".r"):
                    info[".takes/" + f] = "rejected earlier"
        say = words(pid, text, st)
        items.append({"id": "%s.%s" % (WHO, name_of(pid)), "kind": "audio", "group": "briefings",
                      "label": "Far Posting %d, %s: the advisor's briefing · ElevenLabs v4, the advisor's own voice" % (i + 1, name), "text": text,
                      "file": os.path.relpath(take_path(pid, 1), BATCH_DIR).replace(os.sep, "/"),
                      "target": os.path.relpath(game_path(pid), ROOT).replace(os.sep, "/"),
                      "meta": {"voice": "advisor", "engine": "ElevenLabs v4, the advisor's clone (cast.json)",
                               "context": "Read when the player opens this posting's dispatch on The Marshal's Road.",
                               "speak": say if say != text.replace("*", "") else "", "take_info": info}})
    me = os.path.relpath(os.path.abspath(__file__), ROOT).replace(os.sep, "/")
    os.makedirs(BATCH_DIR, exist_ok=True)
    out = os.path.join(BATCH_DIR, "batch.json")
    json.dump({"batch": BATCH, "title": "v2.8 The Far Postings: the advisor's five briefings (3 takes each; Claude's pick is advice in the chips)",
               "actions": [
                   {"id": "install", "kind": "install", "label": "Put accepted in the game",
                    "help": "Each accepted take becomes that posting's spoken briefing (assets/voice/advisor/tour_<posting>.mp3).",
                    "cmd": ["python3", me, "--install"], "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]},
                   {"id": "regen", "kind": "regen", "label": "Redo rejected",
                    "help": "New takes of every rejected briefing in his voice. A note becomes direction for the words; the rejected take stays beside the new ones.",
                    "cmd": ["python3", me, "--regen"],
                    "options": [{"flag": "--takes", "label": "Takes per line", "type": "int", "default": 3, "min": 1, "max": 6},
                                {"flag": "--no-notes", "label": "Ignore the notes", "type": "bool", "default": False}]}],
               "items": items}, open(out + ".tmp", "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    os.replace(out + ".tmp", out)
    ## v2.8.2: the pre-screen's flags on the takes' chips, flagged takes last (words checked with PRESCREEN_WORDS=1)
    import prescreen
    prescreen.annotate_batch(BATCH_DIR, check_words=os.environ.get("PRESCREEN_WORDS") == "1")
    print("batch: %d briefings with takes (of %d), in review/%s" % (len(items), len(plan()), BATCH))


def install():
    dry = "--dry-run" in sys.argv
    subprocess.run([sys.executable, os.path.join(ROOT, "tools", "review", "review.py"), "apply", BATCH] + (["--dry-run"] if dry else []), check=True)
    print("installed the accepted briefings; Godot imports them the next time the project opens")


def regen():
    sys.path.insert(0, os.path.join(ROOT, "tools", "review"))
    import review
    import notes
    takes = TAKES
    if "--takes" in sys.argv:
        takes = max(1, min(6, int(sys.argv[sys.argv.index("--takes") + 1])))
    use_notes = "--no-notes" not in sys.argv
    rejected = [it for it in review.merged_batch(BATCH)["items"] if it["status"] == "reject"]
    if not rejected:
        print("nothing rejected")
        return
    st = state()
    texts = {pid: t for pid, _, t in plan()}
    directed = []
    redo = set()
    for it in rejected:
        pid = it["id"].split(".", 1)[1][len("tour_"):]
        redo.add(pid)
        ent = st.setdefault(pid, {"round": 1})
        ent["round"] = int(ent.get("round", 1)) + 1
        if use_notes and notes.meaningful(it.get("note")):
            directed.append({"id": pid, "text": texts.get(pid, ""), "speak": words(pid, texts.get(pid, ""), st), "note": it["note"], "who": WHO})
        tdir = os.path.join(BATCH_DIR, ".takes")
        os.makedirs(tdir, exist_ok=True)
        main = take_path(pid, 1)
        if os.path.exists(main):
            n = 1 + sum(1 for f in os.listdir(tdir) if f.startswith(name_of(pid) + ".r"))
            os.replace(main, os.path.join(tdir, "%s.r%d.mp3" % (name_of(pid), n)))
        for k in range(2, 10):
            if os.path.exists(take_path(pid, k)):
                os.remove(take_path(pid, k))
    if directed:
        for pid, (speak, why, how) in notes.rewrite_speech(directed).items():
            st[pid]["speak"] = speak
            print("  direction (%s): %s: %r%s" % (how, pid, speak, "  (" + why + ")" if why else ""))
    save(st)
    generate(takes, only=redo)


def show_plan():
    p = plan()
    n = sum(len(words(pid, t, {})) for pid, _, t in p) * TAKES
    print("%d briefings x %d takes: %d characters, about $%.2f at $0.08 per 1k (ElevenLabs v4)" % (len(p), TAKES, n, n / 1000.0 * 0.08))
    for i, (pid, name, text) in enumerate(p):
        print("  %2d %-24s %3d chars  %s" % (i + 1, name, len(text), "(installed)" if os.path.exists(game_path(pid)) else ""))


if __name__ == "__main__":
    if "--install" in sys.argv:
        install()
    elif "--regen" in sys.argv:
        regen()
    elif "--batch" in sys.argv:
        write_batch()
    elif "--plan" in sys.argv:
        show_plan()
    else:
        sys.exit(1 if generate() else 0)
