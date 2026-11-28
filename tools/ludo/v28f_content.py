#!/usr/bin/env python3
"""v2.8, the battlefield lane: three sounds for a battle's beats, generated into the review batch `v28f_sounds`.

The game is whole without them: game/ui/battle_feel.gd asks `Audio.has_sfx` and falls back to the sounds the
game already has (the drumroll, a cannon and drum, nothing for the groan) until a pick is installed.

    python tools/ludo/v28f_content.py --make             # generate two takes of each (about 2 credits a take)
    python tools/ludo/v28f_content.py --batch            # rebuild review/v28f_sounds/batch.json from what's there
    python tools/ludo/v28f_content.py --install          # the accepted takes into assets/audio/sfx/ (the batch's button)
    python tools/ludo/v28f_content.py --install --picks  # and Claude's pick for each one not yet decided (v2.8's sprint)

Ludo's own output stays in review/v28f_sounds/raw (review/ is gitignored); only an installed pick reaches the game.
"""
import json
import os
import shutil
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BATCH = "v28f_sounds"
BD = os.path.join(ROOT, "review", BATCH)
TARGET = "assets/audio/sfx/%s"

## id -> (game name, duration, prompt, what it's for). Prompts by docs/PROMPTING.md: one sound, said as what is heard,
## outdoors, no music where music would fight the score
SOUNDS = {
    "groan": ("groan", 2.0,
              "a company of about forty soldiers groaning together in dismay as their side loses, a low disappointed "
              "\"ohhh\" from many men's voices outdoors on a battlefield, falling away, no music",
              "the result heard from his side: his men groan when a battle of his is lost (the winner's cheer is his when he wins)"),
    "roll_deciding": ("roll_deciding", 1.4,
                      "a tight military snare drum roll building quickly in a crescendo for one second and stopping dead, "
                      "outdoors, one drum, no music",
                      "under the dice of a throw that can end the battle (it stops as the dice land)"),
    "capital_sting": ("capital_sting", 2.5,
                      "a single huge orchestral brass and timpani hit, a dark dramatic stinger as a great city falls, "
                      "one chord that rings out and decays, no melody",
                      "the moment a capital is taken on the battlefield (the report's bell, capital_fall, comes after it)"),
}
PICKS = {"groan": "a", "roll_deciding": "a", "capital_sting": "a"}  ## Claude's picks (v2.8: the sprint installs its picks), chosen by their envelopes, not by ear: the groan that holds and falls away, the roll that is the louder of two alike, the sting with the harder attack


def raw(gid, take):
    return os.path.join(BD, "raw", "%s%s" % (gid, "" if take == 1 else ".t%d" % take))


def found(base):
    for ext in (".mp3", ".wav", ".ogg"):
        if os.path.exists(base + ext):
            return base + ext
    return ""


def make():
    sys.path.insert(0, os.path.dirname(__file__))
    if not os.environ.get("LUDO_API_KEY"):
        ## a worktree has no .env.local of its own: the main checkout's (read, never printed)
        main_env = os.path.abspath(os.path.join(ROOT, "..", "..", "..", ".env.local"))
        if os.path.exists(main_env):
            for line in open(main_env):
                for sep in ("=", ":"):
                    if line.startswith("LUDO_API_KEY" + sep):
                        os.environ["LUDO_API_KEY"] = line.split(sep, 1)[1].strip().strip('"')
    import ludo
    ludo.KEY = ludo.api_key()
    c = ludo.account()
    print("credits before: %.1f" % c.get("available", 0))
    man = json.load(open(ludo.MANIFEST))
    style = man["style"]
    os.makedirs(os.path.join(BD, "raw"), exist_ok=True)
    assets = []
    for gid, (name, dur, prompt, _why) in SOUNDS.items():
        a = {"id": "v28f_sfx_" + gid, "kind": "sfx", "duration": dur, "prompt": prompt,
             "out": os.path.relpath(raw(gid, 1), ROOT).replace("\\", "/"), "takes": 2}
        ludo.MANIFEST_V[a["id"]] = 1
        assets.append(a)
    assets = ludo.with_takes(assets)
    failures = []
    ludo.worker(assets, style, False, failures)
    c2 = ludo.account()
    print("credits after: %.1f (spent %.1f)" % (c2.get("available", 0), c.get("available", 0) - c2.get("available", 0)))
    if failures:
        print("FAILED:", failures)
    write_batch()


def takes_of(gid):
    """[(label, path)] for every take on disk: take A the first, B the second (ludo.py's .takes/ folder)."""
    out = []
    first = found(raw(gid, 1))
    if first:
        out.append(("a", first))
    tdir = os.path.join(BD, "raw", ".takes")
    if os.path.isdir(tdir):
        for f in sorted(os.listdir(tdir)):
            if f.startswith(gid + ".t2."):
                out.append(("b", os.path.join(tdir, f)))
    return out


def write_batch():
    items = []
    for gid, (name, dur, prompt, why) in SOUNDS.items():
        takes = takes_of(gid)
        if not takes:
            continue
        rel = os.path.relpath(takes[0][1], BD).replace("\\", "/")
        item = {"id": gid, "kind": "audio", "group": "the battlefield", "label": name, "text": why, "prompt": prompt,
                "target": TARGET % name, "file": rel}
        if len(takes) > 1:
            item["takes"] = [{"file": os.path.relpath(p, BD).replace("\\", "/"), "label": "take %s" % k.upper()} for k, p in takes[1:]]
            item["take_label"] = "take A"
        if gid in PICKS:
            item["text"] += "  · Claude's pick, in the game until you decide: take %s." % PICKS[gid].upper()
        items.append(item)
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    batch = {"batch": BATCH, "title": "v2.8 the battlefield: a groan, a deciding roll, a capital's sting", "items": items,
             "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                          "help": "Copies each accepted take to assets/audio/sfx/, where the battlefield plays it.",
                          "cmd": ["python3", script, "--install"]}]}
    os.makedirs(BD, exist_ok=True)
    with open(os.path.join(BD, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: %d items" % (BATCH, len(items)))


def install(picks):
    p = os.path.join(BD, "review.json")
    v = json.load(open(p, encoding="utf-8")).get("items", {}) if os.path.exists(p) else {}
    for gid, (name, _d, _p, _w) in SOUNDS.items():
        e = v.get(gid, {})
        takes = dict(takes_of(gid))
        want = ""
        if e.get("verdict") == "accept":
            pk = str(e.get("pick", ""))
            want = next((k for k, path in takes.items() if pk and path.replace("\\", "/").endswith(pk)), "a")
        elif e.get("verdict") == "reject":
            for ext in (".mp3", ".wav", ".ogg"):
                dst = os.path.join(ROOT, TARGET % name + ext)
                if os.path.exists(dst):
                    os.remove(dst)
                    print("removed", dst)
            continue
        elif picks and gid in PICKS:
            want = PICKS[gid]
        if want and want in takes:
            src = takes[want]
            dst = os.path.join(ROOT, TARGET % name + os.path.splitext(src)[1])
            shutil.copyfile(src, dst)
            print("installed %s (take %s) -> %s" % (gid, want.upper(), os.path.relpath(dst, ROOT)))


if __name__ == "__main__":
    args = sys.argv[1:]
    if "--make" in args:
        make()
    elif "--batch" in args:
        write_batch()
    elif "--install" in args:
        install("--picks" in args)
    else:
        print(__doc__)
