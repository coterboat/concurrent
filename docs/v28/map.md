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
| **South America** | New Granada · Peru · Brazil · Chile · Río de la Plata | 3: New Granada (New Spain), Brazil (St Helena), Chile (New Zealand) |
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
- **St Helena** joins **Brazil** to **Guinea** and the **Cape Colony**: the South Atlantic.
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
- **Known to the war lane:** `weather_marks.gd` draws a storm-closed crossing over the seam as its two halves,
  both red, with the strike only on the longer (it reads `art.lanes[i]["wrap"]`).

## Fairness

Measured with `tools/study/alps.gd` (every chair the same brain, Standard as a New War has it, 60 wars a row, seeds
2700 on; a sixth chair is any seat id, which the engine takes). The worths now: North America 3, South America 2,
Europe 5, the Porte 4, Africa 3, Asia 5, Oceania 2.

| seats (veteran, claimed in turn) | by chair | by draft order (1st chooser first) | a capital in... won (of wars it stood there) | lead changes · won from behind |
|---|---|---|---|---|
| 2 | 27 · 33 | 32 · 28 | Asia 30/59, the Porte 23/43, Europe 7/18 | 1.2 · 3% (conquest 37 of 60) |
| 3 | 21 · 18 · 21 | 17 · 20 · 23 | Europe 24/60, Asia 20/60, the Porte 16/60 | 2.9 · 26% |
| 4 | 14 · 14 · 14 · 18 | 3 · 8 · 16 · 33 | Africa 15/32, North America 10/16, South America 8/12, Europe 20/60, Asia 5/60, the Porte 2/60 | 2.9 · 30% |
| 2, the hard AI against the veteran (alternating chairs) | 26 · 34 | 27 · 33 | Asia 26/60, the Porte 31/51, Europe 3/9 (general won 32, veteran 28) | 1.2 · 8% |
| 4, dealt at random | 7 · 19 · 18 · 16 | (no draft) | South America 14/28, the Porte 10/28, North America 9/34, Europe 9/47, Africa 8/48, Asia 5/29, Oceania 5/26 | 2.8 · 21% |
| 6 (not offered tonight) | 6 to 14 (10 is even) | 3 · 7 · 10 · 17 · 18 · 5 | North America 23/60, South America 19/60, the Porte 8/60, Europe 5/27, Africa 2/60, Asia 2/60, Oceania 1/33 | 3.6 · 33% |

What it says:
- **By chair it is fair at every size**, and at 2 and 3 seats it is fair by draft order too.
- **At 4 seats and more the draft order is not.** The veteran AIs' first claims all walk into the middle (Europe,
  Asia, the Porte: a capital stood in each in 60 wars of 60), they wear one another down, and whoever claims last
  gets the edges and wins most often. Dealt at random, the same map is near even (a capital region wins 17 to 36%
  of wars where 25% is even, South America 50% on 28 wars). So most of the skew is the AI's draft, the same habit
  the v2.7 alps study found on every map ("on every map the AI's first draft claim walks into the middle"). The
  fix is in `engine/ai.gd`'s draft valuation (the rules lane's file), not in the map. With Dad drafting for himself
  (the advisor uses the same chief-of-staff valuation), the quiet edges are the strong pick at 4 seats, and How
  to Play could say so.
- **What the map's own numbers moved:** North America at 4 made it a fortress (its capital won 46 of 60 four-seat
  wars, 4th chooser 22 and 3rd 30), so it is worth 3 and New England reaches Great Britain. The middle is worth
  more for being open on every side (Europe 5, Asia 5, the Porte 4).
- **Tried on the same seeds and not kept** (each 60 wars at 4 seats unless said): richer middles (Asia 6 or 7, the
  Porte 5: the Porte's capital still won 1 to 7 of 60); fortresses at Constantinople and Cairo (no better); fewer
  borders for the Porte and Asia (the first chooser then won 30 of 60, the skew flipped); a Caribbean crossing
  (Virginia to New Granada: better at 6 seats, 13 of 60 for North America and 5.2 lead changes a war, but the 4th
  chooser won 44 of 60 at 4); the narrow Atlantic, Brazil to Guinea, as well (no better).


## Checks

- `tests/test_v28m.gd`: 23 checks (48 lands). The graph, the gates, the islands' doors, the 1812 names where they lie on the
  globe, the art against the rules, the wrap's halves on opposite edges and `toward`, the deal and the claim
  quotas at 2 to 6 seats, wars at 2, 4 and 6 seats replayed to their hashes, and a session that boots on it.
- `tools/shots/v28m.gd` (`./scripts/probes.sh v28m`): (to fill)

## Files (all this lane's)

- `tools/mapgen/globe47.py`, `tools/mapgen/globe47.geo.json` (new); `tools/mapgen/mapgen.mjs` (`geo.wrap`, and a
  seed point's own reach)
- `maps/globe47.json`, `maps/art/globe47_art.json`, `maps/art/globe47_data.png` (+ `.import`, Keep File),
  `maps/art/globe47_preview.png` (new)
- `game/board/map_art.gd` (`wraps`, `wraps_round`, `toward`, `lane_ends`)
- `game/world3d/marches.gd`, `game/world3d/diorama.gd`, `game/world3d/scenery.gd` (the crossings over the seam);
  `game/world3d/terrain.gd` (`step_for`), `land.gd` and `world_view.gd` (call it)
- `game/board/map_board.gd`: `_draw_arrow` (its top), `_draw_clash` (pa/pb), and new `_seam_side`,
  `_draw_seam_arrow`, `_seam_room` (unchanged since v28 be0f139)
- `game/ui/setup_screen.gd`: the MAPS list only (the Globe last; the shell lane carries the file whole)
- `tools/study/alps.gd` (a sixth chair)
- `tests/test_v28m.gd`, `tools/shots/v28m.gd` (new)

## Needs for other lanes

1. **A sixth seat** (on Alex's list for the trip: the director's call, 11-27; it is more than two lists: the
   roster, the bar's chips, dice and token colours, the setup rows at 1440×900). What flips on the map's side:
   `MAX_PLAYERS = 6` at the top of `globe47.py` and a regenerate. Its pools already have a "6", the test already
   plays a six-seat war, and the six-seat fairness is measured above.
2. **The shell lane** sizes the eighth card (done on v28). **The tour lane** wants a posting on the Globe.
