# Voice audit: every shipped line against its own words

Made by `python3 tools/voice_audit.py audit` (v2.9.3). **Flags only, no verdicts:** a flag says where to listen first, not that a line is bad. Nothing was replaced or regenerated. Worst first; each path plays from the repo.

229 lines with a voice file, 6 flagged. The json beside this file (`voice-audit.json`) holds every line, its numbers and its transcript.

**The words were not heard in this pass** (`--local`): only the signal checks ran (clipping, edge silence, loudness, pace). A line with the wrong words, cut short or spliced is NOT caught without the listening pass: the checker's proof shows the signal checks alone catch 3 of the 5 damaged copies (clipped, silence added, another voice's line) and miss the truncated and spliced ones. Run `python3 tools/voice_audit.py audit` with a working Gemini key for the words.

| # | File | Flags | Written | Heard | Numbers |
|---|---|---|---|---|---|
| 1 | `assets/voice/advisor/close_hold_v2.mp3` | loud | By the skin of our teeth, Commander. But we hold. | (not heard) | 3.6 s; head 0.24, tail 0.02; -6.5 dB; pace ×1.13; clip runs 0 |
| 2 | `assets/voice/oren/reserves.mp3` | pace | Everybody! Everybody charge! | (not heard) | 2.0 s; head 0.18, tail 0.00; +2.7 dB; pace ×0.50; clip runs 0 |
| 3 | `assets/voice/ysolde/eliminated.mp3` | pace | This is not the end of my house. | (not heard) | 1.9 s; head 0.28, tail 0.06; +2.6 dB; pace ×1.97; clip runs 0 |
| 4 | `assets/voice/advisor/charge.mp3` | pace | Charge! | (not heard) | 0.8 s; head 0.02, tail 0.08; -1.2 dB; pace ×0.52; clip runs 0 |
| 5 | `assets/voice/advisor/melee_v2.mp3` | pace | Three armies, one field. Chaos, Commander. Glorious chaos. | (not heard) | 5.8 s; head 0.24, tail 0.00; -1.4 dB; pace ×0.55; clip runs 0 |
| 6 | `assets/voice/oren/retreat.mp3` | pace | Retreat! Tactical retreat! Very tactical! | (not heard) | 3.0 s; head 0.20, tail 0.04; -2.1 dB; pace ×0.54; clip runs 0 |

## The checks and their bars

- **words:** the transcript's word error rate against the script over 20% (punctuation, case and the voice's `*stars*` ignored).
- **clip:** 1 or more runs of 3 samples in a row at full scale.
- **head / tail:** more than 0.75 s of silence before the first word, or 1.25 s after the last (a 20 ms window under -42 dBFS is silence).
- **loud:** speaking loudness more than 6 dB from the voice's median.
- **pace:** words a second of speech under ×0.55 or over ×1.70 the voice's median.

Voice medians: advisor -20.7 dBFS, 2.66 words/s, hask -21.7 dBFS, 2.25 words/s, imre -19.3 dBFS, 2.06 words/s, oren -21.7 dBFS, 3.30 words/s, quill -21.4 dBFS, 2.78 words/s, varek -21.2 dBFS, 2.11 words/s, ysolde -21.0 dBFS, 2.56 words/s
