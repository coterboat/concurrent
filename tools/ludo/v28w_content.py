#!/usr/bin/env python3
"""v2.8, the war lane: the weather's three signs (a storm, mud, snow) for the forecast plate and the region's mark
on the map (game/ui/weather_plate.gd, game/board/weather_marks.gd).

The screen is whole without them: both draw each sign in code (a cloud and its rain, a churned rut, a flake) until
its picture is installed at assets/hud/weather_<kind>.png. Two takes of each are generated into the review batch
`v28w_signs` and nothing more. A picture reaches the game when it's installed: the take the owner accepts in the
review table, or (v2.8, the director's word for tonight's sprint) Claude's pick until he decides (PICKS below).
They're new pictures: nothing they replace.

    python tools/ludo/v28w_content.py --cost      # what a run would spend (free)
    python tools/ludo/v28w_content.py --make      # generate what's missing, build the batch
    python tools/ludo/v28w_content.py --batch     # rebuild review/v28w_signs/batch.json from what's there
    python tools/ludo/v28w_content.py --install   # each sign's accepted take (or Claude's pick) to assets/hud/

It calls tools/ludo/ludo.py's own builder with its entries, so tools/ludo/manifest.json is read, never written.
On the PC `python3` is the Store's stub: use `python`.
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)

BATCH = "v28w_signs"
BD = os.path.join(ROOT, "review", BATCH)
RAW = "review/%s/raw" % BATCH  ## Ludo's own output (review/ is gitignored)
TARGET = "assets/hud/weather_%s.png"
SIDE = 128  ## the picture the game reads: square, with its alpha (the plate draws it at 28 px, the map at 16)
PY = "python" if os.name == "nt" else "python3"

## (docs/PROMPTING.md: one clear subject, said positively, a shape that reads small; the table's brass and enamel, as
## the HUD's ring and coin were made)
FRAME = ("a small round campaign medallion with a polished gilded brass rim, its face in deep enamel, %s, bold simple "
         "shapes that read clearly at a tiny size, front view, isolated on plain white background")
SIGNS = {
    "storm": ("a storm", "a dark slate-blue storm cloud with slanting silver rain falling from it and a single gold bolt "
                         "of lightning, on a midnight blue enamel face"),
    "mud": ("mud", "a deep cart rut churned in thick brown mud with a wagon wheel sunk to its hub, on an earth brown "
                   "enamel face"),
    "snow": ("snow", "a single large white six-armed snowflake crystal, on an icy pale blue enamel face"),
}
TAKES = ["a", "b"]
PICKS = {"storm": "b", "mud": "a", "snow": "a"}  ## Claude's picks until the owner decides (looked at 11-27, at 128, 28 and 18 px)
WHY = {
    "storm": "its bolt bigger and brighter under a paler cloud than A's, so it still reads at 28 px",
    "mud": "the wheel sunk in the rut has a lighter hub than B's, the one shape that holds at 28 px",
    "snow": "a crisper flake against a whiter face than B's glow",
}


def entries():
    out = []
    for kind, (_, face) in SIGNS.items():
        for t in TAKES:
            out.append({"id": "v28w_weather_%s_%s" % (kind, t), "kind": "image", "type": "ui_asset", "cutout": True,
                        "aspect": "ar_1_1", "out": "%s/%s_%s" % (RAW, kind, t), "prompt": FRAME % face})
    return out


def raw_of(name):
    for ext in (".png", ".webp", ".jpg"):
        p = os.path.join(ROOT, RAW, name + ext)
        if os.path.exists(p):
            return p
    return ""


def prep(src, dst):
    """The sign as the game reads it: its alpha kept, trimmed to what's drawn, square, 128 px."""
    from PIL import Image
    im = Image.open(src).convert("RGBA")
    box = im.getchannel("A").getbbox()
    if box:
        im = im.crop(box)
    side = max(im.width, im.height)
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    sq.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
    sq = sq.resize((SIDE, SIDE), Image.LANCZOS)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    sq.save(dst, "PNG", optimize=True)


def make():
    import ludo
    ludo.KEY = ludo.api_key()
    style = json.load(open(ludo.MANIFEST, encoding="utf-8"))["style"]
    failures = []
    ludo.worker(entries(), style, False, failures)
    if failures:
        print("FAILED:", failures)
    write_batch()


def write_batch():
    os.makedirs(os.path.join(BD, "takes"), exist_ok=True)
    items = []
    for kind, (label, face) in SIGNS.items():
        takes = []
        for t in TAKES:
            src = raw_of("%s_%s" % (kind, t))
            if src:
                rel = "takes/%s_%s.png" % (kind, t)
                prep(src, os.path.join(BD, rel))
                takes.append({"file": rel, "label": "take %s" % t.upper()})
        if not takes:
            continue
        pick = next((x for x in takes if kind in PICKS and x["file"] == "takes/%s_%s.png" % (kind, PICKS[kind])), takes[0])
        item = {"id": "weather_" + kind, "kind": "image", "group": "The weather's signs", "label": "Weather: %s" % label,
                "text": "The sign of %s on the forecast plate and by the region's name on the map (drawn in code until one is installed)." % label +
                        ("  · Claude's pick, in the game until you decide: %s, %s." % (pick["label"], WHY.get(kind, "")) if kind in PICKS else ""),
                "prompt": FRAME % face, "target": TARGET % kind, "file": pick["file"],
                "takes": [x for x in takes if x is not pick], "take_label": pick["label"]}
        if kind in PICKS:
            item["meta"] = {"take_info": {pick["file"]: "Claude's pick"}}
        items.append(item)
    if not items:
        print("batch %s: no takes yet" % BATCH)
        return
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    batch = {"batch": BATCH, "title": "v2.8 the weather's signs (the forecast plate, the map)", "items": items,
             "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                          "help": "Copies each accepted sign to assets/hud/weather_<kind>.png; a rejected one is taken out (back to its drawing in code).",
                          "cmd": ["python3", script, "--install"]}]}
    with open(os.path.join(BD, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: %d items, %d takes" % (BATCH, len(items), sum(1 + len(i["takes"]) for i in items)))


def install():
    p = os.path.join(BD, "review.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    marks = data.get("items", {}) if isinstance(data, dict) else {}
    batch = json.load(open(os.path.join(BD, "batch.json"), encoding="utf-8"))
    for item in batch["items"]:
        kind = item["id"].replace("weather_", "")
        e = marks.get(item["id"], {})
        verdict = str(e.get("verdict", ""))
        dst = os.path.join(ROOT, TARGET % kind)
        if verdict == "reject":
            for q in (dst, dst + ".import"):
                if os.path.exists(q):
                    os.remove(q)
                    print("take out", os.path.relpath(q, ROOT), "(rejected: drawn in code)")
            continue
        rel = (str(e.get("pick") or "") or item["file"]) if verdict == "accept" else (item["file"] if kind in PICKS else "")
        if not rel:
            print("%s: no verdict yet and no pick" % kind)
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(os.path.join(BD, rel), dst)
        print("copy", rel, "->", TARGET % kind, "" if verdict == "accept" else "(Claude's pick)")


def main(argv):
    if "--cost" in argv:
        n = len(SIGNS) * len(TAKES)
        print("%d images with their backgrounds cut out, about %.1f credits" % (n, n * 0.5 + n * 0.25))
    elif "--make" in argv:
        make()
    elif "--batch" in argv:
        write_batch()
    elif "--install" in argv:
        install()
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
