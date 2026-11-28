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
  the rule, as the ways to win are). Its facts come from the rules lane's `docs/v28/rules.md` ("The rule") and
  `engine/weather.gd`. Each weather's name and its one-line effect are the engine's own, put in as the page is shown
  (`HowToScreen.worded()`: `{STORM}` is `Weather.word("storm")` in capitals, `{storm}` is `Weather.rule_text("storm")`),
  so the page says what the table says, and follows if the rules lane rewords them. The page says:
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
  - Each weather's name and effect on the page are `Weather.word` / `Weather.rule_text`'s, and no `{` is left.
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
- The rank badge: `_badge()`, by the seam agreed with the record lane (below).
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
  - A fresh player (no war in the record) has no badge.
  - With a war in the record (a career file of the probe's own: 12 wars, 23 merit, the Road left out), the record
    lane's badge reads "Colonel" in the top-right corner, inside the screen and clear of the doors, at all three sizes.
  - A click on it opens the service record.
  - On the New War screen (the record lane's hunk in setup_screen.gd), the one player's seat wears the rank: one
    badge on the face, inside its row and clear of the name field, at all three sizes, nothing off the screen.
- Evidence: v28s ok, 64 facts, 21 shots. v27s ok, 136 facts, 49 shots. Then with the rules lane's engine (v28 at 4c1d74c) and the
  record lane's badge: v28s ok, 67 facts; v27s ok, 136; v25 ok, 45 (all 24 How to Play pages fit; its OpenGL timing
  fact failed once beside another session's probe and passed alone); check.sh ok (test_v27, test_v28).

## The rank badge's seam (agreed with the record lane, 11-27 ~19:30)

Theirs: `res://game/ui/rank_badge.gd`, `extends Control`, no class_name, made with `new()`. A shoulder board drawn in
code, with the rank's name beside it, about 44 px tall and up to about 180 wide. Its tooltip is the rank's line and
what the next rank asks. It reads `Career.rank()` itself. `signal pressed`, and `var font_size` (16), `words` (true)
and `rank_id`, set before `add_child` (afterwards, `refresh()`). Its static `worn()` says whether there's a rank to
wear (`Career.wears()`: the player's own record, or a test's file of its own, with a war in it); when there isn't,
it hides itself. It needs the record lane's `game/core/career.gd` (`wears()`).

Mine (`game/ui/title_screen.gd` `_badge()`, called in `_ready` before the credit line):
1. Soft-loads `rank_path` (`RANK_BADGE`), so the title stands without it.
2. Returns early unless `worn()`, so a fresh player's title has no badge node at all.
3. Sets `font_size = BADGE_PX` (19, the small doors' size) and `words = true`, and connects `pressed` to
   `main.show_record()` when the record's door is on the title.
4. Names it "RankBadge" and anchors it top-right, 28 px in from the right and the top, growing left and down from its
   own size, clear of the doors (they end at x=510).
5. The corner rather than beside Service Record (their suggestion): the small doors stand two to a row, with no third
   place, and the corner reads as what the player wears.

## Wave 2: the Charge, and six presets

The director's brief (20:05): the Charge, a second table rule (`{"id": "charge", "name": "Charge", "choices": [[false,
"Volleys only"], [true, "Bayonet charges"]]}`, off in every preset), and a sixth preset, "Foul Weather — the full war,
in storms, mud and snow" (`foul_weather`, Standard plus weather, fourth in `PRESET_ORDER`, after Secret
Orders). Both are the rules lane's, on v28 at b19301f; tested against them.

- `game/ui/setup_screen.gd`:
  - The rules card stands whole with any number of rows. Once laid out (`_fit_custom`, the next frame), only if it
    runs past the screen, it gives way a step at a time: the hint, the air between rows, the helps a size smaller,
    the pickers shorter. If it still can't stand whole, its rules scroll between the title and the buttons.
    `custom_steps` says how far it went. `_open_custom(more)` takes rows a probe adds (a stand-in Charge row until
    the rules lane's is in).
  - The line under Rules: a preset with any of the table's extra rules on (`EXTRA_ORDER`: weather, the Charge) is
    said in the preset's sentence, then the extras ("And the weather: …; and the Charge: an attacker may settle a
    battle in one throw with the bayonet."). It takes the preset with the fewest extras turned off, so the sixth
    preset plus the Charge reads as the sixth preset's sentence and the Charge.
  - The Rules picker, shut, says the preset's name, the words before its dash ("Foul Weather"; `preset_name()`).
    Open, it lists every preset in full. It was sized to its longest item, so Foul Weather's full name (395 px)
    made it 439 px. That widened the column and narrowed every map card by 42 px at every size: at Large the
    names drew at 25 px and the Ring's facts took three lines. The line under the row already says what the
    preset is.
  - At the least name size (18 px), a map name still too long for its card wraps whole inside the card, which grows
    for it. No map has such a name; the probe tries one.
  - `PRESET_WORDS["foul_weather"]`: "The full war, every rule on, fought through storms, mud and snow.", in the
    line of Capital War's and Secret Orders' sentences (the words after its name's dash, "The full war, in storms,
    mud and snow.", would have been said without it).
- `game/ui/howto_screen.gd`:
  - "The Charge" after Weather, gated on `Rules.rule("charge")`. The facts are the rules lane's `docs/v28/rules.md`
    ("The Charge"): the attacker only, at a battle call, one column (into a pass too); never a melee, a clash, the
    spoils or a scramble, never into mud or snow, not in a war of one-roll battles; men plus twice the die, every
    defender counting, walls a pip; an even throw again; the winner loses half the loser's men and keeps one;
    Fortune can't rethrow it but counts its luck. The standing orders are named and said in the engine's own words
    (`Combat.stance_name` / `stance_help`, the order card's), put in as the page is shown (`{STANCE:charge}`,
    `{stance_help:charge}`, `{stance:bold}` …).
  - Both new pages say how to turn their rule on from `rules.gd` itself (`how_words(id)`: the Custom card's row and
    choice, and any preset that has it on: "…or choose Foul Weather. Every other preset leaves it at Fair skies.").
    The weather page's "Every preset keeps fair skies" would have been wrong the moment the sixth preset landed.
- The picture: `assets/art/howto_charge.webp` (new, 1344x768, and its `.import`). Three takes into the review batch
  `v28s_charge` (`tools/ludo/v28s_content.py --item charge`):
  - A: the line goes in. Claude's pick: bayonets levelled, officer and colours leading, at defenders behind a stone
    wall (the rule's one pip for walls).
  - B: shoulder to shoulder. Its front rank holds its muskets backwards over the shoulder.
  - C: the battalion on the hillside. 1770s tricornes mixed in.
  - Spent 1.5 credits. Three new lines in `assets/ludo_ledger.json`: `v28s_howto_charge_a`, `_b`, `_c`.
- Probe facts (`v28s`, at all three sizes):
  - The Charge page is after Weather, in the book exactly when the rule is, has its own picture, and says who may
    charge, the throw, what it costs, Fortune's part and the standing order. Its standing orders are the order
    card's own names and words.
  - The Weather page says how to turn it on as `rules.gd` has it.
  - The extras line reads as one sentence. With the rule in, Standard with the Charge reads its sentence and the Charge.
  - The rules card with thirteen rows stands whole, Done on the screen.
  - With the rule in, the Charge on shows in the line, whole.
  - Begin the War is on the screen.
  - The Rules row holds six presets and Custom (Foul Weather the sixth): shut, each says its name, whole in a
    300 px picker; open, each in full; the map list keeps its width; Customize… on the screen.
  - The Charge page's words are whole.
- Evidence (on v28 at b19301f with the record lane's and the map lane's files): v28s ok, 104 facts, 33 shots; v27s ok,
  137; v18 ok, 19; check.sh ok. The rules card with 13 rows stands whole without giving way at all three sizes (0 steps).
