# Cloud run 12-22: art and sound (branch `claude/concurrent-art-1222`)

Every screen and moment with its own picture, music and sound. Started from `claude/concurrent-moments-1217` (aef1250).
The box: a 4-core Linux cloud container, Godot 4.5.1, Xvfb 1440×900, no sound card.

**Before and after:** nineteen pairs, newest first, in [pairs/](pairs/README.md).

## HANDOFF

**State (22 Dec):** every batch is generated, looked at or measured, whole in `cloud-review/`, and my pick of each item is in
the game. The Ludo queue is empty of this lane's jobs. Next, for whoever merges: nothing is half done. The full suite is green at the last code (62 files, 1,810 passed, 0 failed, no
SCRIPT ERROR), and so are the probes that meet this work, run with everything installed: v210a (74 facts), v210b, v210c, v210f, v210g,
v27s, v28q, v28r, v28t, v29mt, v29mw; before the last batches, v28n, v29mb, v29md and v29mf as well. Two probes had races that the
new files' loading exposed (v210g gave the paper 14 frames to land; v28t picked a page under the Road's ceremony): both wait for the thing itself now.

**What to merge.** The whole branch. Hooks and probes are ordinary commits; each installed batch is its own commit (table
below), so any one can be reverted alone. Two batches build on another: `v210_player_moves` needs `v210_player` (revert both,
or the silhouette gets the painted man's loops); to drop the rank boards, take `assets/ranks/small/` out too, and the service record's backdrop is `v210_howto`'s last picture.

**For the FINISH lane, found on the way, not this lane's to fix:**
- Probe `v27v` was red at the base (aef1250) and is red now, with four facts about the report's words (the attacker told as
  "marching from", the colour of a red seat's gain, where a rival's lead comes, "Dad held · Varek 1…" in the reveal). They look
  like facts that last week's word changes left behind.
- Probe `v27s` was red at the base for one stale fact (it asked for "v2.8" in the corner). It asks for the project's version now.
- `game_screen.gd` `hand_off_clear()` builds the hotseat cover's contents as well as clearing the log, and the report calls it
  too, so a hidden cover is built under every hotseat report. Harmless today: `_cover` is hidden there.
- On this box the full suite runs in about 9 minutes as 62 separate files, three at a time through `tools/test_one.gd`,
  against 45 in one run.

**Ludo's Forge is retired.** `ludo.py` asks for Ignis where a recipe says Forge or nothing, and v19's weapon keyframes ask for Griffin
(`test_ludo.py` has the mapping; no sheet has been made through it yet). The research lane's docs are merged in. My runner held up to 16
jobs in the shared queue; the director's cap of 6 reached me only after the run was over.

**Box gotchas.** Godot 4.5.1's import rewrites 25 `assets/models/land/*.glb.import`: restore them. Probes are faster in a second
copy of the clone (`cp -r`, its own `.git`, so its own probe lock) with its own `XDG_DATA_HOME`. Ludo allows 50 waiting jobs
an account and 150 job reads in five minutes, shared by every lane: `tools/ludo/v210_run.py` is written for that.

| | |
|---|---|
| ![The Gazette](img/gazette_orders.webp) | ![The Road](img/road.webp) |
| ![A conquest's ending](img/ending_conquest.webp) | ![A region broken](img/beat_broken.webp) |
| ![Two at one computer](img/hotseat.webp) | ![How to Play](img/howto.webp) |

## The inventory, ranked by how often a player meets it

Walked with the game's own probes at the base (v27s, v28r, v28s, v28t, v27v), the kept pictures of last week's moments, and
a read of every `_draw()` and every `Audio.sfx`/`music`/`ambience` call in `game/`. Every file the code names exists; the
gaps were moments that borrowed another moment's picture or sound, things drawn in code, and last run's takes, made on
10 December and never in the game because nobody had accepted them.

| # | What | How often | It was | Now | Batch |
|---|---|---|---|---|---|
| 1 | **The player's face, none chosen** | every screen of every war | a black cut-out | a painted officer, his eyes lost under his hat (still nobody); he breathes, smiles, scowls and bows | `v210_player`, `v210_player_moves` |
| 2 | **The rank board** | title, roster, bar, every ending, the record | drawn in code | eight painted boards, and short ones cut to read at 44 px | `v28x_ranks` |
| 3 | **The turning points on the map** (region broken, lead, level, gamble, great battle, claim) | most rounds | words alone, over borrowed sounds | an emblem each on the banner, a sound each | `v210_icons`, `v210_sfx` |
| 4 | **The planning's tent** | every round with weather | the same dry tent in every weather | rain, snow and mud | `v210_beds` |
| 5 | **The walk-in warning, a claim staked or broken** | most rounds / claim wars | the report's sting; one banner for both | their own | `v28x_stingers` |
| 6 | **The battlefield's close** (against the odds, the brink, the last man) | a few times a war | the order's fanfare, the drumroll | their own | `v210_sfx` |
| 7 | **The music of a claim standing; second takes of besieged and endgame** | claim wars; every war's end | the planning theme; one take each, over and over | `claim`, `besieged_2`, `endgame_2` | `v210_music` |
| 8 | **The ending's painting** | every war's end | one victory and one defeat for all five ways a war ends | Capital war, Secret orders and conquest each won and lost, with films | `v28x_endings`, `v210_endings` |
| 9 | **The Gazette** | every war's end | flat paper, no plates, a die's clunk | rag paper, a crest, six engraved plates by what the war was, a press's thump, its own quiet music | `v210_gazette`, `v210_sfx`, `v210_music` |
| 10 | **The promotion, a decoration pinned, the final count** | most wars' ends | the order's fanfare, the battle drum, the battle's roll | their own | `v28x_stingers`, `v210_sfx` |
| 11 | **The Road's postings** | every visit | the order bar's icons | an emblem each (15) | `v28x_postings` |
| 12 | **The Road's sheets and ends** | every visit | bare parchment, a baton and a star drawn in code | ink country, the painted baton, a frontier fort | `v210_road` |
| 13 | **The Road's and the record's music; the record opened; a seal broken** | every visit | the title's theme; silence; the sealing sound | their own | `v28x_music`, `v28x_stingers` |
| 14 | **How to Play** | a first evening | nine of 25 pages wore another page's picture | their own | `v210_howto` |
| 15 | **The service record's backdrop** | every visit | dark parchment | the campaign chest (How to Play's picture, dimmed) | `v210_howto` |
| 16 | **The film of a commander wiped out** | once a war | flew one side's green whoever fell | nobody's colours | `v210_films` |
| 17 | **The cover between two commanders at one computer** | every hotseat turn | bare wood | a guarded tent at night | `v210_cover` |
| 18 | **The hourglass icon** | the Far Postings (until row 11) | its cut-out had failed: a white square | a clean one | `v210_icons` |

Left as they are, by design or because they are right in code: the board's marks and arrows, the charts' lines, the
weather plate, the dice, the seat shapes, the Road's route. `tour_medal.gd`, `medal.gd`, `fortune_pips.gd` and
`rank_badge.gd` still hold drawn versions; they show only if a picture is taken out of the build.

## How a picture or sound gets in, and out again

- Each thing asks for its own file and shows what it showed before without it (`game/core/asset_hooks.gd`,
  `Audio.BORROWED`). So any "provisional install" commit can be reverted by itself and the game stays whole
  (`git revert <commit>`; `tests/test_v28q.gd` and probe `v210a` are green either way).
- The batches are whole in `cloud-review/`, every take, with my pick marked and what I saw wrong with the others. On the Mac:
  `python3 tools/ludo/v210_content.py --import` and `python3 tools/ludo/v28x_content.py --import`, then `./scripts/review.sh`.
  An accepted take replaces the provisional one with the table's Install button.

## What was installed, a commit each

| Commit | Batch |
|---|---|
| `8065194` | v28x_ranks (the eight rank boards, my first-ranked takes; halos cleaned, mipmaps on) |
| `b1b379e` | v28x_postings (an emblem for each of the Road's fifteen postings) |
| `0631413` | v28x_stingers (promotion C, medal pin A, seal broken A, claim staked A and broken A, walk-in warning B, record opened A) |
| `eb7ae91` | v28x_music (the Road's fife and drum march, take A) |
| `85ebb8d` | v28x_endings (Capital and Secret Orders wars won and lost, each a painting and its loop) |
| `f4519f6` | v210_player (the commander with no face chosen, take C: a painted officer, his eyes lost under his hat) |
| `805b5c7` | v210_road (the far frontier, and the ink country on the Road's two sheets) |
| `1dd16da` | v210_gazette (six engraved plates and the crest) |
| `9268763` | v210_icons (the turning points' emblems, a clean hourglass) |
| `e3e2754` | v210_films (a commander wiped out, in nobody's colours) |
| `e651740` | v210_sfx (nine of the moments' own sounds; the last man and the press wait for a second take) |
| `69e3c01` | v210_beds (the tent in rain, snow and mud) |
| `b59cf09` | v210_music (the claim, second takes of besieged and endgame, the Gazette's minuet) |
| `32323eb` | v210_howto (nine How to Play pages in their own pictures, and the campaign chest behind the record) |
| `0cb4eef` | v210_endings (a war won outright, won and lost, each a painting and its loop) |
| `2de2e3f` | v210_player_moves (the commander with no face chosen wins, loses and falls) |
| `0247155` | v210_cover (the cover between two commanders at one computer) |
| `5b2c294` | v210_gazette, the rag paper |
| `6b9189a` | v210_sfx, second takes (the lead lost, the last man, the press) |
| `531f055` | v210_beds, the snow's second take |
| `f60f366` | v210_sfx, third takes (the last man's fife, the paper's smack, the medal's clink) |
| `9533b4a` | v210_player_moves, his breathing |

## The ledger

**Ludo: 189.6 credits** of the 500 allowed (`cloud-review/ludo_ledger_1222.json`, every call). The account went from 2,580.7 to
1,835.2 over the same hours; the rest is the other games' lanes. About 1.5 more credits went on two pictures asked for twice
when the runner was changed (their jobs are not in the ledger).

| Batch | Takes | Credits |
|---|---|---|
| v210_beds | 6 | 12.0 |
| v210_cover | 2 | 1.0 |
| v210_endings (paintings) | 4 | 2.0 |
| the three films | 3 | 36.0 |
| v210_films (first frames) | 2 | 1.0 |
| v210_gazette | 18 | 9.0 |
| v210_howto | 15 | 7.5 |
| v210_icons | 14 | 7.0 |
| v210_music | 8 | 13.6 |
| v210_player, v210_player_moves | 13 | 69.0 |
| v210_road | 7 | 3.5 |
| v210_sfx | 28 | 28.0 |

**ElevenLabs: at most 49,000 characters** of the 60,000 allowed: four music tracks (take C of `v210_music`) and three weather
loops (take C of `v210_beds`). The plan's counter lags and is shared, so this is its whole movement, an upper bound
(`cloud-review/elevenlabs_ledger_1222.json`).

## How each thing was judged, and what I could not judge

- **Pictures:** every take was looked at, and what was wrong is written beside it in the table (invented lettering on milestones, a
  First World War cap in a Napoleonic engraving, a fist with two thumbs, a fort cut off at the sides).
- **Films:** a frame a second looked at; the loop's seam measured (0.6% on both new ones). Two of Ludo's sound tracks were almost
  silent (-46 and -48 LUFS), so the game's own wind, flag and drum are laid under them.
- **Sound: nobody has heard any of it.** This box has no sound card and I have no ears. Each take was measured: length, loudness,
  clipping, silences, where its energy lies, how many hits, its pitch over time. So I can say that the region-broken trumpet
  steps down five notes to a held low C, that the first "last man" had no fife in it, and that one rain was a single
  thunderclap every ten seconds. I cannot say that any of them is good. The same goes for the music: my pick is Ludo's, to match the
  score it joins, not because it is better than ElevenLabs' take C.
- **Motion at a real frame rate** was not seen (the box draws about a frame a second in a war).
- **No fresh player** has played with any of this.

## For Alex

Shortest first; each with my pick.

1. **Listen first to these six**, because they play most: `lead_won`, `lead_lost`, `region_broken`, `herald`, the rain, and the
   claim's music. a) Keep what you like in the Review Table. b) Revert `v210_sfx`'s commits, and every moment sounds as it did.
2. **The player with no face chosen is now a man**, his eyes hidden under his hat, where he was a black silhouette. You had chosen the
   silhouette. a) Keep the painted one (my pick: he is on every screen, and he reacts now). b) Revert `v210_player` and
   `v210_player_moves`.
3. **The dark over the ending's painting went from 55% to 36%.** a) Keep (my pick: the paintings were all but black). b) Put it back:
   one number in `game_over.gd`.
4. **How to Play's pages have their own picture, dimmed, behind them** instead of flat black. a) Keep (my pick). b) Flat black.
5. **A war won outright** (80% of the map, or the last one standing) paints the arch. The other take, a commander before a map of the
   world painted wholly crimson, says it more plainly, but it is a map of the real world and its middle stands behind the panels. a) The arch
   (my pick). b) The map, and a film of it (10 credits).
6. **The rank badges at badge size** (pair 19). The painted ones are handsomer, the drawn ones bolder. a) Painted (my pick, now rimmed in gold
   and brightened). b) Drawn at badge size: delete `assets/ranks/`.
7. **Ludo's lip-sync** (`POST /assets/video/from-audio`): the research lane measured that it follows the voice; nobody has heard it. Nothing
   here is built on it. `docs/ludo/2026-12-22-whats-new.md` has the clip.
8. **Spoken lines wait**: Ysolde's two of 10 December (`cloud-review/v28x_voices`), the Road's briefings already waiting
   on you are besides, and eleven new ones are written in `tools/voicestudio/waiting_lines.json` for the new moments. Nothing was recorded and
   no voiced line was touched.
