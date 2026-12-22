#!/usr/bin/env python3
"""v2.10: the tent's three weathers as twenty-second loops from ElevenLabs (take c of tools/ludo/v210_content.py's `v210_beds`): Ludo's
ambiance ends at ten seconds, and a gust or a thunderclap that comes round every ten is heard as a loop.
    ELEVENLABS_API_KEY=… python3 tools/elevenlabs/el_beds.py
"""
import json
import os
import urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
WORDS = {
    "rain": "steady constant heavy rain drumming on a canvas tent roof, even and continuous, no thunder, no voices",
    "snow": "constant soft cold winter wind around a canvas tent, canvas creaking gently, a small fire crackling low, even and continuous, no voices",
    "mud": "constant light drizzle on a canvas tent and water dripping into puddles, even and continuous, no voices",
}
for k, text in WORDS.items():
    out = os.path.join(ROOT, "review", "v210_beds", "raw", "ambience_%s_c.mp3" % k)
    if os.path.exists(out):
        continue
    body = json.dumps({"text": text, "duration_seconds": 20, "loop": True, "prompt_influence": 0.4, "model_id": "eleven_text_to_sound_v2"}).encode()
    r = urllib.request.Request("https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128", data=body,
                               headers={"xi-api-key": os.environ.get("ELEVENLABS_API_KEY", ""), "Content-Type": "application/json"})
    open(out, "wb").write(urllib.request.urlopen(r, timeout=180).read())
    print(k, os.path.getsize(out))
