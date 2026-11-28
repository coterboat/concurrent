# v2.8 tour lane: the Marshal's Road, second round

The tour lane's notes for v2.8 (11-27, the sprint before Alex flies). v2.7's notes are `docs/v27/tour.md`.
Tests `tests/test_v28t.gd`, probe `tools/shots/v28t.gd` (through `scripts/probes.sh v28t`).

## Slice 1: the tutorial counts as First Command

Alex, after walking rc2: "if the player chooses the tutorial, have that count as progress towards The Marshall's
Road so they don't have to repeat the same map they just beat."

The tutorial is First Command's ground (The Isthmus, `knife7`) and its rival (Captain Oren). So a tutorial won is
recorded as First Command.

### What a tutorial earns: the posting's own terms

**The call: score it by the posting's own terms.**
- Bronze is "win the war", silver adds Oren's capital, and gold adds a walk-in.
- They are facts about what the player did, and the ending ticks each one off beside the medal. Ticking off "Walk
  into a land he marched out of ✓" and then handing over bronze would contradict itself on one screen.
- It's what Alex asked for: the player doesn't have to fight the map again. A player who won it plainly still has
  silver and gold to earn in the posting itself, and the page says so.
- On the probe's run the advisor's own plan won the tutorial 6 to 5 on points, with no walk-in and Oren's capital
  untaken: bronze. A player who follows the lessons (round 1 walks into Ridge, round 2 is invited onto Mill) can earn
  gold, which is what the tutorial teaches.

The rules:

| The war | What the Road does |
|---|---|
| The tutorial, won | First Command's medal by its terms, if it's better than the one held. A try and a win are counted. The entry is marked `tutorial`, so the page says where the medal was earned. |
| The tutorial, lost | Nothing at all: no try and nothing written. The player chose to learn, not to take the posting. |
| A tutorial after the posting's own war | It can raise the medal, never lower it, and never rewrite the posting war's rounds. |
| The posting fought after a tutorial medal | At the same medal or better, its own war becomes the record and the `tutorial` mark goes. |
| A tutorial on another map (an old save dealt at random) | Not First Command. |
| A test or probe (the save slot moved aside) | Says what it would earn and writes nothing. This is the v2.7 rule. |

`Tour.posting_of(config)` is the posting a war counts as: `config.tour.posting`, or First Command for the tutorial.
`Tour.tutorial(config)` tells whether a config is the tutorial. `Tour.brief(config)` stays empty for the tutorial, so
its screens show no posting card: the tutorial teaches in its own words.

### A tutorial won before tonight: credited once, as bronze

`Tour.credit_tutorial()` runs when the Road screen opens. If First Command holds no medal and the career's log has a
tutorial won on `knife7`, it gives First Command bronze, marked `tutorial`. The career's log is
`user://career.json`'s `log`, the last 80 wars, and each entry carries `tutorial`, `won`, `map` and `rounds`.

- The Road shows it as it would a war's result: the medal struck, the seal broken. The line under the title reads
  "First Command: Bronze, for the tutorial you won on its ground. Silver and gold are still there to earn."
- It is bronze because that is all the record can tell. The log says the war was won; it doesn't say whether Oren's
  capital fell or a walk-in was made.
- It looks once (`tutorial_credit` in tour.json) and never again. If a war's result is still waiting to be shown,
  that result keeps its place.

### The ending and the Road

- The tutorial's ending asks the Road too: the gate in `game_over.gd` `_road_result` now passes a tutorial.
- A tutorial won puts First Command's medal on the honours shelf and its terms in the posting panel.
- **"On to the Road" comes first** on the ending, ahead of "Now a real war" and "Play the tutorial again". The v2.7
  review put "the real thing" first, and the Road's next posting is a real war that also tells the player what to do
  next. It is offered only when the tutorial earned a medal: a tutorial lost ends as in v2.7. *Director: if the
  first-hour lane wants "Now a real war" kept first, swap the two lines; probe v28t's order fact says which.*
- On the Road, the line under the title says "First Command: Bronze, won in the tutorial. The Road goes on from
  there." First Command's page says "Your best: bronze, earned in the tutorial. Fight the posting itself for a better
  one." With gold it says "Gold, earned in the tutorial. Nothing more to win here."

### Evidence

- **Watched failing first.** The same war on v2.7's `tour.gd` answered `{}` for a tutorial won: nothing counted, so
  "First Command's gold" failed. The new test file doesn't compile there at all, since `posting_of` and
  `credit_tutorial` aren't in it.
- **`test_v28t`: 25 passed, 0 failed.** The real tutorial is played headless (`Tutorial.config`, with the veteran's
  brain in the player's seat). The tests cover:
  - lost, won gold, silver and bronze;
  - the posting's own war taking the record over, and the tutorial never lowering or rewriting it;
  - the fence;
  - the credit: found, once, nothing to credit, already won, fenced.
- **Probe `v28t`: 16 facts, all ok.**
  - The real tutorial, started as the title starts it, is played through the game screen on the advisor's plan and
    won (6 to 5).
  - The ending shows First Command: Bronze with the terms ticked. Its buttons are On to the Road · Now a real war ·
    Play the tutorial again · Service record · Main menu, everything on screen at 1440 and at Large.
  - On to the Road opens the Road: the medal is struck, the Company's Ledger opens, and The Open Door invites.
  - First Command's page says "earned in the tutorial".
  - The credit fact passes, and the player's own Road is untouched.
- The screenshots were looked at: the ending at 1440 and Large, the Road after, the page, and the credit.

### Files

| File | What changed |
|---|---|
| `game/tour/tour.gd` | `TUTORIAL_POSTING`, `posting_of`, `tutorial`, `credit_tutorial`; `judge` reads `posting_of`; `war_ended`'s tutorial rules; the `tutorial` mark in `progress()` and on a result |
| `game/ui/tour_screen.gd` | credit on open; the news line for a tutorial or credited medal; the page's record line |
| `game/ui/game_over.gd` (shared) | two hunks: `way_on()`'s tutorial branch offers "On to the Road" first when `road` has a medal; `_road_result()`'s gate also passes a tutorial |
| `tests/runner.gd` (shared) | two lines: the preload and the section for `test_v28t` |
| `tests/test_v28t.gd`, `tools/shots/v28t.gd`, `docs/v28/tour.md` | new |

The contract is unchanged except for one addition: `Tour.war_ended` and `Tour.progress` may carry `"tutorial": true`.
The career reads `Tour.progress()` live as before, so a tutorial's medal counts toward rank like any posting's. On
the probe's ending, "+12 merit this war" includes it.
