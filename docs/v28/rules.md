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

The switch: `weather` in `game/core/rules.gd`, `false` in every preset but Foul Weather (below). Rules remembered from before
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

The arena: four seats (general, veteran, recruit, Hask), lands claimed in turn, levée 3, seed 1000, the
same seeds with weather off and on. The off rows are rules 25 without weather; the Known World's 120 is
v2.7's own fingerprint, **9f7f539724eb**, unchanged. Every weather row: 0 AI sheets repaired, 0 violations.

| map, wars | weather | median length | won early | seats (red blue green gold) | lead changes | won from behind | margin | within 3 |
|---|---|---|---|---|---|---|---|---|
| Known World, 120 | off | 8 | 3 | 32 36 22 30 | 1.8 | 27% | 7.8 | 35 of 117 |
| Known World, 120 | on | 8 | 1 | 33 27 27 33 | 1.5 | 26% | 8.2 | 33 of 119 |
| Known World, 120 | on, a clear round in three | 8 | 3 | 31 32 21 36 | 1.7 | 27% | 7.4 | 38 of 117 |
| Wide World, 40 | off | 10 | 4 | 5 13 10 12 | 2.0 | 25% | 8.0 | 12 of 36 |
| Wide World, 40 | on | 10 | 2 | 9 8 10 13 | 1.6 | 35% | 10.8 | 9 of 38 |
| Wide World, 40 | on, two regions | 10 | 1 | 9 8 13 10 | 2.1 | 22% | 9.6 | 12 of 39 |
| The Ring, 40 | off | 10 | 1 | 8 10 10 12 | 2.4 | 27% | 9.5 | 11 of 39 |
| The Ring, 40 | on | 10 | 0 | 9 10 10 11 | 2.1 | 32% | 8.3 | 16 of 40 |
| The Globe, 40 | off | 12 | 1 | 14 9 10 7 | 1.9 | 12% | 20.8 | 2 of 39 |
| The Globe, 40 | on | 12 | 5 | 9 13 10 8 | 2.2 | 12% | 15.4 | 8 of 35 |

(The Globe was measured on a copy of v28's `maps/globe47.json` and its art; it isn't one of my files.)

What it says: weather is **fair** (seats as even as without it, or more so: the Known World's 32/36/22/30
becomes 33/27/27/33 over 120 wars), it **doesn't change the war's length**, and on **drama it is close to
neutral**: the Known World's lead changes dip (1.8 → 1.5 over 120 wars, within reach of noise) while its wins
from behind and close finishes hold; the Ring and the Globe finish closer with it (11 → 16 and 2 → 8 within
three points); the Wide World is mixed. A clear round in three softens it to almost nothing measurable, so
every round has weather: the point is that it's there to plan around. One region a round on every map;
two regions on the Wide World read no better.

### The preset

**Foul Weather** ("Foul Weather — the full war, in storms, mud and snow"): Standard's war with the weather,
nothing else. One click for a table that wants it, rather than the Custom card. The setup screen names a
preset it has no sentence for from the words after its name's dash, so it needs nothing from the shell;
the shell may give it a sentence of its own.

## The Charge (rules 25, the table's rule "charge")

Alex: "how can we make combat feel more engaging". The first-hour lane named the missing decision: every
exchange is three steady volleys, so a battle's only choice is whether to keep paying. The Charge is a
call, not a system: the one-roll battle's throw, at a battle call.

### The rule

- **Who, when:** the attacker, at a battle call: after an exchange of three volleys, never before the first,
  the moment Press on / Reserves / Fall back are offered.
- **The throw:** each side adds its men to **twice its die** (a pip is worth two men). Walls (a fortress or a
  capital, `MapLib.defender_bonus`) add a pip to the defenders, as they add a man to the firing line. Every
  defender counts, the dug-in garrison too. An even throw is thrown again.
- **After:** the winner loses half as many men as the loser had (rounded down) and keeps at least one, the
  one-roll battle's rule. The battle is over.
- **Fortune** can't throw a charge again, but its luck (the outcome against its odds) goes into the battle's
  luck, so Fortune's ledger counts it like any fight's.
- **Not offered:**
  - in a melee of fronts, a border clash, spoils or a scramble (one column, one land);
  - in a war with one-roll battles (they already are one throw);
  - into a land under mud or snow (the bayonets bog down: `Weather.no_charge`).
  - Into a pass it is (the column is already six).
- **Why twice the die:** with men + one pip (the one-roll battle) a charge is the favourite's free win and the
  underdog's hopeless one; at two a pip it's a real call both ways. 5 against 7 charges at 32% (fought out
  with the firing line, 22%): the underdog's swing. 8 against 4 charges at 81% (fought out, 95%), but keeps
  two or three more men: the favourite's risk.

### The standing orders

- A new one, **Charge** (`Combat.STANCE_CHARGE = "charge"`): "Fix bayonets: your officers charge at the first
  call where a charge has one chance in three or better, and never fall back." While waiting they throw in
  the reserves.
- With the rule on the old ones learn it:
  - **All in** charges once its reserves are in, when the charge is the better chance;
  - **Officer's judgment** charges when it's clearly better (ten points, and one in four at least);
  - **Fall back if it turns** and **To the last man** never charge.
- With the rule off every order calls exactly what it always did (test_v28 checks every order on 144 pairs).
- `Combat.stances_for(map)`: the four, plus the Charge where it's played (the order card's list).
- **The commanders:** Hask and Oren fight under the Charge where it's played (a `"charge"` lean, read only
  when the rule is on); Ysolde's All in charges on the odds; Quill (careful) never.

### The seam

| where | what |
|---|---|
| `Combat.CALL_CHARGE` | `"c"`, recorded in `sheet.calls[key]` like the other calls; a recorded `"c"` where none may be called is a press |
| `Combat.charge_on(map)` | the rule, rules ≥ 25, volley battles |
| `Combat.charge_rate(a, d, d_bonus)`, `Combat.charge_throw(a, d, rng, d_bonus)` | the odds; the throw |
| `Combat.CHARGE_PIP` | static, 2 (the arena's `cp=`) |
| `Combat.charge_of(event)` | the charge that settled an Invasion, or {} |
| `event["charge"]` (Invasion) | `{at, call: "c", a, d, da, db, pip, fort (pips), w, left, rethrown, by, carried}`, only when a charge settled it; the same dict is the last of `event["calls"]`; not in `rolls` |
| `session.pending["charge"]`, `["chargeOdds"]`, `["fort"]` | the plate: may the attacker charge now, at what odds |
| `session.answer(Combat.CALL_CHARGE)` | the call; `officer_call()` and `pending["officer"]` can be `"c"` |
| `session.charge_on()` | whether the war plays with it |
| `rules.gd` `charge` | `[[false, "Volleys only"], [true, "Bayonet charges"]]`, off in every preset; `summary()` says "charges" |

### Its evidence

(The arena, on and off on the same seeds, and the preset question: in the next handover.)

## Files

- New: `engine/weather.gd`, `tests/test_v28.gd`, `docs/v28/rules.md`.
- Changed:
  - `engine/types.gd` (EVENT_WEATHER; MapDef.weather, weather_seed, charge)
  - `engine/map.gd` (column_cap's round)
  - `engine/validate.gd` (packets, surges, regroup)
  - `engine/resolve.gd` (the weather event; the round into `_column_room` and the surge column; the charge)
  - `engine/combat.gd` (the Charge: call, stance, odds, throw, doctrine)
  - `engine/maneuver.gd` (validate, plan)
  - `engine/ai.gd` (the weather; the tempers)
  - `engine/autoplay.gd` (the seed)
  - `game/core/session.gd`
  - `game/core/rules.gd` (weather, charge, Foul Weather)
  - `game/view_events.gd` (the weather's caption)
  - `tools/arena.gd` (`weather=`, `wx=`, `charge=`, `cp=`, the repairs and charges lines, rules 25 default)
  - `tests/runner.gd` (registration, slice 1)
  - `tests/test_v27.gd` (a new game plays rules 24 *or later*, slice 1)

For the other lanes:
- `game/ui/order_card.gd` calls `MapLib.column_cap(s.map, to_id)` for the pass note; under mud it needs
  `s.world.round` as the third argument to say six.
- The setup screen's Custom card draws a row per rule, so it now has twelve (Weather and Charge).
