# v2.8 rules lane: weather (rules 25)

Alex asked for it by name: "what optional things could we add in to spice up gameplay such as weather?"
Weather is a table rule, off in Standard and every preset, on through Custom (Rules → Weather).

## The rule

Each round one region has weather. You see it while you plan the round, with the next round's forecast,
so it is never a surprise. It reuses what a player already knows; there's no new arithmetic.

- **Storm** over a region: every sea crossing touching it is closed this round. No attack, no surge and no
  regroup march goes across it, either way. A storm falls only where a drawn sea lane touches the region.
- **Mud** in a region: every border into its lands holds six, like a pass: a column of six from each land,
  reserves and surges included. Open ground only: grass, forest, moor, coast and ash.
- **Snow** on a region: no surge (no second wave) goes into its lands this round. Mountains and snowfields
  only, and only in a war with surges.

Which kinds a region can have comes from its `regionTerrain`; the region and the kind are drawn evenly
among those that fit. Desert gets only storms (where the sea touches it).

Rounds: `world.round` is the round being planned, so the sky over an order is this round's. The regroup
phase after a round's battles comes when the world is already on the next round, so it marches under the
coming round's sky (the one shown as "now" in that phase).

## The seam (what the other lanes build on)

`engine/weather.gd`, preloaded as `Weather` (no class_name, like the rest of `engine/`):

| call | answers |
|---|---|
| `Weather.on(map)` | `map.weather and map.rules >= 25` |
| `Weather.at(map, round) -> Array` | `[{"region", "kind"}]`, kind `storm` / `mud` / `snow`; `[]` when off or clear |
| `Weather.closed(map, round, from, to) -> bool` | storm: this border is a sea crossing with an end in a stormed region |
| `Weather.cap(map, round, from, to) -> int` | mud: `map.pass_cap` (6) into a muddy land, 0 = none |
| `Weather.no_surge(map, round, to) -> bool` | snow: no surge into this land |
| `MapLib.column_cap(map, to, round := 0)` | the column into a land, pass and mud together (0 = no cap); **pass the round** |
| `Weather.sea_lane(map, a, b)`, `Weather.lanes_of(map)` | the drawn sea crossings (`maps/art/<id>_art.json` "lanes") |
| `Weather.word(kind)`, `Weather.rule_text(kind)`, `Weather.line(map, w)` | "Storm"; "No crossing by sea touching it this round."; "Snow on the Spine" |
| `Weather.fits(map, region)`, `Weather.regions(map)`, `Weather.kind_in(map, round, region)` | what a region's ground allows; the weather over one region |

The seed rides on the map: `MapDef.weather` (the switch) and `MapDef.weather_seed`. The session sets
`weather_seed = match_seed` (new game and load), `Autoplay.play` sets it per war. `Weather.at` is
`Rng.derive_stream(match_seed, round, "weather")`, so nothing new is serialized: `config["weather"]` is
saved with the game and the seed is the save's `matchSeed`. (Amended from the first proposal,
`at(map, seed, round)`: validation and the AI only have the map and the world, and threading the seed
through them would have touched dozens of signatures.)

On the session (`game/core/session.gd`):

- `weather_on() -> bool`
- `weather_now() -> Array`, `weather_next() -> Array`: `[{"region", "kind", "name"}]` (name: the region's display name)
- `storm_text(from, to)`: why an order across a stormy sea can't be given
- `set_attack`, `set_surge` and `add_move` refuse what the weather forbids, in words; `max_attack` and
  `surge_most` hold to the mud's six.

The report: `Types.EVENT_WEATHER = "Weather"`, the first event of every round when the rule is on:
`{"kind": "Weather", "round": N, "weather": [{"region", "kind"}]}`. It changes no state;
`game/view_events.gd` passes it through and captions it. The weather never stops an order at resolve:
an order it forbids can't be sealed (`Validate.validate_sheet` refuses it), so there is no "stopped" list.

The switch: `weather` in `game/core/rules.gd`, `false` in every preset. Rules remembered from before
v2.8 have no key and still read as their preset (`Rules._unset`). A save from before v2.8 loads with fair skies.

## Gates

Everything sits behind `Weather.on(map)` (rules ≥ 25 and the switch). New games default to rules 25.
A war without weather resolves under 25 exactly as under 24: the 16-war check
(`arena.gd -- map=known24 n=16 seats=general,veteran,recruit,hask deal=draft levee=3 seed=500`) still
gives **c8eb04e0cf68**, and test_v28 plays the Known World and the Ring under 24 and 25 to the same
world every round. Under rules 24 the switch does nothing.

## The AI

The AI never orders what the weather forbids (`engine/ai.gd`): no attack target or source across a
stormy sea, no threat counted across one, columns into mud held to six as into a pass, no surge into
snow or across a storm, no regroup across a storm (`engine/maneuver.gd` `plan` and the in-sheet regroup).
The advisor's plan is the AI's, so it obeys too. Measured: 0 AI sheets repaired by the engine in every
weather war (the arena's `repairs` line, test_v28's whole wars).

## Evidence

ARENA_TABLE

## Files

- New: `engine/weather.gd`, `tests/test_v28.gd`, `docs/v28/rules.md`.
- Changed:
  - `engine/types.gd` (EVENT_WEATHER; MapDef.weather, weather_seed)
  - `engine/map.gd` (column_cap's round)
  - `engine/validate.gd` (packets, surges, regroup)
  - `engine/resolve.gd` (the event; `_column_room` and the surge column take the round)
  - `engine/maneuver.gd` (validate, plan)
  - `engine/ai.gd`
  - `engine/autoplay.gd` (the seed)
  - `game/core/session.gd`
  - `game/core/rules.gd`
  - `game/view_events.gd`
  - `tools/arena.gd` (`weather=`, `wx=`, the repairs line, rules 25 default)
  - `tests/runner.gd` (registration)
  - `tests/test_v27.gd` (a new game plays rules 24 *or later*)

For the other lanes: `game/ui/order_card.gd` calls `MapLib.column_cap(s.map, to_id)` for the pass
note; under mud it needs `s.world.round` as the third argument to say six. The setup screen's Custom card
draws a row per rule, so it gains an eleventh (Weather); it needs checking at 1440×900 with Large text.
