# v2.7, the tour lane: The Marshal's Road

Handoff note, kept current. Worktree `.claude/worktrees/v27-tour-5c3935`, branch `claude/v27-tour-5c3935`.
Nothing committed. Test file for the director to register in `tests/runner.gd`: **`tests/test_v27t.gd`**
(`run(report, tree)`). Probe: **`v27t`**.

## Milestones

| | What | State |
|---|---|---|
| M1 | The ladder (ten postings), progress and medals (`game/tour/tour.gd`, contract 3b), the Road's screen, test and probe | **in** (carried into `v27`) |
| M2 | The postings on the seam: three fixed starts (Highford, A Third of the Map, The Crown Besieged) | **in**: they play on the rules lane's M1 and are balanced |
| M2b | A Crown for the Taking (Capital War), Sealed Orders (Secret Orders) | **in**: balanced on the final rules |
| M3 | Balance: every posting played headless with a brain in our seat, medals set from the numbers | **in**, on the final rules (table below) |
| M4 | The advisor's ten briefings as a review batch | script written and priced (`--plan`: 5,370 characters, about $0.43); the director said run it, but this session's permission check refused the run (it reads the ElevenLabs key from the main checkout's `.env.local`): **to be run from a checkout that has `.env.local`** (below) |
| + | Each posting's sketch map on its page (`game/ui/tour_chart.gd`) | **in** |

## What's built

**The ladder** (`game/tour/tour.gd`, static, no autoload). Ten postings, I to X, over all six maps, climbing
from Captain Oren alone to Varek, Ysolde and Imre at one table. Each has a name, a place, a picture (one of the
game's own icons), a two-sentence briefing in the advisor's voice, a one-line task, and three medals whose terms
build on one another (silver asks bronze's and its own; gold all three). A posting is a config for
`main.start_game()` (contract 1): the player in the red seat, its commanders after, the Standard table, and
`config["tour"] = {"posting": id}`. No fixed seed: every try is a new war. A fixed start is written compactly
in the ladder (`"hold": {"you": {land: [men, dug in]}, "hask": {...}, "neutral": {...}}`, capitals and handicap by
who holds them) and `Tour.scenario_of` turns it into contract 1's shape with the seats' ids.

**What a posting needs.** `needs: "start"` opens when the session has the seam (`Tour.seam()`: `scenario()` and
`outcome()`); `needs: "capitals" | "orders"` when the engine has the ways to win too (`Tour.ways()`:
`engine/victory.gd` with `capital_war` and `orders_war`). A posting that isn't there yet says "Not in this build
yet" on its seal and is never started. The summit moves to the alpine map when one of `Tour.SUMMIT_MAPS` exists.

**Progress** in `user://tour.json`, written whole (a `.part` beside it, then renamed, as the save is), and
**only when the save slot is the player's own** (`Tour.writes()`: `Session.SAVE_PATH` untouched, or a test has
pointed `Tour.PATH` at its own file). A file cut short or full of nonsense reads as what's sound in it. Each
posting keeps its best medal, the fewest rounds that medal was earned in, its tries and its wins (wars won). A war
is counted once (by `war_id`): asked again, `war_ended` gives the same answer.

**Seals.** Every posting won is open, and so are the first **two** not yet won: nobody is walled in by one war,
and a posting can be passed over (it stays open, and the Road points back to it). The baton is every posting won.

**The Road** (`game/ui/tour_screen.gd`, `tour_road.gd`, `tour_medal.gd`, `tour_chart.gd`). A campaign sheet on the
war table: parchment, a ruled border, the compass rose, and a road in three legs winding up to the marshal's
baton. The road travelled is a staff officer's red dashes; the road ahead is faint dots. A posting not yet earned
lies under the game's wax seal; an open one shows its picture; one won wears its medal at its shoulder. The next
posting to fight is ringed in a slow gold pulse. Hover one for its task and what you've won there.

On the right, the dispatch: posting number and place, name, task, who waits there (portraits, their names in
their colours on the map, Easy/Medium/Hard), the advisor's briefing beside his portrait, the war in a line (map,
seats, rounds, rules, "the lands already held", a handicap in words: "two more recruits a round for us, three
fewer for Varek"), the three medals with the ones held lit, your record there, a **sketch map**, and the seal ("Take the
posting", "Fight it again", "Under seal", "Not in this build yet"). The sketch is the map's own land shapes
(from its data image), each land washed in its holder's colour as the war opens, the sea and borders in ink, the
land or region the medals ask for outlined in gold and named, a crown on each capital; an ordinary posting's
sketch is the bare ground with its prize picked out. It steps aside where a page has no room (Large text on a
small laptop). A sealed posting can be clicked: name, task, and that its orders are sealed. Keys: arrows walk the
Road, Enter takes the posting, Esc goes back.

**Coming back from a war.** The ending calls `Tour.war_ended(session)`; it keeps the medal and leaves the result
for the Road (`Tour.fresh()`). The Road then opens as it stood before the war, with the war's news under the
title ("First Command: Gold, in 5 rounds. The seal is broken on The Company's Ledger."), and a beat later the
medal is struck into its place (it drops in large and settles, with a flash and Fortune's chime), the seal on the
posting it opened cracks and falls away in two halves (with the seal's sound), and the next posting is chosen and
starts to pulse. The news is shown once (`Tour.seen()`). A war lost says so plainly and leaves the posting open.
The war that wins the last posting hands over the baton (it lights, rays turn behind it, the fanfare).

**The bench** (`game/tour/trial.gd`): any posting fought many times through the real Session with a brain in our
seat; the medals counted, and how often each condition held in the wars won and in all of them; `rivals=`,
`map=`, `length=` try a posting another way. It never touches the player's save, wars or Road.

## Contract 3b as built

- `Tour.POSTINGS`: the ladder in order, `[{"id", "name", "place", "map", "rivals", "brief", "task", "terms", …}]`;
  `Tour.POSTINGS.size()` is the Road's length.
- `Tour.progress() -> {id: {"medal", "rounds", "tries", "wins"}}`, every posting present (contract 3b's shape, plus
  `tries` and `wins`).
- `Tour.war_ended(session) -> {"posting", "name", "medal", "was", "next"}` as the plan says, plus `"best"` (held
  now), `"won"` (**the war itself**: Highford and the Crown give a medal in a war lost), `"rounds"`, `"opened"`
  (postings whose seals this war broke), `"baton"` (this war finished the Road), `"terms"` (`[{"medal", "text",
  "met"}]`, for the ceremony to tick off). `{}` for a war that isn't a posting.
- Also: `Tour.medals(prog)`, `Tour.baton(prog)`, `Tour.open_ids(prog)`, `Tour.next_id(prog, after)`,
  `Tour.config_for(id, name, face)`, `Tour.brief(config)` (the posting a war is, for the pause menu or an objective
  card: number, name, task, briefing, the medals' words), `Tour.judge(session)`, `Tour.fresh()`/`seen()`,
  `Tour.playable(p)`, `Tour.seam()`, `Tour.ways()`.

## The ten postings (for Alex to read)

The medals build: silver asks bronze's terms and its own, gold all three.

| | Posting | Where | Against | Task |
|---|---|---|---|---|
| I | **First Command** | The Isthmus | Captain Oren | Win your first war. |
| II | **The Open Door** | The Ring | Commodore Hask, Captain Oren | Punish the walk-in. |
| III | **The Company's Ledger** | The Wide World | Governor Quill, Captain Oren | Keep a region to the end. |
| IV | **The Pass at Highford** | The Marches, the lands already held | Commodore Hask, massed opposite the pass | Hold a pass against the odds. |
| V | **A Crown for the Taking** | The Known World, a Capital war | Quill, Hask, Oren | Win a Capital war. |
| VI | **The Duel** | The Marches | Viceroy Ysolde | Beat a hard commander, one against one. |
| VII | **Sealed Orders** | The Thousand Isles, Secret orders | Admiral Imre, Governor Quill | Carry out secret orders. |
| VIII | **A Third of the Map** | The Wide World, the lands already held | Grand Marshal Varek, holding twenty lands to our ten | Win a war begun from behind. |
| IX | **The Crown Besieged** | The Ring, the lands already held | Ysolde, Imre, Hask, Quill, sworn together | Outlast a coalition. |
| X | **The Marshal's Baton** | The High Passes (the map lane's alpine map) | Varek, Ysolde, Imre | Beat the three hard commanders together. |

**I. First Command.** *Seven lands and one road between them, Commander, with Captain Oren at the far end of it.
He charges at whatever he sees first, so let him, and take what he leaves behind.*
Bronze: win the war. Silver: take Captain Oren's capital. Gold: walk into a land he marched out of.

**II. The Open Door.** *Commodore Hask attacks everything and garrisons nothing, and Captain Oren is little
better. Watch where their columns come from, Commander: the land behind each one stands empty, and it is ours
for the walking.*
Bronze: win. Silver: walk into three lands left empty. Gold: make it five, and never be walked in on more than
once.

**III. The Company's Ledger.** *Governor Quill has come for the Heartlands, and he has counted what they pay to
the last coin. Take them before he does, and be holding them on the day the war ends.*
Bronze: win. Silver: hold the Heartlands when it ends. Gold: hold them whole from the seventh round to the end.

**IV. The Pass at Highford.** *Highford is a pass: six men abreast and no more, however many stand behind them.
The Commodore has massed his army at Lowmeadow across from it, and he has no patience at all, so hold the pass
and let him break on it.*
We hold the south (nine lands), Hask the north, with seven men at Lowmeadow facing the pass.
Bronze: hold Highford when the war ends (won or lost). Silver: never lose it, not for a single round. Gold: win
the war as well.

**V. A Crown for the Taking.** *Nobody will count lands in this war, Commander: it goes to whoever holds the
capitals. Guard our own as if it were the only land we had, and go and fetch two more.*
A Capital War on the Known World (kept off the Ring, where the rules lane found a Capital War favours one seat).
Bronze: win. Silver: take two capitals with your own hand. Gold: win it before the last round.

**VI. The Duel.** *Viceroy Ysolde holds what she takes, and throws in every reserve to keep it. There is no
third army to hide behind on the Marches, Commander: it is her crown or ours.*
A recruit a round more for us (the page says so).
Bronze: win. Silver: never lose our own capital. Gold: win it before the last round.

**VII. Sealed Orders.** *The War Office has sent our orders under seal, and the Admiral and the Governor have
theirs. Carry ours out before they carry out their own, and give neither of them cause to guess what ours say.*
A recruit a round more for us. Our order is dealt by lot, as theirs are; carrying it out is a claim, held a round.
Bronze: win. Silver: win it by our orders: carry them out, and hold them a round. Gold: hold Great Vane when it
ends.

**VIII. A Third of the Map.** *The Grand Marshal holds two lands in every three, and his line is long and thinly
held. Ours is short and the reserves come to us, Commander, so make him come to us, and make every mile cost
him.*
We hold Duneveil, the Sunward Isles and Ambergate (ten lands, our men massed on a four-land front); Varek the
other twenty, thinly. Two more recruits a round for us, three fewer for him.
Bronze: win. Silver: end it holding twenty lands: the map turned round. Gold: take his capital.

**IX. The Crown Besieged.** *We hold the Crown, and four commanders have sworn to take it from us before they
turn on one another. Every road to the Throne goes through a gate, Commander. Hold the gates.*
We hold the Crown and its five gates (eleven lands, the Throne our capital); each of the four holds the rest of
an outer realm (three lands), sworn together (a pact: they leave one another be while we stand); the fifth
realm, the Windmoor, is neutral. A recruit a round more for us.
Bronze: still hold The Throne when the war ends (won or lost). Silver: never lose it, not for a single round.
Gold: win the war with the whole Crown in hand.

**X. The Marshal's Baton.** *Varek, Ysolde and Imre at one table: the three best commanders alive, and not one of
them gives a second chance. Win this, Commander, and there is nothing left that we can teach you.*
Fought on the High Passes, even.
Bronze: win. Silver: put one of them out of the war. Gold: put two of them out.

## Evidence

- `tests/test_v27t.gd` under `tools/test_one.gd`, on the finished rules lane's files from `v27`: **69 passed, 0 failed**, no
  `SCRIPT ERROR`: the ladder's shape, every config and fixed start (every land held once, crowns on their own
  land, seats by id, the pact and handicap on the right seats), unlocking, each condition against its fact,
  progress kept/raised/never lowered, counted once, a medal earned in a war lost (Highford), a file cut short, the
  fences, and every playable posting's war to its end headless (two of them also played without the posting's
  name on the config: the same hashes, round for round).
- Probe `v27t`: **32 facts, 0 FAIL**, 26 screenshots, looked at: a Road not yet begun, half walked, after a war
  won (the medal struck, the seal breaking), after a war lost, walked to the baton, and the pages with their
  sketches (Highford's held lands, the Ledger's Heartlands, the Third's twenty lands); at 1440×900, 1440 Large
  (1252×783), a 1366×768 laptop at Large and 1080p at 150%. Every posting at least 119 px on the sheet (laptop),
  none over another; every posting's page (forty) inside the dispatch with its button whole.
- All ten postings play to an end on the final rules (the summit on the High Passes, IX with its pact).
- `./scripts/check.sh`: **green** (tool tests, compile 118 scripts, test_match, test_properties, test_v24, test_v27,
  test_v27t, test_view_events).

### Balance (on the final rules: rules 24, the claim, the pact, the AI's grudges)

Every posting fought many times through the real Session with a brain in our seat: recruit, veteran and general
are the game's Easy, Medium and Hard. The aim: bronze there for the veteran (a decent commander), gold hard for
the general. Seeds 2800 on, n = 30 unless marked. The AI in our seat plays to win, not to the posting's task, so
a task like "hold Highford" or "walk in three times" is a floor: a player who chases it does better. Rerun any
row with `godot --headless --path . --script res://game/tour/trial.gd -- posting=<id> n=30
brains=recruit,veteran,general` (`income=you:1` tries a handicap, `rivals=`, `map=` another set-up).

| Posting | set as | veteran | general | the posting's own measure (all wars, veteran / general) |
|---|---|---|---|---|
| I First Command | Isthmus, Oren | 70% | 67% | silver's capital 17 / 20%; gold's walk-in 23 / 27% (recruit: 60% win) |
| II The Open Door | Ring, Hask and Oren | 37% | 43% | three walk-ins 73 / 63%; gold (five, walked in on once at most) 13 / 3% |
| III The Company's Ledger | Wide World, Quill and Oren | 40% | 60% | the Heartlands held at the end 17 / 37%; whole from round 7: 7 / 20% |
| IV The Pass at Highford | fixed start, Hask massed at Lowmeadow | win 17% | win 50% | Highford held at the end 40 / 70%; never lost 30 / 67% |
| V A Crown for the Taking | Known World, Capital War, Quill, Hask, Oren | 27% | 37% | medals: veteran 13 / 10 / 3%, general 23 / 0 / 13% (recruit: 20% win) |
| VI The Duel | Marches, Ysolde, **+1 recruit a round for us** | 33% | 67% | even it was 10-23% / 47-53% |
| VII Sealed Orders | Isles, Imre and Quill, Secret Orders, **+1 for us** | 30% | 47% | won by the orders (a claim held) 17 / 33%; even it was 20 / 37% (recruit 10%) |
| VIII A Third of the Map | fixed start, Varek's twenty lands thin, +2 us / -3 him | 37% | 63% | twenty lands at the end 7 / 37%; his capital 10 / 27% |
| IX The Crown Besieged | fixed start, the four in a pact, **+1 for us** (n=20) | win 15% | win 10% | the Throne held at the end 60 / 30%; never lost 45 / 15%. In the pact and even: 40 / 20% held, 10 / 0% won; at +2: 65 / 55% held, 40 / 35% won |
| X The Marshal's Baton | High Passes, Varek, Ysolde, Imre, even (two seed sets, 44 wars) | 16% | 32% | a commander put out: half the wars; two put out: veteran 2%, general 5%. A recruit more for us made it 36% / 34% |

The others barely moved when the AI changed (the same seeds, before and after: First Command 70/70 to 70/67,
the Open Door 33/50 to 37/43, the Ledger 40/53 to 40/60, the Duel 33/70 to 33/67, the Third 30/67 to 37/63);
Highford's veteran holds the pass less often (57% to 40%), the general's as often (67 to 70%).

Variants measured and set aside (the rows behind the calls): the Open Door on the Known World 33% (veteran,
three seats), against Hask alone 48%; the Ledger with Quill and Hask 27%, Quill alone 57%; Highford with Hask on a
recruit more 23% and his men doubled 0-8%; A Third of the Map at +3/-3 10%, thin at +3/-4 65%; Sealed Orders with
Imre and Ysolde 25% (before the final AI); the summit on the Wide World (before the final AI) 10-17% / 21-35%, on
the map lane's draft of the High Passes 44% / 50%.

## Files added (all mine; nothing outside the plan's table)

- `game/tour/tour.gd`, `game/tour/trial.gd`
- `game/ui/tour_screen.gd`, `game/ui/tour_road.gd`, `game/ui/tour_medal.gd`, `game/ui/tour_chart.gd`
- `tests/test_v27t.gd`, `tools/shots/v27t.gd`, `tools/ludo/v27t_content.py`
- `docs/v27/tour.md`

Copied in from the director's `v27`, not mine (as told): `CLAUDE.md`, `docs/V27_PLAN.md`, `tools/probe.gd`,
`tools/first_war.gd`, `scripts/probes.sh`, `scripts/shot.sh`, `engine/**` (the finished rules), `game/core/session.gd`,
`game/core/rules.gd`, `game/view_events.gd`, `maps/**` (the High Passes), `tests/test_v24.gd`, `tests/test_v27.gd`,
`tools/shots/v24b.gd`. `tests/runner.gd` is left at HEAD here: the
director's preloads the record and voices lanes' tests, which aren't in this worktree.

## Calls made

1. **Two postings open at a time**, and a posting may be passed over. The brief asked for it; it also means a
   posting that waits on a later piece of the build never blocks the Road.
2. **The medals build on one another** (gold asks all three), so a medal always means more than the one below it,
   and the dispatch can say "And: …".
3. **The best medal is kept**, never lowered; a faster war at the same medal is kept as the record.
4. **Every medal term was set from the bench**: wherever a silver or gold held in nearly every war won, it was
   replaced, so each medal is a step (First Command's "hold The Gate" held in 100% of wins; the Ledger's "leave
   Quill without a region", the Duel's "take her capital", the Third's "more than half the map" likewise).
5. **First Command is the Isthmus against Oren**, like the tutorial: the first real command after the lesson,
   five rounds, a first medal and a first seal broken inside half an hour. Its gold is the walk-in the tutorial
   teaches.
6. **The Open Door is on the Ring, not the Known World**: with Hask and Oren the Known World gave the veteran
   brain 33% (par for three seats), the Ring 45%, with walk-ins in nearly every war won. A duel against Hask
   alone would have made half the Road one-on-ones.
7. **The Ledger is Quill and Oren** (with Hask it was 27%).
8. **Highford's odds are where his army stands, not more recruits**: one recruit a round more for Hask snowballed
   (the veteran brain won 3% to 23% across the variants tried); seven men massed at Lowmeadow tells the story and
   plays fair. The words say "massed his army at Lowmeadow", not "twice our numbers".
9. **A Third of the Map's handicap is two recruits more for us and three fewer for Varek**, with his twenty lands
   thinly held; without it the general's brain lost every war by round 5. The facts line says the handicap.
10. **Highford and The Crown Besieged give bronze without a win**: holding the pass, or the Throne, is the task.
11. **A posting's picture is one of the game's own icons**; the medals and the sketch are drawn in code. The Road
    needs no new art.
12. **No fixed seed.** Every try is a new war; the medals are what's fixed.
13. **The advisor speaks a briefing only when its voice is installed** (`assets/voice/advisor/tour_<id>.mp3`); the
    words stand alone until Alex accepts a take. The batch reuses the voices lane's `tools/elevenlabs/el.py` and
    the advisor's clone in `cast.json` (imported, not edited).
14. **The summit is on the High Passes** (`maps/alps23.json`), the alpine map, now in `v27`: Dad's map for the last
    war. A posting's place is read from its map, so the map's final name (waiting on Alex) carries over by itself.
15. **The Duel gives us a recruit a round more.** Even, a decent commander (the veteran's brain) won 10-23%
    against Ysolde while a good one won half: the steepest step on the Road for the player it's for. With it,
    33-47% and 70%. Ysolde stays the rival: she's alone nowhere else on the Road.
17. **On the final rules two more postings give us a recruit a round** (the page says so in words): the AI now
    chases its order and the crowns, blocks a revealed claim and keeps its pacts, and Sealed Orders fell to 20%
    for the veteran's brain and The Crown Besieged to a 10% win (0% for the general's). With it: 30%, and 15% won
    with the Throne held 60%. A bigger one overshot (the Crown at +2: 40% won, too easy a gold). The summit stays
    even: over two seed sets it's 16% / 32%, the hardest bronze on the Road, as it should be (at +1: 36% / 34%).
18. **The Capital War posting stays on the Known World**: the rules lane found a Capital War on the Ring favours one
    seat (36% to 16% over 120 wars).
16. **Gold asks for something you can chase, not luck**: the Open Door's "never walked in on" became "not more than
    once" (0 of 30 for the general's brain before); the Ledger's became "whole from the seventh round" (it held
    whenever silver did as "twenty lands"); the Capital war's "never lose our own" held in 89-100% of wins, so it
    asks for the war won before the last round.

## What I need from other lanes

- **Shell:** the title's door: `main.show_tour()` swapping in `res://game/ui/tour_screen.gd` (`var main`; it leaves
  by `main.show_title()`). It reads the player's name and face from `Settings.last_setup`, and starts a war
  through `main.new_war(...)` then `main.start_game(cfg)`. The How to Play page below.
- **Record:** the ending calls `Tour.war_ended(session)` once when `session.config` has `"tour"`, shows the medal,
  ticks off `result["terms"]`, and offers "Back to the Road" (`main.show_tour()`). `result["won"]` is the war
  itself: when it's false and `result["medal"]` isn't empty (Highford, the Crown), lead with the medal.
- **War / shell:** `Tour.brief(session.config)` gives the posting's task and medals' words, for an objective card
  or the pause menu, if either wants to remind a player what the posting asks.
- **Rules:** nothing: the seam, both ways to win and the pact are all in, and every posting is balanced on them.

## The briefings batch: how to run it

From a checkout with the ElevenLabs key in its `.env.local` (the main checkout has it; a worktree doesn't), once
these files are there: `python tools/ludo/v27t_content.py` (`python3` on the Mac). It makes three takes of each of
the ten briefings in the advisor's own ElevenLabs v4 clone (`tools/elevenlabs/cast.json`, kind "clone"), each
loudness-matched to his welcome line, into the review batch **`review/v27t_briefings`** (5,370 characters, about
$0.43 at v4's $0.08 per 1,000). Resumable. Nothing is installed until Alex accepts a take: the table's "Put
accepted in the game" copies it to `assets/voice/advisor/tour_<posting>.mp3`, which the Road plays when a
posting's page is opened. `--plan` prices it with no calls; `--regen` re-rolls the rejected, a note steering the
words.

## What to poke at

- Win the first posting and come back to the Road: the medal should strike, the third posting's seal break, the
  second posting start to pulse, and the news be there once.
- Play Highford: hold the pass and lose the war; the ending should still give the medal, and the Road keep it.
- Click a sealed posting; walk the Road with the arrow keys; Esc back to the title.
- The sketches: Highford (the Marches split, the pass in gold), A Third of the Map (Varek's twenty lands), The
  Crown Besieged (the Crown and its gates).
- Large text on a laptop: the dispatch for The Crown Besieged (four commanders) is the longest page; its sketch
  steps aside there.

## Words for the CHANGELOG (the director's)

> **The Marshal's Road** (the title's new door; `game/tour/`, `game/ui/tour_*.gd`). Ten postings between wars,
> each a war with a briefing, a task and three medals, from a first command against Captain Oren to Varek, Ysolde
> and Imre at one table: a walk-in to punish, a region to keep, a pass to hold, a Capital war, a duel, secret
> orders, a war begun from a third of the map, a coalition to outlast. Bronze for doing what a posting asks;
> silver and gold ask more on top, and the best is kept. Winning a posting breaks the next seal on the Road; two
> stay open at a time. All ten won is the marshal's baton (and the service record's last rank). Three postings
> open on a fixed start (the rules lane's seam). **No rule change**: a posting is a war's config, and the engine
> never reads `config["tour"]` (a posting's war plays to the same hashes with and without it, tested). Progress is
> kept in `user://tour.json`, written only for the player's own wars. Every posting was balanced by playing it
> headless with an AI in the player's seat (the tour lane's note has the tables).

## Words for How to Play (the shell's page)

> **The Marshal's Road.** Between wars there is the Road: ten postings, each a war with a task of its own, from a
> first command against Captain Oren to Varek, Ysolde and Imre at one table.
>
> Each posting has three medals. Bronze is for doing what it asks; silver and gold ask more on top, and the best
> you've earned is kept. Win a posting and the next seal on the Road breaks. Two are always open, so a posting
> that beats you can wait. Win all ten and the marshal's baton is yours.

## Words for PLAYTEST.md (the director's)

> - **The Marshal's Road** (the title's new door). Ten postings with briefings and medals; progress in
>   `user://tour.json`. **Poke:** `./scripts/probes.sh v27t` (a Road not yet begun, half walked, after a war won
>   and lost, walked to the baton, at four window sizes). Take posting I from the Road and finish it: the ending
>   should give the medal, and back on the Road the medal strikes and the third posting's seal breaks.
> - **The postings on a fixed start** (IV, VIII, IX) open on round 1's recruits with the lands already held.
>   **Poke:** `godot --headless --path . --script res://game/tour/trial.gd -- posting=highford n=10 brains=veteran`
>   plays one posting ten times with an AI in the player's seat and prints its medals.
