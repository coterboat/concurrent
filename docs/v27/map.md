# v2.7 map lane: The High Passes

*Handoff note. Working name; the map and a few lands wait on Alex (where they ski): a rename is an edit at the top
of `tools/mapgen/alps23.py` and two commands (below).*

## What's built

**`maps/alps23.json`: The High Passes.** 23 lands in 5 regions, for 2 to 4 commanders, 10 rounds, cards, supply.
Four valleys, each the mirror image of the others, round a Roof of snow down the middle:

```
   LARCHWALD (NW, forest)          THE ROOF (snow)         HORNVALE (NE, mountain)
   Larchholm  Hawk Stair ──── Raven's Col ──── Marmot Stair  Hornstead
   Greywater  Bellmere  Stonegarde ─┘   │   └─ The Eyrie  Mirrormere  Coldspring
      ┆            ~~ lake ~~      The Hospice      ~~ lake ~~            ┆
   Willowford Swanmere  Sunkeep ───┐    │   ┌─ Wolfhold  Stillwater  Gentian Ford
   Amberfield  Vine Stair ──── Windscar Col ──── Shepherd's Stair  Milkwater
   VINELANDS (SW, grass)                                   EDELMOOR (SE, moor)
```

- **Every valley is the same valley**: 5 lands, worth 3: a head, a lake town (-mere), a **stair** (a pass: six men
  at a time), a **fortress** (Stonegarde, the Eyrie, Sunkeep, Wolfhold), both under the valley's col, and a ford on
  the lake shore.
- **The Roof** (worth 2): Raven's Col, the Hospice, Windscar Col, all three passes. The road over the top runs col,
  Hospice, col; the Hospice is reached only from the cols. In a duel it starts held by a neutral five, and taking it
  means columns of six up from the cols.
- **Lakes**: a long lake parts the north valleys from the south on each side, crossed at its far end (Greywater to
  Willowford, Coldspring to Gentian Ford). The summit stands between the two lakes.
- No new rules: passes, forts, supply, a pinned neutral, as the engine already means them.

**On the land it is the Alps** (`game/world3d/`, only for a map whose art asks: `look` in `tools/mapgen/alps23.geo.json`,
carried by mapgen into `maps/art/alps23_art.json`): each land's heart stays its valley floor, where its garrison stands
and its battles are fought, and the ground climbs from there to peaks between the valleys (to about 215, the six
maps' lands top out near 175), cut by the passes the roads carve; the Roof is a high snowfield. Snow from 112 up,
dark pines on the slopes stopping at a tree line, glacier-green lakes. The rules stand as buildings: a star fort on
each fortress, a blockhouse on all seven passes, and the Hospice has its chapel (a name may now call for a second
piece beside the rules' one). Its villages and forts may stand higher than on the six (an alpine map's height cap).

**Its card** is second in the map list, under the teaching map: "Four valleys under a roof of snow, and every way up
takes six men at a time." (two lines at 1440×900). The region names are short (Larchwald, Hornvale, Vinelands,
Edelmoor, the Roof) and placed by hand where they read at the fit on the chart and the land, at Normal and Large text.

## Evidence

### Tests and gates

- `tests/test_v27m.gd`, under `tools/test_one.gd`: **38 passed, 0 failed, no SCRIPT ERROR**. The graph (23 lands, the
  regions sum, every road both ways, every land reachable, the four valleys the same shape), the traits where they
  stand, the art agreeing with the graph (every token on its land, the two crossings, every road a border or a
  crossing, the data texture on Keep File), the deal at 2, 3 and 4 seats, **three whole wars (2 and 4 seats claimed in
  turn, 3 dealt) replayed round by round to the same hashes**, conserved, their reports true; a session boots on it;
  its land alpine and no other map's.
- `./scripts/check.sh`: ok (tool tests, compile, test_v25, test_v27m).
- **Probe `v27m`** (`./scripts/probes.sh v27m`): **27 facts, all ok**, 11 shots, all looked at: the card at 1440 and at
  Large; the chart and the land at the fit at 1440 and at Large (names clear of one another and of the bars, every
  bonus in view and on no other region's name); the land's look (peaks over the snow line, the snow line, glacier
  water, pines under the tree line, 4 star forts, 7 blockhouses, the Hospice's chapel, 38 of 38 buildings on their
  shadows); and its cost to draw against the Marches' at the fit (4.5 to 5.4 ms a frame across runs here, the
  Marches 4.3 to 5.1, on a machine busy with every lane's runs).
- **The six maps' land probes**: `v20` 20 facts, `v201` 24, `v204` 6, `board3d` 6, all ok; their shots look as before.
- **Export smoke in a pack** (`--export-pack "Windows"`, then `--main-pack … --script tools/export_smoke.gd`): **7 maps,
  0 failed**. The pack stores `maps/art/alps23_data.png` raw (Keep File), its data loads at 2800×2050 and a war starts on
  every map. The smoke now reads the maps from the setup screen's list, so a new map is never left out.
- **The six maps' land is unchanged**: the six built with HEAD's `terrain.gd` and with this one, heights, ground colours
  and terrain weights compared: **identical on all six** (knife7, marches18, known24, isles24, ring26, world30). The
  trees and buildings draw the same random numbers on a map with no `look`, and the water's new colours default to the
  old constants.

### The arena

`tools/study/alps.gd` (new) counts wins **by chair**, **by draft order** (1 = chose first) and **by where each
capital stood**, with every chair given the same brain, so what's left is the map. Standard (claimed in turn,
capitals, Fortune, levée 3, firing line, rules 23), seed 2700 on. Any variant can be tried on the same seeds without
editing the map (`add=`, `cut=`, `pass=`, `fort=`, `plain=`, `bonus=`, `pin=`, …).

**The quick brain (veteran), 200 wars each**

| seats | median rounds | conquest | won from behind | finishes within 3 | walk-ins | by chair | by draft order |
|---|---|---|---|---|---|---|---|
| 2 | 10 of 10 | **12 / 200** | **28%** | 74 of 188 | 4.5 | 97 · 103 | 114 · 86 |
| 3 | 10 | 5 / 200 | 12% | 42 of 195 | 6.1 | 70 · 68 · 62 | 46 · 74 · 80 |
| 4 | 10 | 2 / 200 | 32% | 114 of 198 | 5.7 | 60 · 45 · 51 · 44 | 50 · 52 · 42 · 56 |

**The hard brain (general), 40 wars each**

| seats | median rounds | conquest | won from behind | finishes within 3 | walk-ins | by chair | by draft order |
|---|---|---|---|---|---|---|---|
| 2 | 10 of 10 | **7 / 40** | 7% | 6 of 33 | 7.5 | 16 · 24 | 21 · 19 |
| 3 | 10 | 4 / 40 | 10% | 3 of 36 | 8.1 | 8 · 17 · 15 | 7 · 20 · 13 |
| 4 | 10 | 0 / 40 | 27% | 18 of 40 | 8.3 | 10 · 10 · 8 · 12 | 7 · 15 · 8 · 10 |

The ladder holds (arena, `seats=general,veteran`, 40 duels): general 28, veteran 12; 10 of 40 end in conquest.
Capitals by valley at 4 seats (veteran, wars won of capitals there): Edelmoor 49/156, Hornvale 42/155, Larchwald
34/140, Vinelands 44/157 (a Roof capital 31/192). The duel's fingerprint (`5811daf5d35d`) was the same before and
after the land was redrawn: the drawing never touches play.

**The duel against the Marches**, same tool, same seeds, 200 wars, veteran:

| | median | conquest | won from behind | finishes within 3 | walk-ins | capitals fallen |
|---|---|---|---|---|---|---|
| The Marches | 8 | 162 / 200 | 7% | 9 of 38 | 11.2 | 2.19 a war |
| The High Passes | 10 | 12 / 200 | 28% | 74 of 188 | 4.5 | 0.25 a war |

### The draft-order skew is the AI's, on every map

The AI's first claim is its capital, and it goes to the richest region per land, usually the middle. Measured the
same way (veteran, 3 seats, 100 wars): **the Ring's first chooser wins 6, the Known World's 21, the Wide World's 18**
(a fair share 33). At 4 seats: the Ring 3 of 100, the Isles 10, the Known World's fourth 5. The High Passes: 46 of
200 at 3 seats (the same fault), 50 of 200 at 4 (fair). By chair (the order is rolled) every map is fair. Sent to the
director for the rules lane (`engine/ai.gd` `draft_pick`); the map is not bent to hide it.

### How it got here (each step on the same seeds)

1. **First draft** (half-turn symmetry, a five-land Roof chain): a fine duel (hard brain 18/40 conquests, veteran
   6/200, 31% won from behind), but at 4 seats the two big valleys' capitals won **38 of 40**: a half-turn pairs the
   valleys only two by two. → Redrawn with two mirror axes: four equal valleys.
2. **Four valleys, the Hospice touching all four forts, all Roof lands passes, Roof worth 4**: the Roof was a fortress
   in the middle: its holder won 151 of 151 duels, conquest 128/200, a Roof capital 149 of 200 at 4 seats.
3. Dials (Roof worth 3 or 2, a stronger neutral, more lands each, 95% to dominate) moved the duel only to about 37%
   conquest and 1-7% won from behind. **Structure did it:** the forts' roads to the Hospice cut (it is reached only
   from the cols), the forts under the cols instead, the valley stairs made passes: conquest 15/200, 27% from behind.
4. **Roof worth 2** (from 4): the duel unchanged, the 4-seat draft fair (with all three Roof lands passes 47·45·49·59).

## Files changed or added

- `maps/alps23.json`, `maps/art/alps23_data.png` + `alps23_data.png.import` (`importer="keep"`, written by hand
  before Godot saw it), `maps/art/alps23_art.json`, `maps/art/alps23_preview.png` (+ the `.import` Godot wrote)
- `tools/mapgen/alps23.py` (the source: one valley, mirrored; every name at its top), `tools/mapgen/alps23.geo.json`
- `tools/mapgen/mapgen.mjs`: a map's `look` goes through into its art (three lines; the six have none)
- `game/board/map_art.gd`: reads `look`
- `game/world3d/terrain.gd` (the alpine climb), `props.gd` (pines, tree line), `scenery.gd` (the Hospice's chapel,
  an alpine height cap), `world_view.gd` (snow line, lake colour), `water.gdshader` (its colours as uniforms, same
  defaults)
- `game/ui/setup_screen.gd`: **the `MAPS` line only** (see "Needs" below)
- `tools/study/alps.gd`, `tests/test_v27m.gd`, `tools/shots/v27m.gd` (new, with their `.uid`)
- `tools/export_smoke.gd`: reads the maps from the setup screen's list (no lane owns it; a seven-map smoke needed it)
- `docs/v27/map.md`

Regenerate: `python tools/mapgen/alps23.py && node tools/mapgen/mapgen.mjs alps23`.

## Needs from the director

- **A two-line fix in `game/board/map_board.gd` (not mine)**: its bonus search (`_bonus_spot`) never counted the
  region's own name as covered, so where the ground under a name is full of tokens it set the "+3 ●●○○○" on the
  name's letters. On this map that happens on the land's fit (Larchwald's, the Vinelands') and at Large text; any
  map can do it. Tried in my tree and taken out again: with it, every bonus clears every name in all four views
  (probe v27m, 27 facts), each set just above, below or beside its name. The probe holds it strictly once the line
  is in (it looks for the comment). In `_bonus_spot`, after `for other in drawn_bonus.values(): near.append(other)`:
  ```
  	## its own region's name is covered too: else, the ground under it full of tokens, the bonus was set on its letters
  	near.append(Rect2(p + Vector2(-name_w * 0.5, -float(sz) * 0.74), Vector2(name_w, float(sz) * 0.74)))
  ```
- **`setup_screen.gd`**: the shell lane's copy (in the director's tree) calls their new `Confirm.backdrop()`, `Style`
  and `main.gd`, so it doesn't compile in a lane tree on its own. My tree keeps HEAD's file with one line changed;
  the shell's file has the same two `MAPS` lines, so at the merge put the High Passes second there:
  `const MAPS := ["res://maps/knife7.json", "res://maps/alps23.json", "res://maps/marches18.json", …`
- **Register `tests/test_v27m.gd`** in `tests/runner.gd`.
- The rules lane: the draft AI's first claim (above).

## Calls made

- **Working name "The High Passes"**, id `alps23` (the id never shows).
- **Mirror symmetry on both axes**, not a half-turn: the only way four seats get four equal homes. The land's noise
  keeps the drawn shapes from looking mirrored.
- **The Roof pays 2, not 4.** At 4 it was the AI's first claim and either a fortress (with passes) or a grave
  (without). The Roof is wanted for the road it holds, and the Hospice is the hardest nut on the map.
- **Eleven lands carry terrain** (7 passes, 4 forts): it's the alpine map. Every pass is named a Stair or a Col, so the
  name says what it does.
- **Second in the map list**, under the teaching map: it's the gift, and the list is long.
- **Short region names, placed by hand.** The board sizes region names by the map's width (44 px here) and this map
  is height-bound at the fit, so "The Larchwald" and "The Gentian Moor" ran into each other and the Roof's. Now
  Larchwald, Hornvale, Vinelands, **Edelmoor** (the moor valley; Gentian Ford keeps its gentians) and the Roof: the
  Roof's and the north valleys' names in a top margin, spread wide (a name may run past the map's edge into the
  board's dark, never under a bar), the south valleys' on their lakes. A bottom margin put names under the command bar.
- **No Ludo spend**: the land's models already had what the map needed (forts, blockhouses, a church for the
  Hospice, a farm for Amberfield). Nothing for `tools/ludo/v27m_content.py`.
- **The peaks are tamed** to about 213 (the first alpine pass reached 321 and stood a fang of ice on Windscar Col).

## To poke at

- A duel from the Vinelands against the Hornvale (diagonal) and against the Larchwald (across the lake).
- Take the Hospice from a neutral five with columns of six; then hold it.
- A battle on the Roof and one in a valley: the stage is level, the peaks round it don't hide the armies.
- Dad's laptop: the land costs what the Marches' does (4.5 ms a frame at the fit here, the Marches 5.1).

## Lands and regions, for Alex to read (and rename)

| region | worth | lands |
|---|---|---|
| The Roof | 2 | Raven's Col · The Hospice · Windscar Col |
| Larchwald (forest, NW) | 3 | Larchholm · Hawk Stair · Bellmere · Stonegarde · Greywater |
| Hornvale (mountain, NE) | 3 | Hornstead · Marmot Stair · Mirrormere · The Eyrie · Coldspring |
| Vinelands (grass, SW) | 3 | Amberfield · Vine Stair · Swanmere · Sunkeep · Willowford |
| Edelmoor (moor, SE) | 3 | Milkwater · Shepherd's Stair · Stillwater · Wolfhold · Gentian Ford |

## Words for the CHANGELOG and How to Play

**CHANGELOG (v2.7): The High Passes.** A seventh map, and the first for a duel that lasts. Four valleys, each the
mirror image of the others, round a Roof of snow: every way up is a pass that takes six men at a time, each valley's
fortress stands under its col, and the Hospice at the summit is reached only from the cols. Two long lakes part the
north valleys from the south, crossed at their far ends. On the land it's the Alps: valleys under peaks, snow from the
snow line up, dark pines to the tree line, glacier lakes. Measured on the same seeds (200 wars, the quick brain): two
commanders conquer each other in 12 wars of 200 (the Marches: 162), the median war runs all 10 rounds, 28% are won
from behind and 74 finish within 3 points; at 3 and 4 seats every chair wins its share. (The arena tables:
`docs/v27/map.md`.)

**How to Play, Maps:** *The High Passes* (23, 2–4 commanders): four valleys under a roof of snow. Every way up is a
pass (six men at a time), each valley's fortress guards its col, and the Hospice at the top is reached only from the
two cols. The duel that lasts.
