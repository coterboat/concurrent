# Cloud run 12-22: art and sound (branch `claude/concurrent-art-1222`)

Every screen and moment with its own picture, music and sound. Started from `claude/concurrent-moments-1217` (aef1250).
The box: a 4-core Linux cloud container, Godot 4.5.1, Xvfb 1440×900, no sound card.

## HANDOFF

(kept current at the top; see the end of this section for the last state)

@@HANDOFF@@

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
| 17 | **The hourglass icon** | the Far Postings (until row 11) | its cut-out had failed: a white square | a clean one | `v210_icons` |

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

@@REST@@
