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
| M3 | Balance: every posting played headless with a brain in our seat, medals set from the numbers | **in**, benched on the final rules (11-26: a war for domination keeps v2.6's commanders; Capital war and Secret orders the draft by lot, the grudges and, for a Capital war, the capital named at deployment): every posting in its band, nothing changed (table below). Posting V's words were checked against the capital named at deployment and still hold (they never say how it's chosen) |
| M4 | The advisor's ten briefings as a review batch | **made** (11-26, on Alex's word): 30 takes in his ElevenLabs v4 clone, 5,511 characters, about $0.44 (and the tenth again when its words named Camp Hale: 654 characters, about $0.05), every take 10-15 s and within half a LUFS of his welcome line; batch `review/v27t_briefings` in this worktree. **Picked** by measure: nine, A Third of the Map left as words (below). **Not installed:** this session's permission check refused recording the picks as verdicts on a relayed answer; it waits on Alex's own word |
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
  "met"}]`, for the ceremony to tick off), `"counted"` (written to the Road: true only once `tour.json` has really
  been replaced, as the career's `counted`) and, only when the write was tried and failed, `"unsaved": true` (the
  ending can say the medal wasn't kept; RV-009 F2). `{}` for a war that isn't a posting.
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
| X | **The Marshal's Baton** | Breckenridge and Vail (the map lane's alpine map) | Varek, Ysolde, Imre | Beat the three hard commanders together. |

**I. First Command.** *Seven lands and one road between them, Commander, with Captain Oren at the far end of it.
He charges at whatever he sees first, so let him, and take what he leaves behind.*
Bronze: win the war. Silver: take Captain Oren's capital. Gold: walk into a land he marched out of.

**II. The Open Door.** *Commodore Hask attacks everything and garrisons nothing, and Captain Oren is little
better. Watch where their columns come from, Commander: the land behind each one is left thin, and it is ours
for the walking.*
Bronze: win. Silver: walk into three lands their commanders had marched out of. Gold: make it five, and never be
walked in on more than once. (v2.9.1: the words said "left empty"; what is counted is any land its commander marched
out of that round, a garrison or not, `session.gd` `_tally`.)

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

**X. The Marshal's Baton.** *Varek, Ysolde and Imre at one table, with Camp Hale in the middle of it: the three
best commanders alive, and not one of them gives a second chance. Win this, Commander, and there is nothing left
that we can teach you.*
Fought on Breckenridge and Vail (the map lane's alpine map, named 11-26 for where Alex and his dad ski), even. Camp
Hale is the middle of the board, and on the real ground where the 10th Mountain Division trained for war in the
mountains: hence the last words.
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
- All ten postings play to an end on the final rules (the summit on Breckenridge and Vail, IX with its pact).
- `./scripts/check.sh`: **green** (tool tests, compile 118 scripts, test_match, test_properties, test_v24, test_v27,
  test_v27t, test_view_events).

### Balance (on the final rules, 11-26: rules 24, the claim, the pact; a war for domination keeps v2.6's commanders, a Capital war and Secret orders the draft by lot and the grudges)

Every posting fought many times through the real Session with a brain in our seat: recruit, veteran and general
are the game's Easy, Medium and Hard. The aim: bronze there for the veteran (a decent commander), gold hard for
the general. Seeds 2800 on, n = 30 unless marked. The AI in our seat plays to win, not to the posting's task, so
a task like "hold Highford" or "walk in three times" is a floor: a player who chases it does better. Rerun any
row with `godot --headless --path . --script res://game/tour/trial.gd -- posting=<id> n=30
brains=recruit,veteran,general` (`income=you:1` tries a handicap, `rivals=`, `map=` another set-up).

| Posting | set as | veteran | general | the posting's own measure (all wars, veteran / general) |
|---|---|---|---|---|
| I First Command | Isthmus, Oren | 70% | 70% | silver's capital 17 / 20%; gold's walk-in 20 / 23% |
| II The Open Door | Ring, Hask and Oren | 33% | 50% | three walk-ins 63 / 60%; gold (five, walked in on once at most) 7 / 3% |
| III The Company's Ledger | Wide World, Quill and Oren | 40% | 53% | the Heartlands held at the end 33 / 27%; whole from round 7: 13 / 10% |
| IV The Pass at Highford | fixed start, Hask massed at Lowmeadow | win 20% | win 47% | Highford held at the end 57 / 67%; never lost 50 / 60% |
| V A Crown for the Taking | Known World, Capital War (capitals named at deployment), Quill, Hask, Oren, even (two seed sets, 60 wars) | 25% | 37% | the seed sets: 13 / 30% and 37 / 43%; two capitals taken 20 / 30%. A recruit more for us made it 33 / 32%: no better for the general, so left even |
| VI The Duel | Marches, Ysolde, **+1 recruit a round for us** | 33% | 70% | her capital never ours to lose: 47 / 47%; won early 23 / 43% |
| VII Sealed Orders | Isles, Imre and Quill, Secret Orders, **+1 for us** | 27% | 43% | won by the orders (a claim held) 27 / 27%; the Vane held 20 / 20% |
| VIII A Third of the Map | fixed start, Varek's twenty lands thin, +2 us / -3 him | 30% | 67% | twenty lands at the end 3 / 33%; his capital 7 / 30% |
| IX The Crown Besieged | fixed start, the four in a pact, **+1 for us** | win 20% | win 10% | the Throne held at the end 53 / 37%; never lost 43 / 17%; the whole Crown and the war 20 / 7% |
| X The Marshal's Baton | Breckenridge and Vail, Varek, Ysolde, Imre, even (44 wars) | 23% | 25% | a commander put out by our hand: 16 / 14% (70 / 36% of the wars won); two: 2 / 2%. Medals: silver 14 / 7%, gold 2 / 2% (RV-009 F1: it had counted rivals put out by anyone, 57 / 45%) |

**The last bench (11-26), against the one before it (11-25, when every war had the draft by lot and the
grudges):** nothing left its band, so nothing was changed. The wars for domination (I, II, III, VI, X, and the
fixed starts IV, VIII, IX) are back on v2.6's commanders, and the first bench's numbers came back exactly where
the posting and its map are the same: First Command 70/70, the Open Door 33/50, the Ledger 40/53, Highford's pass
held 57% by the veteran (40% on the draft by lot), the Third 30/67. The Duel 33/70 and Sealed Orders 27/43 as
before. A Crown for the Taking (a Capital war, the capitals now named at deployment) read 13/30 on the usual seeds,
so it was run again on seeds 3100 (37/43): 25/37 over 60 wars, where it was 27/37. The summit on its renamed map
(the lands in another order, which moves the AI's draft) is 23/25 where it was 16/32.

Variants measured and set aside (the rows behind the calls): the Open Door on the Known World 33% (veteran,
three seats), against Hask alone 48%; the Ledger with Quill and Hask 27%, Quill alone 57%; Highford with Hask on a
recruit more 23% and his men doubled 0-8%; A Third of the Map at +3/-3 10%, thin at +3/-4 65%; Sealed Orders with
Imre and Ysolde 25% (before the final AI); the summit on the Wide World (before the final AI) 10-17% / 21-35%, on
the map lane's first draft of the alpine map 44% / 50%.

## Files added (all mine; nothing outside the plan's table)

- `game/tour/tour.gd`, `game/tour/trial.gd`
- `game/ui/tour_screen.gd`, `game/ui/tour_road.gd`, `game/ui/tour_medal.gd`, `game/ui/tour_chart.gd`
- `tests/test_v27t.gd`, `tools/shots/v27t.gd`, `tools/ludo/v27t_content.py`
- `docs/v27/tour.md`

Copied in from the director's `v27`, not mine (as told): `CLAUDE.md`, `docs/V27_PLAN.md`, `tools/probe.gd`,
`tools/first_war.gd`, `scripts/probes.sh`, `scripts/shot.sh`, `engine/**` (the finished rules), `game/core/session.gd`,
`game/core/rules.gd`, `game/view_events.gd`, `maps/**` (Breckenridge and Vail), `tests/test_v24.gd`, `tests/test_v27.gd`,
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
14. **The summit is on Breckenridge and Vail** (`maps/alps23.json`, "The High Passes" while it waited for its name),
    the alpine map, in `v27`: Dad's map for the last war. A posting's place is read from its map, so the page took the
    new name by itself; the fallback, the tests and this note were changed by hand (11-26), and the briefing now
    names Camp Hale, the land in the middle of the board, where the 10th Mountain Division trained.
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

## The briefings batch

**Made on 11-26** (Alex: "go ahead and run it here"): `python tools/ludo/v27t_content.py` made three takes of each
of the ten briefings in the advisor's own ElevenLabs v4 clone (`tools/elevenlabs/cast.json`, kind "clone"), each
loudness-matched to his welcome line (-22.0 LUFS; the takes measure -21.7 to -22.6, 10.4 to 14.6 s), into the review
batch **`review/v27t_briefings`**: 5,511 characters, about $0.44 at v4's $0.08 per 1,000, in 37 s. The key can't read
the account (no `user_read`), so there was no balance check before; the cost is the characters. A worktree has no
`.env.local`: the run read the main checkout's key into its own environment only, never printed or written.

`review/` is gitignored, so the batch is in **this worktree** and doesn't travel with the files. Open it with this
worktree's own table, on a port of its own so it doesn't meet a table already running from the main checkout:
`python tools/review/review.py serve --port 8770 --open` (run from this worktree). Nothing is installed until Alex
accepts a take: the table's "Put accepted in the game" copies it to `assets/voice/advisor/tour_<posting>.mp3` (in the
checkout the table runs from), which the Road plays when a posting's page is opened; carry those mp3s with the lane's
files. `--plan` prices it with no calls; `--regen` re-rolls the rejected, a note steering the words. The briefing's
words are read from `game/tour/tour.gd`, so a reworded briefing needs its line made again (`--regen` after a reject).
Each take's chip in the table now says how it ends (`chip()` in the script, from `tools/ludo/voice_measure.py`):
"falls 3.6 st", and ", lifts on the last word" when its last few voiced frames climb 2 st or more off the low of
the last 350 ms.

### Claude's picks (by measure, not by ear; Alex: "Install Claude's picks, I review after")

By `docs/PROMPTING.md`: the ending falls (the advisor's "satisfied close", never a rising end), the pauses sit at
the commas and full stops, no word swallowed. Measured with `voice_measure.py` (the end against the line, the end
against the 350 ms before, the lift on the last word) and a scratch aligner that places each mark on the speech's
clock and matches it, in order, to the pauses (runs of 70 ms or more, 20 dB under the clip's loud level).

| # | Posting | Pick | Why |
|---|---|---|---|
| I | First Command | take 2 | falls 3.6 st; 0.72 s between the sentences (the three are near twins: 3.5, 3.6, 3.2) |
| II | The Open Door | take 3 | falls 4.0 st and stays down; 0.70 s between the sentences; no pause off a mark (takes 1 and 2 add one, about "attacks everything") |
| III | The Company's Ledger | take 3 | falls 2.5 st (take 1 1.6, take 2 level) |
| IV | The Pass at Highford | take 3 | falls 1.5 st, the most of the three (take 2 ends level); 0.4 s shorter than take 2 but the same speaking time as take 1: its pauses are shorter, no word lost |
| V | A Crown for the Taking | take 3 | all three fall 3 st; the most air between the sentences (0.62 s) |
| VI | The Duel | take 1 | falls 5.9 st cleanly; takes 2 and 3 lift on "ours" |
| VII | Sealed Orders | take 2 | the only one that falls (5.4 st): take 1 rises, take 3 lifts on its last word |
| VIII | A Third of the Map | **none: words alone** | all three fall to -5 or -6 st through "every mile cost" and then lift on "him" (+3.5, +8.1, +3.8 st in its last tenth of a second): the rising end the cast table keeps away from. A redo: three more takes cost about $0.05 |
| IX | The Crown Besieged | take 2 | falls 1.8 st, the most; take 3 lifts on "gates" |
| X | The Marshal's Baton | take 2 (of the new words) | the briefing now names Camp Hale, so its line was made again (11-26: three takes, 654 characters, about $0.05; the old words' takes are kept unlisted in the batch's `.old_words/`). All three pause at every mark and run 14.8 s; take 2 falls the most (4.0 st) and gives the colon after "the middle of it" the most air (0.71 s) |

In the nine picks every pause of a quarter second or more sits on a mark. Every mark has its pause except two
that all three takes run through: "between them, Commander" (I) and "come to us, Commander" (VIII). No take runs
short for its words: the three of a briefing are within 0.4 s, and where a pick is shorter its pauses account for
it. There's no Whisper on the PC (VoiceStudio isn't running), so a slurred word can only be heard.

What every take of a line shares, so only a redo (a note on a reject) could change it: the full stop before the
short last sentence is quick in IX ("Commander. Hold the gates.", about 0.1 s) and X ("a second chance. Win this",
about 0.15 s), and the colon in II ("Commander: the land") and the comma in V ("this war, Commander") get under
0.1 s. PROMPTING's rule 1: an ellipsis is the only mark that adds a pause, and it goes in the line's `speak`, never
its words; a note asking for "more pause before Hold the gates" does that on `--regen`.

**Not installed yet.** Accepting the picks writes verdicts into the batch's `review.json`, which is how its
install step knows what to copy; this session's permission check refused that on an answer relayed by the
director (CLAUDE.md: "Don't make review verdicts for the owner"). Either Alex says so in the tour session ("install
your picks") and it accepts the nine and runs `--install`, or he accepts them in the table himself (port 8770)
and presses "Put accepted in the game". Either way each lands as `assets/voice/advisor/tour_<id>.mp3`; then
`--headless --import` writes their `.import` files, and probe `v27t` checks the Road reads the nine and leaves
the Third silent.

## The outside review, RV-009 (11-26)

Codex's round RV-009 (`docs/reviews/inbox/RV-009-codex.md` in `v27`) and the fresh-eyes pre-walk. Tests for F1 and
F4 were watched failing first (three facts on the old judge), then the judge fixed.

- **F1, the summit's medals counted rivals anyone put out.** "Put one / two of them out" now counts the distinct
  rivals whose "out" fact in the war's story (engine/story.gd: who fell, and who took his last land) says we did it.
  A war without the story can't say, so it counts none. Re-judged on the same 44 wars: put out by our hand 16 / 14%
  of all wars (70 / 36% of the wars won), where the old count gave 57 / 45%. Silver 14 / 7%, gold 2 / 2%: still
  there to earn, gold the Road's rarest, so the medals stand as written.
- **F4, the Ledger's gold for a war won before round 7.** "From the seventh round to the end" now needs round 7
  to have been played. Re-judged on the same 60 wars: unchanged (gold 13 / 10%; none of them was won that soon with
  the Heartlands held), but the medal now means what it says.
- **F2, a save that fails was silent.** `Tour._write` says whether it wrote (1), wasn't asked to (0: a test, a
  probe) or failed (-1: the folder can't be written, the rename failed), and `war_ended` reports `counted` and, on a
  failure, `unsaved`; the file that was there stands. Tested with the Road pointed at a folder that isn't there. The
  career's own writer (career.gd:159) is the record lane's.
- **F3, the ending works out the rank before the Road is written** (game_over.gd, the record lane's). Nothing new
  is needed from Tour: the career reads the Road live, so if the ending calls `Tour.war_ended` first it should take
  `Career.rank()` beforehand for the rank before the war. A `Tour.progress_before(result)` can be added if they'd
  rather.
- **Pre-walk: the sketches.** A sealed posting has no sketch (its page is under seal); the blank ones were open
  postings whose lands are claimed when the war begins (I, II, V, VI, X), plain paper on grey. Each region of the
  ground is now washed in a muted tone of its own (`tour_chart.gd` `TONES`). And every land a briefing names is
  written on the sketch in cream (the prize stays gold): Lowmeadow on Highford's, Camp Hale on the summit's. Probe
  facts for all three; the screenshots looked at.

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
