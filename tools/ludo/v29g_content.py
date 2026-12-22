#!/usr/bin/env python3
"""v2.9g, the Gazette: the front page's engravings, one for each kind of moment and an ornament for the masthead
(game/ui/gazette_page.gd reads assets/art/gazette/<kind>.webp when it exists, and draws its engraved-rule plate when it
doesn't). Two takes a picture, generated into ONE review batch (`v29g_gazette`) and nothing more: no take is installed
until the owner accepts it in the review table (no "Claude's pick" here: the page is whole without them).

    python3 tools/ludo/v29g_content.py --cost               # what a run would spend (free)
    python3 tools/ludo/v29g_content.py --make [ids...]      # generate what's missing, build the batch
    python3 tools/ludo/v29g_content.py --batch              # rebuild the batch from what's there
    python3 tools/ludo/v29g_content.py --install            # the accepted takes into assets/art/gazette/ (rejected: out)

The house style (tools/ludo/manifest.json "style") is a grand oil painting; a broadsheet's pictures were engravings, so
every prompt here carries its own style (`style: False`) and says what an engraving of 1810 looks like. Written by
docs/PROMPTING.md: room in the frame, the outcome staged rather than the struggle, said positively, the period's
uniforms named, the imperial theme as it was. It calls tools/ludo/ludo.py's own builder, so manifest.json is read,
never written. On the PC `python3` is the Store's stub: use `python`.
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)

BATCH = "v29g_gazette"
SIZE = (1200, 675)  ## 16:9; the page shows a wide band of it (KEEP_ASPECT_COVERED), so each prompt keeps its subject mid-frame
ORN_SIZE = (900, 300)
TAKES = ("a", "b")

ENGRAVING = ("A finely detailed steel engraving printed in black ink on cream newsprint, as in a broadsheet newspaper of "
             "1810: crisp line work, cross-hatching and stippled shading, pure black ink lines on clean, even cream paper, the look of an "
             "antique woodcut illustration; the scene is kept in the middle band of the picture, with open sky above and "
             "plain ground below")

## (looked at 12-10, walk-in takes A and B: the engraving reads; B's paper took watercolour stains and a red tint, so the
## style line asks for black ink on clean paper from the second picture on; the walk-in's two takes keep the first line)
## kind -> (what the moment is, the scene). One scene, two takes (two rolls of the same words: docs/PROMPTING.md, voices
## rule 5 holds for pictures too, and a second roll is cheaper than a second idea)
PICTURES = {
    "walkin": ("a walk-in: a land taken that its owner had marched out of",
               "Napoleonic-era infantry in shakos and white crossbelts strolling in through the wide-open gates of an empty "
               "hilltop fort, muskets shouldered, one soldier raising their own regimental flag over the gatehouse, while far "
               "off on the road the fort's former garrison marches away in a long column with their backs turned"),
    "capital": ("a capital taken",
                "A conquering Napoleonic army entering a captured capital city in triumph: columns of infantry in shakos "
                "marching under a grand triumphal arch, cavalry with sabres raised, the victor's eagle standard carried high, "
                "the defeated city's banner lying in the street, cathedral domes and palace roofs behind"),
    "claim": ("a claim to the war staked by holding the crowns",
              "A victorious Napoleonic marshal in a bicorne and epaulettes standing on a dais with one hand resting on a "
              "table where three royal crowns sit on velvet cushions, officers and grenadiers in bearskins saluting around "
              "him, standards and eagles raised behind"),
    "claim_orders": ("a claim staked by secret orders carried out",
                     "A Napoleonic staff officer in a bicorne breaking the wax seal of a folded despatch at a campaign table "
                     "by lantern light, a map spread under his hand with pins planted in it, a courier in a hussar's pelisse "
                     "standing at attention beside him, an eagle standard in the tent's corner"),
    "claim_broken": ("a claim to the war broken",
                     "A Napoleonic eagle standard toppled and lying across a broken crown on a battlefield, a victorious line "
                     "of infantry in shakos cheering with muskets raised high behind it, smoke drifting over the field"),
    "out": ("a commander put out of the war",
            "A defeated Napoleonic general in a long greatcoat and bicorne handing over his sword to a mounted victorious "
            "marshal, his last soldiers laying their muskets in a pile and their furled flags on the ground beside it, a "
            "ruined farmhouse and bare trees behind"),
    "upset": ("an assault won against the odds",
              "A small band of Napoleonic light infantry in shakos storming over the earthwork walls of a big redoubt and "
              "planting their flag on its battlements, the fleeing defenders' abandoned cannon and toppled gabions all "
              "around them, a much larger enemy column already in flight down the far slope"),
    "held": ("a land held against the odds",
             "A thin line of Napoleonic infantry in shakos holding a stone wall around a farmhouse, firing a volley in a "
             "cloud of musket smoke, their colours still flying over them, while a great enemy column falls back down the "
             "slope in front of them leaving its fallen behind"),
    "region": ("a region taken whole",
               "A Napoleonic army's columns marching across a wide valley under the victor's eagle standards, a captured "
               "fortress on one hill and a captured town on another both flying the victor's flag, peasants watching from a "
               "roadside, mountains beyond"),
    "storm": ("a storm closing the crossings by sea",
              "A great storm at sea off a rocky coast: tall ships of the line with reefed sails heeling in towering waves, "
              "lightning splitting the clouds, a harbour lighthouse on the headland, a troop transport sheltering in the "
              "harbour with soldiers in shakos watching from the quay"),
    "masthead": ("the masthead's ornament",
                 "A heraldic ornament for a newspaper masthead: an imperial eagle with spread wings standing on a laurel "
                 "wreath, crossed standards and a cannon behind it, a ribbon scroll beneath, centred on a plain background"),
}


def raw_dir():
    return "review/%s/raw" % BATCH  ## Ludo's own output (review/ is gitignored)


def bd():
    return os.path.join(ROOT, "review", BATCH)


def target(kind):
    return "assets/art/gazette/%s.webp" % kind


def prompt(kind):
    return "%s. %s" % (PICTURES[kind][1], ENGRAVING)


def entries(only=()):
    out = []
    for kind in PICTURES:
        if only and kind not in only:
            continue
        for t in TAKES:
            out.append({"id": "v29g_%s_%s" % (kind, t), "kind": "image", "type": "art", "style": False,
                        "art_style": "Hand-Painted", "aspect": "ar_16_9", "out": "%s/%s_%s" % (raw_dir(), kind, t),
                        "prompt": prompt(kind)})
    return out


def raw_of(kind, t):
    for ext in (".png", ".webp", ".jpg"):
        p = os.path.join(ROOT, raw_dir(), "%s_%s%s" % (kind, t, ext))
        if os.path.exists(p):
            return p
    return ""


def prep(src, dst, size):
    """The picture as the page reads it: a webp the page's size, cropped to the middle."""
    from PIL import Image
    im = Image.open(src).convert("RGB")
    w, h = im.size
    k = max(size[0] / w, size[1] / h)
    im = im.resize((round(w * k), round(h * k)), Image.LANCZOS)
    x, y = (im.width - size[0]) // 2, (im.height - size[1]) // 2
    im = im.crop((x, y, x + size[0], y + size[1]))
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    im.save(dst, "WEBP", quality=86, method=6)


def make(only=()):
    import ludo
    ludo.KEY = ludo.api_key()
    style = json.load(open(ludo.MANIFEST, encoding="utf-8"))["style"]
    failures = []
    ludo.worker(entries(only), style, False, failures)
    if failures:
        print("FAILED:", failures)
    write_batch()


def write_batch():
    os.makedirs(os.path.join(bd(), "takes"), exist_ok=True)
    items = []
    for kind, (what, _) in PICTURES.items():
        takes = []
        for t in TAKES:
            src = raw_of(kind, t)
            if src:
                rel = "takes/%s_%s.webp" % (kind, t)
                prep(src, os.path.join(bd(), rel), ORN_SIZE if kind == "masthead" else SIZE)
                takes.append({"file": rel, "label": "take %s" % t.upper()})
        if not takes:
            continue
        items.append({"id": "gazette_" + kind, "kind": "image", "group": "The Gazette",
                      "label": "%s (the Gazette's engraving)" % kind,
                      "text": "The engraving on the Gazette's front page for %s. Without one the page draws a plate of "
                              "engraved rules." % what,
                      "prompt": prompt(kind), "target": target(kind), "file": takes[0]["file"],
                      "takes": takes[1:], "take_label": takes[0]["label"]})
    if not items:
        print("batch %s: no takes yet" % BATCH)
        return
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    batch = {"batch": BATCH, "title": "v2.9g The Gazette: the front page's engravings", "items": items,
             "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                          "help": "Copies each accepted take to assets/art/gazette/<kind>.webp (a rejected one is taken out).",
                          "cmd": ["python3", script, "--install"]}]}
    with open(os.path.join(bd(), "batch.json"), "w", encoding="utf-8") as f:
        json.dump(batch, f, indent=1)
    print("batch %s: %d items, %d takes" % (BATCH, len(items), sum(1 + len(i["takes"]) for i in items)))


def install():
    p = os.path.join(bd(), "review.json")
    data = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    verdicts = data.get("items", {}) if isinstance(data, dict) else {}
    batch = json.load(open(os.path.join(bd(), "batch.json"), encoding="utf-8"))
    for item in batch["items"]:
        e = verdicts.get(item["id"], {})
        verdict = str(e.get("verdict", ""))
        dst = os.path.join(ROOT, item["target"])
        if verdict == "reject":
            for q in (dst, dst + ".import"):
                if os.path.exists(q):
                    os.remove(q)
                    print("take out", os.path.relpath(q, ROOT), "(rejected: the page draws its plate)")
            continue
        if verdict != "accept":
            continue
        rel = str(e.get("pick") or "") or item["file"]
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(os.path.join(bd(), rel), dst)
        print("copy", rel, "->", item["target"])


def main(argv):
    only = [a for a in argv if not a.startswith("--")]
    if "--cost" in argv:
        n = len(entries(only))
        print("%d images, about %.1f credits (an image is 0.5)" % (n, 0.5 * n))
    elif "--make" in argv:
        make(only)
    elif "--batch" in argv:
        write_batch()
    elif "--install" in argv:
        install()
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
