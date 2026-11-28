#!/usr/bin/env python3
"""v2.8, the shell lane: How to Play's new pages get their pictures, in the style of the other pages
(assets/art/howto_*.webp: the house style in tools/ludo/manifest.json, 16:9, 1344x768). Two pictures: the Weather
page's (`weather`) and the Charge's (`charge`, wave 2).

Three takes a picture, each staged its own way, generated into the picture's review batch (`v28s_weather`,
`v28s_charge`) and nothing more. A picture reaches the game when it's installed: the take the owner accepts in the
review table, or (v2.8, the director's word for tonight's sprint) Claude's pick until he decides (`pick` below).
Each is a new picture: nothing it replaces. A page is whole without its picture (game/ui/howto_screen.gd draws a
page with no picture as words alone).

    python tools/ludo/v28s_content.py --cost [--item charge]      # what a run would spend (free)
    python tools/ludo/v28s_content.py --make [--item charge]      # generate what's missing, build the batch
    python tools/ludo/v28s_content.py --batch [--item charge]     # rebuild the batch from what's there
    python tools/ludo/v28s_content.py --install [--item charge]   # the accepted take (or Claude's pick) into assets/art/

`--item` is `weather` unless it says otherwise. It calls tools/ludo/ludo.py's own builder with its entries, so
tools/ludo/manifest.json is read, never written. On the PC `python3` is the Store's stub: use `python`.
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)

SIZE = (1344, 768)  ## as every How to Play picture
PY = "python" if os.name == "nt" else "python3"

## (docs/PROMPTING.md: room in the frame, say it positively, the period's uniforms named, the imperial theme as it was)
PICTURES = {
    "weather": {
        "page": "Weather", "text": "a storm, mud and snow, and the forecast a round ahead",
        "takes": {
            "a": ("the road, the pass and the storm",
                  "A Napoleonic-era army on campaign caught by the weather, 1810s: a column of infantry in red coats, tall black "
                  "shakos and white crossbelts, muskets shouldered, trudging along a rutted road churned into deep brown mud, a team "
                  "of six horses straining to drag a bronze field cannon out of the mire while gunners heave at its wheels; ahead the "
                  "road climbs toward mountains already white with fresh snow, and over them a towering thunderstorm breaks, grey "
                  "veils of rain sweeping across the valley; in the foreground a mounted staff officer in a bicorne raises a brass "
                  "spyglass to study the dark sky ahead. A wide landscape with open sky above and room around the column"),
            "b": ("the forecast from the tent",
                  "A staff officer's campaign tent at dusk, 1810s: an officer in a navy coat with gold epaulettes and a bicorne stands "
                  "at the open tent flap holding a brass barometer, looking out over a valley where storm clouds gather above "
                  "snow-capped peaks; below him a column of red-coated infantry in shakos struggles along a road of deep mud, a bronze "
                  "cannon sunk to its axles and gunners straining at the spokes; warm lantern light inside the tent, cold blue storm "
                  "light outside, a campaign map pinned on the table beside him"),
            "c": ("snow on the pass, mud below",
                  "A column of Napoleonic-era infantry in grey greatcoats and shakos crossing a high mountain pass in a snowstorm, "
                  "1810s, a crimson imperial standard streaming in the wind at its head, a bronze cannon on a sledge hauled through "
                  "deep snow by men and horses; far below in the valley the road is a ribbon of mud under lashing rain, lightning "
                  "over the far ridge. A wide view with room around the figures and the flag"),
        },
        ## (looked at 11-27: B's officer is a powdered-wig 1770s figure, C is snow alone with no mud)
        "pick": "a",
        "why": "all three weathers in one picture (the storm over the pass, the road churned to mud under the gun, snow on the peaks) and an officer reading the sky ahead with his glass, the forecast",
    },
    "charge": {
        "page": "The Charge", "text": "a line of infantry going in with the bayonet",
        "takes": {
            "a": ("the line goes in",
                  "A line of Napoleonic-era infantry, 1810s, in red coats, tall black shakos and white crossbelts, charging at the run "
                  "with bayonets fixed and levelled, mouths open in a roar, an officer out in front with his sabre raised and the "
                  "crimson colours streaming above them, through drifting musket smoke toward an enemy line in navy-blue coats "
                  "wavering behind a low stone wall; dust kicked up under their boots, golden late-afternoon light. A wide view with "
                  "room around the line, the officer and the flag"),
            "b": ("shoulder to shoulder",
                  "Red-coated Napoleonic infantrymen, 1810s, in shakos and crossbelts, lunging forward shoulder to shoulder with "
                  "bayonets fixed and levelled at waist height, faces fierce, a young drummer beside them beating the charge, the "
                  "smoke of the last volley still hanging over the field; ahead the enemy's navy-blue line breaks and turns to run. "
                  "Seen from just behind the front rank, with room above the bayonets and the drummer whole in the frame"),
            "c": ("the battalion on the hillside",
                  "A sweeping hillside battle, 1810s: a whole battalion of infantry in red coats and shakos goes in with the bayonet, "
                  "a long glittering line of steel crossing open ground at the double under a crimson imperial standard, the enemy "
                  "gunners in navy blue abandoning their battery on the crest, cannon smoke rolling across the field under a "
                  "dramatic sky. A wide view with room around the line and the standard"),
        },
        ## (looked at 11-27: B's front rank holds its muskets backwards over the shoulder, C mixes 1770s tricornes in)
        "pick": "a",
        "why": "the line going in with bayonets levelled, its officer and colours leading, at defenders behind a stone wall (the rule's one pip for walls)",
    },
}

ITEM = "weather"


def _item():
    return PICTURES[ITEM]


def batch_name():
    return "v28s_" + ITEM


def bd():
    return os.path.join(ROOT, "review", batch_name())


def raw_dir():
    return "review/%s/raw" % batch_name()  ## Ludo's own output (review/ is gitignored)


def target():
    return "assets/art/howto_%s.webp" % ITEM


def entries():
    return [{"id": "v28s_howto_%s_%s" % (ITEM, k), "kind": "image", "type": "art", "aspect": "ar_16_9",
             "out": "%s/%s" % (raw_dir(), k), "prompt": prompt} for k, (_, prompt) in _item()["takes"].items()]


def raw_of(k):
    for ext in (".png", ".webp", ".jpg"):
        p = os.path.join(ROOT, raw_dir(), k + ext)
        if os.path.exists(p):
            return p
    return ""


def prep(src, dst):
    """The picture as the page reads it: 1344x768 webp, as the other pages' pictures."""
    from PIL import Image
    im = Image.open(src).convert("RGB")
    w, h = im.size
    k = max(SIZE[0] / w, SIZE[1] / h)
    im = im.resize((round(w * k), round(h * k)), Image.LANCZOS)
    x, y = (im.width - SIZE[0]) // 2, (im.height - SIZE[1]) // 2
    im = im.crop((x, y, x + SIZE[0], y + SIZE[1]))
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    im.save(dst, "WEBP", quality=88, method=6)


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
    it = _item()
    os.makedirs(os.path.join(bd(), "takes"), exist_ok=True)
    takes = []
    for k, (label, _) in it["takes"].items():
        src = raw_of(k)
        if src:
            rel = "takes/%s.webp" % k
            prep(src, os.path.join(bd(), rel))
            takes.append({"file": rel, "label": "take %s: %s" % (k.upper(), label)})
    if not takes:
        print("batch %s: no takes yet" % batch_name())
        return
    pick_k = it["pick"]
    pick = next((t for t in takes if pick_k and t["file"] == "takes/%s.webp" % pick_k), takes[0])
    item = {"id": "howto_" + ITEM, "kind": "image", "group": "How to Play", "label": "%s (How to Play's page)" % it["page"],
            "text": "The picture over How to Play's %s page: %s." % (it["page"], it["text"]) +
                    ("  · Claude's pick, in the game until you decide: take %s, %s." % (pick_k.upper(), it["why"]) if pick_k else ""),
            "prompt": it["takes"][(pick_k or "a")][1], "target": target(), "file": pick["file"],
            "takes": [t for t in takes if t is not pick], "take_label": pick["label"]}
    if pick_k:
        item["meta"] = {"take_info": {pick["file"]: "Claude's pick"}}
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    batch = {"batch": batch_name(), "title": "v2.8 How to Play: the %s page's picture" % it["page"], "items": [item],
             "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                          "help": "Copies the accepted take to %s, over How to Play's %s page." % (target(), it["page"]),
                          "cmd": ["python3", script, "--install", "--item", ITEM]}]}
    with open(os.path.join(bd(), "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: 1 item, %d takes" % (batch_name(), len(takes)))


def install():
    it = _item()
    p = os.path.join(bd(), "review.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    e = (data.get("items", {}) if isinstance(data, dict) else {}).get("howto_" + ITEM, {})
    verdict = str(e.get("verdict", ""))
    dst = os.path.join(ROOT, target())
    if verdict == "reject":
        for q in (dst, dst + ".import"):
            if os.path.exists(q):
                os.remove(q)
                print("take out", os.path.relpath(q, ROOT), "(rejected: the page is words alone)")
        return
    rel = str(e.get("pick") or "") if verdict == "accept" else ("takes/%s.webp" % it["pick"] if it["pick"] else "")
    if verdict == "accept" and not rel:
        rel = json.load(open(os.path.join(bd(), "batch.json"), encoding="utf-8"))["items"][0]["file"]
    if not rel:
        print("nothing to install: no verdict yet and no pick")
        return
    src = os.path.join(bd(), rel)
    shutil.copyfile(src, dst)
    print("copy", os.path.relpath(src, ROOT), "->", target(), "" if verdict == "accept" else "(Claude's pick)")


def main(argv):
    global ITEM
    if "--item" in argv:
        ITEM = argv[argv.index("--item") + 1]
    if ITEM not in PICTURES:
        sys.exit("no picture %s (%s)" % (ITEM, ", ".join(PICTURES)))
    if "--cost" in argv:
        n = len(_item()["takes"])
        print("%d images, about %.1f credits (an image is 0.5)" % (n, 0.5 * n))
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
