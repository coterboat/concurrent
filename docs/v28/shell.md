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
  - `MAPS` ends with the map lane's `"res://maps/globe47.json"` (The Globe, 47 lands), character for character the
    line the map lane put in its own copy, so this file can be carried whole. `tools/export_smoke.gd` walks `MAPS`,
    so this line needs the map lane's `maps/globe47.json` and `maps/art/globe47_*` in the same carry. Copies of them
    sit in this worktree only to test against; they are the map lane's.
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
- Evidence: v28s ok, 14 facts, 7 shots against the stand-in. A 352 px name fits beside the picture at 1440 (548 px
  card) and across the top at Large (360 px card). Then with The Globe in `MAPS`: every card whole at all three sizes,
  the names at 26 px (v28s ok, 64 facts with slices 2 to 4).

## Slice 2: the weather switch (done)

The rules lane's rule, as its worktree has it (`game/core/rules.gd`, not mine: copied into this worktree only to probe
against): `{"id": "weather", "name": "Weather", "choices": [[false, "Fair skies"], [true, "Storms, mud and snow"]]}`,
`"weather": false` in every preset, and "weather" in `Rules.summary()`.

- The rules card draws its rows from `Rules.RULES`, so its Weather row comes by itself, last. The card fits with
  twelve rows at all three sizes, Done on the screen.
- `game/ui/setup_screen.gd` `rules_words`: a preset with the weather turned on is still said in the preset's sentence,
  with `WEATHER_WORDS` after it ("And the weather: a storm, mud or snow somewhere each round, forecast a round
  ahead.") instead of "Your own mix: ..." listing every rule. A mix of the table's own lists "weather" among the rest
  (the rules lane's summary). `preset_words()` is the old sentence lookup, split out.
- "To win" never reads the weather. With it off, the Rules row and its line are exactly as before.
- `_start` already copies every rule into the war's config, so `config["weather"]` reaches the session.
- Probe facts (`v28s`, all three sizes, with the fullest column: five commanders, a Capital war, Long):
  - Off: the Rules row, its line and "To win" are as before.
  - The rules card has its Weather row, set to Fair skies, and the whole card and its Done are on the screen.
  - On: the picker reads Custom, the line reads the preset's sentence and then the weather, "To win" is unchanged,
    both lines are whole, and Begin the War is on the screen.
  - A mix of the table's own names the weather.

## Slice 3: How to Play's Weather page (done)

- `game/ui/howto_screen.gd`: a page "Weather" after Supply, gated `"weather"` (in the book only when rules.gd has
  the rule, as the ways to win are). Its facts come from the rules lane's `engine/weather.gd` header and the rule's
  help:
  - Storm closes every sea crossing touching the region, both ways (no attack, surge or regroup march).
  - Mud makes every border into the region hold six, like a pass (reserves and surges too), on open lowland.
  - Snow stops surges into mountain lands, in a war with surges; the first wave still attacks.
  - One region a round, this round's weather and the next round's forecast shown while you plan.
  - The regroup phase marches under the next round's sky.
  - Every preset keeps fair skies.
- The picture: `assets/art/howto_weather.webp` (new, replaces nothing; 1344x768 as every page's; its `.import` is
  needed too). Made by `tools/ludo/v28s_content.py`, three takes into the review batch `v28s_weather`
  (`review/` is gitignored, on this PC):
  - A: the road, the pass and the storm. Claude's pick, installed until Alex decides: all three weathers in one
    picture, and an officer reading the sky ahead (the forecast).
  - B: the forecast from the tent. Its officer is a powdered-wig 1770s figure.
  - C: snow on the pass. Snow alone, no mud.
  - Spent 1.5 credits (3976.7 before, 3975.2 after). The script calls ludo.py's own builder, so
    `tools/ludo/manifest.json` is not touched; `assets/ludo_ledger.json` gets its three lines, as every run does.
- Probe facts:
  - The page is after Supply, and in the book exactly when the rule is.
  - It has its own picture, 1344x768.
  - Its words say what a storm, mud and snow do, the forecast, and fair skies in every preset.
  - Where `engine/weather.gd` is in the build, its `rule_text` agrees with the page's words.
  - It opens whole at all three sizes, nothing off the screen.

## Slice 4: the title's lit door, the Road's mark, the rank badge (done; the badge awaits the record lane)

What happened before (the director asked): the tutorial was the lit door only until it was *begun*. The title's
button set `seen_tutorial` the moment it was clicked, so a first-timer who left the tutorial halfway, or lost it,
came back to a title with nothing lit and the tutorial among the small doors. Nothing ever looked at whether it was
won.

Now (`game/ui/title_screen.gd`):
- The tutorial is the lit door until it is won.
  - Won means the Road's first posting is earned (the tour lane makes a tutorial win count as First Command).
  - Without the Road in the build, won means the tutorial was opened and a war of the player's own was seen through
    (`Career.read()["wars"]`), so a v2.7 player who has played wars isn't asked to go back.
  - Opened but not won, it reads "Finish the Tutorial" (it was "First time? Play the Tutorial").
- Once it is won, the Road's card is the lit door, first in the column, New War under it. A saved war still comes
  first. With every posting won, nothing is lit (as v2.7 did after the tutorial).
- The lit Road card gets the lit plate, and its own words stay drawn by the card. Its pips show the first medal and
  its line says "1 of 10 won. Next: ...". That is the v2.7 card, reading the Road's progress.
- `tutorial_won(road, seen, wars)` and `wars_seen_through()` are static (they soft-load career.gd, as `road_state`
  soft-loads the Road).
- The rank badge: `_badge()` makes `rank_path` (`res://game/ui/rank_badge.gd`) with `new()`, hands it `main` if it
  has one, and anchors it top-right 28 px in, growing left and down. It shows nothing until the record lane's file
  is in the build.
- `tools/shots/v27s.gd`: its stand-in Road had First Command earned, which now counts as the tutorial won. It gets a
  fresh Road (`STUB_FRESH`) for the first launch, the saved war and the fullest title. Its returning-player fact is
  now "the Road is first and lit" (it was "nothing lit").
- Probe facts (`v28s`; the career read from a file of the probe's own, the Road from stand-ins):
  - A first launch: the tutorial first and lit.
  - Opened and not won: "Finish the Tutorial", still first and lit.
  - Won: the Road first and lit, New War under it, Tutorial among the small doors, the first medal on the card and
    "1 of 10 won. Next: The Second Posting.".
  - Opened, with two wars seen through: the Road lit.
  - Every posting won: nothing lit.
  - A saved war: Continue first and lit, the Road unlit.
  - The badge in the top-right corner, inside the screen and clear of the doors, at all three sizes (a 380x120
    stand-in until the record lane's is in).
- Evidence: v28s ok, 64 facts, 21 shots. v27s ok, 136 facts, 49 shots.

## The rank badge's seam (proposed to the record lane, 11-27 ~18:50)

1. `res://game/ui/rank_badge.gd` (theirs): `extends Control`, made with `new()`, reads `Career.rank()` itself.
2. The title puts it top-right, 28 px in from the right and the top, growing left and down from its own size, clear
   of the doors (they end at x=510 to 620).
3. At most 380x120 design px.
4. With no rank to show yet, it hides itself or shows Ensign: their call, to be told.
5. The title sets `main` on it if it has the property; clicking it, if they make it clickable, calls
   `main.show_record()`.
6. Under a test it reads the `Career.PATH` the test points at, and writes nothing.
(Their answer goes here.)
