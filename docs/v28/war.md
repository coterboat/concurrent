# v2.8 the war lane: the weather on the war's screen

The rules lane's weather (rules 25, `engine/weather.gd`; off in Standard) shown on the war's screen: the forecast, the
region wearing it, and the reason given where an order is. Display only. What the weather does is the engine's, and
so are the words it's said in (`Weather.line`, `Weather.rule_text`, `session.storm_text`).

## What the screen does

1. **The forecast plate** (`game/ui/weather_plate.gd`). A plate in the strip the map keeps clear, top left, under the
   round's plate (and under the crowns or the sealed order when the war has one; the watcher's plate stands under it):
   ```
   WEATHER
   [cloud]  THIS ROUND   Storm over Midsea
                         No crossing by sea touching it this round.
   [rut]    NEXT ROUND   Mud in the Spine
                         Every border into it holds six, like a pass.
   ```
   - It stands from the deployment through every planning phase and the round's report.
   - At the report, THIS ROUND is the round fought, as the round's plate says, and NEXT ROUND is the world's.
   - A round with no weather reads "Fair skies".
   - A forecast that changes flashes its row once as the orders open, silently: the advisor's forecast line is the
     voices lane's (below).
2. **The region wears it** (`game/board/weather_marks.gd`, on the chart and on the 3D land alike).
   - **The ground:** bits 5 and 6 of each land's flags in the board's state texture (32 storm, 64 mud, 96 snow), read
     by `map.gdshader` and the 3D `ground.gdshader` (`weathered()`). A storm turns the land slate, with rain sweeping
     over it; mud browns it; snow whitens it.
   - **The sky:** rain slants over a storm's lands and snow drifts over snow's, a few dozen strokes a land, drawn in
     screen space so it falls down the screen on the chart and on the land alike. The board redraws every other frame
     while it falls, as the chart's ships do.
   - **A mark by the region's name:** its sign and word (STORM, MUD, SNOW), placed in the first of ten spots round
     the name that no token, name or bonus stands on.
   - **A crossing the storm closes:** its dashes go dull red, struck through with a cross, in place of the gold dashes.
     These are exactly the crossings `Weather.closed` closes.
3. **Where an order is given, the reason** (`game/ui/weather_facts.gd`: `why`, `why_surge`, `dress_attack`,
   `cap_line`, `surge_line`).
   - **The land card's Attack chip** (and the orders panel's): on a crossing the storm closes it reads "Storm: no
     crossing", stands disabled, and carries the session's refusal in its tooltip. Under mud the tooltip leads with
     "Mud: six at a time: 6 go from Firth, against 4 now".
   - **The order card:** "Mud in the Spine: no more than 6 may go from Firth at a time. Attack from another land too to
     bring more.", where it would otherwise have called the mud "A pass". The surge card says the same of a surge into
     mud.
   - **An attack given anyway** (a drag, a click): refused by `session.set_attack`, and `game_screen.order_attack`
     toasts the session's words ("A storm closes the sea between X and Y this round.").
   - **A surge into snow:** refused by `session.set_surge` ("Snow lies on X: no surge goes into it this round.").
4. **What could come at a land holds to the weather** (`game/core/board_facts.gd` `threat_on`, mine since v2.7). The
   sword plates, the walk-in warning at the seal and the order card's danger line no longer count men who can't cross
   a stormy sea this round, and they count no more than the mud's column from each land. With the rule off they are
   as v2.7.
5. **With weather off** nothing here shows, no land is flagged, and nothing is drawn. The screen is v2.7's.

## Seams agreed

- **The rules lane:** the seam as built in its tree. I build against its files and don't hand them back.
  - Engine: `Weather.on(map)`, `Weather.at(map, round)`, `Weather.closed(map, round, from, to)`,
    `Weather.cap(map, round, from, to)`, `Weather.no_surge(map, round, to)`, `Weather.line`, `Weather.rule_text`.
  - Session: `weather_now()` and `weather_next()` (`[{"region", "kind", "name"}]`), and `storm_text(from, to)`.
  - It differs from the director's first proposal: there is no seed argument (the map carries `weather_seed`, the
    war's seed), and snow means "no surge into its lands". `WeatherFacts` takes each answer as the contract has it: an
    entry naming no region of the map, or no kind it knows, is left off the table.
- **The voices lane:** the plate names the land, and the advisor's voice says only the kind (fixed audio).
  - `talk.forecast()` is in its `table_talk.gd`, called in game_screen's `elif` chain at the reinforcement phase; that
    `game_screen.gd` line is the voices lane's.
  - The plate raises no banner and plays no sound. Its silent flash keys on a new kind or region next round.
  - The advisor speaks `forecast_<kind>` only when the forecast touches a living human's lands, once a round and at
    most twice a war per kind. A rival (Hask's storm, Oren's mud, Varek's snow) may say it as the orders open. All
    nine lines are voiced and installed (the voices lane).
- **The first-hour lane:** one line in `land_card.gd` (`WeatherFacts.dress_attack`, before `row.add_child(b)` in
  `_strike_row`), and two in `order_card.gd` (the pass line takes `WeatherFacts.cap_line` when the mud holds the
  column; an `elif` with `surge_line` in `_rebuild_surge`), each with its preload. Sent to it to agree.

## Files

New, mine:
- `game/ui/weather_plate.gd`
- `game/ui/weather_facts.gd`
- `game/board/weather_marks.gd`
- `tests/test_v28w.gd`
- `tools/shots/v28w.gd`
- `docs/v28/war.md`

Changed, mine:
- `game/ui/war_watch.gd`: its plate stands under the weather's.
- `game/ui/orders_panel.gd`: the Attack chip's `dress_attack` line, and its preload.
- `game/core/board_facts.gd`: `threat_on` holds to the round's weather.

Hunks in shared files:
- `game/ui/game_screen.gd`: the `WeatherPlate` preload, `var forecast`, and three lines after `objective.attach(self)`
  that make the plate.
- `game/board/map_board.gd`: the `WeatherMarks` preload; `weather`, `weather_closed` and `drawn_weather`; the flags
  line in `refresh()`; `WeatherMarks.draw` after the region labels in `_draw_overlay`; the closed-lane skip in
  `_draw_lanes`; a `live` line in `_process`.
- `game/board/map.gdshader` and `game/world3d/ground.gdshader`: `F_WEATHER`, `weathered()`, one call before the
  `F_DIM` block. The ground shader also has three lines after its `paint` mix, so the lit land wears it too.
- `tests/runner.gd`: the `V28wTest` preload and its section.
- `game/ui/land_card.gd`, `game/ui/order_card.gd`: the first-hour lane's, as above.

## Evidence

- `test_v28w`: 16 passed, against the rules lane's engine (4c1d74c).
  - The rule off reads nothing.
  - The plate's answers are the session's, rounds 1 to 12, and an off-contract answer is dropped.
  - The words are the engine's, on every region.
  - Over 40 rounds every crossing the engine closes says "Storm: no crossing this round", every mud cap says its
    number, every surge into snow says "Snow: no surge this round", and nothing else says a word (160 closed, 228
    capped, 36 snowed).
  - The report shows the round fought.
  - The flags sit beside v2.7's.
  - What could come at a land: under a storm, nothing comes over the closed crossing (Strait to Throne, where with the
    rule off it would be 20); through mud, six at most (Keep to Vale, where with the rule off it would be 20).
  - `test_v27w` (25) and `test_v113` (33), the v2.7 and v1.13 threat facts, are unchanged.
- Probe `v28w`: 26 facts, all green against the rules lane's engine, at 1440×900, at Large text and on the laptop.
  - **plate:** the plate says round 1's "Snow on the Spine" and the forecast "Mud in Crownlands", with what each does,
    in the window, under the round's plate, clear of the roster and above the bar, on all three screens. The chart
    flags exactly the region's four lands, and the SNOW mark stands by the region's name.
  - **storm:** the 4 crossings a storm over the Southern Rim closes are drawn closed, exactly the engine's (6 of 10
    stay open).
  - **round:** round 2's THIS ROUND is what round 1's NEXT ROUND said, the new forecast's row flashed once, and the
    chart wears round 2's.
  - **land:** on the 3D land the board still wears it. At the land's lowest quality the frame rate held with the
    weather falling: 53.4 frames a second, 52.0 without, on this PC.
  - **why:** Cape's land card says "Storm: no crossing" on Sound's Attack, disabled, with the session's refusal in its
    tooltip. An attack given anyway is refused with the toast "A storm closes the sea between Cape and Sound this
    round." Under mud, Lagoon's Attack on Reef has the tooltip "Mud: six at a time: 6 go from Lagoon, against 5 now:
    66%", and the order card reads "Mud in Midsea: no more than 6 may go from Lagoon at a time. Attack from another land
    too to bring more.", with no "A pass:".
  - **off:** no plate, no land flagged, nothing drawn.

## Words for the director to carry

- **How to Play** (the weather's page is the rules lane's; a line on the screen for it): "While you plan, the plate
  under the round's shows this round's weather and next round's, and the region wears it on the map: rain over a
  storm, a brown churn under mud, snow on the high ground. A crossing the storm closes is struck through in red. If the
  weather stops or holds an order, the card where you give it says why."
- **CHANGELOG** (the war lane): the forecast on the table (this round's weather and next round's, under the round's
  plate); the region wears its weather on the chart and on the 3D land (a tint, rain or snow falling, its mark by the
  region's name), and the crossings the storm closes are struck through; a blocked or capped order says why where
  it's given ("Storm: no crossing" on the land card, the mud's words on the order card). Evidence: `test_v28w` 14,
  probe `v28w` 26 facts, the land's frame rate at its lowest quality unchanged with the weather falling.
- **PLAYTEST, what to poke at:** start a war with Weather on (the setup's Rules). Then:
  - Read the plate in round 1. Does the region it names wear it on the map, in 2D and in 3D?
  - Try to attack across a crossing struck through in red, from the land card and by dragging.
  - Attack into mud with more than six. What does the card say?
  - Play into round 2: did the forecast come true?
  - Set the land's quality to its lowest and watch the rain. Does the map stutter?
