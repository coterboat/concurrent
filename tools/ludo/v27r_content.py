#!/usr/bin/env python3
"""v2.7, the record lane: a picture for each of the service record's decorations.

The game is whole without them: game/ui/medal.gd draws every decoration in code (a ribbon in its colours,
a body in its metal and shape, its device) until its picture is installed at assets/medals/<id>.webp.
This script asks Ludo for a picture of each, generated into the review batch `v27r_medals` and nothing
more: a picture reaches the game only when the owner accepts it in the review table and installs it (or, at his
word in v2.7, as Claude's pick until he decides: CLAUDE_LEFT_IN_CODE below).

    python tools/ludo/v27r_content.py --cost          # what a run would spend (free)
    python tools/ludo/v27r_content.py --make          # write the manifest, generate what's missing, build the batch
    python tools/ludo/v27r_content.py --make latchkey # just these
    python tools/ludo/v27r_content.py --batch         # rebuild review/v27r_medals/batch.json from what's there
    python tools/ludo/v27r_content.py --redo honest_die broken_sword   # a new take of these, the first kept beside it
    python tools/ludo/v27r_content.py --edit reprieve # an image edit of the nearest take (EDITS), that take kept beside it
    python tools/ludo/v27r_content.py --install       # copy the accepted pictures to assets/medals/ (the batch's button);
                                                      # a rejected one is taken out, back to its drawing in code
    python tools/ludo/v27r_content.py --install --picks   # and Claude's pick for each one not yet decided (v2.7, Alex's word)

The words of each decoration (its name, what it was for, its colours, metal, shape and device) come from
game/core/career.gd, read here so the picture and the case never disagree.
"""
import json
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MAN = os.path.join(ROOT, "tools", "ludo", "manifest.json")
CAREER = os.path.join(ROOT, "game", "core", "career.gd")
BATCH = "v27r_medals"
BD = os.path.join(ROOT, "review", BATCH)
RAW = "review/%s/raw" % BATCH  ## Ludo's own output (review/ is gitignored): never the game's folders
TARGET = "assets/medals/%s.webp"
HEIGHT = 384  ## the picture the game reads: 2:3, tall enough for the case's plate at Large text
PY = "python" if os.name == "nt" else "python3"

COLOURS = {
    "9c2b22": "crimson", "e6dcc4": "ivory", "1f3558": "navy blue", "2f6b3c": "dark green", "d9b45a": "gold",
    "5a3b22": "brown", "16161a": "black", "5b3a7e": "violet", "6b6f76": "steel grey", "d2691e": "orange",
    "2a6a70": "teal",
}
METALS = {"gold": "polished gold", "silver": "bright silver", "bronze": "warm bronze", "iron": "dark blued iron"}
SHAPES = {
    "disc": "a round medal with a raised rim",
    "cross": "a cross pattée, its four arms widening to their ends",
    "star": "an eight-pointed star of faceted rays",
    "shield": "a small heater shield with a raised border",
    "wreath": "a round medal ringed by a wreath of laurel leaves",
}
## what is raised on its face, said as a picture (numerals are said as things: generated letters come out garbled)
DEVICES = {
    "flag": "a regimental flag on its staff", "star": "a five-pointed star", "key": "an old iron door key",
    "bar": "a heavy iron door bolt shot home", "flame": "a single upright flame", "crown": "an imperial crown",
    "crown_cut": "an imperial crown cut through by a sabre", "ember": "a glowing coal with rays around it",
    ## (v2: the first takes drew "a single die showing five" as a button with five holes, "a sword broken in two"
    ## whole, and a compass rose on a star as a plain star. Each now says the shape the eye must find)
    "die": "a small cube-shaped gaming die seen at an angle so that two of its faces show, five pips on the front face and three on the top",
    "dice": "a pair of dice",
    ## (v3: "snapped in two" still came back whole; a hilt with only a stump left is a shape the model draws)
    "sword": "the hilt of a sword pointing upward with only a short jagged stump of blade left above its guard, the rest of the blade broken away",
    "scales": "a pair of balance scales, perfectly level", "square": "a tiny infantry square of eight soldiers",
    "sabres": "two crossed cavalry sabres", "IV": "four small stars in a row", "packet": "a folded letter closed with a wax seal",
    "tower": "a castle tower with battlements", "III": "three small laurel wreaths in a row", "X": "a ring of ten small stars",
    "compass": "a round raised boss at the star's centre engraved with a mariner's compass rose: a thin ring, a long needle pointing north and three shorter points for east, south and west", "VI": "six tiny regimental standards spread in a fan", "spur": "a cavalry spur with its star rowel",
    "pennant": "a ship's long pennant flying from a mast", "book": "a closed ledger with brass corners",
    "baton": "a marshal's baton studded with stars", "signet": "a signet ring", "glass": "a brass naval spyglass",
    ## (v2.7's Reprieve: a broken thing said as the shape the eye must find, as the sword taught us)
    ## (v2: the first take drew a plain silver boss; the seal now has its colour, the cross's centre to sit on, and its crack said edge to edge)
    "seal_broken": "at the very centre, a raised disc of deep red sealing wax stamped with a small crown, broken by one jagged black crack running across it from edge to edge",
}


def medals():
    """[{id, name, for, ribbon, metal, shape, device}] from career.gd's MEDALS."""
    src = open(CAREER, encoding="utf-8").read()
    body = src[src.index("const MEDALS := ["):src.index("## the six commanders")]
    out = []
    for m in re.finditer(r'\{"id": "([a-z_]+)", "name": "([^"]+)", "for": "([^"]+)", "hint": "[^"]+",\s*"ribbon": \[([^\]]+)\], "metal": "(\w+)", "shape": "(\w+)", "device": "([A-Za-z_]+)"', body):
        out.append({"id": m.group(1), "name": m.group(2), "for": m.group(3), "ribbon": re.findall(r'"([0-9a-f]{6})"', m.group(4)),
                    "metal": m.group(5), "shape": m.group(6), "device": m.group(7)})
    return out


def ribbon_words(stripes):
    names = [COLOURS.get(c, "plain") for c in stripes]
    if len(names) == 2:
        return "half %s, half %s" % (names[0], names[1])
    if len(names) == 3 and names[0] == names[2]:
        return "%s with a broad %s stripe down its middle" % (names[0], names[1])
    return "striped " + ", ".join(names[:-1]) + " and " + names[-1]


def prompt_of(m):
    ## by docs/PROMPTING.md: the whole object in frame with room on every side, what is there said positively,
    ## the period drawn as it was
    return ("A single Napoleonic-era military decoration, as awarded to an officer around 1805: %s in %s, hanging from a short "
            "folded silk ribbon %s, with a small metal bar at the ribbon's top. Raised on its face: %s, crisply struck. "
            "Seen straight on, upright and centred, the whole decoration and its ribbon in frame with generous empty margin on every "
            "side, on a plain flat white background. Rich hand-painted detail, soft light from the upper left glinting on the metal, "
            "a slight wear on the edges, the colours deep and true."
            % (SHAPES[m["shape"]], METALS[m["metal"]], ribbon_words(m["ribbon"]), DEVICES.get(m["device"], "a five-pointed star")))


## a decoration's picture made again: its version here (ludo.py makes an asset again when its version is
## past the ledger's), and its first take kept beside the new one in the batch for the owner to choose between
VERSIONS = {"honest_die": 2, "broken_sword": 3, "compass": 2, "reprieve": 2}

## v2.7, at Alex's word ("Install Claude's picks, I review after"): the take Claude chose for each decoration, which
## `--install --picks` puts in the game for every one the owner hasn't decided in the review table. His verdicts always
## win: one he accepts installs the take he chose, one he rejects goes back to its drawing in code. Claude's pick is the
## newest take (the batch item's own file), except any here, left drawn in code because no take shows the device.
## (None now: the Broken Sword's takes A to C drew whole blades and The Reprieve's take B its seal uncracked, and a
## drawing beside the paintings read as a mistake, so each became an image edit of its nearest take: EDITS.)
CLAUDE_LEFT_IN_CODE = {}
## and what the owner may want to look at twice among the picks
CLAUDE_NOTES = {
    "broken_sword": "take D, an image edit of take C: the blade snapped, its point standing apart (and a little past the shield's rim)",
    "reprieve": "take C, an image edit of take B: the seal cracked across (a thin crack at the case's size)",
    "honest_die": "take B: the die at an angle, five pips and three (take A drew a button with five holes)",
    "compass": "take B: the compass rose on its boss (take A a plain star)",
    "long_service": "the ring has twelve stars, not ten",
    "trophy_hask": "a chequered flag on a staff more than a long pennant on a mast: the weakest pick",
}


def claude_pick(mid):
    """The batch file Claude picked for a decoration, or None where it stays drawn in code."""
    return None if mid in CLAUDE_LEFT_IN_CODE else "medals/%s.webp" % mid


## v2.7: a decoration whose device no fresh take would draw is an image edit of its nearest take instead: the take
## (raw/<id>.v<n>.png, kept as an earlier take) and what to change on it, said as the shape the eye must find
EDITS = {
    "broken_sword": {"from": 3, "v": 4, "prompt":
        "Break the sabre on the shield in two: its blade snapped clean through halfway up, the lower half still on the hilt "
        "and ending in a jagged break, the upper half with the point lying a little apart and tilted, a clear gap of plain "
        "silver shield between the two jagged ends. Keep everything else exactly as it is: the hilt and its guard, the "
        "shield, the ribbon, the bar, the light and the painted style."},
    "reprieve": {"from": 2, "v": 3, "prompt":
        "Crack the red wax seal at the centre of the cross: one bold jagged black crack running right across the seal from "
        "edge to edge, splitting it into two pieces with a thin dark gap between them, the crown on it cut through. Keep "
        "everything else exactly as it is: the silver cross, the ribbon, the bar, the light and the painted style."},
}


def entries():
    out = []
    for m in medals():
        e = {"id": "v27r_medal_" + m["id"], "kind": "image", "type": "item-icon", "art_style": "Hand-Painted", "aspect": "ar_3_4",
             "style": False, "cutout": True, "out": "%s/%s" % (RAW, m["id"]), "prompt": prompt_of(m), "v": VERSIONS.get(m["id"], 1)}
        ed = EDITS.get(m["id"])
        if ed:
            e = {"id": e["id"], "kind": "edit", "from_file": "%s/%s.v%d.png" % (RAW, m["id"], ed["from"]), "prompt": ed["prompt"],
                 "augment": False, "cutout": True, "out": e["out"], "v": ed["v"]}
        out.append(e)
    return out


def write_manifest():
    man = json.load(open(MAN, encoding="utf-8"))
    mine = {e["id"]: e for e in entries()}
    man["assets"] = [a for a in man["assets"] if a["id"] not in mine] + list(mine.values())
    with open(MAN, "w", encoding="utf-8") as f:
        json.dump(man, f, indent=1)
        f.write("\n")


def raw_of(mid):
    for ext in (".png", ".webp", ".jpg"):
        p = os.path.join(ROOT, RAW, mid + ext)
        if os.path.exists(p):
            return p
    return ""


def earlier_takes(mid):
    """The earlier takes of a decoration made again, oldest first (raw/<id>.v1.<ext>, .v2, ...: each kept before the
    next one lands)."""
    out = []
    for n in range(1, 10):
        for ext in (".png", ".webp", ".jpg"):
            p = os.path.join(ROOT, RAW, "%s.v%d%s" % (mid, n, ext))
            if os.path.exists(p):
                out.append((n, p))
    return out


def prep(src, dst):
    """The picture as the game reads it: trimmed to the decoration, set on a 2:3 transparent canvas, webp."""
    try:
        from PIL import Image
    except ImportError:
        shutil.copyfile(src, dst.replace(".webp", os.path.splitext(src)[1]))
        return
    im = Image.open(src).convert("RGBA")
    box = im.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
    if box:
        im = im.crop(box)
    w, h = im.size
    k = min((HEIGHT * 2 / 3 * 0.94) / w, (HEIGHT * 0.94) / h)
    im = im.resize((max(1, int(w * k)), max(1, int(h * k))), Image.LANCZOS)
    canvas = Image.new("RGBA", (HEIGHT * 2 // 3, HEIGHT), (0, 0, 0, 0))
    canvas.paste(im, ((canvas.width - im.width) // 2, (canvas.height - im.height) // 2), im)
    canvas.save(dst, "WEBP", quality=90, method=6)


def write_batch():
    os.makedirs(os.path.join(BD, "medals", ".takes"), exist_ok=True)
    items = []
    for m in medals():
        src = raw_of(m["id"])
        rel = "medals/%s.webp" % m["id"]
        if src:
            prep(src, os.path.join(BD, rel))
        group = "trophies taken off the commanders" if m["id"].startswith("trophy_") else "decorations"
        item = {"id": m["id"], "kind": "image", "group": group, "label": m["name"], "text": "%s  (%s, %s, %s)" % (m["for"], m["metal"], m["shape"], m["device"]),
                "prompt": prompt_of(m), "target": TARGET % m["id"], "file": rel}
        ## Claude's pick, said where the owner reviews (its chip, when there are takes to choose between)
        if m["id"] in CLAUDE_LEFT_IN_CODE:
            item["text"] += "  · Claude left this one drawn in code: " + CLAUDE_LEFT_IN_CODE[m["id"]] + "."
        else:
            item["text"] += "  · Claude's pick, in the game until you decide" + (": " + CLAUDE_NOTES[m["id"]] if m["id"] in CLAUDE_NOTES else "") + "."
            item["meta"] = {"take_info": {claude_pick(m["id"]): "Claude's pick"}}
        earlier = earlier_takes(m["id"])
        if earlier:
            names = "ABCDEFGHI"
            item["takes"] = []
            for n, path in earlier:
                fr = "medals/.takes/%s.v%d.webp" % (m["id"], n)
                prep(path, os.path.join(BD, fr))
                item["takes"].append({"file": fr, "label": "take %s (%s)" % (names[n - 1], "first" if n == 1 else "earlier")})
            new = names[len(earlier)]
            item["label"] = m["name"] + " (made again: take %s is the newest)" % new
            item["take_label"] = "take %s (newest)" % new
        items.append(item)
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    actions = [
        {"id": "install", "kind": "install", "label": "Install accepted",
         "help": "Copies each accepted picture to assets/medals/, where the service record and the ending show it in place of the one drawn in code.",
         "cmd": ["python3", script, "--install"], "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]},
        {"id": "regen", "kind": "regen", "label": "Redo rejected", "help": "A new picture for each rejected one, its note folded into the prompt (spends about 1 credit each).",
         "cmd": ["python3", script, "--regen"], "spends": True},
    ]
    batch = {"batch": BATCH, "title": "v2.7 the service record: a picture for each decoration", "actions": actions, "items": items}
    with open(os.path.join(BD, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: %d items, %d with a picture" % (BATCH, len(items), sum(1 for it in items if os.path.exists(os.path.join(BD, it["file"])))))


def verdicts():
    """{item id: {"verdict", "note", ...}} as the review table keeps them (review/<batch>/review.json)."""
    p = os.path.join(BD, "review.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    items = data.get("items", {}) if isinstance(data, dict) else {}
    return items if isinstance(items, dict) else {}


def install(dry, picks=False):
    """The owner's verdicts into the game: an accepted picture copied to assets/medals/ (the take he chose), a rejected
    one taken out with its .import (the decoration goes back to its drawing in code), an undecided one left as it is.
    With --picks, Claude's pick (CLAUDE_LEFT_IN_CODE, claude_pick) for each one he hasn't decided."""
    v = verdicts()
    n = out = 0
    for m in medals():
        e = v.get(m["id"], {})
        verdict = str(e.get("verdict", ""))
        dst = os.path.join(ROOT, TARGET % m["id"])
        if verdict == "accept":
            rel = str(e.get("pick") or "medals/%s.webp" % m["id"])  ## the take the owner chose
        elif verdict == "reject":
            for p in (dst, dst + ".import"):
                if os.path.exists(p):
                    print(("would take out" if dry else "take out"), os.path.relpath(p, ROOT), "(rejected: drawn in code)")
                    if not dry:
                        os.remove(p)
                        out += p == dst
            continue
        elif picks:
            rel = claude_pick(m["id"])
            if rel is None:
                print("leave %s drawn in code (%s)" % (m["id"], CLAUDE_LEFT_IN_CODE[m["id"]]))
                continue
        else:
            continue
        src = os.path.join(BD, rel)
        print(("would copy" if dry else "copy"), os.path.relpath(src, ROOT), "->", os.path.relpath(dst, ROOT),
              "" if verdict == "accept" else "(Claude's pick)")
        if not dry and os.path.exists(src):
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(src, dst)
            n += 1
    print("installed %d, taken out %d" % (n, out))


def ludo(ids, force=False):
    cmd = [sys.executable, os.path.join(ROOT, "tools", "ludo", "ludo.py"), "--jobs", "6"] + (["--force"] if force else []) + ids
    return subprocess.call(cmd, cwd=ROOT)


def regen():
    v = verdicts()
    man = json.load(open(MAN, encoding="utf-8"))
    by_id = {a["id"]: a for a in man["assets"]}
    redo = []
    for m in medals():
        e = v.get(m["id"], {})
        if str(e.get("verdict", "")) != "reject":
            continue
        aid = "v27r_medal_" + m["id"]
        a = by_id.get(aid)
        if a is None:
            continue
        note = str(e.get("note", "")).strip()
        a["prompt"] = str(e.get("prompt", "")).strip() or (prompt_of(m) + (" " + note if note else ""))
        a["v"] = int(a.get("v", 1)) + 1
        redo.append(aid)
    with open(MAN, "w", encoding="utf-8") as f:
        json.dump(man, f, indent=1)
        f.write("\n")
    if redo:
        ludo(redo)
    write_batch()


def main(argv):
    only = [a for a in argv if not a.startswith("--")]
    if "--cost" in argv:
        n = len([m for m in medals() if not only or m["id"] in only])
        print("%d pictures: about %.1f credits (an image 0.5, its cut-out 0.5)" % (n, n * 1.0))
        return
    if "--install" in argv:
        install("--dry-run" in argv, "--picks" in argv)
        return
    if "--regen" in argv:
        regen()
        return
    if "--batch" in argv:
        write_batch()
        return
    if "--edit" in argv:
        ## an image edit of the nearest take (EDITS): the newest take kept beside it as the earlier one it was made from
        for mid in only:
            ed = EDITS[mid]
            src = raw_of(mid)
            keep = os.path.join(ROOT, RAW, "%s.v%d.png" % (mid, ed["from"]))
            if src and not os.path.exists(keep):
                shutil.copyfile(src, keep)
        write_manifest()
        rc = ludo(["v27r_medal_" + mid for mid in only])
        write_batch()
        sys.exit(rc)
    if "--redo" in argv:
        ## a new take of each named decoration at its new version (VERSIONS), its first take kept beside it
        for mid in only:
            src = raw_of(mid)
            if src:
                n = len(earlier_takes(mid)) + 1
                shutil.copyfile(src, os.path.join(os.path.dirname(src), "%s.v%d%s" % (mid, n, os.path.splitext(src)[1])))
        write_manifest()
        rc = ludo(["v27r_medal_" + mid for mid in only])
        write_batch()
        sys.exit(rc)
    if "--make" in argv:
        write_manifest()
        ids = ["v27r_medal_" + m["id"] for m in medals() if not only or m["id"] in only]
        rc = ludo(ids)
        write_batch()
        sys.exit(rc)
    print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
