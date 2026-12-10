#!/usr/bin/env python3
"""v2.8.6 assets lane (cloud run 1210): Viceroy Ysolde's two lines that are still words without sound
(lines.json "unvoiced": `grudge_walkin`, and `region`'s first variant; its second has a voice). Both takes of each
ended rising in v2.7 (batch v27v_voices), so this rolls 4 takes a line in her cast voice (tools/elevenlabs/cast.json,
ElevenLabs v4), finished as v2.7's were (el_lines.samples_finish: loudness-matched to her greeting, 44.1 kHz mono
mp3), and measures each ending (tools/ludo/voice_measure.py `end_tail_st`: a falling end is negative).

The batch is written to cloud-review/v28x_voices (tracked) and comes into the review table with
`python3 tools/ludo/v28x_content.py --import v28x_voices`. Nothing is installed until a take is accepted:
Install copies it to assets/voice/ysolde/<line>.mp3. Taking the key off lines.json's "unvoiced" list afterwards is
optional (the list only tells a probe's ear the silence is known).

    python3 tools/elevenlabs/el_v28x.py --plan    # the lines, the characters; no calls
    python3 tools/elevenlabs/el_v28x.py           # make what's missing, write the batch
    python3 tools/elevenlabs/el_v28x.py --install --batch-name v28x_voices [--dry-run]
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "voicestudio"))
sys.path.insert(0, os.path.join(ROOT, "tools", "ludo"))

BATCH = "v28x_voices"
BD = os.path.join(ROOT, "cloud-review", BATCH)
WHO = "ysolde"
TAKES = 4
## line id -> (lines.json key, variant index, when it's heard)
LINES = {
    "grudge_walkin": ("grudge_walkin", 0, "as she marches on you, who walked into a land she'd left bare"),
    "region": ("region", 0, "she has won a whole region (its second variant already has a voice)"),
}


def text_of(key, i):
    L = json.load(open(os.path.join(ROOT, "game", "data", "lines.json"), encoding="utf-8"))["lines"][WHO][key]
    return L[i] if isinstance(L, list) else L


def plan():
    import vs_samples as base
    n = 0
    for name, (key, i, when) in LINES.items():
        say = base.spoken(text_of(key, i))
        n += len(say) * TAKES
        print("%-14s %s  (%d takes)" % (name, say, TAKES))
    print("%d characters, about $%.2f at v4's price" % (n, n / 1000.0 * 0.08))


def make():
    import el
    import el_cast
    import el_lines
    import vs_samples as base
    cast = el_cast.load()
    match = base.game_path(WHO, "greet")
    for name, (key, i, when) in LINES.items():
        say = base.spoken(text_of(key, i))
        for k in range(1, TAKES + 1):
            out = os.path.join(BD, WHO, "%s_t%d.mp3" % (name, k))
            if os.path.exists(out):
                continue
            os.makedirs(os.path.dirname(out), exist_ok=True)
            audio = el.speak(cast[WHO]["voice_id"], say, seed=base.seed_of("%s.%s.v28x" % (WHO, name), 1, k))
            el_lines.samples_finish(audio, out, match)
            print("made", os.path.relpath(out, ROOT))
    write_batch()


def write_batch():
    import voice_measure as vm
    items = []
    for name, (key, i, when) in LINES.items():
        files = []
        info = {}
        for k in range(1, TAKES + 1):
            rel = "%s/%s_t%d.mp3" % (WHO, name, k)
            p = os.path.join(BD, rel)
            if not os.path.exists(p):
                continue
            m = vm.measure(p, detail=True)
            tail = m.get("end_tail_st")
            info[rel] = "%.1f s, ending %s" % (m.get("dur") or 0, ("falls %.1f st" % -tail) if tail is not None and tail < 0
                                              else ("rises %.1f st" % tail) if tail is not None else "not measured")
            files.append((tail if tail is not None else 99, rel))
        if not files:
            continue
        files.sort()  ## the take whose ending falls most first (the note v2.7's takes failed on)
        first = files[0][1]
        items.append({"id": "voices_%s_%s" % (WHO, name), "kind": "audio", "group": "Ysolde", "label": "Ysolde: %s" % name,
                      "text": text_of(key, i), "file": first, "target": "assets/voice/%s/%s.mp3" % (WHO, name),
                      "takes": [{"file": r, "label": "take %s" % r.rsplit("_t", 1)[1][0]} for _, r in files[1:]],
                      "meta": {"voice": WHO, "context": when, "take_info": info, "lane": "cloud run 1210, assets",
                               "why": "unvoiced since v2.7: both takes ended rising; the falling-most take is listed first"}})
    script = "tools/elevenlabs/el_v28x.py"
    data = {"batch": BATCH, "title": "v2.8.6 assets lane: Ysolde's two lines without a voice", "items": items,
            "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                         "help": "Copies each accepted take to assets/voice/ysolde/<line>.mp3; nothing else.",
                         "cmd": ["python3", script, "--install", "--batch-name", BATCH],
                         "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]}]}
    os.makedirs(BD, exist_ok=True)
    with open(os.path.join(BD, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(data, f, indent=1, ensure_ascii=False)
    with open(os.path.join(BD, "README.md"), "w", encoding="utf-8") as f:
        f.write("# %s\n\nInto the review table: `python3 tools/ludo/v28x_content.py --import %s` (copies this folder to "
                "`review/%s/`, keeping any verdicts already there), then `./scripts/review.sh`.\n" % (BATCH, BATCH, BATCH))
    print("batch %s: %d items" % (BATCH, len(items)))


def install(batch, dry):
    bd = os.path.join(ROOT, "review", batch)
    p = os.path.join(bd, "review.json")
    marks = (json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}).get("items", {})
    for item in json.load(open(os.path.join(bd, "batch.json"), encoding="utf-8"))["items"]:
        e = marks.get(item["id"], {})
        if e.get("verdict") != "accept":
            print("%-28s %s" % (item["id"], e.get("verdict", "pending")))
            continue
        rel = e.get("pick") or item["file"]
        print("copy %s -> %s%s" % (rel, item["target"], "  (dry run)" if dry else ""))
        if not dry:
            dst = os.path.join(ROOT, item["target"])
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(os.path.join(bd, rel), dst)


if __name__ == "__main__":
    a = sys.argv[1:]
    if "--plan" in a:
        plan()
    elif "--install" in a:
        install(a[a.index("--batch-name") + 1], "--dry-run" in a)
    elif "--batch" in a:
        write_batch()
    else:
        make()
