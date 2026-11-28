#!/usr/bin/env python3
"""v2.8, the record lane: the Marshal's Road's medal painted, in bronze, silver and gold.

The ending pins a posting's medal on its shelf (game/ui/game_over.gd `_road_medal`), drawn in code by
game/ui/medal.gd until its picture is installed at assets/medals/road_<metal>.webp. This script asks Ludo for two
takes of each metal into the review batch `v28r_road` and nothing more; a picture reaches the game only through the
batch's install step: the owner's verdict, or (at his word for v2.7's decorations, carried to tonight's sprint) Claude's
pick until he decides (CLAUDE_PICKS below).

    python tools/ludo/v28r_content.py --cost            # what a run would spend (free)
    python tools/ludo/v28r_content.py --make            # write the manifest, generate what's missing, build the batch
    python tools/ludo/v28r_content.py --batch           # rebuild review/v28r_road/batch.json from what's there
    python tools/ludo/v28r_content.py --install         # copy the accepted takes to assets/medals/ (the batch's button)
    python tools/ludo/v28r_content.py --install --picks # and Claude's pick for each metal not yet decided

Never replaces an existing asset: road_<metal>.webp are new files.
"""
import json
import os
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import v27r_content as base  # noqa: E402  (prep, ribbon_words: one picture style for every decoration)

ROOT = base.ROOT
MAN = base.MAN
BATCH = "v28r_road"
BD = os.path.join(ROOT, "review", BATCH)
RAW = "review/%s/raw" % BATCH
TARGET = "assets/medals/road_%s.webp"
METALS = ["bronze", "silver", "gold"]
## the ribbon the ending's code drawing gives a posting's medal (game_over.gd `_road_medal`)
RIBBON = ["1f3558", "d9b45a", "9c2b22", "d9b45a", "1f3558"]
## two takes of each: the Road as a star (the code drawing's shape) and as a round medal
TAKES = {
    "a": "an eight-pointed star of faceted rays",
    "b": "a round medal with a raised rim",
}
## what is raised on its face, said as the shape the eye must find (docs/PROMPTING.md: numerals and words come out garbled)
DEVICE = ("a narrow road winding up a steep mountain from the bottom edge to a small regimental flag planted on the "
          "summit at the top, the road drawn as one clear zigzag line")

## Claude's pick for each metal, which `--install --picks` puts in the game until the owner decides. Set once the takes
## have been looked at (docs/v28/record.md says why); the owner's verdict always wins.
## (11-27: the round medal, take B, for all three: at the shelf's 52 by 74 the road's zigzag and the summit's flag read
## on its face, and the star's rays crowd them; the three are one set)
CLAUDE_PICKS = {"bronze": "b", "silver": "b", "gold": "b"}
CLAUDE_NOTES = {"silver": "its flag is the smallest of the three"}


def prompt_of(metal, take):
    return ("A single Napoleonic-era military campaign medal, as awarded to an officer around 1810: %s in %s, hanging from a "
            "short folded silk ribbon %s, with a small metal bar at the ribbon's top. Raised on its face: %s, crisply struck. "
            "Seen straight on, upright and centred, the whole decoration and its ribbon in frame with generous empty margin on "
            "every side, on a plain flat white background. Rich hand-painted detail, soft light from the upper left glinting on "
            "the metal, a slight wear on the edges, the colours deep and true."
            % (TAKES[take], base.METALS[metal], base.ribbon_words(RIBBON), DEVICE))


def items():
    return [(metal, take) for metal in METALS for take in sorted(TAKES)]


def entries():
    return [{"id": "v28r_road_%s_%s" % (metal, take), "kind": "image", "type": "item-icon", "art_style": "Hand-Painted",
             "aspect": "ar_3_4", "style": False, "cutout": True, "out": "%s/%s_%s" % (RAW, metal, take),
             "prompt": prompt_of(metal, take), "v": 1} for metal, take in items()]


def write_manifest():
    man = json.load(open(MAN, encoding="utf-8"))
    mine = {e["id"]: e for e in entries()}
    man["assets"] = [a for a in man["assets"] if a["id"] not in mine] + list(mine.values())
    with open(MAN, "w", encoding="utf-8") as f:
        json.dump(man, f, indent=1)
        f.write("\n")


def raw_of(name):
    for ext in (".png", ".webp", ".jpg"):
        p = os.path.join(ROOT, RAW, name + ext)
        if os.path.exists(p):
            return p
    return ""


def write_batch():
    os.makedirs(os.path.join(BD, "medals", ".takes"), exist_ok=True)
    out = []
    for metal in METALS:
        files = {}
        for take in sorted(TAKES):
            src = raw_of("%s_%s" % (metal, take))
            rel = "medals/.takes/road_%s_%s.webp" % (metal, take)
            if src:
                base.prep(src, os.path.join(BD, rel))
                files[take] = rel
        pick = CLAUDE_PICKS.get(metal, "a")
        main = "medals/road_%s.webp" % metal
        if pick in files:
            shutil.copyfile(os.path.join(BD, files[pick]), os.path.join(BD, main))
        item = {"id": "road_" + metal, "kind": "image", "group": "the Marshal's Road", "label": "The Road's medal, %s" % metal,
                "text": "A posting's medal on the ending's shelf (%s, the star or the round medal, a road climbing to a flag)" % metal,
                "prompt": prompt_of(metal, pick), "target": TARGET % metal, "file": main,
                "take_label": "take %s" % pick.upper(),
                "takes": [{"file": files[t], "label": "take %s (%s)" % (t.upper(), "star" if t == "a" else "round")} for t in sorted(files) if t != pick]}
        if metal in CLAUDE_PICKS:
            item["text"] += "  · Claude's pick, in the game until you decide" + (": " + CLAUDE_NOTES[metal] if metal in CLAUDE_NOTES else "") + "."
            item["meta"] = {"take_info": {main: "Claude's pick"}}
        out.append(item)
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    actions = [{"id": "install", "kind": "install", "label": "Install accepted",
                "help": "Copies each accepted picture to assets/medals/road_<metal>.webp, where the ending's shelf shows it in place of the one drawn in code.",
                "cmd": ["python3", script, "--install"], "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]}]
    batch = {"batch": BATCH, "title": "v2.8 the record: the Marshal's Road's medal, painted", "actions": actions, "items": out}
    with open(os.path.join(BD, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: %d items" % (BATCH, len(out)))


def install(dry, picks=False):
    p = os.path.join(BD, "review.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    v = data.get("items", {}) if isinstance(data, dict) else {}
    n = 0
    for metal in METALS:
        e = v.get("road_" + metal, {}) if isinstance(v, dict) else {}
        verdict = str(e.get("verdict", ""))
        dst = os.path.join(ROOT, TARGET % metal)
        if verdict == "accept":
            rel = str(e.get("pick") or "medals/road_%s.webp" % metal)
        elif verdict == "reject":
            for q in (dst, dst + ".import"):
                if os.path.exists(q):
                    print(("would take out" if dry else "take out"), os.path.relpath(q, ROOT))
                    if not dry:
                        os.remove(q)
            continue
        elif picks and metal in CLAUDE_PICKS:
            rel = "medals/road_%s.webp" % metal
        else:
            continue
        src = os.path.join(BD, rel)
        print(("would copy" if dry else "copy"), os.path.relpath(src, ROOT), "->", os.path.relpath(dst, ROOT))
        if not dry and os.path.exists(src):
            shutil.copyfile(src, dst)
            n += 1
    print("installed %d" % n)


def main(argv):
    if "--cost" in argv:
        print("%d pictures: about %.1f credits (an image 0.5, its cut-out 0.5)" % (len(items()), len(items()) * 1.0))
        return
    if "--install" in argv:
        install("--dry-run" in argv, "--picks" in argv)
        return
    if "--batch" in argv:
        write_batch()
        return
    if "--make" in argv:
        write_manifest()
        rc = subprocess.call([sys.executable, os.path.join(ROOT, "tools", "ludo", "ludo.py"), "--jobs", "6"] + [e["id"] for e in entries()], cwd=ROOT)
        write_batch()
        sys.exit(rc)
    print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
