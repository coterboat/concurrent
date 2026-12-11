# The voice checker's proof (11 Dec 2026, signal checks only)

`python3 tools/voice_audit.py proof <scratch folder> --local`: twenty shipped lines with no reason to doubt (four of each
voice, chosen by a fixed hash of their paths) and five copies damaged on purpose, from five other lines, in a scratch
folder. The bar: all five damaged flagged, at most two of the twenty.

**Signal checks only (the listening model's quota was spent: see the run log, Part C): 3 of the 5 damaged flagged, 0 of
the 20 clean. The bar is not met.**

| Damaged copy | How | Flagged by |
|---|---|---|
| clipped | +18 dB, cut off at full scale | clip, loud |
| silence | 2.5 s of silence before the first word | head |
| another voice | Oren's `victory.mp3` under an advisor line's script | pace |
| truncated | cut at half its length | **not flagged** (the words would catch it: half the script unheard) |
| spliced | its middle third replaced by half of `advisor/reserves_v3.mp3` | **not flagged** (the words would catch it) |

The twenty clean lines: hask/eliminated, advisor/reinforce, advisor/dug_in, advisor/hold_v4, advisor/reinforce_v3,
imre/walkin, quill/reserves, varek/retreat, quill/victory, varek/victory, hask/reserves, ysolde/lose, oren/greet,
ysolde/walkin, imre/greet, oren/lose, varek/greet, ysolde/reserves, oren/eliminated, varek/reserves: none flagged.

So the signal flags in `voice-audit.md` are worth a listen, but a clean signal says nothing about the words. Run
`python3 tools/voice_audit.py proof <folder>` (25 calls) and then `audit` (229 calls) with a key that has the quota; the
proof keeps its answers in `<folder>/proof_cache.json` across a restart.
