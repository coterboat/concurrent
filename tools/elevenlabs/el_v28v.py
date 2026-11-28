#!/usr/bin/env python3
"""v2.8 the voices lane (batch `v28v_voices`): the weather's new lines, in the cast's ElevenLabs v4 voices
(tools/elevenlabs/cast.json: the advisor's own voice cloned, never a new one), 2 takes each. The lines are the
weather keys (WEATHER_KEYS) that lines.json lists under "unvoiced": the advisor's forecasts, a round ahead of a
storm, mud or snow. They're in the game as words already (a line with no voice shows its bubble and holds for a
reading time); a kept take gives one its voice. Built on tools/elevenlabs/el_v27v.py (same table, same buttons).

Nothing goes into the game until a take is kept in the review table.

    python tools/elevenlabs/el_v28v.py --plan     # the lines, the characters, the cost; no calls
    python tools/elevenlabs/el_v28v.py            # make what's missing (resumable), write the batch
    python tools/elevenlabs/el_v28v.py --install  # the table's button: kept takes into the game, their keys
                                                  # off the "unvoiced" list once every take of a line has a voice
    python tools/elevenlabs/el_v28v.py --regen    # re-roll the rejected; a note steers the words
    python tools/elevenlabs/el_v28v.py --pick     # Claude's picks (claude_picks.json) as verdicts, then --install

The owner's call carried to v2.8 (11-27): Claude's picks go in, the owner reviews after. --pick never changes a
verdict the owner has given.

The batch is review/v28v_voices in the checkout this runs in (paths in it are relative).
"""
import io
import json
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "voicestudio"))
sys.path.insert(0, os.path.join(ROOT, "tools", "ludo"))
import el  # noqa: E402
import el_cast  # noqa: E402
import el_lines  # noqa: E402  (its finishing: loudness-matched, 44.1 kHz mono mp3)
import vs_samples as base  # noqa: E402

BATCH = "v28v_voices"
BATCH_DIR = os.path.join(ROOT, "review", BATCH)
LINES_JSON = os.path.join(ROOT, "game", "data", "lines.json")
TAKES = 2  ## new lines get 2 takes (docs/PROMPTING.md, rule 5)
WORKERS = 4
ORDER = ["varek", "ysolde", "quill", "oren", "hask", "imre", "advisor"]

## the weather's keys (v2.8): only these are made here (v2.7's own waiting lines stay with el_v27v.py)
WEATHER_KEYS = ["forecast_storm", "forecast_mud", "forecast_snow", "weather_storm", "weather_mud", "weather_snow",
                "charge", "charge_offer"]  ## (v2.8 wave 2: the Charge's barks, and the advisor's word when the call is first offered)

## when each line is heard, for the table (and for the redo that reads a note)
CONTEXT = {
    "forecast_storm": "as the round opens (weather on): next round a storm closes the sea crossings of one region; the plate names it",
    "forecast_mud": "as the round opens (weather on): next round one region is mud, every road into it holding six men, like a pass; the plate names it",
    "forecast_snow": "as the round opens (weather on): next round one region is under snow; the plate names it",
    "weather_storm": "a rival, as a storm closes the crossings he wanted",
    "weather_mud": "a rival, as mud holds his columns to six",
    "weather_snow": "a rival, as snow falls on his lands",
    "charge": "the battle's last call: a charge with bayonets goes in, one throw to settle the battle (ours: the officers' shout, on the player's click; a rival's: as his front charges). Short: the throw waits for it",
    "charge_offer": "the first time in a war the Charge is offered on the battlefield: what it stakes",
}


def doc():
    return json.load(io.open(LINES_JSON, encoding="utf-8"))


def plan():
    """[(who, name, key, text)]: every take of every weather line, voiced or not (generate makes only the missing takes), in ORDER"""
    d = doc()
    out = []
    for who in ORDER:
        for key in [k for k in WEATHER_KEYS if k in d["lines"].get(who, {})]:  ## (every weather line, voiced or not: the batch keeps the kept ones for review)
            v = d["lines"].get(who, {}).get(key, "")
            for i, t in enumerate(v if isinstance(v, list) else [v]):
                out.append((who, key if i == 0 else "%s_v%d" % (key, i + 1), key, str(t)))
    return out


def picks():
    """Claude's picks: {item id: {take: batch-relative file or None, why, labels: {file: a word for its chip}}}"""
    try:
        return json.load(io.open(os.path.join(BATCH_DIR, "claude_picks.json"), encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def take_path(who, name, k):
    d = os.path.join(BATCH_DIR, who)
    return os.path.join(d, name + ".mp3") if k == 1 else os.path.join(d, ".takes", "%s.t%d.mp3" % (name, k))


def state():
    try:
        return json.load(io.open(os.path.join(BATCH_DIR, "state.json"), encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def save(st):
    os.makedirs(BATCH_DIR, exist_ok=True)
    p = os.path.join(BATCH_DIR, "state.json")
    with io.open(p + ".tmp", "w", encoding="utf-8") as f:
        json.dump(st, f, indent=1, ensure_ascii=False)
    os.replace(p + ".tmp", p)


def words(who, name, text, st):
    """what the voice is given: a note's direction when a redo has one, else the line without its stars"""
    return st.get("%s.%s" % (who, name), {}).get("speak") or base.spoken(text)


def match_of(who):
    """the take each new one is loudness-matched to: the voice's own greeting (the advisor's welcome)"""
    return base.game_path(who, "welcome" if who == "advisor" else "greet")


def one_take(cast, who, name, text, k, st):
    out = take_path(who, name, k)
    if os.path.exists(out):
        return 0
    aid = "%s.%s" % (who, name)
    say = words(who, name, text, st)
    rnd = int(st.get(aid, {}).get("round", 1))
    seed = base.seed_of(aid, rnd, k)
    for attempt in range(4):
        try:
            audio = el.speak(cast[who]["voice_id"], say, seed=seed)
            break
        except el.Error as e:
            if "429" in str(e) or "rate" in str(e).lower() or "busy" in str(e).lower():
                time.sleep(3 * (attempt + 1))
                continue
            raise
    else:
        raise el.Error("%s take %d: still busy after 4 tries" % (aid, k))
    el_lines.samples_finish(audio, out, match_of(who))
    st.setdefault(aid, {"round": rnd})["t%d" % k] = {"seed": seed, "chars": len(say)}
    return len(say)


def generate(takes=TAKES, only=None):
    cast = el_cast.load()
    missing = [w for w in ORDER if not cast.get(w, {}).get("voice_id")]
    if missing:
        sys.exit("no voice for %s in cast.json: run tools/elevenlabs/el_cast.py first" % ", ".join(missing))
    st = state()
    jobs = [(who, name, text, k) for who, name, key, text in plan() if only is None or "%s.%s" % (who, name) in only
            for k in range(1, takes + 1) if not os.path.exists(take_path(who, name, k))]
    if not jobs:
        print("nothing to make")
        write_batch()
        return 0
    need = sum(len(words(w, n, t, st)) for w, n, t, _ in jobs)
    acct = el.account_or_none()
    if acct is not None and acct["left"] < need:
        sys.exit("elevenlabs: %d characters needed, %d left on the plan" % (need, acct["left"]))
    print("making %d takes (%d characters), %d at a time…" % (len(jobs), need, WORKERS), flush=True)
    t0, chars, failed = time.time(), 0, []
    with ThreadPoolExecutor(WORKERS) as pool:
        futs = {pool.submit(one_take, cast, who, name, text, k, st): (who, name, k) for who, name, text, k in jobs}
        for f in futs:
            who, name, k = futs[f]
            try:
                chars += f.result()
            except Exception as e:  # one bad take doesn't stop the rest
                failed.append("%s.%s t%d: %s" % (who, name, k, str(e)[:160]))
            save(st)
    write_batch()
    for f in failed[:10]:
        print("  FAILED " + f)
    print("made %d takes, %d characters (about $%.2f at $%.2f per 1k) in %.0f s"
          % (len(jobs) - len(failed), chars, chars / 1000.0 * el.PRICE_PER_1K, el.PRICE_PER_1K, time.time() - t0))
    return len(failed)


def write_batch():
    cast = el_cast.load()
    st = state()
    pk = picks()
    items = []
    for who, name, key, text in plan():
        if not os.path.exists(take_path(who, name, 1)):
            continue
        aid = "%s.%s" % (who, name)
        info = {}
        for k in range(1, 10):
            p = take_path(who, name, k)
            if os.path.exists(p):
                rel = os.path.relpath(p, BATCH_DIR).replace(os.sep, "/")
                info[rel] = pk.get(aid, {}).get("labels", {}).get(rel, "")
        tdir = os.path.join(BATCH_DIR, who, ".takes")
        if os.path.isdir(tdir):
            for f in sorted(os.listdir(tdir)):
                if f.startswith(name + ".r"):
                    info[os.path.relpath(os.path.join(tdir, f), BATCH_DIR).replace(os.sep, "/")] = "rejected earlier"
        c = cast.get(who, {})
        voice = "the advisor's own voice, cloned" if c.get("kind") == "clone" else "design card %s" % c.get("card")
        say = words(who, name, text, st)
        items.append({"id": aid, "kind": "audio", "group": who, "label": "%s · v2.8 · ElevenLabs v4 · %s" % (name, voice), "text": text,
                      "file": os.path.relpath(take_path(who, name, 1), BATCH_DIR).replace(os.sep, "/"),
                      "target": os.path.relpath(base.game_path(who, name), ROOT).replace(os.sep, "/"),
                      "meta": {"voice": "elevenlabs:%s" % c.get("voice_id", "?"), "engine": "ElevenLabs %s, %s" % (el.V4, voice),
                               "context": CONTEXT.get(key, ""), "speak": say if say != base.spoken(text) else "",
                               "take_info": info}})
    me = os.path.relpath(os.path.abspath(__file__), ROOT).replace(os.sep, "/")
    os.makedirs(BATCH_DIR, exist_ok=True)
    out = os.path.join(BATCH_DIR, "batch.json")
    with io.open(out + ".tmp", "w", encoding="utf-8") as f:
        json.dump({"batch": BATCH, "title": "v2.8 weather: the forecasts in the advisor's own voice, and the rivals' words on it (2 takes each; pick one, or reject both)",
                   "actions": [
                       {"id": "install", "kind": "install", "label": "Put kept takes in the game",
                        "help": "Each kept take becomes that line's voice; a line whose every take has a voice leaves the waiting list. Then Godot re-imports.",
                        "cmd": ["python3", me, "--install"], "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]},
                       {"id": "regen", "kind": "regen", "label": "Redo rejected",
                        "help": "New takes of every rejected line in the same voice (ElevenLabs characters). A note becomes direction "
                                "for the words; the rejected take stays beside the new ones.",
                        "cmd": ["python3", me, "--regen"], "spends": True,
                        "options": [{"flag": "--takes", "label": "Takes per line", "type": "int", "default": 3, "min": 1, "max": 6},
                                    {"flag": "--no-notes", "label": "Ignore the notes", "type": "bool", "default": False}]}],
                   "items": items}, f, indent=1, ensure_ascii=False)
    os.replace(out + ".tmp", out)
    print("batch %s: %d takes to hear (of %d lines)" % (BATCH, len(items), len(plan())))


def voiced_keys():
    """{who: [keys]} of the waiting lines whose every take now has a voice in the game"""
    d = doc()
    out = {}
    for who, keys in d.get("unvoiced", {}).items():
        for key in [k for k in keys if k in WEATHER_KEYS]:
            v = d["lines"].get(who, {}).get(key, "")
            n = len(v) if isinstance(v, list) else 1
            names = [key if i == 0 else "%s_v%d" % (key, i + 1) for i in range(n)]
            if all(os.path.exists(base.game_path(who, nm)) for nm in names):
                out.setdefault(who, []).append(key)
    return out


def install():
    dry = "--dry-run" in sys.argv
    subprocess.run([sys.executable, os.path.join(ROOT, "tools", "review", "review.py"), "apply", BATCH] + (["--dry-run"] if dry else []), check=True)
    done = voiced_keys()
    if done and not dry:
        raw = io.open(LINES_JSON, encoding="utf-8", newline="").read()
        nl = "\r\n" if "\r\n" in raw else "\n"
        d = json.loads(raw)
        for who, keys in done.items():
            d["unvoiced"][who] = [k for k in d["unvoiced"].get(who, []) if k not in keys]
            if not d["unvoiced"][who]:
                del d["unvoiced"][who]
        io.open(LINES_JSON, "w", encoding="utf-8", newline="").write(json.dumps(d, indent=1, ensure_ascii=False).replace("\n", nl))
    for who, keys in done.items():
        print("%s now speaks: %s" % (who, ", ".join(keys)))
    for godot in (os.path.expanduser("~/Downloads/Godot.app/Contents/MacOS/Godot"),
                  os.path.expanduser("~/Documents/godot/Godot_v4.7.1-stable_win64_console.exe")):
        if not dry and os.path.exists(godot):
            print("importing into Godot…", flush=True)
            subprocess.run([godot, "--headless", "--path", ROOT, "--import"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            print("imported: the kept takes are in the game")
            break


def pick():
    """Claude's picks as verdicts: the picked take of every line still pending is accepted (marked "by": "claude",
    with no note, so the lessons' notes stay the owner's); a line with no pick stays pending, words without a voice."""
    sys.path.insert(0, os.path.join(ROOT, "tools", "review"))
    import review
    pk = picks()
    if not pk:
        sys.exit("no claude_picks.json in %s" % BATCH_DIR)
    write_batch()
    d = review.batch_dir(BATCH)
    given = review.load_review(d)["items"]
    done, none = [], []
    for it in review.merged_batch(BATCH)["items"]:
        p = pk.get(it["id"], {})
        if (given.get(it["id"]) or {}).get("verdict", "pending") != "pending":
            continue  # the owner's verdict stands
        if not p.get("take"):
            none.append(it["id"])
            continue
        review.decide(BATCH, it["id"], "accept", take=p["take"])
        done.append(it["id"])
    rv = review.load_review(d)
    for i in done:
        rv["items"][i]["by"] = "claude"
    review.atomic_write_json(d / "review.json", rv)
    print("accepted Claude's pick on %d lines; %d left with no voice: %s" % (len(done), len(none), ", ".join(none) or "none"))


def regen():
    sys.path.insert(0, os.path.join(ROOT, "tools", "review"))
    import review
    import notes
    takes = 3
    if "--takes" in sys.argv:
        takes = max(1, min(6, int(sys.argv[sys.argv.index("--takes") + 1])))
    use_notes = "--no-notes" not in sys.argv
    rejected = [it for it in review.merged_batch(BATCH)["items"] if it["status"] == "reject"]
    if not rejected:
        print("nothing rejected")
        return
    st = state()
    texts = {"%s.%s" % (w, n): t for w, n, _, t in plan()}
    directed = []
    for it in rejected:
        aid = it["id"]
        who, _, name = aid.partition(".")
        ent = st.setdefault(aid, {"round": 1})
        ent["round"] = int(ent.get("round", 1)) + 1
        if use_notes and notes.meaningful(it.get("note")):
            directed.append({"id": aid, "text": texts.get(aid, ""), "speak": words(who, name, texts.get(aid, ""), st), "note": it["note"], "who": who})
        tdir = os.path.join(BATCH_DIR, who, ".takes")
        os.makedirs(tdir, exist_ok=True)
        main = take_path(who, name, 1)
        if os.path.exists(main):
            n = 1 + sum(1 for f in os.listdir(tdir) if f.startswith(name + ".r"))
            os.replace(main, os.path.join(tdir, "%s.r%d.mp3" % (name, n)))
        for k in range(2, 10):
            if os.path.exists(take_path(who, name, k)):
                os.remove(take_path(who, name, k))
    if directed:
        print("reading %d note%s…" % (len(directed), "s" if len(directed) != 1 else ""), flush=True)
        for aid, (speak, why, how) in notes.rewrite_speech(directed).items():
            st[aid]["speak"] = speak
            print("  direction (%s): %s: %r%s" % (how, aid, speak, "  (" + why + ")" if why else ""))
    save(st)
    generate(takes, only={it["id"] for it in rejected})


if __name__ == "__main__":
    if "--install" in sys.argv:
        install()
    elif "--regen" in sys.argv:
        regen()
    elif "--pick" in sys.argv:
        pick()
    elif "--batch" in sys.argv:
        write_batch()
    elif "--plan" in sys.argv:
        p = plan()
        n = sum(len(base.spoken(t)) for _, _, _, t in p) * TAKES
        print("%d lines x %d takes: %d characters, about $%.2f at $%.2f per 1k" % (len(p), TAKES, n, n / 1000.0 * el.PRICE_PER_1K, el.PRICE_PER_1K))
        cast = el_cast.load()
        for who in ORDER:
            print("  %-8s %3d lines  %s" % (who, sum(1 for w, _, _, _ in p if w == who), cast.get(who, {}).get("voice_id", "NO VOICE")))
    else:
        sys.exit(1 if generate() else 0)
