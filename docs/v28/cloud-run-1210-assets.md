# Cloud run 1210, the assets lane: log

The brief: find where v2.8.6 shows a stand-in, a borrowed picture, silence or a plain box at a moment that deserves
better; make the assets with the repo's pipeline, by `docs/PROMPTING.md`; deliver them as review batches the owner
accepts or rejects. No rule, screen or game script changed, and nothing under `assets/`.

## State of the branch: nothing committed

**`git commit` and `git push` were refused by this session's permission layer**, three times. Its reason is the repo's
own rule ("Commit or push only when asked. The owner commits.") weighed against a brief that came from the director,
not the owner. I didn't work around it. The director put the question to the owner (card GAMES-PUSH). Everything is
**staged** in this container's tree on `claude/concurrent-assets-1210`, ready to commit in this order (one logical
change each):

1. `docs/v28/assets-audit.md`, `docs/v28/audit/{road_page,ending,record,claim_banner,title,road_icons_crop,ending_rank_crop}.webp`,
   `tools/ludo/v28x_content.py`, `cloud-review/.gdignore`: the audit and its generator.
2. `cloud-review/ludo_ledger_1210.json`, `cloud-review/ranking_1210.json`, `cloud-review/v28x_{ranks,postings,endings,stingers,music}/`:
   the five Ludo batches, with the second look's third takes and notes.
3. `tools/elevenlabs/el_v28x.py`, `cloud-review/v28x_voices/`: Ysolde's two unvoiced lines (ElevenLabs).
4. `docs/v28/audit/sheet_v28x_*.webp`: a contact sheet per batch (six).
5. `docs/v28/concepts.md`, `docs/v28/concepts/*.webp`: the concept page.
6. This log.

(The script is one file across sets 1–4. Committing it whole with set 1 is fine: every later set only adds data it
reads.)

If this container is reclaimed before anyone commits, nothing is lost on Ludo's side. Every job's output is on Ludo's
CDN at the URL in the ledger, and each was submitted with `request_id` `concurrent-<id>-v1` (`-cut` for the
cut-out), for these 89 ids (the 82 below and the second look's 7: ranks\_{ensign,general,colonel}\_c, endings\_{capitals,orders}\_defeat\_c, film\_orders\_victory\_a2, stingers\_promotion\_c): `v28x_` + concept\_{aging_commander, baton_ceremony, medal_coat, posting_vignette,
road_map}; endings\_{capitals,orders}\_{victory\_{a,b,c}, defeat\_{a,b}}; film\_{capitals_victory_b,
capitals_defeat_a, orders_victory_a, orders_defeat_a}; music_road\_{a,b,c}; postings\_<15 postings>\_{a,b};
ranks\_<8 ranks>\_{a,b}; stingers\_{promotion, medal_pin, seal_break, claim_staked, claim_broken, seal_warning,
record_open}\_{a,b}. `python3 tools/ludo/v28x_content.py --make` in a fresh clone would regenerate (and pay again);
the ledger's URLs are the cheaper way back.

## The audit (`docs/v28/assets-audit.md`)

Every file the code names exists (458 literal paths, every `Audio.sfx` name), so the gaps are moments drawn in code or
borrowing another moment's art or sound. Walked with the probes `v28t`, `v28l`, `v27v`, `v28k`, `v27r` and `v28r`
under `xvfb-run` (Godot 4.5.1, muted, one at a time), all green, no `SCRIPT ERROR`. 13 moments, ranked by how often
they're met:

1. The rank board (drawn in code).
2. The ending's painting (one painting for all five ways a war ends).
3. The promotion (plays the order chip's fanfare).
4. A medal pinned (plays the battle drum).
5. A claim staked or broken (the same drum).
6. The seal's walk-in warning (the report's sting).
7. The Road's 15 postings (they wear the order bar's icons).
8. The Road's and the record's music (the menu theme).
9. The record opening (silent).
10. A posting's seal broken (plays the sealing sound).
11. The Road's 15 spoken briefings (made earlier, waiting on the owner's ears).
12. Five pieces of the advisor's new words, with no voice.
13. The player's silhouette (by design).

## What was generated (rows 1–10, and the concepts)

| batch (`cloud-review/…`) | what | takes | credits | Claude's ranking (advice, not a verdict) |
|---|---|---|---|---|
| `v28x_ranks` | 8 rank boards, Ensign to Marshal: A the flat board the code draws, B the fringed epaulette, C a third for three | 19 | 18.25 | A for six; C for the Ensign and the General (the second look) |
| `v28x_postings` | 15 posting emblems in the icons' house style | 30 | 22.5 | A for fourteen; B for the Ocean Road (the storm is its "any weather") |
| `v28x_endings` | Capital war won and lost, Secret orders won and lost: 12 paintings, a living painting of each first-ranked take (4), and a second film for Secret orders won (griffin-hd, 5 s, first frame = last) | 17 | 56.0 | capitals won B (the crowns read), the rest A |
| `v28x_stingers` | promotion (3 takes), medal_pin, seal_break, claim_staked, claim_broken, seal_warning, record_open | 15 | 30.0 | none: by ear, not measure (see Unverified) |
| `v28x_music` | the Road's march: the menu theme as fife and drum (A), the menu theme in the map room (B), a new march (C) | 3 | 6.0 | none |
| concepts | five pictures for `docs/v28/concepts.md` | 5 | 2.5 | — |
| `v28x_voices` (ElevenLabs) | Ysolde's two unvoiced lines, 4 takes each in her cast voice | 8 | 436 characters, about $0.03 | the least-rising first; all eight rise (below) |
| **total, Ludo** | | **89 jobs** | **143.5** (this lane's ledger) | |

Each batch's items say which game file would read the asset. All but the films need a few lines of game code before an
installed take shows. That list went to the director for the code builder (v2.8.7): `rank_badge.gd`, `game_over.gd`
64/933/973/1026, `objective_plate.gd`, `seal_warning.gd` 179, `tour_screen.gd` 217, `service_record.gd`, `tour.gd`
`"icon"`, `Audio.PLAYLISTS`. Each hook falls back to today's behaviour when the file is absent.

Prepared for the table: the pictures are webp (rank boards 384 px, emblems 256 px, paintings 1344×768). Install writes
an emblem as PNG (`Style.icon` reads `assets/icons/*.png`). Sounds are mp3; a sting is trimmed of leading silence, set
to -18 LUFS by measured gain and limited, and encoded again 1.5 dB lower if the mp3 overshoots (every take now peaks at
or under -0.5 dBFS). Music goes through `loudnorm` to -18 LUFS. Films are mp4 for the browser, and Install converts the
accepted one to Theora at `-q:v 5` (`assets/video/<key>_loop.ogv`).

### The second look (the director's cold review)

Every take was opened again as if someone else made it, against `docs/PROMPTING.md`'s rules ("leave room in the
frame", "say what the hands hold", "say it positively") and the lessons block. **Every take now carries one line on its
chip in the table: its defect, or "clean (second look)"**. The six contact sheets show the same lines. What it changed:

- **Third takes, beside the two (7 jobs, 16 credits).** For the takes I'd have been embarrassed to show:
  - Ensign C: both earlier takes missed the one lace band that is the rank. C has it and now ranks first.
  - General C: A's cords tangled the sabres; C keeps them clear in the board's family. Ranks first.
  - Colonel C: B's crescent had become a moon; C is clean, in the epaulette family.
  - Capitals lost C: B forgot the crown on the sword. C has it, floating just above the point.
  - Secret orders lost C: replaces B's twin officers with one general, but crops his head out of the frame.
  - A second film for Secret orders won: the first jumped at its loop. The second's light holds (seam 1.2%), but its
    sound is still faint (-43.5 LUFS).
  - Promotion C: A and B measured near-identical (spectral likeness 0.98). C is a drum roll into a fife flourish.
- **Pairs too alike to be a real choice.**
  - Among the sounds, only the promotion (fixed by C). The others' A/B pairs differ in envelope, brightness or hits
    even where their spectra are close: claim broken 0.95 (ten splinter hits against one smooth swell), record open
    0.91 (loudest at the start against at 0.6 s).
  - Among the pictures, none. Every A/B pair stages its subject differently by design.
  - The music: no measure here tells the three apart (spectral likeness 0.96–0.99), nor shows that the remixes kept
    the menu's tune (frame-by-frame pitch match no better than a key-shifted baseline). That is for ears.

### Defects flagged in the batches (the main ones)

- Capitals won A: its crowns don't read. Capitals lost B: no crown on the sword.
- Secret orders won A: the flag looks like a real red ensign with a blue canton. Its first film jumps at the loop and
  is near-silent (-49 LUFS); its second film loops cleanly but is still faint.
- Capitals lost A's film sets the trampled standard alight (not asked for).
- Secret orders lost B: twin officers. Secret orders lost C: the general's head out of frame.
- Ensign A's band runs lengthwise; Ensign B has no device. Colonel B's crescent became a moon. Major A is narrower
  than the rest.
- First Command B and The Open Door B repeat today's flag and boot icons. Treaty B's second seal isn't cracked.
- Sounds possibly cut off (still sounding at their last frame): promotion A (22% of peak), medal pin B (40%), seal
  break B (31%). Claim staked B is 81% under 400 Hz: a laptop may barely play it.
- Ludo stretched the music takes: A and B run 106 s (asked 90), C 90 s. A and C end in 1.0 and 1.7 s of silence: a
  tail, not a gap.

### Ysolde's two lines (`v28x_voices`)

`lines.json` lists Ysolde's `grudge_walkin` ("You walked into *my* province as if it had no owner. It has.") and the
first variant of `region` ("Every province of it flies *my* banner. As it should.") as unvoiced: both of v2.7's takes
ended rising. Route: `docs/ASSETS.md`'s ElevenLabs v4 with her cast voice (`tools/elevenlabs/cast.json`), finished as
v2.7's lines were. That's a line with no voice, so the rule against replacing a voiced line isn't touched.

Four takes each. **All eight rise at the end again**: grudge_walkin +1.0 to +3.8 st, region +5.1 to +7.9 st
(`voice_measure` `end_tail_st`). `prescreen.py --words` found every word right. With 2 + 8 takes rising, it's the
voice on these short closing sentences ("It has." / "As it should."), not chance. I stopped rolling. The batch lists the
least-rising first (grudge_walkin take 1, +1.0 st) for ears to judge. The routes left are a VoiceStudio clone on the
Mac (its endings fell more reliably, PROMPTING.md) or keeping them as words.

### Lines the game speaks with no audio

- **Ysolde's two above** (in `lines.json` "unvoiced"; takes now in `v28x_voices`).
- **The Road's 15 briefings** (`Tour.POSTINGS[i]["brief"]`, played from `assets/voice/advisor/tour_<id>.mp3`, none
  installed). Takes exist in the advisor's clone: postings I–X in `v27t`, the Far Postings in `v28t_far_briefings`.
  Those batches are in `review/` on the Mac, waiting on the owner, so I made no new ones. The words, posting I's for
  example: "Seven lands and one road between them, Commander, with Captain Oren at the far end of it. He charges at
  whatever he sees first, so let him, and take what he leaves behind." (all 15 are in `game/tour/tour.gd`).
- **The advisor's new words in code** (no line id, so no voice can be wired without one): audit row 12's table. "The war
  is decided, Commander. There are no more orders to give." (every war's end); the last round's claim line (K2); the
  claim guard's "Mind …" (built from the map, so not voiceable as is); "Merit counts every war, lost or won."; the
  posting plate's task.

### Moments 11 to 13 of the audit

- **11, the briefings:** made, waiting on the owner (above).
- **12, the advisor's words:** listed (above). They need a `lines.json` id each before any take.
- **13, the player's silhouette:** by design. Six faces are offered in Setup, and the silhouette is the default "player"
  face. Concept 2 (a face that ages with rank) is the only proposal, as a question.

### Contact sheets (for a report without the Review Table)

`docs/v28/audit/sheet_v28x_{ranks,postings,endings,stingers,music,voices}.webp`: every take of a batch in one image,
labelled, ★ on the first-ranked take, its line from the second look under it. Films show their middle frame; sounds
show their waveform and measures. `python3 tools/ludo/v28x_content.py --sheets` redraws them.

## How to bring a batch into the review table (tested)

```sh
python3 tools/ludo/v28x_content.py --import          # all six, or name one: --import v28x_ranks
./scripts/review.sh                                    # or double-click Review Table.command
```

`--import` copies `cloud-review/<batch>/` into `review/<batch>/` and keeps any `review.json` already there, so it's
safe to run again. Tested from a clean export of exactly what is staged (`git write-tree` | `git archive`, no
commit):
- `review.py status` lists all six batches, none with a missing file (re-run after the second look).
- A mock verdict file run through Install copied the accepted take (the picked take when `pick` is set) and converted
  the painting's film to `.ogv`; pending items were left alone.
- A second `--import` kept the verdicts.
Each batch folder has a one-line `README.md` saying the same.

## Spend and size

- **Ludo:** 143.5 credits by this lane's ledger (89 charged jobs), of the lane's 400. Refused calls aren't charged:
  16 on an unsupported aspect ratio and 4 on the retired `griffin` model, so the films went to `griffin-hd` (10
  credits each, not 7.5). The account read 3,854.7 available before the first job and 3,544.7 at the last check. That
  difference (310) includes other lanes' jobs on the shared balance. The balance never came near the 470 floor.
- **ElevenLabs:** 436 characters (Ysolde's 8 takes, about $0.03 at v4's price) and 8 speech-to-text checks (the
  pre-screen's word check).
- **Repo size** (`./scripts/repo_size.sh`): history 374 MB before; about 387 MB with this lane's staged files (the films
  and the music are most of it). Comfortable on GitHub.

## Tooling found on the way

- **The Ludo client's defaults are stale in two places.** `ludo.py` `video` defaults to `model: griffin`, which Ludo
  has retired ("Use 'griffin-hd'"). And `aspect_ratio` takes only `ar_1_1, 4_3, 16_9, 19_9, 3_4, 9_16, 9_19`. Any old
  content script that makes a film fails until the default changes. The fix is a one-word change in `ludo.py`, not
  made here (it's shared tooling).
- **`scripts/repo_size.sh` line 11 uses BSD `stat -f %z`.** On Linux, the bot's box and this container, it prints
  errors and counts the uncommitted size as 0. `stat -c %s` is the GNU spelling.
- **Godot 4.5.1's `--import` (needed before the probes on a fresh clone) rewrites 25 `.import` files** (the 4.7.1 keys) and adds 59 untracked
  `.png.import` files. They were reverted and removed here; anyone running the probes on 4.5.1 should do the same before
  committing.

## For the owner

1. **Which way should the rank boards go?** My pick: **the flat board (A)**. It's the shape the code already draws,
   reads at 44 px and keeps the device clear. Or the fringed epaulette (B), more of the period but busier small. Or a
   mix: A for the officers, B for General and Marshal (the bullion suits the generals).
2. **Should the ending's painting follow the way the war was won?** My pick: **yes, for Capital and Secret-orders
   wars**, with the films for the three that loop cleanly. Or the paintings without films. Or keep one painting for
   every ending.
3. **Should the Road get its own music?** My pick: **B, the menu theme in the map room**: the same family as the title,
   quieter for reading. Or A, the fife-and-drum march. Or keep the menu theme.
4. **The concepts** (`docs/v28/concepts.md`): which, if any? My order: the coat of medals, then the painted Road.

## Unverified

- **No sound was heard.** Every sting and the three music takes were judged only by measure: duration, integrated
  loudness, sample peak, silent stretches. Whether a "medal clink" sounds like a medal is for ears, so I ranked no
  sound.
- **The films were seen only as frames:** first, middle and last, plus the loop seam and the sound's loudness. Nothing
  was played back through a player.
- **No asset was seen in the game.** None has a hook yet, and none was installed. The look at 44 px (ranks) and at the
  Road's station size (emblems) was judged from scaled pictures, not the screen.
- **The other lanes' share of the account's 256 credits** is inferred (the account's figure minus this lane's ledger).
