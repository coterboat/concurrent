# v2.7 map lane: Breckenridge and Vail

*Handoff note. Named by Alex for where he and his dad ski (it was "The High Passes" while it waited). Every name is a
real place between Breckenridge and Vail, spelt as the place spells it; a rename is an edit at the top of
`tools/mapgen/alps23.py` and two commands (below).*

## What's built

**`maps/alps23.json`: Breckenridge and Vail.** 23 lands in 5 regions, for 2 to 4 commanders, 10 rounds, cards,
supply. Four valleys, each the mirror image of the others, round the Divide down the middle:

```
 GORE CREEK (NW, Vail's)              THE DIVIDE (snow)              TENMILE (NE)
 Vail        Shrine Pass ───────── Vail Pass ───────── Searle Pass     Copper Mountain
 Lionshead  Back Bowls  Riva Ridge ─────┘  │  └───── Mount Royal  Officers Gulch  Frisco
    ┆             ~~ lake ~~           Camp Hale           ~~ lake ~~               ┆
 Beaver Creek  Minturn  Battle Mountain ──┐  │  ┌─ Imperial Bowl  Peak 8        Dillon
 Red Cliff   Tennessee Pass ────── Fremont Pass ────── Hoosier Pass   Breckenridge
 EAGLE RIVER (SW)                                                    BLUE RIVER (SE, Breckenridge's)
```

- **Every valley is the same valley**: 5 lands, worth 3: a home town at its far end (Vail, Copper Mountain, Red Cliff,
  Breckenridge), a land in the middle by the lake, the valley's own **pass** (six men at a time: Shrine, Searle,
  Tennessee, Hoosier), a **fortress** (Riva Ridge, Mount Royal, Battle Mountain, Imperial Bowl), both under the
  valley's pass over the top, and a ford on the lake shore.
- **The Divide** (worth 2): Vail Pass, Camp Hale, Fremont Pass, all three passes. The road over the top runs Vail Pass,
  Camp Hale, Fremont Pass; Camp Hale is reached only from the two passes. In a duel it starts held by a neutral five,
  and taking it means columns of six up from the passes.
- **Lakes**: a long lake parts the north valleys from the south on each side, crossed at its far end (Lionshead to
  Beaver Creek; Frisco to Dillon, which is Lake Dillon on the real ground). The summit stands between the two lakes.
- **Vail and Breckenridge** are two of the four home towns, at the far ends of opposite valleys, Vail to the north-west
  as on the real ground. A duel's capitals are drafted (each commander's first claim), so no land is a fixed start:
  in 60 duels the capitals stood on 19 different lands.
- No new rules: passes, forts, supply, a pinned neutral, as the engine already means them.

**On the land it is the Alps** (the Rockies, now) (`game/world3d/`, only for a map whose art asks: `look` in
`tools/mapgen/alps23.geo.json`, carried by mapgen into `maps/art/alps23_art.json`): each land's heart stays its valley
floor, where its garrison stands and its battles are fought, and the ground climbs from there to peaks between the
valleys (to about 215, the six maps' lands top out near 175), cut by the passes the roads carve; the Divide is a high
snowfield. Snow from 112 up, dark pines on the slopes stopping at a tree line, glacier-green lakes. The rules stand as
buildings: a star fort on each fortress, a blockhouse on all seven passes, and Camp Hale has its tents beside its
blockhouse (a name may call for a second piece beside the rules' one). Its villages and forts may stand higher than on
the six (an alpine map's height cap).

**Its card** is second in the map list, under the teaching map: "Four valleys under the Divide, and every way up takes
six men at a time." (two lines at 1440×900; the name, the longest yet, on one line). The region names are short (Gore
Creek, Tenmile, Eagle River, Blue River, the Divide) and placed by hand where they read at the fit on the chart and the
land, at Normal and Large text.

## The names, and why each

| land | what it is |
|---|---|
| **Vail**, **Breckenridge** | Where Alex and his dad ski: the home towns of Gore Creek and the Blue River, across the map from each other |
| **Vail Pass** | The pass over the top in the north. On the ground it lies between Vail and the Tenmile valley that leads to Breckenridge, and parts the Gore Range from the Tenmile Range |
| **Camp Hale** | The middle of the road over the top, between Vail Pass and Tennessee Pass as on the ground: where the 10th Mountain Division trained for war in the mountains (1942 to 1945). Tents by its blockhouse on the land |
| **Fremont Pass** | The pass over the top in the south: south of Copper, between Tennessee Pass and Hoosier Pass, as on the ground |
| **Shrine Pass** | Vail's way up: the road from the top of Vail Pass down to Red Cliff |
| **Searle Pass** | Copper's way up: the Colorado Trail's climb from Copper Mountain towards Kokomo Pass and Camp Hale |
| **Tennessee Pass**, **Hoosier Pass** | The tops of the Eagle (over Camp Hale) and the Blue River (south of Breckenridge); both, and Fremont, are on the Continental Divide |
| **Riva Ridge** | Vail's fortress: Vail's run, named for the 10th Mountain's night climb and battle at Riva Ridge in Italy, 1945 |
| **Lionshead**, **Back Bowls** | Vail's west village, towards Beaver Creek across the lake; Vail's bowls, south of town |
| **Copper Mountain**, **Officers Gulch**, **Mount Royal**, **Frisco** | The Tenmile: Copper at its head, the gulch in its canyon, Frisco's mountain as its fortress, and Frisco on Lake Dillon |
| **Minturn**, **Battle Mountain**, **Red Cliff**, **Beaver Creek** | The Eagle, in their order up the river: Minturn beside Beaver Creek, Battle Mountain (its real name) above it as the fortress, and Red Cliff at the far end, under Tennessee Pass |
| **Peak 8**, **Imperial Bowl**, **Dillon** | Breckenridge's: where its skiing began (1961); its top bowl, under the highest chair in North America, as its fortress; and Dillon, across Lake Dillon from Frisco |

Regions: **The Divide** (the Continental Divide), **Gore Creek** (Vail's valley), **Tenmile**, **Eagle River**, **Blue
River** (Breckenridge's). The map's id stays `alps23` (it never shows; the setup list and the Road name it).

### Checked against the ground (11-26)

A fresh-eyes walk found Boreas Pass where Fremont Pass is and Fremont Pass between Vail Pass and Copper; every name
was checked against the real ground again. Six display names changed, ids and their order untouched:

| land id | was | is | why |
|---|---|---|---|
| `boreaspass` | Boreas Pass | **Fremont Pass** | The south pass over the top sits between Tennessee Pass and Hoosier Pass, south of Copper: that's Fremont. Boreas is south-east of Breckenridge, where the map has no land, so it's gone |
| `fremontpass` | Fremont Pass | **Searle Pass** | The pass between Vail Pass and Copper Mountain: Copper's real way up towards Camp Hale (Colorado Trail) |
| `minturn` | Minturn | **Red Cliff** | Up the Eagle the order is Minturn, Battle Mountain, Red Cliff, Camp Hale, Tennessee Pass: Red Cliff is the far end, beside Tennessee Pass |
| `redcliff` | Red Cliff | **Minturn** | Minturn is the Eagle town by Beaver Creek and Vail, not the far end |
| `backbowls` | Back Bowls | **Lionshead** | Lionshead is Vail's west end, towards Beaver Creek across the lake |
| `lionshead` | Lionshead | **Back Bowls** | The bowls are south of town, beside Riva Ridge and Shrine Pass |

**The land ids are fixed** (`IDS` at the top of `tools/mapgen/alps23.py`): the AI's draft breaks its ties in the order of
the ids, and the tables below were measured on these, so a rename changes names only. The regenerated map differs from
the last in those six names alone (ids and their order, roads, traits; the art, the data texture and the preview are
byte-identical), so every table stands. `tests/test_v27m.gd` now holds the ground: by name, who borders whom (Fremont
Pass beside Tennessee and Hoosier, Searle Pass beside Copper, Red Cliff beside Tennessee Pass, Minturn beside Beaver
Creek and Battle Mountain, Lionshead beside Vail and across from Beaver Creek, …) and which way is north and east; on the
old names it fails.

### How a New War opens (CUT OFF)

The probe opens on lands dealt at random (seed 41) so the chart is full at once, and that deal scatters each side's
lands: seven start CUT OFF there. A New War claims its lands in turn (Standard), and `tools/study/alps_opening.gd`
plays that as the session does, the advisor claiming for the human and the AI for itself, and counts each side's
lands out of supply when round 1 begins:

| | wars | lands cut off a war (each side) | wars with any |
|---|---|---|---|
| **Breckenridge and Vail, a duel, claimed in turn** | 100 | **0 · 0** | **0** |
| …at 3 seats | 60 | 0.25 (Dad) · 0.82 · 0.73 of 7 | 51 (mostly one land: 32 wars) |
| …at 4 seats | 60 | 0.05 (Dad) · 0.18 · 0.05 · 0.07 of 5 | 12 |
| …a duel dealt at random (the probe's deal) | 100 | 2.77 · 2.70 of 5 | 100 |
| The Marches, a duel, claimed in turn | 100 | 0 · 0.05 of 3 | 4 |
| The Thousand Isles, a duel, claimed in turn | 100 | 0 · 0.02 of 3 | 2 |
| The Ring, 3 seats / 4 seats, claimed in turn | 60 / 60 | 0.17 · 0.55 · 0.75 / 0.18 · 0.23 · 0.53 · 0.35 | 29 / 43 |

(The Known World, the Wide World and the Isthmus have no supply rule: none ever.) So the duel opens clean, and so does
Dad's own side: the advisor's claims join up. At 3 seats a commander claims 7 lands, more than a valley holds, and the
AI's claims spill across the lake or the Divide; that is the supply rule doing what it does (the Ring at 3 and 4 seats
the same or worse). Nothing to change on the map. If it's wanted, the draft AI could weigh a claim's road home
(`engine/ai.gd`, the rules lane). The probe now says in a comment and a log line that its deal is not a New War's.

## Evidence

### Tests and gates

- `tests/test_v27m.gd`, under `tools/test_one.gd`: **41 passed, 0 failed, no SCRIPT ERROR**. The names (Vail and
  Breckenridge at the far ends of opposite valleys, Vail to the north-west; every pass but Camp Hale named a Pass;
  the names where they sit on the real ground, which fails on the old names),
  the graph (23 lands, the regions sum, every road both ways, every land reachable, the four valleys the same shape),
  the traits where they stand, the art agreeing with the graph (every token on its land, the two crossings, every
  road a border or a crossing, the data texture on Keep File), the deal at 2, 3 and 4 seats, **three whole wars (2 and
  4 seats claimed in turn, 3 dealt) replayed round by round to the same hashes**, conserved, their reports true; a
  session boots on it; its land alpine and no other map's.
- `./scripts/check.sh`: ok (tool tests, compile, test_v25, test_v27m).
- **Probe `v27m`** (`./scripts/probes.sh v27m`): **31 facts, all ok**, 13 shots, all looked at: the card at 1440 and at Large (on v27 with the shell's
  list: its name whole on one line at both, as every map's is, across the top of the card at Large; its blurb inside
  the card, 2 lines at 1440 and 3 at Large, where the others take up to 4); the chart and the land
  at the fit at 1440 and at Large (names clear of one another and of the bars, every bonus in view and on no other
  region's name, **no ship of the chart on a name**); the land's look (peaks to 215 over the snow line at 112,
  glacier water, 3,429 pines under the tree line, 4 star forts, 7 blockhouses, Camp Hale's tents, 37 of 37 buildings
  on their shadows); its cost to draw against the Marches' at the fit (4.2 ms a frame, the Marches 4.2; 6.6 against
  6.6 on a busier run); and swoops to Camp Hale, Riva Ridge, Officers Gulch, Fremont Pass, Vail and Breckenridge (the shots named for them).
- **The rename moved no ground**: every land's anchor, depth and region spot is the same under its new id, the 38
  borders and the two crossings the same pairs (`maps/art/alps23_art.json` compared land by land); only the order of
  the lands (by id) and the data texture's index colours changed.
- **The six maps' land probes**, again after the rename (with `map_art.gd`'s ships rule): `v20` 20 facts, `v201` 24,
  `v204` 6, `board3d` 6, all ok.
- **Export smoke in a pack** (`--export-pack "Windows"`, then `--main-pack … --script tools/export_smoke.gd`): **7 maps,
  0 failed** (after the rename). The pack stores `maps/art/alps23_data.png` raw (Keep File), its data loads at
  2800×2090 and a war starts on every map. The smoke reads the maps from the setup screen's list, so a new map is
  never left out.
- **The six maps' land is unchanged**: the six built with HEAD's `terrain.gd` and with this one, heights, ground colours
  and terrain weights compared: **identical on all six** (knife7, marches18, known24, isles24, ring26, world30). The
  trees and buildings draw the same random numbers on a map with no `look`, and the water's new colours default to the
  old constants.

### The arena

`tools/study/alps.gd` (new) counts wins **by chair**, **by draft order** (1 = chose first) and **by where each
capital stood**, with every chair given the same brain, so what's left is the map. Standard (claimed in turn,
capitals, Fortune, levée 3, firing line, rules 23), seed 2700 on. Any variant can be tried on the same seeds without
editing the map (`add=`, `cut=`, `pass=`, `fort=`, `plain=`, `bonus=`, `pin=`, …). Rerun after the rename: the lands'
order follows their ids, so the AI breaks its ties in another order and each war plays a little differently (the
duel's fingerprint is now `74b22e53d656`). Chairs in seat order: red, blue, green, gold.

**The quick brain (veteran), 200 wars each**

| seats | median rounds | conquest | won from behind | finishes within 3 | walk-ins | by chair | by draft order |
|---|---|---|---|---|---|---|---|
| 2 | 10 of 10 | **15 / 200** | **25%** | 61 of 185 | 4.2 | 100 · 100 | 127 · 73 |
| 3 | 10 | 6 / 200 | 16% | 54 of 194 | 6.6 | 67 · 64 · 69 | 57 · 69 · 74 |
| 4 | 10 | 0 / 200 | 35% | 116 of 200 | 6.3 | 40 · 58 · 52 · 50 | 43 · 42 · 51 · 64 |

**The hard brain (general), 40 wars each**

| seats | median rounds | conquest | won from behind | finishes within 3 | walk-ins | by chair | by draft order |
|---|---|---|---|---|---|---|---|
| 2 | 10 of 10 | **9 / 40** | 7% | 4 of 31 | 6.5 | 26 · 14 | 17 · 23 |
| 3 | 10 | 3 / 40 | 17% | 9 of 37 | 9.4 | 11 · 18 · 11 | 7 · 19 · 14 |
| 4 | 10 | 0 / 40 | 30% | 14 of 40 | 10.5 | 13 · 10 · 9 · 8 | 4 · 11 · 10 · 15 |

The ladder holds (arena, `seats=general,veteran`, 40 duels): general 30, veteran 10; 8 of 40 end in conquest.
Capitals by valley at 4 seats (veteran, wars won of capitals there): Gore Creek 50/146, Eagle River 42/154, Blue
River 39/158, Tenmile 36/151 (a capital on the Divide 33/191). Every chair wins its share at every size: the widest
gap, 26 to 14 in the hard brain's 40 duels, is inside the noise (about 1.9 standard deviations).

**The duel against the Marches**, same tool, same seeds, 200 wars, veteran:

| | median | conquest | won from behind | finishes within 3 | walk-ins | capitals fallen |
|---|---|---|---|---|---|---|
| The Marches | 8 | 162 / 200 | 7% | 9 of 38 | 11.2 | 2.19 a war |
| Breckenridge and Vail | 10 | 15 / 200 | 25% | 61 of 185 | 4.2 | 0.32 a war |

(Before the rename, on the same seeds: duel conquest 12/200, 28% from behind; by draft order 114 · 86 at 2 seats,
46 · 74 · 80 at 3, 50 · 52 · 42 · 56 at 4. The map is the same map; only the order the AI meets its lands in moved.)

### The draft-order skew is the AI's, on every map

The AI's first claim is its capital, and it goes to the richest region per land, usually the middle. Measured the
same way (veteran, 3 seats, 100 wars): **the Ring's first chooser wins 6, the Known World's 21, the Wide World's 18**
(a fair share 33). At 4 seats: the Ring 3 of 100, the Isles 10, the Known World's fourth 5. On this map: the first
chooser 57 of 200 at 3 seats (the same fault; the hard brain's 7 of 40, and 4 of 40 at 4 seats), the fourth 64 of 200
at 4, and at 2 seats the first chooser 127 of 200.
**The rename is a clean experiment on it**: the same map with its lands in another order moved the duel's first
chooser from 114 to 127 and the 3-seat first chooser from 46 to 57, so the skew lives in how the AI's draft breaks
its ties, not in the ground. By chair (the order is rolled) every map is fair. Sent to the director for the rules
lane (`engine/ai.gd` `draft_pick`); the map is not bent to hide it.

### How it got here (each step on the same seeds, under the working names)

1. **First draft** (half-turn symmetry, a five-land Roof chain): a fine duel (hard brain 18/40 conquests, veteran
   6/200, 31% won from behind), but at 4 seats the two big valleys' capitals won **38 of 40**: a half-turn pairs the
   valleys only two by two. → Redrawn with two mirror axes: four equal valleys.
2. **Four valleys, the middle (then the Hospice) touching all four forts, all the top's lands passes, the top worth
   4**: the top was a fortress in the middle: its holder won 151 of 151 duels, conquest 128/200, a capital there 149
   of 200 at 4 seats.
3. Dials (the top worth 3 or 2, a stronger neutral, more lands each, 95% to dominate) moved the duel only to about 37%
   conquest and 1-7% won from behind. **Structure did it:** the forts' roads to the middle cut (it is reached only
   from the two passes over the top), the forts under those passes instead, the valleys' own ways up made passes:
   conquest 15/200, 27% from behind.
4. **The top worth 2** (from 4): the duel unchanged, the 4-seat draft fair (with all three of its lands passes
   47·45·49·59).
5. **Alex's names** (11-26): Breckenridge and Vail. Only names changed; the ground, the roads and the rules are as
   they were.

## Files changed or added

- `maps/alps23.json`, `maps/art/alps23_data.png` + `alps23_data.png.import` (`importer="keep"`, written by hand
  before Godot saw it), `maps/art/alps23_art.json`, `maps/art/alps23_preview.png` (+ the `.import` Godot wrote)
- `tools/mapgen/alps23.py` (the source: one valley, mirrored; every name at its top), `tools/mapgen/alps23.geo.json`
- `tools/mapgen/mapgen.mjs`: a map's `look` goes through into its art (three lines; the six have none)
- `game/board/map_art.gd`: reads `look`; keeps the chart's ornaments off a region name the map writes on the water
  (`"atSea"` on its label spot; only this map marks one, so the six maps' ships, roses and title plates stand where
  they stood: listed for all seven before and after, identical on the six)
- `game/world3d/terrain.gd` (the alpine climb), `props.gd` (pines, tree line), `scenery.gd` (Camp Hale's tents, an
  alpine height cap), `world_view.gd` (snow line, lake colour), `water.gdshader` (its colours as uniforms, same
  defaults)
- `game/ui/setup_screen.gd`: **the `MAPS` line only** (in `v27` it is on the shell's file)
- `tools/study/alps.gd`, `tools/study/alps_opening.gd`, `tests/test_v27m.gd`, `tools/shots/v27m.gd` (new, with their `.uid`)
- `tools/export_smoke.gd`: reads the maps from the setup screen's list (no lane owns it; a seven-map smoke needed it)
- `docs/v27/map.md`

Regenerate: `python tools/mapgen/alps23.py && node tools/mapgen/mapgen.mjs alps23`.

## Needs from the director

Done in `v27` before the rename: the `MAPS` entry (second, on the shell's file), `tests/test_v27m.gd` registered, the
two lines in `map_board.gd` `_bonus_spot`. After the rename, words in other lanes' and the director's files still say
"the High Passes" (none of them is mine to edit):

- `game/tour/tour.gd` (tour lane): the baton's `"place": "The High Passes"` is only the fallback for a map that can't
  be read (`Tour.place_of` reads the map's own name, so the Road already says "Breckenridge and Vail"); its words
  want "Breckenridge and Vail". `tests/test_v27t.gd` lines 83, 174 and 178 name it in their facts' words.
- `tests/runner.gd`: the section title `"v2.7 map: the High Passes"`.
- `README.md` (the Maps row), `PLAYTEST.md` (lines 77, 116 to 118: "the Hospice's chapel" is now Camp Hale's tents),
  `docs/CHANGELOG.md` (lines 253 to 295, 367), `docs/v27/shell.md`, `docs/v27/tour.md`: the name, and the lands
  where they're named (the Hospice → Camp Hale, the Roof → the Divide). The words below are ready to paste.
- The rules lane: the draft AI's first claim (above).

## Calls made

- **The name: "Breckenridge and Vail"**, in Alex's order, both towns in it. The longest map name yet (21 letters):
  it reads whole on its card (a probe fact) and on the Road's station, which holds about 25 at its smallest. Id
  `alps23` unchanged.
- **Every name a real place**, spelt as the place spells it (Officers Gulch has no apostrophe; Lionshead is one word).
  The four valleys follow the real ground loosely: Gore Creek north-west, the Eagle south-west, the Tenmile and the
  Blue to the east, Vail Pass between Vail and the Tenmile, Camp Hale between it and Tennessee Pass, Frisco and Dillon
  across Lake Dillon.
- **Camp Hale for the middle**, though it is a pass by the rules and not one by its name: it is the summit everyone
  wants, held by a neutral in a duel, and the 10th Mountain Division's camp is the place on this ground that belongs
  in a war game. Every other pass is named a Pass (a test fact), and the land gives Camp Hale a blockhouse like the
  others, with its tents beside it.
- **Riva Ridge and Imperial Bowl as fortresses**: the 10th's battle, and Breckenridge's top bowl ("Imperial", in an
  imperial game). Battle Mountain is the Eagle's by its real name; Mount Royal is Frisco's mountain.
- **Region names short** (the board writes them big at this map's fit): Gore Creek, Tenmile, Eagle River, Blue River,
  the Divide; not "the Blue" (a seat's colour).
- **Mirror symmetry on both axes**, not a half-turn: the only way four seats get four equal homes. The land's noise
  keeps the drawn shapes from looking mirrored.
- **The Divide pays 2, not 4.** At 4 it was the AI's first claim and either a fortress (with passes) or a grave
  (without). It is wanted for the road it holds, and Camp Hale is the hardest nut on the map.
- **Eleven lands carry terrain** (7 passes, 4 forts): it's the alpine map.
- **Second in the map list**, under the teaching map: it's the gift, and the list is long.
- **The chart's ships keep off the names.** Its three ships of the line sat on GORE CREEK, THE DIVIDE and TENMILE
  (as they had on the working names): the top margin is this map's widest open water, and its names are written
  there. The five label spots say `atSea`, and the ships sail the bottom margin instead.
- **Short region names, placed by hand.** The board sizes region names by the map's width (44 px here) and this map
  is height-bound at the fit: the Divide's and the north valleys' names in a top margin, spread wide (a name may run
  past the map's edge into the board's dark, never under a bar), the south valleys' on their lakes. A bottom margin
  put names under the command bar.
- **No Ludo spend**: the land's models already had what the map needed (forts, blockhouses, a camp's tents for Camp
  Hale). Nothing for `tools/ludo/v27m_content.py`.
- **The peaks are tamed** to about 215 (the first alpine pass reached 321 and stood a fang of ice on the south pass).

## To poke at

- A duel from Vail against Breckenridge (diagonal), and from Vail against Red Cliff (across the lake).
- Take Camp Hale from a neutral five with columns of six; then hold it.
- A battle on the Divide and one in a valley: the stage is level, the peaks round it don't hide the armies.
- Dad's laptop: the land costs what the Marches' does (4.2 ms a frame at the fit here, the Marches 4.2).

## Lands and regions, for Alex to read

| region | worth | lands |
|---|---|---|
| The Divide (snow, the middle) | 2 | Vail Pass · Camp Hale · Fremont Pass |
| Gore Creek (forest, NW: Vail's) | 3 | Vail · Shrine Pass · Back Bowls · Riva Ridge · Lionshead |
| Tenmile (mountain, NE) | 3 | Copper Mountain · Searle Pass · Officers Gulch · Mount Royal · Frisco |
| Eagle River (grass, SW) | 3 | Red Cliff · Tennessee Pass · Minturn · Battle Mountain · Beaver Creek |
| Blue River (moor, SE: Breckenridge's) | 3 | Breckenridge · Hoosier Pass · Peak 8 · Imperial Bowl · Dillon |

## Words for the CHANGELOG and How to Play

**CHANGELOG (v2.7): Breckenridge and Vail.** A seventh map, named for where Alex and his dad ski, and the first for a
duel that lasts. Four valleys, each the mirror image of the others, round the Divide: every way up is a pass that
takes six men at a time, each valley's fortress stands under its pass over the top, and Camp Hale at the summit, where
the 10th Mountain Division trained, is reached only from Vail Pass and Fremont Pass. Two long lakes part the north
valleys from the south, crossed at their far ends (Frisco to Dillon is Lake Dillon). On the land it's the high
country: valleys under peaks, snow from the snow line up, dark pines to the tree line, glacier lakes. Measured on the
same seeds (200 wars, the quick brain): two commanders conquer each other in 15 wars of 200 (the Marches: 162),
the median war runs all 10 rounds, 25% are won from behind and 61 finish within 3 points; at 3 and 4 seats every
chair wins its share.
(The arena tables: `docs/v27/map.md`.)

**How to Play, Maps:** *Breckenridge and Vail* (23, 2–4 commanders): four valleys under the Divide. Every way up is a
pass (six men at a time), each valley's fortress guards its pass over the top, and Camp Hale at the summit is reached
only from Vail Pass and Fremont Pass. The duel that lasts.
