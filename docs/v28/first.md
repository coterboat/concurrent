# v2.8, the first lane: the feel of a battle

Alex, on v2.7's rc2: "how can we make combat feel more engaging, both in terms of gameplay and visual/audio ui/ux?"
This lane's half is the battlefield (`battle_theater.gd`) and the cards. The rule for the night: picture and sound
only, and the average battle no longer than it was.

## Slice 1: every exchange lands

A battle's exchange now has three beats, and each scales with the stakes:

- **Anticipation.** A throw that can end the battle (a side has no more men than the volleys about to be fired) holds
  its breath. The field dims a touch while the dice are in the air, and a drum rolls under them (`roll_deciding`, new;
  the old `drumroll` when it's missing). It doesn't stack on the theater's own ONE MAN LEFT drum.
- **Impact.** Each man who falls is a hit you feel:
  - the field shakes and a warm flash goes over it;
  - smoke drifts up, and the throw's volley is layered by the men in it (`FeelRules.layers`: a skirmish is its muskets
    alone, a company's has a far volley under it, a brigade's a cannon too, an army's the big gun and the drum);
  - the count of the side that lost the man pops, and the "−1" is written bigger;
  - the killing blow hits hardest (and with a drum at high stakes).
- **Aftermath.** The smoke drifts off. The end is heard from the player's side: his men cheer when they win, as before.
  When they lose they groan (`groan`, new), and the enemy's cheer carries from across the field, 10 dB further off. A
  capital taken on the field has its sting (`capital_sting`, new; a cannon and drum without it), the hardest shake and
  a long fire-lit flash. The report's bell (`capital_fall`) still tolls after the battle closes.
- **A line nearly spent wavers** (`FeelRules.spent`: a quarter of what it brought, one man for a small garrison, five
  at most for a great army). Its count trembles and goes pale, and on the painted field its men sway on their feet.

**The stakes** (`FeelRules.stakes`) are counted from three things:

- the men at risk: the smaller side, twice over. So 3 against 2 is next to nothing, 25 against 20 a great deal, and
  20 against 3 a mop-up.
- whether the throw can end the battle: +0.3.
- whether a capital hangs on it: +0.25. A capital's deciding throw is 1, the full treatment.

Under 0.12 a throw neither shakes nor flashes. Three against two's deciding throw shakes about 3 px at most.

**Motion.** Films set to *Cutscenes and living paintings* shake in full (16 px at most). *Living paintings only* (the
probes' setting) shakes at 60%. *Still paintings* shakes, flashes, dims and drifts nothing; the sounds and the
numbers' colour stay.

**Length.** Nothing waits. Every beat rides on a timer the battle already had, so Space and Escape are as instant as
they were.

**Outcomes.** None move. The feel's two files name no session, world, engine or dice stream, and its shake and smoke
throw their own dice (tests check both).

## Slice 2: the sky over a battle, and the weather on the cards

**The sky.** A battle fought under the round's weather (the rules lane's rules 25, `engine/weather.gd`) looks it:

- a storm drives slanting rain under a dark blue-grey sky, with lightning now and then and a far rumble;
- mud is a steady rain under a brown sky;
- snow drifts down under a pale one.

Still paintings keeps the sky's colour, and nothing falls. The sky clears with the battle.

The theater asks `kind_in(map, view.round, region_of(map, land))`, where the view is the world as these fights
began, so its round is the round being fought. It asks only of a map with `weather` on, and loads the file rather
than preloading it, so main and every war without weather never ask.

**The cards** (my files, the war lane's seam, placed by the war lane by agreement):

- `land_card.gd`: `WeatherFacts.dress_attack` on the Attack chip ("Storm: no crossing", mud's cap first in its
  tooltip).
- `order_card.gd`: `WeatherFacts.cap_line` in place of "A pass", and `surge_line` for the surge held by mud.

I touch neither card in v2.8, so the war lane's hunks apply to main's as they are. `weather_facts.gd` names no
autoload, so preloading it from the cards is safe for the full runner.

**Barks.** None in the ordinary exchange: a voiced bark holds an auto-rolled battle up to three seconds
(`_roll_exchange` waits on a line), which is the one thing the night's rule forbids. The Charge has its barks (wave 2,
below), timed inside its run-in so they hold nothing.

### Files

| File | What |
|---|---|
| `game/ui/feel_rules.gd` | new: the rules (stakes, deciding, spent, strength by Films, layers, shake, flash, heard). Names no autoload, so the tests load it |
| `game/ui/battle_feel.gd` | new: plays them over the field: the dim, the smoke, the flash, the shake (the land's camera through `diorama.shake`), the pops, the wavers, the sounds |
| `game/ui/battle_theater.gd` | hooks, each marked v2.8: the feel built over the field; the ground bled 20 px past the edges, so a shaken field never shows the map; `begin` when a battle opens, `settle` when it closes or is skipped; the stakes and anticipation in `_next_throw`; volley, impact, pop and wavers in `_settle_pair`; `_float_at` bigger by the stakes; the decisive throw's impact; the sting at a capital taken; the end heard from his side in `_finish_engagement`, `_finish_melee` and `_finish_scramble` |
| `game/ui/battle_field.gd` | `waver(ai, on)`: the painted line sways (cleared at `setup`) |
| (slice 2) `battle_feel.gd` `sky(kind)`, `battle_theater.gd` `_weather_at(land)` | the sky over a battle (above) |
| `tests/test_v28f.gd` | new, 24 checks |
| `tests/runner.gd` | shared: two lines (the preload under V27fTest's, and its section after V27fTest's run) |
| `tools/shots/v28f.gd` | new probe (facts below) |
| `tools/ludo/v28f_content.py` | new: the three sounds, generated into review batch `v28f_sounds` |
| `assets/audio/sfx/groan.mp3`, `roll_deciding.mp3`, `capital_sting.mp3` | new, Claude's picks (below); none replaces a sound |

### The sounds (review batch `v28f_sounds`)

Generated with Ludo, two takes each, **18 credits** (3,994.7 before, 3,976.7 after). Take A of each is installed as
Claude's pick. Each was picked by its loudness envelope, not by ear:

- the groan that holds about 0.6 s and falls away;
- the louder of two near-identical rolls;
- the sting with the harder attack (peak 0.68 against 0.48).

They're in the review table for Alex to accept or reject (`--install` puts his verdicts in, and a rejected one comes
out, back to the fallback).

### Evidence

- `test_v28f`: 24/24 (with the feel's "waits on nothing": no await, no touch of the battle's state or clock).
- `check.sh`: ok (tool tests, compile, test_v27, test_v28f, match, properties, view_events). With the rules lane's
  engine borrowed for wave 2, it is green with v28's `test_v27` (109/109); main's `test_v27` expects rules 24 for a new
  game, and v28 starts them on 25.
- Probes `v23` ok, 69 facts, and `calls` ok, 7, with the feel in.
- Probe `v28f`: ok, **43 facts**, on v28's own tree (940c7d8, with this lane's final four files over it). The first
  green run was 22 facts. What it checked:
  - **Live battle** (Dad's 15 at the Gate's 9):
    - 21 hits;
    - the drum before the deciding throw (`roll_deciding` heard);
    - the killing blow at stakes 0.88, the battle's top;
    - the field shook 5.8 px of the 9.6 allowed under Living paintings, and a hit flashes (0.17);
    - counts popped on 18 of 21 hits;
    - 24 men gave 2 layers (`far_volley` heard);
    - "Dad took the Gate, his men cheer";
    - a spent line wavered.
  - **Length:** the same log, played off and on alternately.
    - The same battle off its log isn't the same length twice. The dice's flights draw from `randf()`, whose draws
      shift with every frame-timed sound, and each wait ends on a frame, so other programs on the machine add to it.
    - So the fact is the medians of four runs each, the feel's within the spread the battle has without it.
    - Over the night's runs, 15 or more a side: **28.95 s with the feel against 28.88 s without**.
    - Single runs read 28.58 against 29.03 (off spread 0.42 s), and 27.97 against 29.84 (off spread 4.70 s, the
      machine busy).
    - The structural proof is the test: the feel waits on nothing.
  - **Capital replay** (the Gate made Varek's capital): the deciding throw at stakes 1.00; `capital_sting` heard;
    shook 9.1 px against the plain battle's 5.8.
  - **Still paintings:** moved 0.0 px, flash 0, dim 0.
  - **Escape mid-fight:** closed in 16 frames (the fade), the field at rest.
  - **The sky:** storm 140 drops, snow 90 flakes, each with its colour; under Still paintings, colour only; cleared
    with the battle; a war without weather asks none.
  - **A war without weather** fights under a clear sky: no rain, no snow, no tint, as before.
  - **On the land** (the players' default): every hit that shakes reaches the land's own camera (21 of 21), and the
    flash lies over the land.
  - **The Charge** (wave 2):
    - a war without it never offers it, and a war with it is on rules 25;
    - the standing orders list "Charge";
    - at the call, the plate reads "⚔ Charge · unlikely 19% (C)", the order card's word and number, beside "long shot,
      11% · with the reserves: 39% · charge: unlikely, 19%", and C calls it: CHARGE! across the field, the rule
      under the bar the charge's;
    - the drum comes before the throw, which lands 3.04 s in (the run-in 1.3 s);
    - one throw settles it as the engine recorded: 6 + 2×1 against 10 + 2×5, so the Gate holds with 7 left;
    - the round replays to the same world with `["c"]` on Dad's sheet;
    - a charge off the log plays the same moment.
  - **A Foul Weather war with the Charge on** (everything on one screen):
    - seed 40: mud in Southshore, Dad from the Gate at Docks;
    - the war lane's forecast plate says "Mud in Southshore, every border into it holds six";
    - the battle is fought under the mud's rain, asked of `engine/weather.gd` (70 falling);
    - the Charge is not offered into mud;
    - the sky closes with the battle.

## Wave 2: the Charge, its call and its moment

This is decision 1 below, taken up by the director for wave 2. The engine is the rules lane's (rules 25, the table's
`charge`; `Combat.CALL_CHARGE`, `charge_rate`, `charge_of`, `pending["charge"]` and `["chargeOdds"]`), the words the
voices lane's, the How to Play page and the setup row the shell's. This lane has the call and the moment.

- **The call.**
  - The battle plate offers **⚔ Charge · unlikely 19% (C)** beside Reserves and Fall back, whenever the engine says
    this side may charge (`pending["charge"]`). The word and number are the order card's (`OddsSaid`), from
    `pending["chargeOdds"]`.
  - The odds line adds "charge: unlikely, 19%" to pressing on's.
  - The tooltip says the rule: men + twice the die, the walls a pip, the winner short half as many as the loser had,
    and pressing on's odds for comparison.
  - The advisor offers it once a war (`advisor.charge_offer`) the first time it is the player's to call. The battle
    is already waiting on him, so the line holds nothing.
- **The moment.** A charge is the battle's last word: told after any other call at its index, it settles the battle.
  - **Run-in.** 1.3 s (`RUN_IN`): CHARGE! across the field, the line goes in (the field's charge, its hoofs or
    hurrah), and the feel's drum rolls up. A charge is always the top of the feel's scale (stakes 1).
  - **The bark.** Our side's is `advisor.charge` (urgent: his own click cuts in). A rival's is its own `<voice>.charge`
    (Hask, Oren, Varek). The others go in to the drum alone.
  - **The throw.** One pair of dice at the drum's peak.
  - **The plaque.** Each side's men plus twice its die, the defender's walls as pips: `d + 2×(db + fort)`. An even
    throw is noted when the record says it was thrown again.
  - **The result.** The loser's men all fall and the winner loses his share (both written, popped), with bayonet steel
    and the killing blow's full impact. The battle then ends through `_finish_engagement` as any battle does, so the
    board and the report need nothing new.
- **Off the log.** A charge the officers made (the stance "Charge", or Bold and Judgment where the charge is the better
  chance), or a rival's, plays the same moment from `event["charge"]`.
- **Standing orders.** The order card's stance list is `Combat.stances_for(map)`: "Charge" appears where the table
  plays it.
- **Length.** A charge settles every exchange after it in one throw (the run-in plus one throw, about 3 s), so it can
  only shorten a battle.

**Files.**
- Mine: `game/ui/battle_theater.gd` (`_btn_charge`, the C key, the plate's lines, `_charge`, `_charge_throw`,
  `_charge_land`, the charge's place in `_show_calls`) and `game/ui/order_card.gd`.
  - The card is built on v28's copy at 3bade3a, which has the war lane's weather lines.
  - Its hunks are the stance loop on `Combat.stances_for` and `s.world.round` on the pass note's two `column_cap`
    calls (the rules lane's flag).
- Built against copies of the rules lane's engine; not mine, never to carry: `engine/ai.gd`, `autoplay.gd`,
  `combat.gd`, `maneuver.gd`, `map.gd`, `resolve.gd`, `types.gd`, `validate.gd`, `weather.gd`, `game/core/rules.gd`,
  `game/core/session.gd`, `game/view_events.gd`, and v28's `tests/test_v27.gd` (main's expects rules 24 for a new game).

## The three decisions the battlefield lacks (for Alex to choose; nothing built)

The battlefield offers four calls today:

- **Press on**;
- **Reserves**, the men still at home;
- **Fall back**;
- **Fortune**, to throw an exchange again.

There are also the standing orders the officers follow when nobody is watching. What it lacks, in order of how much
play I think each buys:

**1. The charge: a gamble the player calls.**
- Today every exchange is three steady volleys, so a battle's only decision is whether to keep paying.
- A Charge call would settle the rest of the battle in one throw with bayonets (men + pips, as the decisive style).
  The underdog gets a real swing; the favourite closes fast and risks it.
- The engine already has the decisive throw (`MODE_DECISIVE`), so this is a call, not a system.
- The arena measures it: upsets, length, and how often the AI should charge.
- Rules-gated (25); a standing order "charge when behind" makes it work unwatched.

**2. The defender's withdrawal.**
- Today a defender only watches, and calls Fortune.
- *Give ground* would leave the land before the first volley. The garrison marches to a friendly neighbour, and the
  attacker walks in.
- It trades the land for the men: a counter-attack next round, or a garrison saved from a hopeless fight.
- It is the one decision Dad's side never gets when he's attacked, and the one that makes being attacked something
  he plays.
- Rules-gated; the AI needs a rule for when (a fortress never, a lost cause yes).

**3. Pursuit or hold, when a column falls back.**
- Today a retreat is free once called.
- With pursuit, the winner would choose: *Pursue* fires one more volley at the retreating column (it can cost the
  pursuer a man too), or *Hold*, which keeps his men fresh.
- That gives falling back a price and gives the winner a decision at the moment of victory.
- The cost is small and it's a moment (the cavalry's hoofs, the field emptying).
- The arena sees it in how often falling back saves an army.
- Rules-gated; the officers' standing order picks for the AI and for auto-roll.

## For PLAYTEST.md (the director folds it in)

**v2.8, the battlefield's feel.** Picture and sound only: no outcome moves. The things to poke at:

- **Escalation.** Fight a big battle and a small one. Three against two should stay light. The throw that can end a
  battle dims the field and rolls a drum, and the killing blow hits hardest. A capital's last stand shakes the most
  and has its sting.
- **Losing.** Lose one: your men groan, and the enemy's cheer sounds far off.
- **A spent line.** Watch a side's count tremble and its soldiers sway as it nearly breaks.
- **Settings.** Set Films to *Still paintings*: nothing may shake, flash, dim or fall from the sky, and the sounds stay.
  Space and Escape must be as instant as before.
- **Weather.** With weather on, a battle in a storm, in mud or in snow shows it on the field.
- **Length.** Time a few battles: they must not be longer than v2.7's.
- **On the bot's box.** The shake rides on frames; a slow box should shake less smoothly, never longer.

**v2.8, the Charge (with the rules lane's table rule "charge").** Turn on *Bayonet charges* in the setup's Rules.
- At a battle's call, the plate offers **⚔ Charge: N%** beside pressing on's odds.
- Take it when you're behind and when you're ahead, and see whether the odds it quotes hold up over a few wars.
- Check the moment: CHARGE!, the line goes in under a drum, the advisor's bark, then one throw. The plaque should read
  men + twice the die each, the walls a pip.
- Check the ending: the board and the report should agree with the plaque.
- With "If it turns: Charge" on an order, your officers should charge when you aren't watching, and the battle shows
  you their charge.
- It must never be offered in a melee, into mud or snow, or in a war with one-roll battles.
