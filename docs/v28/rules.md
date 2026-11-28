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

Run again on v28's own tree after both rules were carried (an export of v28 at 7939f06, everything the other
lanes have added beside the engine): the 16-war Standard check still gives **c8eb04e0cf68**, 0 repairs,
0 violations. (`engine/`, `tools/arena.gd`, `maps/known24.json` and `project.godot` are byte-for-byte
the same in my worktree and on v28.)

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
| The Globe, 40 | on, two regions | 12 | 1 | 9 10 11 10 | 1.8 | 12% | 15.4 | 7 of 39 |

(The Globe was measured on a copy of its first cut on v28, be0f139's `maps/globe47.json` and art; the map
lane's final Globe is a little different. It isn't one of my files.)

What it says: weather is **fair** (seats as even as without it, or more so: the Known World's 32/36/22/30
becomes 33/27/27/33 over 120 wars), it **doesn't change the war's length**, and on **drama it is close to
neutral**: the Known World's lead changes dip (1.8 → 1.5 over 120 wars, within reach of noise) while its wins
from behind and close finishes hold; the Ring and the Globe finish closer with it (11 → 16 and 2 → 8 within
three points); the Wide World is mixed. A clear round in three softens it to almost nothing measurable, so
every round has weather: the point is that it's there to plan around. One region a round on every map;
two regions read no better on the Wide World or the Globe.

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
  the reserves, and where no charge can be called (a melee, mud or snow) they fight All in. (Found on the
  hostile reread after the first handover: it had fallen through to To the last man there.)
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

The arena, the same four seats and seeds as the weather's (Hask fights under the Charge; the general and
the veteran under Officer's judgment; the recruit To the last man). An "upset" is an assault that went
against its opening odds (under 30%). Every row: 0 AI sheets repaired, 0 violations, the same length.

| map, wars | rules | settled by a charge | the charger won | upsets a war | lead changes | won from behind | margin | within 3 | seats |
|---|---|---|---|---|---|---|---|---|---|
| Known World, 120 | Standard | | | 2 | 1.8 | 27% | 7.8 | 35 of 117 | 32 36 22 30 |
| Known World, 120 | the Charge | 21% of assaults | 56% | 3 | 1.6 | 26% | 8.8 | 28 of 119 | 31 34 22 33 |
| Known World, 120 | weather | | | 2 | 1.5 | 26% | 8.2 | 33 of 119 | 33 27 27 33 |
| Known World, 120 | weather and the Charge | 20% | 56% | 2 | 1.6 | 25% | 7.9 | 33 of 119 | 27 34 27 32 |
| Known World, 40 | the Charge at one pip (`cp=1`) | 23% | 80% | 2 | 2.1 | 30% | 9.2 | 9 of 38 | 10 8 7 15 |
| Wide World, 40 | Standard | | | 2 | 2.0 | 25% | 8.0 | 12 of 36 | 5 13 10 12 |
| Wide World, 40 | the Charge | 20% | 61% | 3 | 1.8 | 17% | 9.6 | 8 of 38 | 12 8 13 7 |
| Wide World, 40 | weather and the Charge | 21% | 61% | 3 | 1.6 | 30% | 9.9 | 8 of 37 | 8 10 13 9 |

(The arena prints upsets rounded to a whole number a war.) The two Known World 120-war Charge rows are from after the Charge order's All-in fix (0e6925d); before it they read 27 and 36 close finishes, within noise of these.

What it says:
- **The commanders use it:** about one assault in five is settled by a charge.
- **It's a gamble, not a free win:** at two men a pip the charger wins 56–61%. At one pip (the one-roll
  battle's men + pips) it's 80%, the favourite's sure thing, which is why the pip is worth two.
- **It makes upsets:** from about 2 a war to 3 on both maps (with the weather too on the Wide World), the underdog's swing that was asked for.
- **The length doesn't move.**
- **The seats stay even.**
- **War-level drama, on its own:** lead changes dip and the Known World's close finishes fall (35 → 28
  of ~118). With the weather they're level with the weather alone (33 of 119) and near Standard's (35 of 117).

### The preset answer

No sixth preset with the Charge tonight. Foul Weather stays Standard + weather, and the Charge is in Custom.
- Its battles are livelier (more upsets), but the war-level numbers don't argue for it: alone it costs some
  close finishes, and with the weather it's level.
- A preset picked by name should do what the name says.
- The Charge has had a night of life and no human hand on it yet.

When Alex has played it, the question is whether Foul Weather (or Standard) takes it, measured the same way.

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

## Words for the CHANGELOG and PLAYTEST

- **Weather (rules 25, a table's rule, off in Standard; the Foul Weather preset).** Each round one region has
  weather, shown while you plan with the next round's forecast. A storm closes the sea crossings touching
  it, mud holds every border into it to six like a pass, and snow lets no surge in. It's read from the match
  seed and the round, so nothing new is saved and a war replays as it was played. The AI never orders what
  it forbids. The arena: fair, the same length, near-neutral on drama; the Ring and the Globe finish
  closer with it.
- **The Charge (rules 25, a table's rule, off in every preset).** At a battle call the attacker may charge:
  one throw settles the rest of the battle (men plus twice the die each side, the walls a pip; the winner
  loses half as many as the loser had). Not in a melee, nor into mud or snow. A standing order of its own,
  and All in and Officer's judgment learn it; Hask and Oren love it, Quill never. The arena: one assault in
  five is settled by a charge, the charger wins a little over half, and upsets rise from about 2 a war to 3.
- **What to poke at:**
  - a storm closing the sea you meant to cross, and its forecast the round before;
  - mud's six through a land that isn't a pass;
  - snow refusing a surge;
  - a charge at a fortress (the walls' pip);
  - a charge refused in mud;
  - the officers charging in an unwatched battle under All in;
  - a save with weather and charges loaded and played on.

## For the trip: the draft's last chooser on the Globe

The map lane measured the Globe's last chooser winning 33 of 60 four-seat wars with the AI drafting, near
even when the lands are dealt. That's the known draft fault (v2.7: it lives in how the war opens, not in a
map's ground; renaming a map's lands moved it). A first reading tonight, on v28's final Globe, 60 wars each,
the arena's four seats, Standard, seed 1000:

| the draft's order | wins by place in the draft (first chooser first) | seats |
|---|---|---|
| straight (as played) | 2 8 16 34 | 16 13 13 18 |
| snake (`snake=1`) | 5 6 13 36 | 12 12 19 17 |

So **the snake draft doesn't fix it.** The seats are even (the brains rotate through them) but the order is
everything: the first chooser wins 2 or 5 of 60 and the last 34 or 36. A snake changes who picks when after
the first round, and the edge survives it. That points at the first round itself: in Standard **your first
claim is your capital**, so the last chooser founds his after seeing everyone else's, away from them, and the
first chooser's capital is the one everybody drafts around. What I'd try first, in order, each as an arena
switch on the same seeds before any rule:

1. **Capitals named at deployment in every war, not by the first claim.** It's what fixed the Ring's
   last-chooser edge in a Capital war in v2.7 (21 29 24 46 by place in the draft became 25 29 32 34), and it's
   the one change aimed at what the snake reading points to. The code exists (`Victory.deploy_capital`,
   the Capital war's deployment); the switch would open it to every war.
2. **The AI's draft variety** (`Ai._varied`, `draft_var`), which already evens the chairs in the new ways to
   win. Standard keeps v2.6's draft because turning it on cost close finishes (28.0% → 21.8%), so it comes
   second, and only with the closeness measured beside it.
3. Snake draft: measured tonight. It doesn't help on its own; it might with #1.

Each is a rules-gated change to how a war opens, so it needs rules 26 and the usual tests on both sides. A
player can always choose "Dealt at random", which is near even on the Globe.

## The outside review, RV-012 (the engine slice at ce79a3f): one medium finding, two halves

1. **"Reserves refill a muddy border's column past six": by design, rejected.** Mud is "six at a time, like a
   pass", and a pass has held six at a time since v1.7. `Resolve._column_room` is `col × roads in − the
   column's survivors`, so reserves top a thinned column back up to six, never past it. `test_v17.gd`
   pins it ("reserves storming a pass top the column up to six, never past it", 60 battles); test_v28's mud
   test pins mud's own (a full column of six has no room).
2. **"Two packets of six from one land into one pass or muddy land both validate": real, older than v2.8, fixed
   behind rules 25.** `_validate_packets` checked each packet against the column alone and totalled the men
   by their land, not by their border.
   - **Before:** under rules 21 to 24 such a sheet resolves as a melee of two fronts, two columns of six
     from one land, twelve men across one border.
   - **The fix (rules 25):** the men ordered across one border, all packets together, may not exceed the
     column ("only 6 can storm ironford at once from elmspire, all orders together"). Rules 24 and under
     validate exactly as before.
   - **The tests,** watched failing first (`_one_border`):
     - a pass on the Marches: 6 + 6 refused under 25, still accepted under 24, 3 + 3 accepted;
     - a muddy land: 6 + 6 refused, 2 + 4 accepted, both packets accepted on firm ground.
   - **Nobody but a hand-made sheet writes one.**
     - The session keeps one order a border (`set_attack` updates the packet `packet_index(from, to)` finds).
     - The AI writes one packet per target and land it sends from (`packets()`; `_commit` marks the target
       taken). Its scripted sheets now keep the first of a border named twice (`Ai.staged`); neither Road
       script nor the tutorial names one twice.
     - The monkey bot sends once from each land.
     - test_v28's four whole weather wars assert that no AI sheet has two packets on one border.
   - **No saved war changes:** none is kept in the repo's `wars/` or this PC's `user://wars` yet, every one
     kept is rules 24 or older anyway, and the six saves on this PC (rules 23 to 25) have no such sheet.
   - **Standard's 16-war check** is still c8eb04e0cf68.
