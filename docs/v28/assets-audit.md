# v2.8.6 assets audit: where the game shows a stand-in, a borrowed picture, a borrowed sound or silence

Cloud run 1210, the assets lane. Read on the branch `claude/concurrent-assets-1210` at ff83fa4 (v2.8.6). No game file
changed in this lane; what's proposed here is generated into review batches (`cloud-review/`), and most of it needs a
few lines of game code to show (named per row) before an installed take changes anything on screen.

## How it was walked

- **Every file the code names exists.** All 458 literal `res://assets/…` paths in `game/` and `engine/` resolve (a
  prefix like `assets/voice/advisor/capture` counts when `capture.mp3` is there), and every `Audio.sfx("…")` name has a
  file or a variant set (`far`, `musket`). So the gaps are not missing files: they are moments drawn in code, or
  moments that borrow another moment's picture or sound.
- **The code that draws instead of showing a picture:** `grep` for `_draw()` and "drawn in code" in `game/ui/`:
  `rank_badge.gd`, `tour_medal.gd`, `tour_road.gd`, `tour_chart.gd`, `medal.gd` (a fallback: 33 decorations are
  pictures now), `objective_plate.gd`, `objective_reveal.gd`.
- **The sounds each new screen asks for** (`Audio.sfx` per file), against what that sound already means elsewhere.
- **Voices:** every line in `game/data/lines.json` has its audio except Ysolde's `grudge_walkin` (marked unvoiced by
  design). The new advisor words of v2.8.x live in code, not in `lines.json`, and are listed below.
- **Screens, with the game's own probes** (`scripts/shot.sh` under `xvfb-run`, Godot 4.5.1, one at a time, muted):
  `v28t` (31 facts), `v28l` (22), `v27v`, `v28k`, all green, no `SCRIPT ERROR`. The pictures below are from them.

| | |
|---|---|
| ![The Road](audit/road_page.webp) | ![The ending](audit/ending.webp) |
| The Road: posting I–III wear borrowed order icons (the flag, the march boot, the coins); the rest are wax seals | A tutorial war's ending: the same painting behind every ending, the rank a code drawing |
| ![The record](audit/record.webp) | ![A claim](audit/claim_banner.webp) |
| The service record: the rank board and its ladder drawn in code; opens in silence | A rival's claim (Capital war): its banner sounds the battle drum |

![The Road's stations, close](audit/road_icons_crop.webp)
![The ending's rank and medals, close](audit/ending_rank_crop.webp)

## The list, ranked by how often a player meets it

Credits are Ludo's (`docs/PROMPTING.md` "What things cost": an image 0.5, its cut-out 0.25 more, a sound 2, music or
a remix 3, a 5 s living painting 7.5). "Hook" is the game code that would have to read the new file; until it does,
installing a take changes nothing on screen.

| # | Moment | How often | What it is now | Proposed | Credits | Hook |
|---|---|---|---|---|---|---|
| 1 | **The rank board** (title, roster, setup card, the ending's promotion, the record's ladder) | every session, several screens | drawn in code: a navy strap, gold lace, a device per rank | a painted board per rank, Ensign to Marshal: 2 stagings each (the flat board the code draws; the period's fringed epaulette) | 12 | `game/ui/rank_badge.gd` `_Board._draw` |
| 2 | **The ending's painting** | every war's end | `victory.webp` / `defeat.webp` (a fleet and a fort) for all five ways a war ends | a painting for a Capital war won and lost, a Secret-orders war won and lost (2–3 takes each), and a living painting of the first-ranked take of each | 5 + 30 | `game/ui/game_over.gd` line 64 (`art.setup`), by `session.config["victory"]` |
| 3 | **The promotion** | most wars in a first evening (the rank steps up as a ceremony) | `fanfare_order`: the sound of giving an order, heard dozens of times a war | a short bugle fanfare, 2 takes | 4 | `game_over.gd` `_promotion_at` (`_sfx("fanfare_order")` → `promotion` when `Audio.has_sfx`) |
| 4 | **A decoration pinned** | most wars' ends | `drum_boom`, the battle drum | a medal's clink and clasp, 2 takes | 4 | `game_over.gd` (the two `drum_boom` tweens) |
| 5 | **A claim staked / broken** (Capital and Secret-orders wars) | every round a claim stands | `banner` or `drum_boom` for both | a drum roll and a flag snapping open; a pole cracking and a groan, 2 takes each | 8 | `game/ui/objective_plate.gd` |
| 6 | **The seal's walk-in warning** | most rounds a player leaves a land bare | `walkin`, the report's sting, played quieter | a sentry's cut-off bugle note; a handbell, 2 takes | 4 | `game/ui/seal_warning.gd` line 179 |
| 7 | **The Road's postings** (its chart, each page) | every visit to the Road | 15 postings wear the order bar's icons: the march boot is "The Open Door", the attack is "The Duel", the skull is "The Quarrel" | an emblem per posting in the icons' house style, 2 takes each (30 pictures) | 22.5 | `game/tour/tour.gd` `"icon"` per posting → `posting_<id>` |
| 8 | **The Road's and the record's music** | every visit | the title's menu theme plays on | the Road's march: the menu theme remixed for fife and drum, the menu theme in the map room, and a new march | 9 | `Audio.PLAYLISTS` (a `road` mood) and `tour_screen.gd` / `service_record.gd` |
| 9 | **The record opened** | every visit | silence | a ledger set down and opened; a campaign chest unlatched, 2 takes | 4 | `service_record.gd` |
| 10 | **A posting's seal broken** on the Road | once per posting won | `seal`, the order sheet's sealing sound (the opposite act) | a wax seal snapped and a letter unfolded, 2 takes | 4 | `tour_screen.gd` line 217 |
| 11 | **The Road's spoken briefings** (15 postings) | every posting opened | words only (`tour_screen.gd` `_speak` waits on `tour_<posting>.mp3`) | **nothing new**: 15 briefings are made in the advisor's clone (`v27t`, `v28t_far_briefings`) and wait on the owner's ears | 0 | already hooked |
| 12 | **The advisor's new words in code** | see below | the box's words, unvoiced | listed only: each needs a line id in `lines.json` first, and his clone (ElevenLabs) is the only voice for them | 0 | `lines.json` + the caller |
| 13 | **The player's own face**, "Dad" in the roster and the bar | every war | `player.webp`, a silhouette, by design (six faces to pick from in Setup) | a concept only (`docs/v28/concepts.md`: a commander who ages with rank) | 0 | — |

**Generated in this lane: rows 1–10, about 107 credits** (`python3 tools/ludo/v28x_content.py --cost`). Rows 11–13 are
listed, not made.

### Row 12: the advisor's words that have no voice

Each is said in the box or a banner, in his words, and has no line id; the recorded lines don't cover them. Voicing
one means a `lines.json` id (so the subtitle and the voice can't drift apart) and the caller asking `Lines.has`, then
takes in his ElevenLabs clone (`tools/elevenlabs/cast.json`), never a Ludo voice.

| Where | The words | Met |
|---|---|---|
| `game_screen.gd` `war_over_words` (L5) | "The war is decided, Commander. There are no more orders to give." | every war's end |
| `counsel.gd` `final_item` (K2), our claim standing | "Final round. Our claim stands: hold it through this round and the war is ours, whatever the score. If it breaks, the points decide: a point a land and a region's bonus." | a claim war's last round |
| `claim_guard.gd` (K1) | "Mind Vail Pass (…). A land takes 1 recruit, plus 1 for each land of ours beside it, so men alone can't hold it: strike where the blow would come from, or the claim breaks there." | built from the map: names change, so not voiceable as is |
| `game_over.gd` (L2) | "Merit counts every war, lost or won." | a lost war that promoted |
| `posting_plate.gd` (L1) | the posting's name and task ("Punish the walk-in.") | every posting war: the task could be the briefing's last sentence, already voiced in row 11 |

## Already done well (no proposal)

The 30 decorations, the Road's three medals, the weather's three signs, every How to Play page, the cards, the
battle's sheets and effects, the commanders' reaction loops, the films, the music moods and the battle's three new
beats (`groan`, `roll_deciding`, `capital_sting`) all have pictures or sounds of their own. The phase banners have
`phase_sting` and `phase_tap`; the Secret orders' reveal has `reveal`.

## What would sharpen the picture next time

- A probe that ends a Capital war and a Secret-orders war, so the ending's painting can be seen per way to win
  (`v28t` ends a tutorial war; no probe here shows a claim war's ending).
- `Audio.tracing` over a whole probe war, counted: which sounds a war plays most, to rank by ear-time instead of by
  reading the code.
