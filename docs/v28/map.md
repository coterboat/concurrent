# v2.8 map lane: the Globe

The eighth map, `globe47`: the world as it stood in 1812, in 47 lands of our own and seven regions, with islands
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

## The lands

| Region | Lands | Gates (lands with a road out) |
|---|---|---|
| **North America** | Russian America · Oregon Country · Rupert's Land · Canada · Louisiana · New England · Virginia · New Spain | 4: Russian America (Kamchatka), Oregon Country (the Sandwich Islands), New Spain (the Sandwich Islands, New Granada), Rupert's Land (Iceland) |
| **South America** | New Granada · Peru · Brazil · Chile · Río de la Plata | 3: New Granada (New Spain), Brazil (St Helena), Chile (New Zealand) |
| **Europe** | Iceland · Great Britain · Sweden · Spain · France · Italy · Austria · Russia | 5 |
| **The Sublime Porte** | Rumelia · Anatolia · Syria · Egypt · Arabia · Barbary | 6: every one |
| **Africa** | Guinea · Congo · Abyssinia · Cape Colony · Madagascar · St Helena · Mauritius | 4 |
| **Asia** | Persia · Siberia · Kamchatka · China · Japan · Hindostan · Siam | 7: every one |
| **The South Seas** | Philippines · Java · New Holland · New South Wales · New Zealand · Sandwich Islands | 5 |

The names are those of 1812: the polity or the place as it was called that year, spelt as it was spelt then where
that spelling is still read (Hindostan, Rupert's Land, Barbary), and as it is spelt now for the ground itself
(Kamchatka, Madagascar). The Sublime Porte is the Ottoman Sultan's government and the lands that owed it tribute
(Rumelia is its European half; Barbary's regencies paid it homage). Canada is Upper and Lower Canada together, and
Virginia stands for the Republic's south. New Holland is the continent's Dutch name, New South Wales its British
colony, and Mauritius was taken from the French in 1810. St Helena is where Napoleon will be sent three years later.

## The doors

Each island gives a region a door it lacked, so no region is a shell with one or two gates (`tests/test_v28m.gd`
holds it: every region three gates or more):

- **The Sandwich Islands** join America's Pacific coast (Oregon Country, and New Spain: the Manila galleon's road)
  to **Japan** and the **Philippines**, across the seam. This is the one Alex named.
- **Iceland** joins **Rupert's Land** to **Great Britain** and **Sweden**: the North Atlantic.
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
- **The order arrows on the chart** are drawn by `game/board/map_board.gd`, which isn't this lane's file. Today
  an order across the seam is drawn straight from land to land, across the whole map. `map_art.gd` now answers
  `toward(from, to)`: the target's anchor, or across the seam that anchor a map's width over. The board's arrow
  and road code would aim there and draw the arrow from both sides (asked of the director, 11-27).

## Fairness

(measured with `tools/study/alps.gd`; to fill)

## Checks

- `tests/test_v28m.gd`: 23 checks. The graph, the gates, the islands' doors, the 1812 names where they lie on the
  globe, the art against the rules, the wrap's halves on opposite edges and `toward`, the deal and the claim
  quotas at 2 to 6 seats, wars at 2, 4 and 6 seats replayed to their hashes, and a session that boots on it.
- `tools/shots/v28m.gd` (`./scripts/probes.sh v28m`): (to fill)

## Files (all this lane's)

- `tools/mapgen/globe47.py`, `tools/mapgen/globe47.geo.json` (new); `tools/mapgen/mapgen.mjs` (`geo.wrap`)
- `maps/globe47.json`, `maps/art/globe47_art.json`, `maps/art/globe47_data.png` (+ `.import`, Keep File),
  `maps/art/globe47_preview.png` (new)
- `game/board/map_art.gd` (`wraps`, `wraps_round`, `toward`, `lane_ends`)
- `game/world3d/marches.gd`, `game/world3d/diorama.gd`, `game/world3d/scenery.gd` (the crossings over the seam)
- `game/ui/setup_screen.gd`: the MAPS list only (the Globe last)
- `tools/study/alps.gd` (a sixth chair)
- `tests/test_v28m.gd`, `tools/shots/v28m.gd` (new)

## Needs for other lanes

1. **A sixth seat** (whoever owns `engine/setup.gd` and `game/core/style.gd`): append one seat id with its colour,
   shape and label. Appending changes no old war. Then `MAX_PLAYERS = 6` in `globe47.py` and a regenerate.
2. **The order arrows across the seam** (`game/board/map_board.gd`): aim at `art.toward(from, to)` and draw the
   arrow from both sides.
3. **`tests/runner.gd`**: register `test_v28m.gd` (`const V28mTest = preload("res://tests/test_v28m.gd")`, as
   V27mTest is).
4. **The shell lane** sizes the eighth card. **The tour lane** wants a posting on the Globe.
