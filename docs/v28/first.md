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

### Files

| File | What |
|---|---|
| `game/ui/feel_rules.gd` | new: the rules (stakes, deciding, spent, strength by Films, layers, shake, flash, heard). Names no autoload, so the tests load it |
| `game/ui/battle_feel.gd` | new: plays them over the field: the dim, the smoke, the flash, the shake (the land's camera through `diorama.shake`), the pops, the wavers, the sounds |
| `game/ui/battle_theater.gd` | hooks, each marked v2.8: the feel built over the field; the ground bled 20 px past the edges, so a shaken field never shows the map; `begin` when a battle opens, `settle` when it closes or is skipped; the stakes and anticipation in `_next_throw`; volley, impact, pop and wavers in `_settle_pair`; `_float_at` bigger by the stakes; the decisive throw's impact; the sting at a capital taken; the end heard from his side in `_finish_engagement`, `_finish_melee` and `_finish_scramble` |
| `game/ui/battle_field.gd` | `waver(ai, on)`: the painted line sways (cleared at `setup`) |
| `tests/test_v28f.gd` | new, 23 checks |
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

- `test_v28f`: 23/23.
- `check.sh`: (filled in at the hand-over).
- Probe `v28f`: (filled in when green).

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
