# Cloud run 12-22: the finish lane (branch `claude/concurrent-finish-1222`)

## Pictures, before and after (newest first; `docs/v210/pictures/`, before on the left)

| Pair | What changed | Still wrong in the after |
|---|---|---|
| `26_ten_plates_side_by_side.jpg` | the same throw told: each pair's two totals to be read | the totals are small, and "beats" is left to the size and the colour |
| `25_the_last_round_counts_crowns.jpg` | a Capital war's last round: the plate says its rule and who has the most (it asked for a third crown, to hold for a round there wasn't) | the big numbers on the bar are still points |
| `24_ten_tags_on_the_rail.jpg` | five armies on one land: each of the ten pairs' tags whole, in two rows | they are named by where they marched from, not by commander; the dice themselves are crowded |
| `23_pips_above_the_plates.jpg` | the first battle that rolls on its own: the line beside the chips, so the plates no longer rise over the dice | the plates still hide the dice's lowest edge |
| `22_nobody_inside_the_wall.jpg` | at a dug-in land the board's earthwork goes when the battle opens (the attackers formed up inside the defenders' bank) | the defenders have no wall to stand behind now, though the rule line still speaks of walls |
| `21_whose_land.jpg` | the land in 3D wears its commanders' colours: 19 of 24 lands read as another's before, 1 of 24 now | darker than the flat chart; Peak's orange cliffs still lean to red |
| `20_attack_card_stays.jpg` | the attack card holds still while its number is changed | it can still cover lands beside the march |
| `19_chart_names_by_their_lines.jpg` | the ending's chart: each name by the end of its own line ("You" stood on Hask's) | a card's "+6" is still struck through by a line that passes it |
| `18_marks_off_the_counts.jpg` | last round's crosses and arrows off the troop counts; a region's name inside its own lands | a cross can still cover the garrison's shield beside the count; the names still pass behind tokens |
| `17_the_rounds_paper.jpg` | the paper after a round prints an engraving, and its verbs agree (two different walk-ins) | the kinds with no engraving (a region taken, a commander out) still print the drawn box |
| `16_two_readability_fixes_in_one.jpg` | before: the 1.0 branch's battlefield (v2.10.1); after: its plates and letters, this branch's band, sums under their totals, the winner's piece in his colours | the band covers whatever figure stands behind it |
| `15_no_roof_over_the_battle.jpg` | a cottage between the camera and the fight is lifted off the table | the quay behind the title is still busy under the words |
| `14_hotseat_ending_name.jpg` | the name off its own falling line; a lead held from round 1 no longer "swung" the war | the right-hand panel is half empty after a short war |
| `13_medal_done_but_waiting.jpg` | the medal's deed said to be done; the battles add up | the sum now runs on to a second line |
| `12_captions_in_the_middle.jpg` | the report's captions stay in the middle (a long one ran 411 px off to the right; a short one after a stage's banner sat 116 px left, on the plate) | a caption still covers the top of the map (the words are the probe's, longer than any the game has) |
| `11_road_goes_on_with_a_saved_posting.jpg` | a posting half fought is gone on with, or begun again | the second button is plainer than the first |
| `10_gazette.jpg` | the paper's columns shared out, its words true, "Fold the paper" whole | the lead's picture is small for its frame |
| `09_ending.jpg` | the last stand told; the words off the corners | the right-hand panel is half empty after a short war |
| `08_press_on.jpg` | the odds inside the button, on two lines | small: 14 px under a battle |
| `07_plan_when_a_point_behind.jpg` | behind at the last, the plan attacks and says why (it said hold) | "a risk I would take" is an odd thing to say of the last round |
| `06_taken_crowns_and_cards.jpg` | taken crowns stand on the map; the commander cards' lines centred | "NORTHSHORE" still runs behind the tokens |
| `05_title_credits.jpg` | the way to the credits and the licences | the button is plainer than its neighbours |
| `04_ending_panels_clear_of_corners.jpg` | the ending's words clear of the red corner pieces | the two rivals' names still share a line's end on the chart |
| `03_score_plates_and_rule_line.jpg` | the rule between the portraits; each total's terms under it | the plates still cover the lower half of the dice |
| `02_name_plate_whole.jpg` | a commander's words start past his name | the bubble is wider than its few words |
| `01_verdict_off_the_dice.jpg` | the verdict on a band of its own, off the "−1"s | it says what the shout above it has just said |

The art lane's 19 pairs (faces, Gazette plates, endings, emblems, How to Play) are in `docs/v210/pairs/`, with their own README.

## HANDOFF (kept current)

- **State:** main (8de3e93) + bugs-1217 + moments-1217 + the per-round Gazette (gazette-1210) + the art lane (7ff006d) + the
  motion lane (2bc1e9c, nine living pictures) + the 1.0 branch (notes-1221 90ecb97: v2.10.1 and v2.10.2, F2 Playtest Notes);
  version **2.11** on top of its numbering. `engine/` is as on main.
- **The definition of finished:** `docs/v210/FINISHED.md`. What is ticked there is proven; the rest is the work left.
- **The release candidate is the game of `5ee9f19`;** what follows it is documents and one probe. Its proof is the table under "The last proof". Three
  builds of it were made here (macOS, Windows, Linux) and are not kept: `./scripts/export.sh --smoke` makes them again.
- **Every box is ticked.** The last, "the last round of players found nothing that would embarrass a release", by round eleven (30 Dec).
- **Next, if anyone goes on:** the playtester's bot on this branch once it is on main; a person at a real computer with sound.

**Box gotchas**
- The setup script worked: Godot 4.5.1 at `/opt/godot/Godot_v4.5.1-stable_linux.x86_64` and xvfb were there. xdotool wasn't
  (`apt-get install -y xdotool`).
- Export templates: the 4.5.1 `.tpz` unzipped (linux, windows x86_64, macos.zip, version.txt) into
  `~/.local/share/godot/export_templates/4.5.1.stable`.
- An import rewrites 25 `.glb.import` files: `git checkout` them. `*.uid *.png.import *.webp.import build/` are in
  `.git/info/exclude`.
- The suite: `JOBS=4 ./scripts/test.sh`, 4 minutes. `git config core.hooksPath` is set here, so a commit runs check.sh.
- A sweep that calls `probes.sh` with every name takes its own turn back at once and starves another waiter: run it one
  name at a time with a pause between.

## Log

- **Merge.** Conflicts in PLAYTEST, CHANGELOG, project.godot and tests/runner.gd only, both sides kept. Full suite on the
  merged tree: `CONCURRENT ok  passed=1840  failed=0` (16 shards, 4 at once), no SCRIPT ERROR.
- **The three readability faults** reproduced as facts first (probe `v211b` on the old code: every fact red at 1440 and
  Large), then fixed; before and after in the probe's shots.
- **No credits page, and no licences shipped** (the typefaces' OFL and Godot's MIT ask for both): built.

- **The two Gazettes** sit together: extras during the war (Settings turns them off), the war's own page at the ending, one
  How to Play page for both. No extra prints for the last round.
- **Round one of the players** (tutorial 51 min, won; domination 52 min, lost 5 to 6; Capital war 52 min, won; no crash).
  All three: "I'd show it to a friend, but not as finished". What stopped each: "the tutorial never tells a newcomer what
  winning is"; "a beginner who trusts the advisor loses without knowing why"; "the words can't be fully trusted yet". The
  fixes are in the CHANGELOG. Seen and left: the 3D battlefield's crowding at The Gate (a mountain in the field, officers
  in each other's lines); three ranks for a tutorial win; the many names for a soldier; the wiped-out film flying the
  fallen commander's flag (a want on the art lane's list already).
- **The suite's one red under load:** `monkey 1000 games (<30s)` is a wall-clock fact; with three games running it took 41 s,
  alone 9.4 s.

- **Round two of the players** (Secret orders lost to a claim in round 4; the Road's First Command lost 5 to 6; two at one
  computer, 6 to 5; no crash). What stopped each: the advisor's plan ignored the claim that was about to win; words that
  contradict what just happened; one player's chosen land lit on the other's map. The fixes are in the CHANGELOG.
- **A probe that proved nothing:** the first fact for the drifting captions passed on the old code too (a quiet round's captions
  are one width). Shown long, short and with a stage between, the old code reads +411, 0, −116 and stays at −116; the new reads 0.
- **Every kept war** (19, the players' six among them) replays to the hashes it was played to.

- **Round three of the players** (Secret orders lost 10 to 17; the Road lost in round 4; two at one computer, no leak found; no
  crash). The worst: every piece gone from the map after Skip battles at the wrong moment. Red on the old code with the
  player's own sequence in the trace, green at four moments on the new (probe `v211x`).
- **A round's result on the map before it was told** (two players, the same day). The first fact written for the fix passed on
  the old code: it waited for "Captured" over a capital, where the game says "A capital falls!". Put right, the old code
  shows a land taken for 14 frames of a round nobody attacked in, the new for none (probe `v211w`).
- **A fix that would have broken the Road:** the medals' "walk-in" was to be counted only where a land stood empty. A land
  marched out of always keeps a man, so three medals could hardly have been won. A test on the player's own war said so;
  the count is as it was, and the words now say what it counts.
- **Round four, first half** (a war for points lost, 3rd of 4; a Capital war won; Secret orders won on a held claim; no crash).
  All three would show it to a friend. What stopped each: marks hiding the troop counts; the advisor wrong about how a Capital
  war is won; the wrong man named for breaking a claim. Fixed; five facts of `v211z` and the wars' own tests hold them.
- **Round four, second half** (the tutorial won, Gold; two at one computer, Secret orders, a claim held; the Road: First Command
  Gold, The Open Door lost 13 to 21; no crash). What stopped each: an advisor who contradicts himself; one player's secret
  progress sliding across the other's card; plans that ignore the posting's task. The fixes are in the CHANGELOG.
- **Two facts that proved nothing at first:** the sealed order's bar passed on the old code until the probe went to the second
  handover, where 60% of the bar slid. The other (a column called back unasked) was red on it from the start.
- **The walk's first run failed at the title:** the opening painting takes the first click for itself, and the script clicked in
  that breath. The script waits it out now.
- **Round five** (Secret orders lost, 3rd of 4; a Capital war for two at one computer lost to Quill; The Open Door won, Bronze; no
  crash, no secret seen). All three: "yes, nearly". What stopped each: a story that forgot the secret orders; "we" and
  "Commander" with two people watching; a story that quit at round 4 of 10 and disagreed with the paper. Fixed on their own wars.
- **Round six** (a war for points, 3rd of 4; a Capital war, won; no crash). The Capital war's player: "Yes. It looks and reads like
  a released game", but for the paper crediting the winning capture to the wrong rival. The other: "yes, nearly", but for the 3D
  map's colours, which I had left as a choice since round one; it was the wrong choice. Both fixed.
- **Round seven** (a war for points, won 18 to 12; no crash; "Yes. It looks and plays like a released game"). What would have
  stopped them: the ending never told that they took Hask's capital in the last round (a story took two things from a round at
  most, and that round had three). Fixed, with the free-for-all's bar, the Review sheet over a surge, a count under a "+2" and the
  attackers inside a dug-in bank: `v211z` `_last_player`, four facts, all red on 36494a6. Left: "Lone holdout dice" for two
  men; the plan's third attack when 7 points ahead (it says it is a risk, not that you could hold); region names behind tokens.
- **The export's instance trap** (another lane's: a change to a node inside an instanced scene is dropped from the build): not
  possible here. The five .tscn files have one node each and instance nothing; everything else is built in code.
- **Left for a rules version:** the engine's story (`engine/story.gd`) blames the first taker of any land for a broken claim, so a
  rival can bear a grudge against the wrong man. Only the telling is mended here; the grudge itself would change how the
  rivals plan.

- **Alex's answer on the version** (passed on by the director, 19:14Z): it stays **2.11**. "let's keep it as is. Whatever the ultimate
  release will just be like we'll just call 1.0. So it doesn't really matter what we call it right now until we're ready to say
  it's done." The question is off the list below.
- **Alex's answer on the broken claim's grudge** (passed on by the director, 19:16Z): "Yeah, for the Grudge, that's fine." The
  director reads that as: leave it as it is, the pick. `engine/` is unchanged; it is under "Known quirks" in case he meant otherwise.
- **Alex on the last three** (passed on by the director, 19:18Z). "SameTime": "that's fine for now. We can come up with better
  wording than that." The credits: his full name, not "Alex"; nothing is written until he has typed the spelling. "Lone holdout
  dice": undecided. So one small change to `game/ui` is expected after the proving run on df40540, and the new commit is proven again.
- **The kept wars on df40540:** all 40 replay to the hashes they were played to.
- **df40540, proven as far as it went:** suite `CONCURRENT ok passed=2169 failed=0`; macOS, Windows and Linux smokes, 28 facts each;
  the walk of the four modes in the exported Linux build, both steps of each (capital 6 and 5 facts, orders 6 and 5, road 7 and 5,
  hotseat 6 and 5), nothing missing in the logs; 49 of the 85 probes green and none red when I stopped the sweep, since the next
  commit changes the battlefield and needs one of its own.
- **main came in** (eight commits of the bot's, its ledger for 90ecb97; merged clean). **B-029 to B-032** stood on this tree and are fixed;
  **B-033** is a matter of timing and is shut out; **B-019** was fixed in v2.8.1. My first fact for B-033 passed on the old code too
  (a queued line never showed its bubble in the probe); it puts the words up by hand now.
- **Left of the critic's notes:** "The war is over" on the button while the last count runs (a press ends the count first), "ONE CROWN
  FROM VICTORY" in red at the start of a two-crown war, the paper's half-empty column after a short war. The new ideas are for you.
- **The two older branches:** `local/rv-inbox-1214` is five outside reviews (RV-008 to RV-012) whose findings the CHANGELOG answers under
  v2.7 and v2.8; only the review files themselves aren't here. `local/ecstatic-fermi-v26` is the v2.6 chips, and this tree has them.
- **The sweep on 22d4082 found two probes left behind by this branch's own changes** (no earlier sweep here had reached them;
  the game is right in both). `v26` wanted advice too long for the bar cut short with "…", and since 867b602 it goes on to a page:
  now every word must be told across the pages on all four screens (82 facts; with the page-turn taken out, five red, 297 of 661
  characters told at 1440 Large). `v27m` measured "THE DIVIDE" at full size, and since ba63354 a region's name is written no wider
  than its lands: it and `v28m` measure the name as it is drawn.
- **The third red, `v28k`,** wanted the last round's word as it was before ba63354 (a claim first, then the points; a Capital war's
  goes to the most crowns), on a claim staged with one crown, which no war can have. It holds all three now. Beside it stood a
  fault of the game's own words: "so does Commodore Hask and Captain Oren". Mended, so the release candidate is this commit and
  not 22d4082: the suite, the exports and the walk are run again on it.
- **The fourth red, `v28t`,** wanted the Far Postings' line word for word as it was; it was shortened here and still names the Road and
  both numbers. The probe has the words as they are (31 facts, green).
- **The sweep's end: 79 of 85 green, six red,** the last two being `v29mt` (it measured a banner's words on one line; since 9ef8f50 a
  long one takes two, and the picture shows both whole) and `v23` (the first battle's rule line, reworded in cb74492). `v29mt` now
  asks that every line shows, two at most, inside the banner. All six stale probes are brought up to the game.
- **The sweep's audit, read line by line** (74 lines): all but one are a sheet over a screen, a window changing size, the faint log or a
  typed name too long. The one is a fault nobody had seen, because `v112` only looked at the breath before the throw: five armies on
  one land throw ten pairs, and their tags were written over each other. Mended, nine overlaps on the old code and none on the new.
- **Round eight** (a Capital war, won in its last round, no crash; "Yes. It looks and plays like a finished game"). Four things certain and
  wrong, all mended on their own war. One of them had been broken since v2.9.1 with every test green: no battle won against the odds was
  kept. **Left:** the plan's round 5 that thinned a captured crown for a common land, and round 4's that didn't name the crown next door;
  the plan's card over the lands it speaks of; two rival lines that suit three armies said to two; "stormed The Strait with the
  others", who were the player's own; at Large with four commanders the bar's first card overlaps the round's plate by its empty edge.
- **Two gaps in the proof, closed:** the walk covered neither a war for points nor the tutorial, and nothing had turned every Settings
  control and opened the game again. `tools/modes_walk.gd` does all three now.
- **A red walk that was a fair ending:** in the final run's Road, Oren held six of the Isthmus's seven lands after round 2 and won at once, so
  there was no war to continue where the walk looked for one. The kept war replays to its hashes. The walk knows that ending now (seen
  on the same war), and the Road is walked again on fresh ones. The walk plays the advisor's plan and nothing else, and it lost all
  three of its battles to the easiest rival: one war, so it says nothing about the balance.
- **The final sweep's audit** gave three lines the one before hadn't: the brass plates of the same five-army throw, over one another.
  My first check of them passed on the old code: it looked eight frames later, when the plates were gone. It asks for all ten now.
- **`v28f`, red in the final sweep:** a battle's length by the stopwatch with the feel on and off, 29.7 s against 28.0 s, two runs each. Alone it was green once
  (28.6 against 28.1) and red once (29.0 against 28.0), always leaning one way, so I timed it properly: over twelve replays the dice, thrown
  afresh each time, were in the air 11.1 s with the feel off and 11.6 with it on, and all the rest took 17.59 and 17.60. The feel adds
  nothing; the check compared the dice's luck, and leaves their flights out now.
- **The final sweep on 0f670c9: 84 of 86.** The other red, `v28j`, wanted five medals of a kept war that earns six: the Forlorn Hope, which nobody
  could win between v2.9.1 and round eight's mending. The probe asks for it by name now.
- **A flaky probe that was right:** `v29mt` missed the card of a fallen capital three times, and twice I steadied the probe's clock and called it
  the box. It was the game: at Fast a throw longer than its beat was never told. Staged on purpose, it is red every time without the fix.
- **Round nine, the points war** (lost, 2nd of 4; no crash; "Yes, it looks and plays like a finished game"). Three things they would not release,
  all mended on their war (the CHANGELOG has them), so the box in FINISHED.md stays open. **Left:** the ending's chart opens on lands and the
  playback counts lands in a war for points; the report doesn't head a round with a lead lost; two threat numbers for one land (all of its
  neighbours, or those we don't march on); one fight in three lines; a march's log keeps its first number; the names behind the tokens.
- **Round nine, the Capital war** (won on a claim; no crash; "Yes. Nothing stops me"). They found nothing that would embarrass a release; the
  three faults they saw are mended. **Left:** the plan's labels crowd each other where targets stand close; unwon medals are dark; "Beaten
  most" names one of three level; a card set's "+6" floats on its banner; a quick Space leaves a fallen commander's card up a step or two.
- **30 Dec, round ten** (branch `claude/determined-einstein-6f5sop`): a Secret-orders war won on points (22 to 20) and a war for points won on lands (36 to 6). "No, but it is
  close" and "Yes". All they called false is mended, each on their own war (`wars/20261230T044939…`, `wars/20261230T044621…`; the
  CHANGELOG has them). The box's memory ran out once and closed one game mid-war: Continue brought it back whole. **Left:** panels that cover a
  land being talked about; the plan's caution in a won war.
- **30 Dec, round eleven** (the same branch): a Capital war on The Ring won in six rounds, and Secret orders on The Known World won in the last
  (`wars/20261230T084550…`, `wars/20261230T084545…`). "Yes" and "Yes"; "Nothing" and "Nothing". Their small faults are mended (the CHANGELOG has
  them). **Left:** the seal's walk-in warning goes quiet after it is waved away twice, with a log line only; the round's newspaper closes
  itself; the ending's paper doesn't say a sealed order was carried out in a war won on lands; a flat slab shows beside the map in one zoom
  between battles; Oren can speak of a walk-in before the report shows it.

## The last proof (23 Dec, all on `5ee9f19`, one thing at a time)

| What | Printed |
|---|---|
| `JOBS=4 ./scripts/test.sh` | `CONCURRENT ok  passed=2204  failed=0` |
| `./scripts/export.sh --smoke`, macOS | smoke 28 facts; zip 610 MB, sha256 `67bf8012…` |
| the same, Windows | smoke 28 facts; exe 643 MB, sha256 `2e77e017…` |
| the same, Linux | smoke 28 facts; pck 551 MB, sha256 `375dc2fc…` |
| `./scripts/export.sh linux --smoke --walk` | seven walks, two steps each, 14 ok |
| `tools/wars/replay.gd` on every war in `wars/` | 43 of 43 replay to their hashes |
| every probe, one at a time, with `--audit` | 85 of 86 green in one unbroken run; the one red, `v28f`, compared the dice's luck, is corrected in `5c3e854` and has passed since (43 facts) |

The builds say "with uncommitted changes" because Godot's import rewrites 25 `.glb.import` files as it runs; no game code differs.

## Never verified here

- **Sound** (no sound card; every run muted) and **motion at a full frame rate** (about a frame a second in a battle).
- **A real GPU**, and the Windows and Mac binaries on their own machines (their packs are proven, the programs never started).

## Known quirks

- **A broken claim's grudge:** the rivals blame whoever took any land first that round, who may not be the one who broke the claim.
  Left as it is on Alex's word; mending it would change how the rivals plan, so it would need a new rules version, gated.

## Later wording

- **"A SameTime conquest game"** (`game/ui/credits_screen.gd` line 96): stays for now; Alex wants better words than these some day.

## For Alex

Nothing is waiting on you. (The version, the grudge, the "SameTime" line, the credits and the dice's name are all answered.)
