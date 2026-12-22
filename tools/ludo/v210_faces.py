#!/usr/bin/env python3
"""v2.10: the commander with no face chosen moves (batch v210_player_moves): breathing at rest, a win, a loss, a fall,
two takes each (four of the breathing), made and packed exactly as v24_content.py makes the other faces', from assets/portraits/player.png
(batch v210_player, take C). Install puts a kept take's sheet and json at assets/portraits/loops/player_<clip>.*.

    python3 tools/ludo/v210_faces.py --cost | --make | --batch | --picks
    python3 tools/ludo/v210_faces.py --install [--batch-name v210_player_moves] [--dry-run]   # the table's button
Into the review table: python3 tools/ludo/v210_content.py --import v210_player_moves
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import v24_content as F
import v210_content as C

BATCH = "v210_player_moves"
RAW = "review/%s/raw" % BATCH
CLIPS = {"idle": "at rest", "win": "a win", "lose": "a loss", "dead": "fallen"}
KEEP = "His eyes stay hidden in the shadow under the hat's brim from beginning to end."
F.RAW = RAW
F.batch_dir = lambda: os.path.join(C.CLOUD, BATCH)
F.PLAYERS["player"] = ("commander whose eyes are hidden in shadow under his hat", "his", "black bicorne hat", KEEP)
F.LOOPS[("player", "idle")] = "breathes slowly, his shoulders rising and falling a little, his head nearly still. " + KEEP
F.PLAYER_MOTIONS = {
    "win": "lifts his chin a little as his mouth widens into a proud, confident smile and gives one firm nod,",
    "lose": "sets his jaw and presses his lips into a hard grim line, breathing out sharply through his nose as his head dips a little,",
    "dead": "lets his mouth go slack with exhaustion, slowly bows his head so the hat's brim hides his whole face, his shoulders sinking, and stays still with his head bowed to the end.",
}


def items():
    out = []
    for clip in CLIPS:
        e = F.entry("player", clip)
        e["id"] = "v210_player_" + clip
        e.pop("group", None)
        out += [(clip, 1, dict(e)), (clip, 2, dict(e, id=e["id"] + "~t2", out="%s/.takes/player_%s.t2" % (RAW, clip)))]
        if clip == "idle":  ## the first two opened his mouth as he breathed, as if to speak
            shut = "breathes slowly through his nose, his lips gently closed and still from beginning to end, his shoulders rising and falling a little, his head nearly still. " + KEEP
            out += [(clip, k, dict(e, id="%s~t%d" % (e["id"], k), prompt=shut, out="%s/.takes/player_%s.t%d" % (RAW, clip, k))) for k in (3, 4)]
    return out


def raw(e):
    return os.path.join(C.ROOT, e["out"] + ".webp"), os.path.join(C.ROOT, e["out"] + ".json")


def write():
    bd = F.batch_dir()
    os.makedirs(bd, exist_ok=True)
    st = F.load_json(os.path.join(bd, "state.json"), {}) or {}
    n = C.notes()
    rows = {}
    for clip, k, e in items():
        key = "player_%s_%s" % (clip, "abcd"[k - 1])
        src, js = raw(e)
        if not os.path.exists(src):
            continue
        if key not in st:
            st[key] = F.pack("player", clip, k, src, js)
        s = st[key]
        words = "%s; from the portrait: %.1f in, %.1f out" % (s["grid"], s["likeness"]["start"], s["likeness"]["end"])
        if n["flags"].get(key):
            words += "; " + n["flags"][key]
        if n["picks"].get("player_" + clip) == "abcd"[k - 1]:
            words = "Claude's pick, provisionally in the game; " + words
        rows.setdefault(clip, []).append((F.review_of("player", clip, k) + F.PREVIEW, "take " + "ABCD"[k - 1], words, e["prompt"], "abcd"[k - 1]))
    F.save_json(os.path.join(bd, "state.json"), st, indent=1)
    out = []
    for clip, takes in rows.items():
        first = next((t for t in takes if t[4] == n["picks"].get("player_" + clip)), takes[0])
        out.append({"id": "player_" + clip, "kind": "image", "group": "The player's face", "label": "No face chosen: " + CLIPS[clip], "text": first[3], "prompt": first[3],
                    "file": first[0], "take_label": first[1], "takes": [{"file": t[0], "label": t[1]} for t in takes if t is not first],
                    "target": "assets/portraits/loops/player_%s.webp" % clip, "meta": {"take_info": {t[0]: t[2] for t in takes}, "lane": C.LANE,
                    "context": "The player's face in the bar and the roster, until a face is chosen in Setup"}})
    me = "tools/ludo/v210_faces.py"
    F.save_json(os.path.join(bd, "batch.json"), {"batch": BATCH, "title": "v2.10 the commander with no face chosen, moving", "items": out, "actions": [
        {"id": "install", "kind": "install", "label": "Install accepted", "help": "Copies each kept take's sheet and json into the game.",
         "cmd": ["python3", me, "--install", "--batch-name", BATCH], "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]}]}, indent=1)
    print("batch %s: %d clips" % (BATCH, len(out)))


def put(folder, preview, clip, dry=False):
    stem = os.path.join(folder, preview[: -len(F.PREVIEW)] + F.SHEET)
    for ext in (".webp", ".json"):
        dst = os.path.join(C.ROOT, "assets/portraits/loops/player_%s%s" % (clip, ext))
        print("%s%s -> %s" % ("(dry run) " if dry else "", os.path.relpath(stem + ext, C.ROOT), os.path.relpath(dst, C.ROOT)))
        if not dry:
            shutil.copyfile(stem + ext, dst)


def main(argv):
    if "--cost" in argv:
        print("about %d credits" % sum(4 if c == "idle" else 9 for c, k, e in items()))
    elif "--make" in argv:
        import ludo
        from concurrent.futures import ThreadPoolExecutor
        ludo.LEDGER = C.LEDGER
        ludo.KEY = ludo.api_key()
        bad = []
        with ThreadPoolExecutor(max_workers=4) as ex:
            for _, _, e in items():
                ex.submit(ludo.worker, [e], {"image": "", "art_style": ""}, False, bad)
        print("FAILED: %s" % bad if bad else "made")
        write()
    elif "--batch" in argv:
        write()
    elif "--picks" in argv:
        for clip in CLIPS:
            t = C.notes()["picks"].get("player_" + clip)
            if t:
                put(F.batch_dir(), F.review_of("player", clip, "abcd".index(t) + 1) + F.PREVIEW, clip)
    elif "--install" in argv:
        bd = os.path.join(C.ROOT, "review", BATCH)
        marks = (F.load_json(os.path.join(bd, "review.json"), {}) or {}).get("items", {})
        for it in json.load(open(os.path.join(bd, "batch.json"), encoding="utf-8"))["items"]:
            m = marks.get(it["id"], {})
            if m.get("verdict") == "accept":
                put(bd, m.get("pick") or it["file"], it["id"].replace("player_", ""), "--dry-run" in argv)
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
