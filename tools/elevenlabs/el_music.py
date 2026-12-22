#!/usr/bin/env python3
"""v2.10: a second hand at the music. ElevenLabs' music model plays the same briefs as tools/ludo/v210_content.py's
`v210_music`, one take each (take c), into that batch's raw folder, so the review table has the two makers side by side.
    ELEVENLABS_API_KEY=… python3 tools/elevenlabs/el_music.py [key …]     # --cost says the length asked for
"""
import json
import os
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "ludo"))
import v210_content as C

KEY = os.environ.get("ELEVENLABS_API_KEY", "")


def used():
    r = urllib.request.Request("https://api.elevenlabs.io/v1/user/subscription", headers={"xi-api-key": KEY})
    return json.load(urllib.request.urlopen(r, timeout=30))["character_count"]


def main(argv):
    led = os.path.join(C.CLOUD, "elevenlabs_ledger_1222.json")
    book = json.load(open(led)) if os.path.exists(led) else {}
    for it in C.music_items():
        if it["take"] != "a" or (argv and it["key"] not in argv):
            continue
        out = os.path.join(ROOT, "review", "v210_music", "raw", it["key"] + "_c.mp3")
        if os.path.exists(out):
            continue
        before = used()
        body = json.dumps({"prompt": it["prompt"], "music_length_ms": it["duration"] * 1000, "model_id": "music_v1", "force_instrumental": True}).encode()
        r = urllib.request.Request("https://api.elevenlabs.io/v1/music?output_format=mp3_44100_128", data=body,
                                   headers={"xi-api-key": KEY, "Content-Type": "application/json"})
        try:
            data = urllib.request.urlopen(r, timeout=600).read()
        except urllib.error.HTTPError as e:
            print("FAIL", it["key"], e.code, e.read()[:300])
            continue
        open(out, "wb").write(data)
        time.sleep(2)
        book[it["key"]] = {"seconds": it["duration"], "characters": used() - before, "prompt": it["prompt"]}
        json.dump(book, open(led, "w"), indent=1)
        print(it["key"], len(data), book[it["key"]]["characters"])


if __name__ == "__main__":
    main(sys.argv[1:])
