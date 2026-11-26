#!/usr/bin/env python3
"""v2.7 the voices lane (batch `v27v_voices`): every line v2.7 wrote, in the cast's ElevenLabs v4 voices
(tools/elevenlabs/cast.json: the advisor's own voice cloned, a designed voice for each commander), 2 takes
each. The lines are the ones lines.json lists under "unvoiced": the grudges, the quarrels and their answers,
a capital taken back, a region won, a rival's fall, the comeback, the last stand, the war's last round, and
the greetings that know the last war. They're in the game as words already (a line with no voice shows its
bubble and holds for a reading time); a kept take gives one its voice.

Nothing goes into the game until the owner keeps a take in the review table.

    python tools/elevenlabs/el_v27v.py --plan     # the lines, the characters, the cost; no calls
    python tools/elevenlabs/el_v27v.py            # make what's missing (resumable), write the batch
    python tools/elevenlabs/el_v27v.py --install  # the table's button: kept takes into the game, their keys
                                                  # off the "unvoiced" list once every take of a line has a voice
    python tools/elevenlabs/el_v27v.py --regen    # re-roll the rejected; a note steers the words
    python tools/elevenlabs/el_v27v.py --pick     # Claude's picks (claude_picks.json) as verdicts, then --install

The owner's call on this batch (11-26): "Install Claude's picks, I review after". The picks, with why, are in
review/v27v_voices/claude_picks.json (and docs/v27/voices.md); each take's chip in the table says how it measured.
--pick accepts the picked take of every line still pending, and leaves a line with no pick pending: it never
changes a verdict the owner has given, so overturning one in the table and installing again is all it takes.

The batch is review/v27v_voices in the checkout this runs in (paths in it are relative: copy the folder
into another checkout's review/ to review it there).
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

BATCH = "v27v_voices"
BATCH_DIR = os.path.join(ROOT, "review", BATCH)
LINES_JSON = os.path.join(ROOT, "game", "data", "lines.json")
TAKES = 2  ## new lines get 2 takes (docs/PROMPTING.md, rule 5)
WORKERS = 4
ORDER = ["varek", "ysolde", "quill", "oren", "hask", "imre", "advisor"]

## when each line is heard, for the table (and for the redo that reads a note)
CONTEXT = {
    "greet_victor": "his greeting, when he beat you in your last war",
    "greet_beaten": "his greeting, when you beat him in your last war",
    "greet_ahead": "his greeting, when he leads your record by two or more",
    "greet_behind": "his greeting, when you lead your record by two or more",
    "grudge_capital": "as he marches on you, who took his capital",
    "grudge_walkin": "as he marches on you, who walked into a land he'd left bare",
    "grudge_region": "as he marches on you, who broke his region",
    "revenge": "he takes back his capital, or takes the capital of the one who took his",
    "region": "he completes a region",
    "rival_out": "another rival is knocked out",
    "finisher": "he knocks you out of the war",
    "comeback": "last at the halfway mark, he takes the lead",
    "last_round": "the war's last orders open",
    "quarrel": "to another rival who has taken his lands, as he marches on him",
    "retort": "his answer to a rival's threat",
    "region_them": "a rival has completed a region",
    "region_lost": "a rival has broken our region",
    "comeback_us": "last at the halfway mark, we take the lead",
    "comeback_them": "a rival who was last at halfway takes the lead from us",
    "last_lands": "we're down to our last lands",
    "final_reveal": "the war's last orders open",
    "capital_back": "we take our capital back",
    ## the claim (rules 24: a Capital war, Secret orders): reaching the goal is a claim that wins if it stands a round
    "claim_crowns": "he has made his claim to the war: the crowns it takes (Capital war); the table has one round to break it",
    "claim_orders": "his secret orders are done, and so revealed: his claim to the war; the table has one round to break it",
    "claim_lost": "his claim to the war is broken, one round from winning it",
    "claim_breaker": "to you: he has just broken your claim to the war",
    "claim_crowns_us": "as the round opens: our claim on the crowns stands; hold them this round and the war is ours",
    "claim_orders_us": "as the round opens: our orders are done and revealed; hold on this round and the war is ours",
    "claim_crowns_them": "as the round opens: a rival's claim on the crowns stands; take one back this round or lose the war",
    "claim_orders_them": "as the round opens: a rival's orders are done and revealed; break them this round or lose the war",
    "claim_broken_them": "relief: a rival's claim to the war has been broken",
    "claim_broken_us": "our claim to the war has been broken, one round from winning",
}


def doc():
    return json.load(io.open(LINES_JSON, encoding="utf-8"))


def plan():
    """[(who, name, key, text)]: every take of every line still waiting on its voice, in ORDER"""
    d = doc()
    out = []
    for who in ORDER:
        for key in d.get("unvoiced", {}).get(who, []):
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
        items.append({"id": aid, "kind": "audio", "group": who, "label": "%s · v2.7 · ElevenLabs v4 · %s" % (name, voice), "text": text,
                      "file": os.path.relpath(take_path(who, name, 1), BATCH_DIR).replace(os.sep, "/"),
                      "target": os.path.relpath(base.game_path(who, name), ROOT).replace(os.sep, "/"),
                      "meta": {"voice": "elevenlabs:%s" % c.get("voice_id", "?"), "engine": "ElevenLabs %s, %s" % (el.V4, voice),
                               "context": CONTEXT.get(key, ""), "speak": say if say != base.spoken(text) else "",
                               "take_info": info}})
    me = os.path.relpath(os.path.abspath(__file__), ROOT).replace(os.sep, "/")
    os.makedirs(BATCH_DIR, exist_ok=True)
    out = os.path.join(BATCH_DIR, "batch.json")
    with io.open(out + ".tmp", "w", encoding="utf-8") as f:
        json.dump({"batch": BATCH, "title": "v2.7 rivals who remember: the new lines in the cast's voices (2 takes each; pick one, or reject both)",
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
        for key in keys:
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
