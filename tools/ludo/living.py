#!/usr/bin/env python3
"""Living pictures: split a painting the game already has into depth layers (Ludo "Split into Layers", 1 credit
each) and fetch free normal maps. No picture is ever generated here.

    python3 tools/ludo/living.py split title a        # one run ("a", "b"...: a take; the same take is never charged twice)
    python3 tools/ludo/living.py split pass_cover a record a
    python3 tools/ludo/living.py normal player
    python3 tools/ludo/living.py spent
    python3 tools/ludo/living.py --batch <folder of clips>   # the review batch from <name>.mp4 clips (tools/study/living.gd)
    python3 tools/ludo/living.py --import                    # copy the batch into review/ (keeps verdicts)
    python3 tools/ludo/living.py --install [--dry-run]       # the table's button: a rejected picture's layers are removed

Takes land in review/living/<name>/<take>/ (gitignored): layer_00.webp (front) .. layer_NN.webp (back), layers.json.
Account limits are shared by every game's lane: at most 4 of our jobs unfinished, one list request every 12 s, never
one per job (a job that has scrolled off the list is asked for once a minute). tools/ludo/living_build.py makes the
game's stack out of a take. Ledger: cloud-review/living_ledger_1222.json.
"""
import base64
import io
import json
import os
import sys
import time
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ludo  # noqa: E402

ROOT = ludo.ROOT
OUT = os.path.join(ROOT, "review", "living")
LEDGER = os.path.join(ROOT, "cloud-review", "living_ledger_1222.json")
BUDGET = 80

BACK = " Every layer is the full size of the picture. Paint in completely whatever each layer hid behind it."
PICTURES = {
    "splash_title": {"src": "assets/art/splash_title.webp", "max": 12, "prompt":
        "Split by depth, front to back: 1) the near chair at the right edge and the chair at the left bottom corner; "
        "2) the big block of red tin soldiers on the near right; 3) the brass telescope; 4) the globe with its brass "
        "stand; 5) the table with its map and every other small block of tin soldiers; 6) the red chairs behind the "
        "table and the side cabinet; 7) the large tricolour flag on its pole between the windows; 8) the group of "
        "flags on the right; 9) the room's walls, paintings and window frames, with the window openings fully "
        "transparent; 10) everything outside the windows: sky, sea and sailing ships, as one complete harbour view."},
    "pass_cover": {"src": "assets/art/pass_cover.webp", "max": 6, "prompt":
        "Split by depth, front to back: 1) the guardsman on the left; 2) the guardsman on the right; 3) the lit tent "
        "with its poles and ropes; 4) the ground with torches and camp fires; 5) the night sky with stars, complete."},
    "record": {"src": "assets/art/howto_record.webp", "max": 6, "prompt":
        "Split by depth, front to back: 1) the open book, the epaulette and the cocked hat inside the chest; 2) the "
        "whole open chest with its lid and medals; 3) the table and its cloth; 4) the curtain; 5) the window and the "
        "wall, complete."},
    "victory": {"src": "assets/art/victory.webp", "max": 8, "prompt":
        "Split by depth, front to back: 1) the water in front; 2) the sailing ships; 3) the gun smoke; 4) the great "
        "flag on its pole; 5) the fortress on its rock; 6) the sky with the sun and clouds, complete."},
    "officer": {"src": "assets/portraits/player.png", "max": 10, "mode": "rigging", "prompt":
        "Keep the face whole with the head. Layers: hat, head with face, plume or cockade, torso with coat, epaulettes."},
}
for _p, _w in {  ## (round two: How to Play's pages with smoke and candles)
    "round": "1) the officer in green on the right; 2) the officer in crimson on the left; 3) the officer in blue behind; 4) the table with its map, the hourglass on it; 5) the tent's canvas and curtains, the opening transparent; 6) the dawn sky outside",
    "secret_orders": "1) the candle in its brass holder with its flame, and the cup; 2) the officer whole, with his hands, the letter and the seal; 3) the table with the map; 4) the tent's canvas and pole; 5) the night outside",
    "clash": "1) the stone bridge with its arch; 2) the soldiers on the left with their muskets and flags; 3) the soldiers on the right with their muskets and flags; 4) the gun smoke; 5) the dark sky",
    "charge": "1) the charging infantry in crimson on the left, whole; 2) the big red flag on its pole; 3) the stone wall and the defenders on the right; 4) the white gun smoke; 5) the ground; 6) the sky with clouds",
    "weather": "1) the officer on horseback on the right, whole; 2) the soldiers seen from behind on the left; 3) the gun, its horses and the men beside it; 4) the muddy road and hill; 5) the snowy mountains; 6) the storm sky with its rain and lightning",
    "fortune": "1) the candles in their holders and the tin soldiers on the right; 2) the general in the dark coat, whole; 3) the table with its maps; 4) the goddess and her wheel, whole; 5) the rank of soldiers and flags; 6) the tent's curtains and the sky",
    "scramble": "1) the soldiers in front on the left and right with their muskets; 2) the big flags on their poles; 3) the white gun smoke; 4) the hill with the far lines of soldiers; 5) the burning fortress; 6) the smoky sky",
}.items():
    PICTURES["howto_" + _p] = {"src": "assets/art/howto_%s.webp" % _p, "max": 8, "prompt": "Split by depth, front to back: %s, complete." % _w}
for _p, _w in {
    "held": "1) the hedge or bank with the crouching men in front; 2) the drifting gun smoke in the middle; 3) the line of attackers on the slope; 4) the hill and the sky",
    "storm": "1) the rubble in front; 2) the man with the flag and the soldiers climbing; 3) the wall; 4) the smoke and sky",
    "capital": "1) the soldiers seen from behind; 2) the broken gate and its rubble; 3) the domed palace and the houses; 4) the smoke and sky",
    "orders": "1) the milestone and the grass in front; 2) the cloaked rider on his galloping horse, whole; 3) the ground; 4) the stormy sky with rain",
    "crowns": "1) the kneeling men in robes on the right; 2) the commander on his standing horse, whole; 3) the rank of soldiers and flags behind; 4) the arches of the great hall",
    "walkin": "1) the sleeping dog and the stones in front; 2) the gate arch and the walls; 3) the soldiers coming through the open gate; 4) the sky and the road beyond",
}.items():
    PICTURES["plate_" + _p] = {"src": "assets/gazette/plate_%s.webp" % _p, "max": 5, "paper": True, "prompt":
        "A sepia engraving. Split by depth, front to back: %s, complete." % _w}


def image64(spec):
    from PIL import Image
    im = Image.open(os.path.join(ROOT, spec["src"]))
    if spec.get("paper"):  ## an engraving is ink on nothing: given to the splitter on white paper
        im = im.convert("RGBA")
        w = Image.new("RGBA", im.size, (255, 255, 255, 255))
        im = Image.alpha_composite(w, im).convert("RGB")
    b = io.BytesIO()
    im.save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def ledger():
    return json.load(open(LEDGER)) if os.path.exists(LEDGER) else {"jobs": []}


def spent():
    return sum(float(j["credits"]) for j in ledger()["jobs"])


def note(rid, credits, what):
    led = ledger()
    if all(j["request_id"] != rid for j in led["jobs"]):
        led["jobs"].append({"request_id": rid, "what": what, "credits": credits, "at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())})
        json.dump(led, open(LEDGER, "w"), indent=1)


def get(url, path):
    for k in range(5):
        try:
            with urllib.request.urlopen(url, timeout=90) as r, open(path, "wb") as f:
                f.write(r.read())
            return
        except OSError:
            time.sleep(4 * (k + 1))
    raise RuntimeError("could not fetch " + os.path.basename(path))


def run(todo):
    """todo: [(kind, name, take)]"""
    ludo.KEY = ludo.api_key()
    waiting, live = list(todo), {}
    asked = {}
    while waiting or live:
        while waiting and len(live) < 4:
            kind, name, take = waiting.pop(0)
            spec = PICTURES.get(name) or {"src": name}
            if kind == "split" and spent() + 1 > BUDGET:
                sys.exit("the budget is spent (%g)" % spent())
            rid = "concurrent-living-%s-%s-%s" % (kind, name.replace("/", "_"), take)
            body = {"image": image64(spec), "request_id": rid}
            if kind == "split":
                body.update(prompt=(spec["prompt"] + ("" if spec.get("mode") == "rigging" else BACK))[:1000],
                            max_layers=spec["max"], mode=spec.get("mode", "scene"))
            job = ludo.call("POST", "/assets/image/" + ("layers" if kind == "split" else "normal-map"), body)
            live[job["id"]] = (kind, name, take, rid)
            asked[job["id"]] = time.time()
            ludo.log("sent", rid, job.get("status"))
        time.sleep(12)
        jobs = ludo.call("GET", "/assets/jobs?limit=100")
        seen = {j["id"]: j for j in (jobs if isinstance(jobs, list) else jobs.get("jobs", []))}
        for jid in list(live):
            j = seen.get(jid)
            if j is None and time.time() - asked[jid] > 60:
                asked[jid] = time.time()
                j = ludo.call("GET", "/assets/jobs/" + jid)
            if j is None or j.get("status") in ("queued", "running"):
                continue
            kind, name, take, rid = live[jid]
            if j["status"] == "succeeded" and not j.get("result"):
                j = ludo.call("GET", "/assets/jobs/" + jid)
            del live[jid]
            if j["status"] != "succeeded":
                ludo.log("FAILED", rid, j.get("error"))
                continue
            note(rid, float(j.get("credits_charged") or 0), "%s %s (take %s)" % (kind, name, take))
            res = j["result"]
            d = os.path.join(OUT, name, take)
            os.makedirs(d, exist_ok=True)
            if kind == "normal":
                res = res[0] if isinstance(res, list) else res
                get(res["url"], os.path.join(d, "normal.webp"))
            else:
                get(res["url"], os.path.join(d, "restacked.webp"))
                for i, l in enumerate(res["layers"]):
                    get(l["url"], os.path.join(d, "layer_%02d.webp" % i))
                if res.get("zip_url"):
                    import zipfile
                    z = os.path.join(d, "all.zip")
                    get(res["zip_url"], z)
                    with zipfile.ZipFile(z) as zf:
                        for n in zf.namelist():
                            if n.endswith("layers.json"):
                                open(os.path.join(d, "layers.json"), "wb").write(zf.read(n))
                    os.remove(z)
                json.dump([{k: v for k, v in l.items() if "url" not in k} for l in res["layers"]], open(os.path.join(d, "result.json"), "w"), indent=1)
            ludo.log("done", rid, "spent so far %g" % spent())


BATCH = "v211_living"
SHOWN = {
    "splash_title": ("The title and the opening", "Every launch: from the harbour window back over the map table, then a slow drift. Flags, sea, sunbeams and dust stir; the pointer leans it a little."),
    "pass_cover": ("The computer passed on (hotseat)", "Every turn of a hotseat war: fires and lamplight flicker, sparks rise, the tent stirs."),
    "plate_held": ("Gazette plate: the line held", "The gun smoke rolls."),
    "plate_storm": ("Gazette plate: the breach stormed", "The colours fly, the smoke climbs."),
    "plate_capital": ("Gazette plate: a capital taken", "The burning houses smoke; the column marches in."),
    "plate_walkin": ("Gazette plate: the open door", "The cat asleep by the gate breathes."),
    "howto_secret_orders": ("How to Play: Secret orders", "The candle burns, and its light moves over the tent."),
    "howto_weather": ("How to Play: the weather", "Rain falls and the storm clouds move."),
    "howto_fortune": ("How to Play: Fortune", "Three candles burn; the goddess's veil stirs."),
}


def batch(clips):
    import shutil
    import subprocess
    from PIL import Image
    b = os.path.join(ROOT, "cloud-review", BATCH)
    shutil.rmtree(b, ignore_errors=True)
    os.makedirs(os.path.join(b, "takes"))
    items = []
    for n, (label, text) in SHOWN.items():
        spec = json.load(open(os.path.join(ROOT, "assets", "living", n, "living.json")))
        src = spec["painting"].replace("res://", "")
        moving, still = "takes/%s.webp" % n, "takes/%s_still.webp" % n
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-t", "12" if n == "splash_title" else "6", "-i", os.path.join(clips, n + ".mp4"),
                        "-vf", "fps=10,scale=560:-1", "-c:v", "libwebp_anim", "-q:v", "50", "-loop", "0", os.path.join(b, moving)], check=True)
        im = Image.open(os.path.join(ROOT, src)).convert("RGBA")
        Image.alpha_composite(Image.new("RGBA", im.size, (237, 227, 201, 255)), im).convert("RGB").save(os.path.join(b, still), quality=80)
        items.append({"id": "living_" + n, "kind": "image", "group": "living pictures", "label": label, "text": text,
                      "prompt": "Split into layers from %s: no new art" % src, "target": "assets/living/%s/living.json" % n,
                      "file": moving, "take_label": "moving", "takes": [{"file": still, "label": "the still, as it was"}],
                      "meta": {"context": text, "lane": "cloud run 1222, moving pictures", "take_info": {
                          moving: "provisionally in the game; a small 10-a-second preview (the game draws it at its own size and rate)",
                          still: "accept this one to keep the picture still"}}})
    json.dump({"batch": BATCH, "title": "v2.11 the living pictures", "items": items, "actions": [
        {"id": "install", "kind": "install", "label": "Keep the accepted, still the rejected",
         "help": "A picture you reject, or whose still you pick, has its layers taken out of assets/living: its painting (or the title's old film) shows again.",
         "cmd": ["python3", "tools/ludo/living.py", "--install"],
         "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]}]},
        open(os.path.join(b, "batch.json"), "w"), indent=1)
    open(os.path.join(b, "README.md"), "w").write(
        "# v2.11 the living pictures\n\nPaintings already in the game, cut into layers and moved: docs/v210/cloud-run-1222-motion.md. On the Mac:\n"
        "`python3 tools/ludo/living.py --import`, then `./scripts/review.sh`.\n")


def bring():
    import shutil
    dst = os.path.join(ROOT, "review", BATCH)
    shutil.copytree(os.path.join(ROOT, "cloud-review", BATCH), dst, dirs_exist_ok=True)
    print("in review/%s: open the table with ./scripts/review.sh" % BATCH)


def install(dry):
    import shutil
    d = os.path.join(ROOT, "review", BATCH)
    p = os.path.join(d, "review.json")
    marks = json.load(open(p, encoding="utf-8")).get("items", {}) if os.path.exists(p) else {}
    for item in json.load(open(os.path.join(d, "batch.json"), encoding="utf-8"))["items"]:
        e = marks.get(item["id"], {})
        verdict, pick = e.get("verdict", "pending"), e.get("pick") or item["file"]
        if verdict == "reject" or (verdict == "accept" and pick != item["file"]):
            folder = os.path.dirname(os.path.join(ROOT, item["target"]))
            print("%s: still again%s" % (item["id"], " (dry run)" if dry else ""))
            if not dry and os.path.isdir(folder):
                shutil.rmtree(folder)
        else:
            print("%s: %s, left as it is" % (item["id"], verdict))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--batch"]:
        batch(a[1])
        sys.exit()
    if a[:1] == ["--import"]:
        bring()
        sys.exit()
    if a[:1] == ["--install"]:
        install("--dry-run" in a)
        sys.exit()
    if not a or a[0] not in ("split", "normal", "spent"):
        sys.exit(__doc__)
    if a[0] == "spent":
        print("%g of %d" % (spent(), BUDGET))
    elif a[0] == "split":
        run([("split", a[i], a[i + 1]) for i in range(1, len(a), 2)])
    else:
        run([("normal", n, "n") for n in a[1:]])
