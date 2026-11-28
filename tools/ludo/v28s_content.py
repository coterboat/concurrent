#!/usr/bin/env python3
"""v2.8, the shell lane: How to Play's weather page gets its picture, in the style of the other pages
(assets/art/howto_*.webp: the house style in tools/ludo/manifest.json, 16:9, 1344x768).

Three takes, each staged its own way, generated into the review batch `v28s_weather` and nothing more. A picture
reaches the game when it's installed: the take the owner accepts in the review table, or (v2.8, the director's
word for tonight's sprint) Claude's pick until he decides (CLAUDE_PICK below). It's a new picture: nothing it
replaces. The page is whole without it (game/ui/howto_screen.gd draws a page with no picture as words alone).

    python tools/ludo/v28s_content.py --cost      # what a run would spend (free)
    python tools/ludo/v28s_content.py --make      # generate what's missing, build the batch
    python tools/ludo/v28s_content.py --batch     # rebuild review/v28s_weather/batch.json from what's there
    python tools/ludo/v28s_content.py --install   # the accepted take (or Claude's pick) to assets/art/howto_weather.webp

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

BATCH = "v28s_weather"
BD = os.path.join(ROOT, "review", BATCH)
RAW = "review/%s/raw" % BATCH  ## Ludo's own output (review/ is gitignored)
TARGET = "assets/art/howto_weather.webp"
SIZE = (1344, 768)  ## as every How to Play picture

## (docs/PROMPTING.md: room in the frame, say it positively, the period's uniforms named, the imperial theme as it was)
TAKES = {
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
}
CLAUDE_PICK = "a"  ## (looked at 11-27: B's officer is a powdered-wig 1770s figure, C is snow alone with no mud)
CLAUDE_WHY = "all three weathers in one picture (the storm over the pass, the road churned to mud under the gun, snow on the peaks) and an officer reading the sky ahead with his glass, the forecast"
PY = "python" if os.name == "nt" else "python3"


def entries():
    return [{"id": "v28s_howto_weather_" + k, "kind": "image", "type": "art", "aspect": "ar_16_9",
             "out": "%s/%s" % (RAW, k), "prompt": prompt} for k, (_, prompt) in TAKES.items()]


def raw_of(k):
    for ext in (".png", ".webp", ".jpg"):
        p = os.path.join(ROOT, RAW, k + ext)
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
    os.makedirs(os.path.join(BD, "takes"), exist_ok=True)
    takes = []
    for k, (label, _) in TAKES.items():
        src = raw_of(k)
        if src:
            rel = "takes/%s.webp" % k
            prep(src, os.path.join(BD, rel))
            takes.append({"file": rel, "label": "take %s: %s" % (k.upper(), label)})
    if not takes:
        print("batch %s: no takes yet" % BATCH)
        return
    first = takes[0]
    pick = next((t for t in takes if CLAUDE_PICK and t["file"] == "takes/%s.webp" % CLAUDE_PICK), first)
    item = {"id": "howto_weather", "kind": "image", "group": "How to Play", "label": "Weather (How to Play's page)",
            "text": "The picture over How to Play's Weather page: a storm, mud and snow, and the forecast a round ahead." +
                    ("  · Claude's pick, in the game until you decide: take %s, %s." % (CLAUDE_PICK.upper(), CLAUDE_WHY) if CLAUDE_PICK else ""),
            "prompt": TAKES[(CLAUDE_PICK or "a")][1], "target": TARGET, "file": pick["file"],
            "takes": [t for t in takes if t is not pick], "take_label": pick["label"]}
    if CLAUDE_PICK:
        item["meta"] = {"take_info": {pick["file"]: "Claude's pick"}}
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    batch = {"batch": BATCH, "title": "v2.8 How to Play: the weather page's picture", "items": [item],
             "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                          "help": "Copies the accepted take to assets/art/howto_weather.webp, over How to Play's Weather page.",
                          "cmd": ["python3", script, "--install"]}]}
    with open(os.path.join(BD, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: 1 item, %d takes" % (BATCH, len(takes)))


def install():
    p = os.path.join(BD, "review.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    e = (data.get("items", {}) if isinstance(data, dict) else {}).get("howto_weather", {})
    verdict = str(e.get("verdict", ""))
    if verdict == "reject":
        dst = os.path.join(ROOT, TARGET)
        for q in (dst, dst + ".import"):
            if os.path.exists(q):
                os.remove(q)
                print("take out", os.path.relpath(q, ROOT), "(rejected: the page is words alone)")
        return
    rel = str(e.get("pick") or "") if verdict == "accept" else ("takes/%s.webp" % CLAUDE_PICK if CLAUDE_PICK else "")
    if verdict == "accept" and not rel:
        rel = json.load(open(os.path.join(BD, "batch.json"), encoding="utf-8"))["items"][0]["file"]
    if not rel:
        print("nothing to install: no verdict yet and no pick")
        return
    src = os.path.join(BD, rel)
    shutil.copyfile(src, os.path.join(ROOT, TARGET))
    print("copy", os.path.relpath(src, ROOT), "->", TARGET, "" if verdict == "accept" else "(Claude's pick)")


def main(argv):
    if "--cost" in argv:
        print("%d images, about %.1f credits (an image is 0.5)" % (len(TAKES), 0.5 * len(TAKES)))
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
