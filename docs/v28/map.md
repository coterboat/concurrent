# v2.8 map lane: the Globe

The eighth map, `globe47`: the world as it stood in 1812, in 48 lands of our own and seven regions, with islands
that make every ocean a door and a Pacific that wraps round. Alex's ask, in his words: "build the real world
map ... include all additional jumping territories such as Hawaii to jump from north america to japan,
phillipines, and a few others ... a much smarter traditional Risk map that shakes up the stale continents". What
we took from that is the idea, not a board: our own cut of the lands, our own names, the year 1812.

- **Name:** The Globe (not the Known World, not the Wide World). **Blurb:** "The world of 1812: islands make every
  ocean a door, and the Pacific wraps."
- **Players:** two to five today. The map is ready for six: its pools have a "6", the fairness is measured at six,
  and the test plays a six-seat war. But the game has five seats (`engine/setup.gd` SEAT_IDS, `style.gd` SEATS),
  and the New War screen reads a seat id for every chair up to a map's most. `MAX_PLAYERS` at the top of
  `tools/mapgen/globe47.py` becomes 6 once a sixth seat exists (a need for another lane, below).
- **Generated:** `python tools/mapgen/globe47.py && node tools/mapgen/mapgen.mjs globe47`. Every name, land,
  road and crossing is at the top of `globe47.py`. The land ids are fixed (the keys of `LANDS`), so a rename
  changes names only.
- **The id no longer counts the lands.** It was named with 47; Prussia joined as the 48th (11-27, the director's
  ask: a Napoleonic game without Prussia is missing something) and the id stayed `globe47`, as the setup list,
  the tour lane's posting and the war lane's weather already knew it.

## The lands

| Region | Lands | Gates (lands with a road out) |
|---|---|---|
| **North America** | Russian America · Oregon Country · Rupert's Land · Canada · Louisiana · New England · Virginia · New Spain | 5: Russian America (Kamchatka), Oregon Country (the Sandwich Islands), New Spain (the Sandwich Islands, New Granada), Rupert's Land (Iceland), New England (Great Britain) |
| **South America** | New Granada · Peru · Brazil · Chile · Río de la Plata | 3: New Granada (New Spain), Brazil (St Helena, Guinea), Chile (New Zealand) |
| **Europe** | Iceland · Great Britain · Sweden · Prussia · Spain · France · Italy · Austria · Russia | 6 |
| **The Porte** | Rumelia · Anatolia · Syria · Egypt · Arabia · Barbary | 6: every one |
| **Africa** | Guinea · Congo · Abyssinia · Cape Colony · Madagascar · St Helena · Mauritius | 4 |
| **Asia** | Persia · Siberia · Kamchatka · China · Japan · Hindostan · Siam | 7: every one |
| **Oceania** | Philippines · Java · New Holland · New South Wales · New Zealand · Sandwich Islands | 5 |

The names are those of 1812: the polity or the place as it was called that year, spelt as it was spelt then where
that spelling is still read (Hindostan, Rupert's Land, Barbary), and as it is spelt now for the ground itself
(Kamchatka, Madagascar). The Porte (the Sublime Porte: 1812 English said "the Porte") is the Ottoman Sultan's
government and the lands that owed it tribute (Rumelia is its European half; Barbary's regencies paid it homage).
Oceania is the name Malte-Brun gave the South Seas in 1812. Those two region names are shorter than the first cut's
("The Sublime Porte", "The South Seas"): the board writes region names big on a map this wide, and the long ones
ran over their neighbours. Prussia touches France, Austria and Russia, and Sweden through Swedish Pomerania. Canada is Upper and Lower Canada together, and
Virginia stands for the Republic's south. New Holland is the continent's Dutch name, New South Wales its British
colony, and Mauritius was taken from the French in 1810. St Helena is where Napoleon will be sent three years later.

## The doors

Each island gives a region a door it lacked, so no region is a shell with one or two gates (`tests/test_v28m.gd`
holds it: every region three gates or more):

- **The Sandwich Islands** join America's Pacific coast (Oregon Country, and New Spain: the Manila galleon's road)
  to **Japan** and the **Philippines**, across the seam. This is the one Alex named.
- **Iceland** joins **Rupert's Land** to **Great Britain** and **Sweden**: the North Atlantic. And one crossing
  without an island, **New England** to **Great Britain** (the Royal Navy's road to Halifax and Boston in 1812):
  without it North America was a fortress (below).
- **St Helena** joins **Brazil** to **Guinea** and the **Cape Colony**: the South Atlantic. And Brazil reaches
  Guinea straight across the Atlantic's narrows, bulge to bulge: without it South America was a fortress at five
  seats (below).
- **Mauritius** joins **Madagascar** to **Hindostan** and **New Holland**: the Indian Ocean (New Holland's door
  from the west).
- **New Zealand** joins **New South Wales** to **Chile**, across the seam: the far South Pacific.

## The Pacific wraps

The map's west edge is its east edge. The seam runs down the middle of the Pacific, so the Sandwich Islands sit by
America on the left. Four crossings go over it: the Sandwich Islands to Japan and to the Philippines, Russian
America to Kamchatka (the Bering Strait), and Chile to New Zealand. How each piece says so:

- **The chart:** each crossing over the seam is drawn as two dashed halves, one from a land's coast off the left
  edge and one in at the right edge, at the same height, to the other land's coast (`mapgen.mjs`, `geo.wrap`; the
  art json marks each half `"wrap": true`).
- **The land (3D):** a frigate sails each half, out to the edge. A column marching across the seam sails off the
  edge it leaves by, towards its land a map's width over, not back across the whole world (`marches.gd`). A
  battle's beach is the coastal end of the right half (`map_art.gd` `lane_ends`, used by `diorama.gd`).
- **The order arrows on the chart** (`game/board/map_board.gd`, made here with the director's yes): an order
  across the seam is two arrows, one leaving off the edge it goes out by and one coming in at the far edge to its
  land, with the strength written on the half with the more sea (`_draw_seam_arrow`; `map_art.gd` `toward` aims
  each). A clash across the seam is drawn on the side with the more sea. Probe v28m: an order from the Sandwich
  Islands to Japan draws no arrow across the middle of the map.

## The picture

- **Coastlines:** a land's seed points may carry their own reach (`[x, y, r]`, `OUTLINE` in `globe47.py`). From
  those, `mapgen.mjs` draws a land with per-point reaches, and every other map exactly as before (alps23's data
  texture regenerates byte for byte). The Globe traces the shapes a player knows: Hudson Bay inside Rupert's
  Land, Florida and the Gulf of Mexico, Mexico narrowing to the isthmus, South America's bulge and its taper to
  the Horn with Chile a strip, Africa's western bulge, the Horn and the taper to the Cape with Madagascar off it,
  the Mediterranean between, India's wedge, New Holland's block; Scandinavia round a Baltic, Italy's boot, a Black
  Sea between Russia and the Porte, Japan an arc. Still the first cut, for a later pass: Siberia and China (big
  blocks), Arabia, the British Isles' shape, and the islands drawn as two discs (Madagascar, Japan, the Philippines
  read as peanuts).
- **The region names** are placed by hand (`LABELS`). The board sizes them by the map's width, so on a map this
  wide they're written near their largest. At Large text they stand a sixth bigger against the chart, so the top
  row sits below the bar, and every name is marked as on the water (`atSea`), where the chart keeps its ships off it.
- **The land (3D)** is built a cell to 4 map pixels, not 3 (`look.step`, `terrain.gd` `step_for`; no other map
  asks). The Globe is a third bigger than the Wide World, and at 3 its land cost 8.3 ms a frame against the Wide
  World's 4.5 (probe v28m); at 4 it costs about the same (6.2 against 5.3).
- **Every land's name whole on the chart at the fit** (the director's nit from the gate's sweep, 11-27). A land's
  token, with its name under it, stands where `mapgen.mjs` finds the land's deep middle. New Holland's middle (x
  2858) and New South Wales's (3090) were 82 px apart at the fit, and the two names ran into each other ("New
  Hollandlew South Wales"). New Holland's token is set by hand at (2760, 1630) (`ANCHOR_AT` in `globe47.py`, written
  as `geo.anchorAt`, which `mapgen.mjs` takes for a point on the land's own ground; no other map sets it). Probe
  v28m now checks that no two land names meet on the chart at the fit, at 1440 and at Large. Its first run found a
  second pair, "Chile" touching "Río de la Plata", so those two tokens are set apart too: Chile's at (750, 1600),
  Río de la Plata's at (976, 1580), both still well inside their lands (38 and 41 map px from a border or the sea,
  about New Zealand's 44). The closest pair of names now clears by 17 px at Large. No land, road or bonus changed:
  only those three anchors and the preview (the data png is byte for byte the same).
- **Left for the trip:** on the 3D land at the fit, "New Zealand" stands under the view buttons at the right edge
  (as does the end of "New South Wales"). Nudging the anchor can't clear it: the island is about 100 map px wide,
  and the name would have to move about 150 px west, into New South Wales and Java. The fix is the land's fit
  leaving the buttons' strip clear, or the island drawn further west, and both are more than a nudge.
- **A region's bonus sits by its own name** (v2.8, the director's call; `game/board/map_board.gd` `_bonus_spot`, the
  only map_board change in slice 3). The board's search took the first clear spot near a region's name, on its own
  land or else in the water, and never asked whose name was nearest. On the Globe's 3D land the Porte's "+4" sat at
  the end of SOUTH AMERICA, Africa's "+3" by OCEANIA, and Europe's by THE PORTE. Now a spot that lies nearer
  another region's name than its own isn't clear, and failing a clear one it costs what sitting on its own name
  costs. Probe v28m holds it for every map on the chart and the land at the fit: before the change it failed on
  six maps of the eight (the Known World's land had four bonuses astray), after it on one, the Ring's land, where
  the Crown's "+7" has no clear spot at all and stays on its own name as v114 allows (unchanged). v114 green (23
  facts) and v27m green after it (v27m's map count, seven in v2.7, now reads the list).
  Every other map where a bonus moved, before (top) and after (bottom), in the shared notes folder
  `map-lane-bonus/` (`<map>_<chart|land>_before_top_after_bottom.png`): the Known World, chart and land (on the land
  four bonuses move beside their own names: Westreach's, Crownlands', the Spine's, Midsea's), the Wide World, chart
  and land (Thornwood's "+2" moves from under Briarhold to the end of its own name), the Thousand Isles' land
  (Vane's "+3" a few pixels). The others' pairs differ only by the land's own motion (water, flags).
- **Known to the war lane:** `weather_marks.gd` draws a storm-closed crossing over the seam as its two halves,
  both red, with the strike only on the longer (it reads `art.lanes[i]["wrap"]`).

## Fairness

Measured with `tools/study/alps.gd` (every chair the same brain, Standard as a New War has it, 60 wars a row, seeds
2700 on; a sixth chair is any seat id, which the engine takes). The worths: North America 3, South America 2, Europe
5, the Porte 4, Africa 3, Asia 5, Oceania 2. Two crossings without an island, both set from these numbers: New
England to Great Britain, and the Atlantic's narrows, Brazil to Guinea.

| seats (veteran, claimed in turn) | by chair (blue, gold, green, purple, red, white) | by draft order (1st chooser first) | a capital in... won (of wars it stood there) | lead changes · won from behind |
|---|---|---|---|---|
| 2 | 30 · 30 | 33 · 27 | Asia 26/59, the Porte 26/43, Europe 8/18 | 1.2 · 6% (conquest 30 of 60) |
| 2, the hard AI against the veteran (before Brazil–Guinea) | 26 · 34 | 27 · 33 | Asia 26/60, the Porte 31/51, Europe 3/9 (general won 32, veteran 28) | 1.2 · 8% |
| 3 | 18 · 20 · 22 | 17 · 18 · 25 | Europe 28/60, Asia 18/60, the Porte 14/60 | 2.7 · 21% |
| 4 | 14 · 19 · 14 · 13 | 3 · 5 · 18 · 34 | Africa 18/31, South America 9/15, North America 7/14, Europe 21/60, Asia 4/60, the Porte 1/60 | 3.2 · 18% |
| 4, dealt at random | 16 · 13 · 18 · 13 | (no draft) | South America 12/28, North America 11/34, Europe 10/47, Africa 10/48, Asia 7/29, the Porte 5/28, Oceania 5/26 | 2.9 · 26% |
| 5 | 13 · 15 · 11 · 5 · 16 | 2 · 5 · 5 · 23 · 25 | Africa 21/47, South America 20/37, North America 7/36, Europe 9/60, Asia 2/60, the Porte 1/60 | 3.0 · 35% |
| 6 (not offered tonight) | 8 to 14 (10 is even) | 4 · 6 · 10 · 16 · 14 · 10 | North America 32/60, South America 8/60, the Porte 8/60, Europe 5/28, Asia 3/60, Africa 2/60, Oceania 2/32 | 3.2 · 38% |

What it says:
- **By chair it is fair at every size** (the chair is what the game hands out; who drafts first is rolled), and at 2
  and 3 seats it is fair by draft order too.
- **At 4 seats and more the draft order is not.** The veteran AIs' first claims all walk into the middle (Europe,
  Asia, the Porte: a capital stood in each in 60 wars of 60). They wear one another down, and whoever claims last
  gets the edges and wins most often. Dealt at random, the same map is near even: a capital region wins 18 to 32%
  of its wars, where 25% is even (South America 43% on 28 wars). So most of the skew is the AI's draft. It's the
  habit the v2.7 alps study found on every map ("on every map the AI's first draft claim walks into the middle"),
  and it goes on the list as the draft AI's, in `engine/ai.gd`'s draft valuation (the rules lane's file), not the
  map's. The advisor drafts with the same valuation, so for Dad at 4 seats the quiet edges are the strong pick, and
  How to Play could say so.
- **What the map's own numbers moved:** worth 4, North America was a fortress (its capital won 46 of 60 four-seat
  wars), so it is worth 3 and New England reaches Great Britain. At 5 seats South America was one (a capital there
  won 28 of 33, wars won from behind 10%), so Brazil reaches Guinea (20 of 37, from behind 35%). The middle is
  worth more for being open on every side. At 6 seats North America stands out again (32 of 60); that's for the
  night the sixth seat comes.
- **Tried on the same seeds and not kept** (each 60 wars at 4 seats unless said): richer middles (Asia 6 or 7, the
  Porte 5: the Porte's capital still won 1 to 7 of 60); fortresses at Constantinople and Cairo (no better); fewer
  borders for the Porte and Asia (the first chooser then won 30 of 60, the skew flipped); a Caribbean crossing,
  Virginia to New Granada (better at 6 seats, worse at 4, and at 5 South America still won 25 of 35).

## Checks

- `tests/test_v28m.gd`: 23 checks (48 lands). The graph, the gates, the islands' doors, the 1812 names where they lie on the
  globe, the art against the rules, the wrap's halves on opposite edges and `toward`, the deal and the claim
  quotas at 2 to 6 seats, wars at 2, 4 and 6 seats replayed to their hashes, and a session that boots on it.
- `tools/shots/v28m.gd` (`./scripts/probes.sh v28m`): 35 facts. The list, the chart at 1440 and at Large (every
  token, every land name whole, the region names clear of each other, the bars and the ships, the four crossings
  over the seam level, an order across the seam drawn at the edges), the land (every crossing sailed, its cost
  against the Wide World), and every map's bonuses nearer their own names, on the chart and the land.

## Files (all this lane's)

- `tools/mapgen/globe47.py`, `tools/mapgen/globe47.geo.json` (new); `tools/mapgen/mapgen.mjs` (`geo.wrap`, a
  seed point's own reach, and `geo.anchorAt`)
- `maps/globe47.json`, `maps/art/globe47_art.json`, `maps/art/globe47_data.png` (+ `.import`, Keep File),
  `maps/art/globe47_preview.png` (new)
- `game/board/map_art.gd` (`wraps`, `wraps_round`, `toward`, `lane_ends`)
- `game/world3d/marches.gd`, `game/world3d/diorama.gd`, `game/world3d/scenery.gd` (the crossings over the seam);
  `game/world3d/terrain.gd` (`step_for`), `land.gd` and `world_view.gd` (call it)
- `game/board/map_board.gd`: `_draw_arrow` (its top), `_draw_clash` (pa/pb), and new `_seam_side`,
  `_draw_seam_arrow`, `_seam_room` (slice 1); `_bonus_spot` (slice 3: the other regions' names gathered, and a
  spot nearer one of them than its own isn't clear)
- `tools/shots/v27m.gd`: its map count reads the list (the Globe made eight)
- `game/ui/setup_screen.gd`: the MAPS list only (the Globe last; the shell lane carries the file whole)
- `tools/study/alps.gd` (a sixth chair)
- `tests/test_v28m.gd`, `tools/shots/v28m.gd` (new)

## Needs for other lanes

1. **A sixth seat** (on Alex's list for the trip: the director's call, 11-27; it is more than two lists: the
   roster, the bar's chips, dice and token colours, the setup rows at 1440×900). What flips on the map's side:
   `MAX_PLAYERS = 6` at the top of `globe47.py` and a regenerate. Its pools already have a "6", the test already
   plays a six-seat war, and the six-seat fairness is measured above.
2. **The shell lane** sizes the eighth card (done on v28). **The tour lane** wants a posting on the Globe.
