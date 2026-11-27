# v2.8 the shell lane: the New War screen, weather's page, the title

The director's brief (11-27, 18:40 EST, hard handover 21:45): eight maps on the New War screen, the weather switch
wherever the table's rules are chosen and summarised, a How to Play page for weather with its picture, the title once
the tutorial is won (and the rank badge's seam), and `scripts/dad_readme.txt` once the shipped list comes.
Probe: `tools/shots/v28s.gd` (`./scripts/probes.sh v28s`). Built on main at dfa11f3.

## Slice 1: eight maps (done)

- `game/ui/setup_screen.gd`:
  - The list is built from `maps`, a copy of `MAPS`. A probe can add an eighth card against a stand-in before the
    screen is built (`maps.append(path)` and `_mapdefs[path] = def`); the game itself only reads `MAPS`.
  - `_fit_cards`: the names are measured at their full 26 px. Where the longest is wider than the card even
    across its top (narrow mode, Large text), every name is drawn smaller, all alike, never under 18 px, so each
    stays whole on one line. `name_px` says the size, `text_width_at()` measures at a given size.
  - The 1812 map joins `MAPS` (last, the biggest) once the map lane's file is in the build: `tools/export_smoke.gd`
    walks `MAPS`, so the path can't go in before the file does.
- `tools/shots/v27s.gd`: its maps fact now asks for seven maps or more (it asked for exactly seven).
- Probe facts (`v28s`, at 1440, Large and the laptop):
  - Eight cards, the eighth last. It's the 1812 map once it's in `MAPS`, until then a stand-in: "Europe and the
    Seas, 1812", 2 to 6 players, a five-line blurb, on the Wide World's ground.
  - Every card holds its words: the name whole on one line, the facts on one line beside the picture where the
    name is beside it, nothing past the card or the list, nothing cut.
  - The names stay at 26 px unless the longest is wider than the card.
  - The eighth is chosen and scrolled to, and its card is whole in the list.
  - Nothing runs off the screen.
  - At Large, a name longer than any card ("The Continent and the Oceans, 1812") draws every name at 18 px, each
    whole, and the names go back to 26 px when its own name returns.
- Evidence: v28s ok, 14 facts, 7 shots. A 352 px name fits beside the picture at 1440 (548 px card) and across the
  top at Large (360 px card).
