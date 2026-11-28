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

## Slice 2: the Far Postings, the Road's second leg

Alex asked: "how else can we continue to expand upon the Marshall's Road and progression in general?" The answer here
is a second leg of five postings, XI to XV, each teaching something the first ten don't.

### The shape

- **Kept apart from the Road.** `POSTINGS` and `progress()` are still the first ten. `baton()` is still "the ten
  won", so the record's `road()`, `finished` and the last rank are exactly as they were (test_v28t checks it).
  - The leg is `LEG2`, with `leg2()` (the postings this build has), `leg2_progress()`, `leg2_open(prog)`,
    `leg2_open_ids(prog, prog2)`, `leg2_next(...)` and `leg2_done(prog2)`.
  - `number_of(id)` gives I to X on the Road and XI on along the leg. `leg_of(id)` is 1, 2 or 0.
- **When it opens.** Once **five** of the Road's ten are won, any five. Then two stand open at a time, as on the
  Road. Five, not the baton: the summit wins about a quarter of its wars, and Alex wants more to play now, not after
  the hardest war on the Road.
- **A posting that isn't in the build isn't on the leg** (`present`: its map file, and its rule when it names one
  with `needs_rule`). The Ocean Road needs the map lane's Globe and the rules lane's weather. Without either, the leg
  is the first four and whole, with no "not in this build" card.
- **A war there comes back to its own sheet.** The result carries `"leg": 2`. The war that wins the fifth posting
  of the Road carries `"leg2_opened": true`, and the war that wins the last of the leg carries `"leg2_done": true`.
  The Road's line says each.
- **The screen.** A tab beside Back, "The Far Postings ›" and "‹ The Road", turns the sheet. The far sheet is its
  own shorter road up the page, ending at a gold star, "The far frontier", dim until every far posting is won.
  Sealed, it says what breaks the seals: "once 5 postings of the Road are won (4 so far)".

### The postings

| | Posting | Ground | Rivals | What it teaches | Bronze · Silver · Gold |
|---|---|---|---|---|---|
| XI | **The Quarrel** | The Known World, Capital war, fixed start | Hask, Imre | Two rivals who hate each other more than you. Round 1 is staged: each strikes the other's border land, so the feud is lit before we have struck anyone. In a Capital war their planning leans on their grudges (rules 24). | Win · take no land of theirs before round 4 (`patient`) · win before the last round |
| XII | **The Treaty** | The Known World | Quill, Ysolde | One hand tied: a treaty with Quill, whatever he does to us. | Win · take not one of Quill's lands (`spared`) · take the Viceroy's capital too |
| XIII | **The Crown Retaken** | The Marches, fixed start, +2 recruits a round for us | Varek | A comeback: Queensholt, the south's crown, is his when the war opens, and the court has fled to Southhaven. | Hold Queensholt at the end · never lose Southhaven · win too |
| XIV | **The Long Retreat** | The Wide World, fixed start, 6 rounds, Varek and Hask sworn together | Varek, Hask | A defence against the clock: half the world thinly held. A medal for what is kept, not for the war. | Still hold Highcourt · keep a whole region · thirteen lands or more |
| XV | **The Ocean Road** | The Globe, weather on | Imre, Quill, Hask | Oceans as doors (the islands), and storms that shut them. | Win · lands in five of the seven regions (`spread`) · hold the Sandwich Islands from round 8 to the end (`land_from`; the door Alex named) |

Four new conditions. The first two read the war's story like v2.7's `out`:
- `patient n`: no land taken from a rival commander before round n. A neutral land doesn't count.
- `spared ai`: never a land taken from that commander.
- `spread n`: lands held in n regions at the end.
- `land_from land n`: a land held at the end of every round from round n, which must have been played. It is
  `region_from`'s rule for one land.

These ask for different play, not faster play: hold back, keep a promise, keep the court alive, choose what to give
up, spread across oceans.

### Balance (the bench, `game/tour/trial.gd`, an AI in our seat, 11-27)

| Posting | The veteran's brain | The general's brain | Notes |
|---|---|---|---|
| XI The Quarrel | won 63% (n=30) | won 53% | Only we or Hask ever won: the staged blows break Imre. Silver and gold read 0% because the brain never holds back; a player who waits is the posting. Gold was "both crowns", 0–6%, and impossible by design because a Capital war ends once two crowns are held a round. It is now "win before the last round". |
| XII The Treaty | won 33% | won 40% | Spare Quill reads 0% for the same reason: the brain attacks everyone. With gold, the Viceroy's capital fell in 80% of the wars won. |
| XIII The Crown Retaken | won 30%, a medal in 40%, gold 20% (n=20) | won 60%, gold 55% (n=20) | First drawn, 3% and 17%: Varek ended it in five rounds. Re-armed (our six lands 4–5 men, his Queensholt 4, Olivespire 2) with +2 recruits a round for us. +3/−2 made it 85%, too easy. |
| XIV The Long Retreat | Highcourt kept 40%, 13 lands 27% (all 30 wars) | 47%, 27% | Gold was 10 lands, 47%: as often as bronze. Thirteen puts it at about a quarter. |
| XV The Ocean Road | on the final Globe (48 lands, Prussia in): won 45%, bronze 10%, silver 25%, gold 10% (n=20) | won 20%, gold 10% (n=20) | A four-commander war; n=20 is ±20 points. On the first Globe (47 lands) it was 25% and 10%, and every war won took all three medals. The gold, the Sandwich Islands from round 8, now separates them: it held in 22% of the veteran's wins and half the general's. The islands still join New Spain, the Oregon Country, Japan and the Philippines, and the briefing names no bonus. |

Noise at n=30 is about ±9 points. The medals that ask for restraint (the Quarrel's patience, the Treaty's promise) are
the posting's point, and no brain on the bench plays that way. They are judgment calls for Alex's walk.

### Evidence

- **Watched failing first.** The leg's tests on slice 1's `tour.gd` don't compile: no `LEG2`, `leg2()`, `leg_of`,
  `leg2_open` and so on.
- **`test_v28t`: 48 passed, 0 failed** on v28's weather engine, with the map lane's globe47 copied in. Slice 2's tests
  cover:
  - the leg's shape, every fixed start whole, the numbers XI to XV, and `present`;
  - the Quarrel's staged round written on the right seats;
  - the seals: four won, five won (any five), one won there, all won;
  - the conditions: patient, spared, land_from, spread;
  - the fifth posting of the Road saying `leg2_opened`, and a war there keeping its medal there while the Road still
    counts five;
  - the record's `road()` still the ten;
  - the leg done saying so;
  - every far posting's war played to its end headless and judged as itself, the Quarrel's round 1 with its blow
    between the two.
- **`test_v27t` still 76 passed, 0 failed.** check.sh is green: compile, tool tests, match, properties, v27, v28,
  v28t, view_events.
- **Probe `v28t`: 29 facts** (slice 1's 16 and slice 2's 13).
  - The tab is there, and the far sheet is sealed with its words.
  - With five won, the Quarrel's page and its sketch show three realms and three crowns.
  - Every far posting's page holds on four screens (1440, Large, the 1366 laptop at Large, 1080p at 150%), with the
    sheet's postings apart and at least 44 px.
  - Take begins the Quarrel as a Capital war with its staged round.
  - Back from a war there, the Road opens on the far sheet, the medal struck and the next seal broken.
- **Probe `v27t`: 35 facts**, still all ok with the tab in the Road's header.
- The screenshots were looked at: the far sheet sealed and open at 1440, the laptop, and the page.

### Files (slice 2)

| File | What changed |
|---|---|
| `game/tour/tour.gd` | `LEG2` (five postings), `LEG2_OPENS`, `LEG2_NAME`, `NUMERALS`; `posting`, `leg_of`, `leg2`, `present`, `postings_of`, `index_of`, `number_of`, `numeral` to XV; a staged round's sheets written by who stages them (`scenario_of`); `leg2_progress`, `leg2_open`, `leg2_open_ids`, `leg2_next`, `leg2_done`, `medals_in`; `patient`, `spared`, `spread`, `land_from`; `war_ended` on the posting's own leg (`leg`, `leg2_opened`, `leg2_done`); `brief`'s number |
| `game/ui/tour_road.gd` | the sheet for either leg (`leg`, `road_prog`, `SPOTS2`, the far frontier, the station's own number) |
| `game/ui/tour_screen.gd` | the tab and `show_leg`; the screen reads the shown leg's progress, opens on the far sheet when its war was there, the words for a sealed leg, `leg2_opened` and `leg2_done`; "weather" in a posting's facts |
| `tests/test_v28t.gd`, `tools/shots/v28t.gd`, `docs/v28/tour.md` | slice 2's facts and notes |
| `tools/ludo/v28t_content.py` | new: the far briefings' batch (made by the voices lane for this lane) |

**For testing only, not this lane's:** v28's weather files (`engine/*`, `rules.gd`, `session.gd`, `setup_screen.gd`,
`view_events.gd`, `test_v27`, `test_v28`, `arena.gd`, `v27s`, `v28s`, `docs/v28/rules.md` and `shell.md`) and the map
lane's Globe from v28 be0f139 (`maps/`, `tools/mapgen`, `game/board`, `game/world3d`). They are copied into this worktree so the leg is tested on the
engine and the map it will ship with.

### The record lane (the seam): agreed 11-27 at about 19:40, built and on v28 (16075ce)

**The second leg feeds the career: merit, plus one decoration.**
- **Merit.** `Career.road()` adds the Far Postings' medals at MERIT_ROAD's rates (each posting at its best, read
  from `Tour.leg2_progress()`) to the Road's merit, and reports them separately as `"far"`. So `merit_of()` and
  `rank()` count them, while "done" and "postings" stay the Road's ten and "(n of 10 postings)" doesn't move.
- **A decoration, "The Far Postings"** (the 30th), once, for every one of them won. It is earned at the war's end
  when `Tour.leg2_done(Tour.leg2_progress())` is true. It is worth 2 merit like any decoration, sits in the case and
  is pinned on the ending, which is the moment the ending marks. The ending doesn't use the result's `leg`,
  `leg2_opened` or `leg2_done` tonight.
- **The last rank** still asks for the Road's end: `finished` is `Tour.baton(Tour.progress())`, the first ten.
- **The tutorial.** Nothing is needed from the record lane: its config carries no `config["tour"]`, the ending's
  gate lets it through, and `Tour.posting_of(config)` names it First Command. The career log's `"posting"` stays ""
  for it (nothing on screen reads it, and the war list already says "(the tutorial)").
- **The contract the record lane builds on:** `leg2_progress()`, the same shape as `progress()`, and
  `leg2_done(prog2)`. A name or shape change needs telling them first.

### Open

- **The five far briefings are voiced into a review batch**, `review/v28t_far_briefings`.
  - The voices lane made it for this lane with `tools/ludo/v28t_content.py`, which is `v27t_content.py` limited to
    LEG2 plus a `SPEAK` map for direction: "..." before the verdict in the Quarrel and the Long Retreat, the words on
    screen unchanged.
  - Three takes each in the advisor's ElevenLabs clone, loudness-matched: 15 takes, about $0.21.
  - Nothing is installed and no verdict is given. As for the Road's own nine, the install waits on Alex's word.
  - The voices lane's picks, as advice in the chips: quarrel t3, treaty t1, crown_retaken t1, long_retreat t2 (t3
    falls further; listen to both), ocean_road t3.
  - The voices lane's read against PROMPTING.md: no word needs changing. Two optional changes, both kept as they
    are so the takes match the screen:
    - the Treaty's verbless "Not one of his lands" could read "We take not one of his lands";
    - "every ocean a door" was heard as "adore" in 2 of 3 takes, but take 3 is clean.
  - The batch sits in this worktree's `review/` (gitignored), beside `v27t_briefings`. Copy both to whichever
    checkout Alex reviews in.
- The Road's own nine briefing picks (v2.7) still wait on Alex's line in this session.
- The Ocean Road appears once the Globe is in the build. Weather is already in.
