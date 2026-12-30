# Playtest brief

For anyone testing CONCURRENT, and above all the owner's playtest bot, which runs on every push to
`main`. The newest version is at the top: what changed, and what to poke at. The standing checks
further down apply to every push.

## Getting the whole game

- **A plain clone has everything.** Art, audio and films are in ordinary git (no Git LFS), so
  `git clone https://github.com/coterboat/concurrent` or `git pull` brings the complete game.
  If a picture or sound ever looks like a 130-byte text file beginning `version https://git-lfs`,
  the repo has moved to LFS: run `git lfs install && git lfs pull` and see `docs/ASSETS.md`,
  "Storage".
- **Godot 4.5.1**, the editor build (the tests and probes are scripts, so an exported game can't
  run them).
- **Import once per fresh checkout**, before anything else: `godot --headless --path . --import`
  (the `.godot/` cache isn't in git).
- `review/` and `assets/raw/` are gitignored on purpose. They hold takes waiting for review and
  the masters, not the game.

| What | Command | Passes when |
|---|---|---|
| All tests | `godot --headless --path . --script res://tests/runner.gd` | the last line is `CONCURRENT ok passed=N failed=0` |
| Every probe (needs a display, e.g. Xvfb) | `GODOT=godot ./scripts/probes.sh` (or name some: `./scripts/probes.sh v112 v113`). Silent (`PROBE_ARGS=--sound` to hear one), and one at a time on a machine: a second run waits its turn (v2.7) | it ends without `probes: failed:`. Each probe's `ok`/`FAIL` lines are facts about the picture (three armies on three grounds, no arrow left for a dead column): a `FAIL` is a bug, even when the PNG looks fine |
| One screenshot probe | `SHOT_DIR=/tmp/shots GODOT=godot ./scripts/shot.sh <name>` (it takes its turn like the rest; calling `tools/probe.tscn` directly still works, silent, but doesn't wait) | it prints no `FAIL` lines and the PNGs look right |
| The short check before a commit | `GODOT=godot ./scripts/check.sh` | it ends without `check: FAIL` |
| The text CLI | `godot --headless --path . --script res://tools/cli.gd -- play --seed 42 </dev/null` | a clean exit |
| AI wars | `godot --headless --path . --script res://tools/arena.gd -- map=known24 n=6 seats=general,veteran,recruit,hask seed=500` | no `VIOLATION` or `SCRIPT ERROR`, and the fingerprint below |
| Tool tests | `python3 tools/review/test_review.py && python3 tools/ludo/test_notes.py` | `OK` |

A GDScript runtime error doesn't quit headless Godot: it hangs. Treat a run that stops printing
as a crash, and grep the output for `SCRIPT ERROR`.

## How to report

Keep the format of the reports so far. One line per finding, the commit tested at the top:

`B1 file:line — what happens. repro: <command>. expect: <what should>. (game | tooling)`

Say which were checked and found fine too. "v1.10 melee Fortune: offered to the defender, rethrow
shown: fine" is as useful as a bug.

## Not bugs (by design)

- **A human's Fortune is never spent automatically.** The game offers the favour and waits, even
  with auto-roll on.
- **Clashes and scrambles have no Fortune calls.** The stars show dimmed with "no calls in a
  free-for-all".
- **A line the game starts on its own waits for the one being spoken**, and is dropped after 5 s.
  Only a click or key may cut in, and Space or Enter skips.
- **The Marches duel is short and brutal.** One side almost always conquers.
- **Old saves replay under the rules they were played with** (`map.rules`). A v1.8 save plays
  v1.8 Fortune.
- **Probes run with films off** (`motion = "paintings"`). `v19` turns them on.
- **Recruits with no room go home.** A land takes 1 + your neighbouring lands, so lone lands can't
  take every recruit. Since v2.3 the game says so once in the log and the tally rather than asking
  about them; since v2.7 the tally reads "3 placed · 2 can't fit", with the reason under it.
- **A claim must be held a round** (v2.7). Reaching the crowns or completing a secret order as a round
  ends is a claim, not a win: the table gets the next round to break it.
- **A hotseat war earns no rank.** It's kept in the service record as the table's (who sat down, who
  won), with no merit, decorations or score against a commander. An all-AI war writes nothing.
- **The tutorial is the same position every time,** with the same seed and dice, and Oren's first two
  rounds staged.
- **A new line without a voice shows its words and holds the floor for a reading time** (1.8 to 6.5 s
  by its length), in silence. Of v2.7's 165 new lines 163 speak; two of Viceroy Ysolde's are still words alone.
- **One probe at a time on a machine.** A second `probes.sh` waits its turn, across every checkout of
  the clone.

## v2.11: the finished game

What finished means is `docs/v210/FINISHED.md`, a checklist: poke at anything it ticks. No rule changed.

- **The battlefield's words.** **Poke:** a battle against Governor Quill, his words up beside his name: the name whole?
  A battle's end: the verdict on its band above the dice, nothing written through it? A melee of three commanders?
- **Credits**, bottom right of the title. **Poke:** the Licences page to its end; Esc.
- **`JOBS=4 ./scripts/test.sh`** on your box: the same count of facts as `./scripts/test.sh`, sooner.

- **The planning map after a hard round** (round four of the players). **Poke:** last round's crosses and arrows: every troop
  count readable? A region's name inside its own lands, at every zoom, 2D and 3D?
- **A Capital war's last round.** **Poke:** does everything on the screen say the same rule, the most crowns, points only on a
  tie? The plate at the left, the laurel on the bar, the final count's Crowns? **A battle won at long odds:** in the Service Record after? **An attack card:** press − ten times without moving the pointer.
- **A Secret-orders claim broken by one rival while another takes a land of yours:** the banner, the report, the ending, the
  paper and the playback should all name the same man, the right one.

- **The land in 3D, late in a war:** at a glance, whose is each land? **Poke:** the last round's red dusk, on every map.
- **The story of a war** (the ending, the playback, the Gazette): every capital taken, by whom and from whom, named in all three?
  A long war told to its last rounds?
- **A battle at a dug-in land, on the land in 3D:** nobody standing inside an earthwork, and the earthworks back on the board after?
- **Your six against 90ecb97** (B-019, B-029 to B-033) are answered in the CHANGELOG. **Poke:** the first Auto-roll of a war: the
  line beside the chips whole, and the pips above the plates? The advisor's words once a battle is decided?
- **A free-for-all:** the bar in the order of the portraits, its chances adding up to a hundred?
- **Review, then Surge onward…:** the sheet goes, and the lands to pick from are clear?
- **Win a battle against a commander with a lit star** (round eleven, probe `v211u`): the bar says "Decided, unless he calls on Fortune" until he
  can't. Try to find a "Decided." that is taken back.
- **Attack, then "Surge onward…"** (round eleven): no card may stand over the lands you can pick.
- **Storm a land beside a rival** (round ten, probe `v211t`): the call says the odds you end up *holding* it, and who fights you for
  it once the defenders fall. **Poke:** does that number fall sensibly as the rival's column grows? Fortune offered while you defend
  against two columns: does its "now" agree with the bar above it?
- **Turn in a set whose card is one of your lands,** then open that land's card: the free soldier counted, and named?
- **March on a neighbour strong enough to march back** (round ten): the plan's "could bring up to N", the seal's warning and the map's
  red number are one number?
- **A posting of the Road that sets a task:** does the advisor's plan serve the task, and say so?

### The living pictures

- **The launch:** the war room should come back from the harbour window and settle; the title comes up after about two
  seconds. Click, press a key or move the mouse during those seconds: the title comes at once and nothing opens. Try it on a
  slow machine and on an ultra-wide screen: no picture edge, no seam, no jump.
- **Settings, Moving paintings:** each of the four choices, from the title, changes the picture behind at once.
- **A hotseat war:** the cover between turns flickers and breathes. **A finished war's Gazette:** its engraving
  stirs, but for the crowns and the rider. **How to Play:** Secret orders, the weather and Fortune stir; turn past them and back.
- Say if a frame gets slow on integrated graphics at the title: this draws seven layers where one film was.

## v2.10, art and sound (cloud run 12-22)

New pictures, sounds and music only; no rule, word or timing of a round changed. What to poke at:
- Every screen for a missing or stretched picture: the player's face with none chosen (Setup, bar, roster, ending), the rank
  badge small and large, the Road's two sheets, How to Play page by page, the service record's backdrop.
- A Capital war or Secret orders to its end, and a war won outright: the ending's painting, and the Gazette's plate.
- The report's banners with an emblem over them (a region broken, the lead, a great battle, a claim) at 1440×900 and Large
  text: nothing cut off, nothing over a face.
- Turn the weather on and listen in the planning: rain, snow or mud on the tent, and back to the dry tent when it clears,
  after a battle, and in the next war.

## v2.10.2: Playtest Notes

Run from the project (not a plain export), F2 on any screen opens "What just happened?". Type a line and press Enter: the
picture, the words and the war's save land in `user://playtest/<time>/`. `python3 tools/playtest/read.py <that folder>`
makes a page of it. Does F2 ever fail to open, open over something it shouldn't, or leave the game stopped? Does a war
play any differently after one? Probe `v210n`.

## v2.10.1: the battlefield read at a glance

No rule changed. In any battle, at any text size: is every commander's name whole while he speaks? Is the verdict ("YOU
TAKE THE GATE") clear of the "−1"s and the dice? Can you read the sums on the brass plates? A melee of three or more and a
free-for-all are the crowded ones: look there first. Probe `v210r`.

## v2.10: moments (the war better to watch and to feel)

No rule changed; every kept war replays as it was. What to poke at:

- **The Gazette.** Finish any war. Under the chronicle on the ending, "Read the Gazette" sits beside "Watch it played
  back". It opens a newspaper front page over the ending: a headline, the round the war turned on, the war's bitterest
  quarrel, who the dice loved and robbed, the butcher's bill, notices, a chart of the count with the turn marked.
  - Is every sentence true of the war you just played? (The turn's round, who took what from whom, the capital and its
    round, who was put out and where.) A wrong fact here is a bug.
  - Does everything fit the paper at 1440×900 with Large text, in a long war with five commanders? Nothing should be
    cut off at the bottom of a column.
  - Esc, "Fold the paper" and a click beside the paper each close it, and the ending is as it was.
  - Settings, films set to Still paintings: the paper is there at once, with no drop.
  - `./scripts/probes.sh v210g` checks it on three kept wars (93 facts).

- **The crown and the claim.** In a Capital war (or any war with capitals), storm a rival's capital and watch the
  battle: the verdict should name it ("YOU TAKE BRIARGATE, CAPTAIN OREN'S CAPITAL") under a shout ("A CROWN TAKEN!").
  Does the longer verdict fit over the dice rail with long names (Grand Marshal Varek, The Thousand Isles' lands)?
  - Hold enough crowns as a round ends: the round's report on the map should close on "You claim the war!" (after "The
    dust settles"), the crowns pulsing. Let a rival claim, then take a crown back: "…'s claim is broken!" closes that
    round. A claim made in the war's last round ends the war instead (no beat).
  - Win by a claim while behind on points: the ending's table should be headed by you.
  - `./scripts/probes.sh v210c` (22 facts).

- **The final count.** Play a war to its last round. The last report ("The final reckoning") should open on the
  scores everyone took into the round, then count each commander up, the winner last, then write who won. Before the
  count ends nothing on it should tell you the result. NEXT, Space or the button during the count ends it; the next
  press goes to the ending. With five commanders, does it feel long (about 8 s)? `./scripts/probes.sh v210f` (53 facts).

- **The herald and the lead.** Send a big column at a big stack (24 men in the fight, 8 or more on the smaller side):
  the report on the map should stop on "A great battle at …" with both numbers and the odds, then fight it. Small
  fights get no herald. Does a late-war round with four or five great battles feel slow? (Each herald is two beats.)
  - When the lead on points changes hands, the round's report should close on "… takes the lead" after "The dust
    settles". `./scripts/probes.sh v210b` (20 facts).

### v2.10, the second session: a region broken, a rival level, the brink

- **A region broken and a rival drawing level, on the map:** at the end of a round's report, after "The dust settles", a
  region broken ("Oren breaks your South Crown") and a rival drawing level at the top ("Oren draws level with you") each
  get a banner of their own, the lands answering (a new leader's banner is the first session's, above).
  **Poke:** play until somebody breaks a region or ties the lead: did the banner come, hold long enough to read, and
  say the right names and points? At Large text, does the banner's line fit? With battles skipped (Skip ▶▶ on the report),
  the banner is skipped too: is the round's summary enough then?
- **The walk-in gamble:** seal with a land left open ("Seal anyway"). If nobody comes, the report ends on "Nobody walked
  into …, you left it open, and the gamble held."
  **Poke:** does it ever say so for a land that someone did come for (a column met on the road, a battle there)? It should not.
- **The reveal** says whose the attacks are ("You held · Oren 4."). **Poke:** in a war of four, does the line fit?
- **The title remembers your last war** in a line over the credit. **Poke:** finish a war, back to the title: is the line
  there and true? Lose one: does it say who took it and your place?
- **Small things a third player found:** a commander out of the war says nothing more; a melee's or scramble's outcome
  no longer shows under the map before its battle; the bar never says 100% while both sides stand; a capital taken on
  the map is named on its card. **Poke:** knock a rival out early: does he ever speak again?
- **A Capital war, from your side:** take your own capital back ("You take Docks back!", not "YOUR CAPITAL FALLS!"); hold
  your land against an assault that falls back ("DOCKS HOLDS!"). **Poke:** does a rival's brink win over you read as a
  loss, not a cheer?
- **From the brink:** a battle you (or anyone) were favoured to win, where the bar fell under 30% and you won anyway,
  ends on FROM THE BRINK! with "Decided, from N% down." under the bar.
  **Poke:** watch a big assault go wrong and come right: did the shout come? Does it ever come for a fight that never
  looked lost (it should not)?
- **Probes:** `./scripts/probes.sh v29mt v29mb` (both play rounds of the players' kept war again; each checks it ends on its
  kept hash).

## v2.9g: The Gazette (branch claude/concurrent-gazette-1210)

<!-- v2.9g gazette: begin (its own section, so it merges beside v2.8.8 and v2.9) -->
Presentation only: no rule changed (rules 25), and every kept war replays as it was.

- **A front page after a big round.** When a round has a big moment, the report opens under a broadsheet, *The
  Gazette Extraordinary*: the round for a dateline, a headline, a picture, two lines of what happened. It stays about
  two seconds; a click or any key puts it away sooner and does nothing else. Always news: a claim to the war made or
  broken, a commander put out. News when a commander at the table is in it, and not in the round after another page: a
  capital taken, a walk-in, a battle won or a land held against the odds, a region taken whole from a rival, a storm
  between two commanders. A quiet round prints nothing. Off in Settings ("The Gazette after a big round"); never in the
  tutorial. **Poke:** play a standard war on the Known World with weather on and leave a land empty to be walked into;
  lose your capital; press a key, then click, while the page is up (the report must still be there after either);
  set Large text and look at a page; turn it off in Settings. How often does a page come (the study says about two
  rounds in five)? Does any page say anything the report didn't, or anything about anyone's orders? It must not.
- **Its pictures aren't in yet.** The engravings are in a review batch (`v29g_gazette`, gitignored); until one is
  accepted the page draws a ruled plate with the place's name in a cartouche. That plate is by design, not a missing
  picture.
- **Probe `v29g`** (26 facts) and `tests/test_v29gz.gd`. `tools/study/gazette_rate.gd` counts how often it prints.
<!-- v2.9g gazette: end -->

## v2.9.4: the bugs lane (B-019 to B-027)

No rule changed; every kept war replays as it was. Most of the nine were probes that had fallen behind the screen;
the game changes are three.

- **Capital chip, quick clicks (B-021).** "★ Make this our capital" ignores a press that comes with the click that opened
  the card (under 800 ms, or under 2 frames, which is what a slow box turns a quick double-click into).
  **Poke:** click a land of yours twice in a row, fast: the crown must not move. Wait a second and press the chip: it moves.
- **Tutorial, rounds 1 and 2 (B-022).** The advisor's "could bring up to N against X. We will have ..." says a land's men
  as its token does and never "dug in" (round 3 teaches the shield). **Poke:** play the tutorial; read round 1 and 2's
  danger lines, then round 3's shield lesson.
- **The Road's page on a short window (B-025).** At 1440×900 with Large text the posting's page closes up to stay inside
  the window. **Poke:** the Road, any posting, Large text: the "Take the posting" button must be whole and on screen.
- **Skip as a battle closes (B-028).** The map's camera comes home however the report is skipped. **Poke:** a land
  battle, win or lose it, and press Skip (the report's) as the battlefield fades; then in regroup and the next orders: is the
  map at the view it had before the battles, not zoomed down on the fight?
- **The report's lines** ("…, marching from Cairn.", "…; Dad lost 6.") are by design; their probes were stale.


## v2.9.3: the release candidate (the exported game, every mode)

No rule changed; every kept war replays as it was. This version is about the **exported** game, not the editor's tree.

- **Builds:** `./scripts/export.sh --smoke` builds the Mac zip, the Windows exe and a Linux build (a new preset) and runs
  the smoke inside each pack. The Mac build could not be made before (the ETC2/ASTC switch).
  **Poke:** on your Linux box, `./scripts/export.sh linux --smoke`: do the sizes and sha256 lines print, and does the
  smoke pass inside the pack? Then run `build/linux/CONCURRENT.x86_64` itself: the title, a war, Quit, run again,
  Continue.
- **The four ways to play, walked in the build:** `./scripts/export.sh linux --walk` (an hour or more a mode on a slow
  box) starts a Capital war, Secret orders, the Road and hotseat on fresh user folders, plays three rounds, quits,
  relaunches and continues.
- **What a fresh player tripped on, fixed in words and on the screen:** the Advisor's plan chip pressed is parchment, not
  a blank outline; a melee's line under its title keeps clear of a second face on the left; the plate says "Round 1 of
  8" over round 1's regroup (it said round 2); a land's tip says who holds it once it is claimed under the pointer (it
  said "Empty"); Skip battles says the round's fights still left play out on the map.
  **Poke:** a three-sided melee: is the line under MELEE AT … whole? Claim a land with the pointer on it: does its tip
  change? After round 1's battles, what round does the plate name?

## v2.9.2: a second-evening player's full war on v2.9.1 (this push)

Words and the screen only; no rule changed, every kept war replays as it was.

- **Landings:** a battle on a coast, attacked from over the water, puts your army under your portrait like any other.
  **Poke:** an assault from a ship onto a land with sea on two sides: whose colour stands where?
- **The round report:** every line is there; when they don't fit, the list scrolls and says how many more are below.
  **Poke:** a big round (eight or more fights) at Large text: can you read every line, inside the window?
- **Numbers that must add up:** a fight's "9 against 6" says the reserves the officers called up and from where; a
  column's "came through" counts them; a land's line puts the fresh man after the battle; two sets traded in one round
  both pay that round's price, and the report says so. The strip's "up to 15" and the plan's "up to 9" are said
  together where they differ; a land that would fall even with its column home is named in the plan.
  **Poke:** any number in the report you can't square with the map or another line.
- **The seal:** after Go back, the second SEAL goes through and says "Sealed as warned". A double click on ORDERS
  can't seal the round. **Poke:** double-click the dial as fast as you can on a slow machine.
- **Small:** no "throw it again" on the last round's favour; "owed" is explained where it is said and on the Fortune
  button; a brass plate never covers the line over the dice; "WALK-IN?" rises above the token; a commander's bubble
  goes when his face does.

## v2.9.1: a first-time player's tutorial evening, and a second evening's full war

Words and the screen only; no rule changed, every kept war replays as it was.

- **Title:** Settings and Quit stand at the foot of the title, the same place before and after the tutorial is won.
  The tutorial's button says "Loading the war…" at once. **Poke:** does any click on the title land on a button you
  didn't aim at?
- **The battlefield:** your men stand on your side under your portrait, attacking or defending. The brass plates sit
  above the dial. After Fortune the old dice, plates and "Decided." go, and the fallen stand up. **Poke:** a battle
  where Oren attacks you: whose colour stands where?
- **Words that must be true:** "walk-in" only for a land nobody stood in; the report names the road a column came by,
  each of your columns' fate, what a held assault cost, and any Fortune spent. "Up to N" names every land it counts.
  The land card says when men march out. The "If it turns" line says what the reserves are and what stays.
  **Poke:** read the round report against the battles you watched: does any number disagree?
- **The open land:** the tutorial stops you every turn a sheet leaves a land open (round 5's Ridge 3 against 8), the
  plan rings it with "Ridge keeps 3 · Oren could bring up to 8?", and the tutorial's words follow the advisor's plan
  once you take it. **Poke:** does the tutorial ever tell you to do something the plan on your sheet contradicts?
- **Things covering things:** the order card stands off its target; the plan's notes stand off the land names; the
  plan closes a land's popup first. A drag let go over the sea says so. **Poke:** at Large text, anything covered?
- **The plan that empties a land** (round 9): take the advisor's plan when it sends a land's men down the road to the
  rival's land beside it. Its card says "It leaves Cairn with 2 dug in, and Quill could bring up to 6", the map rings
  Cairn, and the seal stops for it, as it would for a sheet you wrote. **Poke:** does the plan ever leave a land open
  without a word?
- **Cards whose men can't stand** (round 9): trade a set when your lands are full. The plan's card says "15 troops: 6
  of them fit on our lands, 9 would go home"; the advisor keeps the cards unless it is the last round; sealing a set you
  traded asks first ("Keep the cards" or "Seal anyway"); the final reckoning says "15 of 24 recruits placed, 9 went
  home". **Poke:** is there a round where the plan still trades for men who go home without saying so?
- **Counting your men** (round 9): the advisor says a land's men as the token draws them ("2 and 2 dug in"); the round
  report gives a line per land of yours that changed ("Wold: 7, +4 recruits, +1 fresh to the garrison: now 12").
  **Poke:** pick a land and check the line against what you saw on the map before and after.
- **The dice table** (round 9): a "−1" stays over every die that lost a man until the throw is taken up; each brass
  plate names its terms under the totals ("6×5+4 men · 1×5+4 men+1 wall"). **Poke:** can you rebuild every total?
- **The ending** (round 9): it covers the map from its first frame; the standings wear the rank you were promoted to;
  the chart's names never print on each other; no "Next income" on the final reckoning. Title buttons and the sword
  plate beside a threatened land say what they are on hover. **Poke:** the "If it turns" list on an attack card (under
  More): does it open on a click, on the words and on the arrow?

## v2.9: open doors, and the plan that explains itself

Screen only; no rule changed, every kept war replays as it was.

- **Open doors:** order an attack and empty the land behind it. A faint dashed arrow comes in from the rival who could
  walk in, "up to N?" at its head; keep more men home and it goes. The attack card shows the column as "GO" and
  "STAY" piles, the STAY edge red while the land is open. At most three doors at once. Settings, "On the map", Open
  doors turns them off. **Poke:** does a door ever look like a promise rather than a possibility? On the Ring or a big
  map, are three doors enough, or too many? Does a door ever show for a land no rival borders?
- **The advisor's plan:** press Advisor's plan. Its attacks are drawn on the map, numbered, each with one reason
  (a capital, a region it completes, "nobody holds it", or the numbers), and the lands it leaves open are ringed. The
  dialog sits on the side away from the plan. Close it and the map is as it was; Use this plan puts it on the sheet.
  **Poke:** is every reason true when you check it against the map? Does a note ever sit under the dialog or over a
  token you need to read, at Large text?
## v2.8.1: your report on b2a5766 (this push)

- **B-019:** order an attack, lower how many go on its card, then click the same enemy land again (or drag the same
  arrow, or press the Attack chip if it shows). **Poke:** the log keeps one `Attack ordered` line, the card opens, and
  the number you chose stays. Probe `v28b` checks it through the board's own click.
- **Your critic's notes on b2a5766, the words:** the weather plate's NEXT ROUND row now says "next round"; a storm's
  report line says "It shut your ports at …" (not "your ships stayed in harbour"); a standing order to charge shows on
  the order card as "⚔ If it turns: CHARGE" in crimson without opening More; a charge that broke is one report line
  with the land held; the sealed Far Postings say "0 of 5 far postings won" and "(the Road: 4 of 5 won so far)", and
  "Under seal" no longer looks like a button. **Poke:** a war with weather and the Charge on; set Charge on one attack
  and look at the card; read the report after a storm and after a charge that fails.

- **A first-time player's first hour (9 Dec, `docs/playtests/1209-ledger.md`):** "Use this plan" no longer moves you to
  the orders (the dial still says ORDERS, the log says the plan is on your sheet); the order card says what the odds are
  against (field and dug in); the log's "Attack ordered" follows the card's number; "X does not border Y" lists what Y
  does border, and no toast outlives the orders; a turn-in that can't be pressed looks it and says a set takes three;
  the Road stands above New War on the title; a rival's words are put away under the pause; a phase banner goes when
  the pointer moves onto it or the map is clicked; the fate marks (red cross, broken banner, chevron) have tooltips;
  the land tip says what the shield is; the advisor's plan names the lands it leaves open; the report joins a road
  clash to the assault that followed and says "at once" only of several commanders; Hurry hurries the dice for the
  order; "Laying out the land…" shows while the 3D land builds; the Road's header names the posting that's next.
  **Poke:** play a first war with the Advisor's plan in round 2; drag to a land that isn't a neighbour; pause while a
  rival is talking; quit mid-war and look at the title; start a war on The Ring with the land on.

- **A second first-time player (9 Dec, round 2):** Pick the best set with one card looks out and says why when
  pressed; a card names what "not your land" costs; a click past a land's cap says "Full: N at most" on the land; a
  click in the regroup says what the regroup is; the first battle that rolls on its own points at Skip battles; an
  attack's card warns when the columns can meet on the road; tooltips for "If it turns", the ≤N tags, a region's dots
  and Score; a film never outlasts its sound by more than 2.5 s. **Poke:** one card in hand, press Pick the best set;
  click a land six times at the regroup; press Auto-roll in the first battle; hover a region's +3 and its dots; win a
  war on a slow machine and listen to the ending.

- **Polish from the pitch book (10 Dec, v2.8.8):** drag an order and the lands it can land on glow while the rest dim;
  in a battle's call, PRESS ON shows its odds on the dial, Reserves theirs and Fall back the men it saves. **Poke:**
  drag from a land to one it doesn't border and let go (no order, and the toast names its borders); drag in the
  regroup from a port; take a battle to a call with reserves at home and read the three buttons at Large text.

- **A by-hand veteran (9 Dec, round 7, v2.8.7):** a land's tip and card say its men once ("11 armies + 3 in the
  garrison = 14 in all"); the token's disc keeps counting who can march after you order them out (a dim 0, the shield
  on its shoulder); the attack box says what stays is the garrison; a land held only by its garrison wears its
  owner's colour; the phase banner goes after 2 s of real time, or at your first click or key; Esc twice over the
  battles never leaves the pause open; Pick the best set looks out with one card; a region one to three lands short
  names them in the tip and the medal standing; the odds line shows the reinforced figure beside the headline; the
  Fortune line, the commanders' stars and a cut log line explain themselves under the pointer; the title's Road card
  holds its words inside its frame. **Poke:** order every marcher out of a dug-in land and watch its disc; look at a
  rival's capital with nobody but its garrison; press Esc, Esc over the report in round 3 of a war; hover the stars.

- **A Road player (9 Dec, round 6, v2.8.6):** in a posting war the round's plate names the posting and its task;
  point at it for the three medals and where each stands now, click it for the Rules, which open on them; a lost
  war's promotion says why; an open posting says two stand open in any order; the record shows the Road (n of 10,
  each posting's best medal) and names posting wars; no advisor prompt after the war is decided; the plan's buttons
  stay put; Fight it again no longer wears the seal; the gold +N square is named. **Poke:** play Posting II and
  watch the plate's walk-in counts after each round; lose a posting and read the rank line; open the record after
  two postings; take the advisor's plan every round and click where its button was.

- **A second-evening player (9 Dec, round 5, v2.8.5):** with your claim standing, the advisor names the claim's lands
  an enemy can out-number however you place, and the cap, and Auto-place fills them first; the last round says the
  claim decides first, then the points; a refusal's note goes when the orders open or a card opens over it; Cancel
  attack is logged; Auto-place keeps its place in the last round; the Score note opens above the table; "Take your
  capital" (not "You's"); one count of cards; tips name the shield's small number and the dice's army size; the
  Road's card says what it gives; a finished war takes the tutorial off the title's first door. **Poke:** complete a
  Secret order on a border land and read the advisor before you place; play the last round with Auto-place; turn in
  a set and compare the roster with the bar; cancel an attack from its card.

- **A fourth first-time player (9 Dec, round 4, v2.8.4):** NEXT clicked while the camera swoops down to a battle no
  longer settles it behind your back (a call that answered nothing); a call with only PRESS ON live isn't asked; the
  ending says the promotion in words at once and finishes its ceremony within 8 s on a slow machine, naming the medals
  the shelf can't hold; Back from the Service record returns to the ending; the first report says how score is counted;
  a battle says what changed since your orders; a fallen capital's line says where the court fled; the walk-in card
  names your long shots. **Poke:** at a battle you ordered, click NEXT repeatedly as the camera swoops down, then play
  the call; win a war and open the Service record, then Back; attack a land its owner can reinforce.

- **A third first-time player (9 Dec, round 3, v2.8.3):** Esc over the battles asks once a war before it skips them
  (a second Esc within 4 s does); "2 attacks on 1 land" in the bar; Review shows the orders first; a land's card counts
  the recruits just placed; the pause names the round on the plate and the round you'd come back to; nothing of one
  report shows under the next; a commander's words stay off the battle's title; plates read "35 beats 7"; ? Dice opens
  mid-field; the first battle says the base is the side; the out turn-in is plain words; an attack's card names the
  most that could reach the land it leaves; the music no longer dies after Quit to title. **Poke:** press Esc once on
  the battle report's map, then again; open ? Dice and press Esc twice; order two columns at one land; Quit to title
  from a round's planning and open the Service Record, listening.

## v2.8: weather, the Charge and the Globe

**Rules 25** for new games. Its two new rules are a table's choice, off in Standard, and with both off a war is exactly
rules 24's: the same 16 AI wars give the arena's fingerprint `c8eb04e0cf68` on v2.6.1, v2.7 and v2.8 (the table's
`arena.gd` line with `n=16 deal=draft levee=3 seed=500`). Every save replays by its own rules. What's new: **weather**
(one region a round under a storm, mud or snow, forecast a round ahead) and a sixth preset, **Foul Weather**; **the
Charge** (a call at a battle settling the rest of it in one throw); an eighth map, **the Globe** (the world of 1812,
48 lands); a battle that lands in picture and sound, no longer; the tutorial counting as the Road's first posting, and
a second leg of five, **the Far Postings**; a rank worn, a ranks page and the honours of war. Each lane's notes are in
`docs/v28/`, and `docs/CHANGELOG.md` (v2.8) has the evidence.

**By design:**
- **Weather and the Charge are off in Standard.** Foul Weather is Standard plus weather; the Charge is in no preset
  (Custom only). Under rules 24, or in a save from before v2.8, neither does anything.
- **The weather never stops an order in the battles.** An order it forbids can't be sealed (the card says why), so the
  report has no "stopped by the storm" line: it says where the weather touched a commander's round.
- **The regroup phase marches under the next round's sky** (it comes after the round's battles).
- **No charge in a melee of fronts, a border clash, the spoils or a scramble,** nor into mud or snow, nor in a war of
  one-roll battles. Fortune can't throw a charge again. Under the Charge order where no charge can be called, the
  officers fight All in.
- **The threat plates say nothing of a charging rival.** They count men, and where they warn a charge takes the land
  less often than fighting it out.
- **A hand-made sheet with two columns across one border that holds six is refused** under rules 25 (the outside
  review, RV-012); under rules 24 it validates as before. No screen or AI writes one.
- **The Globe seats five at most;** the map is built for six, the game has five seats. An order over the Pacific is
  drawn as two arrows, off one edge and in at the other.
- **A tutorial lost writes nothing on the Road.** A tutorial won before v2.8 is credited as bronze, once, when the Road
  next opens. The Far Postings open at five of the Road's ten won, not at the baton; the Marshal still asks for the ten.
- **No rank is worn before the record holds a war,** nor at a table of two people, nor in a test or probe. The honours'
  battles, lands, capitals and odds count from the first war played on v2.8.
- **New voices, sounds and pictures are Claude's picks,** chosen by measure, for Alex to review: 15 lines, 3 sounds,
  the weather's three signs, two How to Play paintings, four medal pictures.

- **Weather** (`engine/weather.gd`, `weather_plate.gd`, `weather_marks.gd`, `weather_facts.gd`). A storm closes the sea
  crossings touching its region, mud holds every border into it to six like a pass, snow lets no surge in. The forecast
  plate under the round's, the region wearing it on the chart and the 3D land (rain, mud, snow; closed crossings struck
  through in red), the cards saying why, the report's line, the advisor's forecasts. **Poke:** start a war with Foul
  Weather (or Custom → Weather) and read the plate in round 1: does the region it names wear it, in 2D and in 3D? Try an
  attack across a crossing struck through in red, from the land card and by dragging; attack into mud with more than
  six; try a surge into snow; play into round 2 and see whether the forecast came true. Then
  `godot --headless --path . --script res://tools/arena.gd -- map=known24 n=6 seats=general,veteran,recruit,hask deal=draft levee=3 weather=1`:
  no `VIOLATION` or `SCRIPT ERROR`, and send its `fingerprint` and `repairs` lines (repairs should be 0). And
  `./scripts/probes.sh v28w` (27 facts): set the land's quality to its lowest and send its two frame-rate lines (with
  the weather falling and without): on software GL the ratio matters, not the numbers.
- **The Charge** (`engine/combat.gd`, `battle_theater.gd`, `order_card.gd`). At a battle call the plate offers "⚔ Charge
  · unlikely 19% (C)", the order card's word and number, and C calls it: a 1.3 s run-in (CHARGE!, the drum, the bark),
  one throw as the engine recorded (men plus twice the die each side, the walls a pip; the winner loses half as many as
  the loser had), and the battle ends. A charge off the log plays the same moment. A standing order of its own; All in
  and Officer's judgment learn it; Hask and Oren love it, Quill never. How to Play has its page. **Poke:**
  `./scripts/probes.sh v28f` (43 facts, a Foul Weather war with the Charge on among them: no charge offered into mud):
  send its length lines (the medians with the feel and without) and the charge's "throw lands N s in". The arena line
  above with `charge=1` (and with `weather=1 charge=1`): send its `charges` line. In a war with Custom → Charge on,
  charge at a fortress (the walls' pip), set "If it turns: Charge" on an order and watch an unwatched battle show its
  charge, and save mid-war with weather and charges, load and play on.
- **The words and voices** (`recap.gd`, `table_talk.gd`, `weather_said.gd`, `banter.gd`). The report's weather line and
  charge line; the advisor's forecast once a round when next round's sky touches you; Hask's storm, Oren's mud, Varek's
  snow; the charge barks, each 1.3 s or less. **Poke:** `./scripts/probes.sh v28v` (9 facts; it waits on the voice
  queue, so if a fact fails send the lines around it). And `tests/test_v28v.gd` under `tools/test_one.gd` (21 checks).
- **The feel of a battle** (`feel_rules.gd`, `battle_feel.gd`, every war). Shake, flash and smoke on each man who falls,
  scaled by the stakes; a drum under a throw that can end it; a spent line wavering; the end heard from the player's
  side; a sting for a capital; a battle under weather wears its sky. No battle is longer and no outcome moves.
  **Poke:** `tests/test_v28f.gd` (24 checks) and probe `v28f` (above). Time a few battles with Space and Escape: they
  should end as instantly as on v2.7. Under Films → Still paintings nothing should shake, flash or fall from the sky.
  On your box the shake rides on frames: it should shake less smoothly, never longer.
- **The Globe** (`maps/globe47.json`, eighth in the map list). Islands make the oceans doors; the Pacific wraps. A
  region's bonus now sits by its own name on every map (it had strayed on six of eight). **Poke:**
  `./scripts/probes.sh v28m` (33 facts) and `v114`, and `tests/test_v28m.gd` (23 checks, wars at 2, 4 and 6 seats replayed to their hashes).
  Order a march from the Sandwich Islands to Japan: no arrow should cross the middle of the map. Send the probe's frame
  costs against the Wide World's. Then
  `godot --headless --path . --script res://tools/arena.gd -- map=globe47 n=6 seats=general,veteran,recruit,hask deal=draft levee=3`
  and its fingerprint.
- **The Marshal's Road** (`game/tour/tour.gd`, `tour_road.gd`, `tour_screen.gd`). A tutorial won is First Command,
  scored by its terms; the tutorial's ending offers On to the Road first; the Far Postings tab, sealed until five are
  won. **Poke:** `./scripts/probes.sh v28t` (29 facts: the real tutorial played and won through the game screen, the
  far sheet sealed and open at four screens). Then
  `godot --headless --path . --script res://game/tour/trial.gd -- posting=quarrel n=10 brains=veteran` and send its
  medals.
- **The career** (`career.gd`, `service_record.gd`, `rank_badge.gd`, `game_over.gd`). The rank worn at the table, on
  the setup card, the ending and the record; the ranks and honours pages; the Road's medal painted; The Far Postings,
  the 30th decoration; RV-011 F1 fixed. **Poke:** `./scripts/probes.sh v28r` (62 facts) and `v27r` (119). If
  `user://career.json` or `user://tour.json` appears on your box after any test or probe, that is a bug.
- **The shell** (`setup_screen.gd`, `howto_screen.gd`, `title_screen.gd`). Eight map cards, every name whole; the
  rules card at thirteen rows (Charge and Weather last); the Rules picker, shut, showing the preset's name alone; How to
  Play's Weather and Charge pages, each saying how to turn its rule on (the weather's: Customize… or Foul Weather,
  every other preset at Fair skies); the title's lit door following the tutorial and the Road; the rank badge top
  right. **Poke:** `./scripts/probes.sh v28s` (104 facts), `v27s` (137) and `v25`. Say if any of the thirteen rows,
  Done or Begin the War is off the screen on yours.
- **New tests:** `test_v28`, `test_v28w`, `test_v28v`, `test_v28f`, `test_v28m`, `test_v28t`, `test_v28r` (the full
  suite here: 1,530 passed, 0 failed). **New probes:** `v28w`, `v28v`, `v28f`, `v28m`, `v28t`, `v28r`, `v28s`.

## v2.7: the war around the war

**Rules 24** for new games. A Standard war resolves exactly as v2.6's did (three wars recorded before any change
replay round for round to the same hashes under rules 23 and 24), and every save replays by its own rules. In a
Standard war the AI commanders draft and plan exactly as v2.6's did (the same 16 AI wars give the arena's fingerprint
`c8eb04e0cf68` on v2.6.1 and here): their grudges lean their plans, and they draft by lot, only in the two new ways
to win. What's new stands around the war: two more ways to win (Capital War and Secret Orders, each won by a claim
held a round), a designed tutorial, rivals who hold grudges and say so, the war's own screen for all of it, a knocked-out player's
ways on, an ending that tells the war, a service record, the Marshal's Road (ten postings with medals), a seventh map
(Breckenridge and Vail), and a shell that fades and asks every question one way. Eight lanes built it at once; each one's
notes are in `docs/v27/`, and `docs/CHANGELOG.md` (v2.7) has the evidence. Your box is the first slow machine to see
any of it.

- **The tutorial is a designed war** (`game/core/tutorial.gd`): the same position, seed and dice every time, five
  rounds. Round 1, Oren's staged sheet empties Ridge and you walk in; round 2, the advisor stops the seal once before
  you empty Ridge beside his men, with Hold Ridge lit (Enter takes it). Rounds 1 and 2 say neither "shield" nor "dug
  in". **Poke:** `./scripts/probes.sh v23` (69 facts; it plays the tutorial twice at 1366×705 at Large, clicked as
  the screen says: once following the lessons, answering the stop with Enter, once sealing anyway). Send its log's
  round-by-round lines: which round each lesson came in, whether the stop came once, and the war's result. If The Gate
  doesn't take the first click, its log says it clicked again: say so. Then `tools/first_war.gd` step 1 as before.
- **The first battle, the order card, the board's marks** (every war). The dice help no longer opens by itself;
  Fortune isn't offered while the odds after the exchange are 90% or more, and "cost you dear" needs a drop of ten
  points; the odds word is chosen from the number beside it (`game/ui/odds_said.gd`: "LIKELY 70%", never "lock"), on
  the order card, the land card, the orders panel and the advisor's plan alike; no land's tip while a card is open.
  **Poke:** `./scripts/probes.sh v27f` (34 facts: a Standard war's first round at three screens: one sword plate at
  most, no big 0 on any land, the card's "N go · X keeps 1 at home" and its odds word, the battle's one line under the
  odds and a storm's reason line, Fortune's plate on a long shot and none at 99%). Say if a line is cut or sits on the
  odds bar.
- **Capital War and Secret Orders** (`engine/victory.gd`, two new presets on the Rules row). **Poke:**
  `godot --headless --path . --script res://tools/arena.gd -- map=known24 n=6 seats=general,veteran,recruit,hask deal=draft levee=3 victory=capitals`
  and the same with `victory=orders`: no `VIOLATION` or `SCRIPT ERROR`, and send each run's `fingerprint` and its
  "how each war was decided" lines. Four-fifths of the map, or standing alone, ends every war first: a Capital war's
  crowns and a sealed order count only when nobody holds the map. Then `tests/test_v27.gd` under `tools/test_one.gd`
  (109 checks, about two minutes here: on your box, longer).
- **Rivals who remember** (`game/core/banter.gd`, `game/ui/table_talk.gd`, `recap.gd`): grudges spoken only on the
  round a rival marches on the one who hurt him, quarrels, the comeback, the last stand, the claim's banner, the round's
  report rewritten (its colours say gain, green, or loss, never a seat's colour; a lost melee gives its numbers; a
  rival's lead comes after your own lines). 165 new lines: 163 voiced (Claude's picks, for Alex to review), two of
  Ysolde's words alone. **Poke:** `./scripts/probes.sh v27v` (65 facts). Its scenes wait for the voice queue, which
  drops a line kept waiting past 5 s, as it should: on your box that is the likeliest miss, so if a fact
  fails send the lines around it.
- **The war's screen** (`objective_*.gd`, `war_watch.gd`, `seal_warning.gd`, the clock in `command_bar.gd`): your
  sealed order on its plate, the crowns, the claim, a knocked-out player's three ways on (Watch on, See how it ends, A
  new war), the planning clock, the seal's walk-in warning (Go back lit: Enter takes it); a claim's page quotes the
  rival's order, then the one thing to do; a duel's roster names its commanders whole; the orders panel says the order
  card's odds word. **Poke:** `./scripts/probes.sh v27w`
  (`PROBE_ARGS=--only=first,orders,hotseat,crowns,seal,clock,fallen` runs parts of it). Send its "See how it ends" and
  "Watch on" lines: how many rounds and moments in how many seconds. On your box time runs slow (v2.6.1), so a count of
  rounds logged and hashes kept matters more than the seconds.
- **The ending and the service record** (`game_over.gd`, `chronicle.gd`, `career.gd`, `service_record.gd`): the
  ceremony, the chronicle, the map played back, ranks and 29 decorations, each a painted picture now. The Road's medal
  is written before the rank is counted, and a record that can't be written says NOT KEPT and claims nothing.
  **Poke:** `./scripts/probes.sh v27r` (119 facts). It checks that the player's own career and Road are untouched: if
  `user://career.json` or `user://tour.json` appears on your box after any test or probe, that is a bug.
- **The Marshal's Road** (the title's new door; `game/tour/`, `game/ui/tour_*.gd`). Ten postings with briefings and
  medals; progress in `user://tour.json`. The briefings are words for now: their voices wait on Alex. The Baton's
  "put them out" counts only rivals you put out, and the Ledger's gold needs round 7 played. **Poke:**
  `./scripts/probes.sh v27t` (35 facts: a Road not yet begun, half walked, after a war won and lost, walked to the
  baton, the sketches, at four window sizes). Then
  `godot --headless --path . --script res://game/tour/trial.gd -- posting=highford n=10 brains=veteran`, which plays one
  fixed-start posting ten times with an AI in the player's seat and prints its medals.
- **Breckenridge and Vail** (`maps/alps23.json`, second in the map list; the alpine land in `game/world3d/`). **Poke:**
  `./scripts/probes.sh v27m` (31 facts: the card, its name whole at both text sizes, the chart and the land at the
  fit, the look: peaks, snow line, pines, forts, blockhouses, Camp Hale's tents, and its frame cost against the
  Marches'). Send its two frame-cost lines: on
  software GL the ratio between the maps matters, not the milliseconds. Also `v204` and `board3d`: the six other maps'
  land should look exactly as before.
- **The shell** (`main.gd`, `title_screen.gd`, `confirm.gd`, `setup_screen.gd`, `howto_screen.gd`): the title's doors and
  lit button, the fades, one dialog, **New War** (it was New Game), "To win" on the setup screen, the How to Play pages
  (both say four-fifths of the map wins at once whichever way to win). Every map's name is whole on New War at Large
  text, across the top of its card. **Poke:** `./scripts/probes.sh v27s` (136 facts). Its OpenGL child opens a
  question over the title and checks the painting goes dark behind it: on your box that is the real renderer, so send its five patch values. And `./scripts/probes.sh v25`:
  one of its OpenGL facts ("the land kept every effect through the war's opening") failed on the PC under load. Say
  whether it passes on yours, and at which step the land settled.
- **New tests:** `test_v27`, `test_v27r`, `test_v27v`, `test_v27t`, `test_v27w`, `test_v27f`, `test_v27m` (the full suite
  here: `CONCURRENT ok passed=1308 failed=0`). **New probes:** `v27s`, `v27w`, `v27v`, `v27t`, `v27r`, `v27f`, `v27m`, and
  `v23` rewritten.
- **The harness:** every probe and the first-time walk are silent now, and probes take turns: one at a time on a
  machine, across every checkout and worktree of the clone. On your box that changes nothing unless two runs overlap;
  if one sits waiting for its turn with nothing else running, say so.

## v2.6.1: your report on f43f499

Tools only (`tools/first_war.gd`, `scripts/await_bots.sh`, `scripts/sync_main.sh`): nothing in the game changed.

- **B-018:** your box runs the game's clock slow. Under 7.5 frames a second Godot gives each frame about 0.13 s of game
  time, so a battle's last word or the report's banner takes minutes there, and the walk acts only every 10 or 15
  frames. It now calls the war still only after 30 s and 120 frames with nothing moving. **Poke:** `tools/first_war.gd`
  step 1, then step 2, as before. Step 1 has 90 minutes for its two rounds now, and step 2 90 for the war. A war still
  going then ends the walk at that line (`the war plays to its end`), with nothing failed after it. If it stalls,
  send the whole `stood still` line: it says for how long, over how many frames, at what rate, and whether a film
  had paused the report.
- **Also:** `scripts/await_bots.sh` and `scripts/sync_main.sh` find a Python that runs on Windows. Linux is unchanged.

## v2.6: the war's chips

No rule change (rules 23), nothing in `engine/` or `session.gd`: every save replays as it was played. Alex's call
C17: the war's chips were 22 to 24 px tall on a 1366×768 laptop. `docs/CHANGELOG.md` (v2.6) has the numbers.

- **The chips:** every chip on the war's bar and under the battle's dice stands 36 px at 1440×900 (25 before),
  about 32 on a laptop. **Poke:** `./scripts/probes.sh v26` (73 facts).
  - It sets the window to four sizes, up to 1920×985. If your screen is smaller, its log says what window it got
    (`the window is … here`), and the facts are about that one.
  - Send its `chip heights` table.
- **The advisor's panel:** his plan, the latest dispatches and the pages of his advice (‹ 1 / 6 ›) share one line
  under his words. His words shrink a point at a time to fit a narrow bar, never below 14 px. **Poke:** any probe's
  shots of the war. Nothing on the bar should run off the foot of the screen: say if a word does.
- **The battlefield's foot** (`game/ui/battle_controls.gd`, peeled out of `battle_theater.gd`): the ROLL dial is
  whole now (it hung 4 px below the screen). Space, Enter, Esc and the calls' letters are unchanged. **Poke:** the
  probes that open battles (v202, v21, v22, v23, v24p).
- **New:** probe `v26`, `game/ui/battle_controls.gd`.
- **Your report on `ec97c35`:** B-013 to B-016 are in the ledger as fixed. B-017 and B-018 were both in our tools:
  - **B-017:** `v204` now expects no seating coat on Compatibility (your box), as `v25_gl` does, and every coat
    elsewhere. **Poke:** `./scripts/probes.sh v204`.
  - **B-018:** the first-time walk counts the report's beats as the war moving on, so a long report on your box no
    longer reads as standing still. A report that stops still fails in 30 s. **Poke:** `tools/first_war.gd` step 1,
    then step 2, as before. On your box step 2 may take over an hour (its limit is 90 minutes).

## v2.5: Dad's laptop

No rule change (rules 23), nothing in `engine/`: every save replays as it was played. A first-time player's
pass aimed at Alex's dad's laptop (integrated graphics, a small screen). `docs/CHANGELOG.md` (v2.5) has it all.

- **OpenGL (the Compatibility renderer), which your box draws in software:** the buildings were near-black and
  the sea grey there. They should be lit, and the sea blue. **Poke:** `./scripts/probes.sh v25` (45 facts; it
  runs a second Godot on OpenGL). Say what its `PROBE` lines report about your renderer.
- **The land's starting step:** on integrated graphics, and on software renderers like your llvmpipe, the land
  now starts two steps down. Every machine also remembers the step it settled on (`land_quality` in the user's
  settings), so your box's land should start lower and stay lower. Say whether your probes run faster for it.
- **A first-time war, end to end:** `tools/first_war.gd` plays it in two launches, as a new player meets it.
  Read its header: it refuses any user folder that isn't fresh. Say if it passes on Linux.
- **The window:** a small screen opens maximized, and a laptop's first launch reads Large text. Neither
  applies in a probe (a probe isn't the main scene); `test_v25` holds the window rule.
- **The save:** it's written beside the slot, then put in place. One that can't be read is set aside as
  `savegame.unreadable.json`, with a line on the title.
- **New tests and probes:** `test_v25`, `v25`, `tools/first_war.gd`.

## v2.4.2: your report on d6c1f58 and 91128e7

B-013 to B-016 are fixed, all in probes, plus one line in the land's watchdog. `docs/CHANGELOG.md` (v2.4.2)
has the evidence.
- **B-013 (v202 hung):** the probe held the whole run to a 60th of a second a frame, and the land's watchdog
  took those held frames for fast ones. On your box the land drew its dearest effects (SSAO, 2× MSAA, four
  shadow splits) in software through every held moment. The watchdog now sees your real frames and steps the
  land down as the game does on a slow machine. The probe holds a 60th only around the clash.
- **B-014 (v22, "then Dad's assault on Mill"):** a battle moves on by itself 2.6 s after it ends. The probe
  waited a minute of your frames there, then fought the next battle by mistake. Fixed.
  **The crash (signal 11) didn't reproduce here** in 15 runs. If it comes back, send the lines after
  `handle_crash` (a debug build of Godot gives function names), your Godot version and your renderer.
- **B-015 (v21, "-1 left standing"):** the same trap at a battle's end. Fixed.
- **B-016 (v24p, the token meshes):** it's your Godot version, not llvmpipe. Before Godot 4.7 an antialiased
  line is drawn about a pixel wider than asked, and the meshes are matched to 4.7's lines. v24p now holds the
  meshes to their 4.7 picture (`tools/shots/ref/v24p_tokens.webp`) on any Godot, and to the old drawing as
  well on 4.7 or later. Its log names your Godot, its renderer and how wide it draws a 2 px line
  (`PROBE Godot …`): say what it says.
- **Poke:** `PROBE_SECS=5400 ./scripts/probes.sh v202 v21 v22 v24p`. All four should pass.
  - Send each probe's `done` line and its `lap` lines (each part's frames and seconds), so we can see where
    your box's time goes.
  - Here, as your box (`PROBE_ARGS=--box=40`), they took 2,234, 1,246, 1,692 and 1,243 frames. Yours should
    need fewer: some waits take real time, not frames.
  - If v202 still runs out of time, its laps say which part ran long.
- **New in the harness** (`tools/probe.gd`): `PROBE_ARGS=--slow=MS` makes every frame take MS longer to draw,
  as yours do (`--box` only moves the game on). Also `p.secs()` (a wait in game seconds) and `p.lap()`.
- **Which Godot do you run?** This brief says 4.5.1; the PC and Dad's build are on 4.7.1.

## v2.4.1: the review round

- **Three lines have voices now:** Imre's "Check." (was a 0.24 s clip), the advisor's "Fortune, favour us now!
  Throw again!" and Quill's Fortune line. **Poke:** `./scripts/probes.sh v23`. Its sound trace should find
  nothing missing. Say which round its war ends in: it can be won early, and then the last lessons go untested.
- **The land's B models** are kept as they were; their pictures are added beside them (`assets/models/land/*_b.png`).
- This push adds the review round's assets and changes no code: your report on d6c1f58 (B-013 to B-016,
  all probes on your box) still stands, and its fixes come next.

## v2.4: Alex's playtest of v2.3.1

**Rules 23** for new games: a commander's fronts make one call together, and a melee's even volley is
fired again. Every older save replays as it was played. The full story is in `docs/CHANGELOG.md` (v2.4),
and each part's notes in `docs/v24/`.

- **The 3D swoop down to a battle and back** (the board's overlay was the cost, not the 3D). On your box this
  is the best test there is of what changed. **Poke:**
  - `./scripts/probes.sh v24p` (29 facts, none of them timings).
  - Run `tools/study/swoop.gd` and say what it measures there: frame times, and how many over 50 ms.
  - The board should look exactly as before: the tokens are drawn from meshes now.
- **Split storms (rules 23):** an AI commander's two columns fall back together, and an old save's split
  retreat is shown for what it is (the column leaves the field and the count). **Poke:** `./scripts/probes.sh
  v24b`, and the arena: `$G --headless --path . --script res://tools/arena.gd -- map=known24 n=40
  seats=general,veteran,recruit,hask deal=draft levee=3`. It now prints split retreats a game (should be 0.00).
  Say what Hask wins: he won more in every table here.
- **Melee ties fired again:** "EVEN VOLLEYS ARE FIRED AGAIN" on the table in a two-front battle.
- **A battle closes by itself** after its last line, and **the charge bugle plays once.**
- **The map** (`./scripts/probes.sh v24m`, 58 facts):
  - the music waits for the intro film;
  - OK lets go of the land;
  - the bare-land warning leaves out the land you invade;
  - a loaded war comes back on its view;
  - the "+N marching in" tab;
  - the introductions on the roll for the order;
  - the ranked garrison shields (wood, brass, steel, gold, the number kept; G no longer cycles them).
- **Faces:** the reactions wait in a review batch, so in a clean clone the game shows the old stills.
  `./scripts/probes.sh v24f` stands in reactions cut from the talk loops. `python3 tools/ludo/test_ludo.py`
  should pass on Linux too.
- **Every war is kept** in `user://wars/` (`game/core/war_records.gd`). **Poke:** play a war from the
  client, then `python3 tools/wars/collect.py` and `tools/wars/replay.gd -- wars/<id>.json`: it should replay
  to every round's hash on Linux too. Never commit the wars your runs make: only Alex's and his dad's belong
  in `wars/`.
- **New tests and probes:** `test_v24`, `test_v24m`, `test_v24w`, `test_v24d`; `v24b`, `v24m`, `v24f`, `v24p`.
- v202 and v22 still hold the game steady (v2.3.1), so give the probes `PROBE_SECS=5400` on your box.

## v2.3.1: your report on d7a840b

- **B-013 and B-014 fixed** (probes, not the game): on your box a frame takes about a second, so the
  clash's half-second shove and a musket ball's third of a second could start and end between frames.
  Both probes now hold the game to a 60th of a second a frame while they watch those moments
  (`p.steady()` in `tools/probe.gd`). That costs frames: about 3,900 for v202 and 2,200 for v22, so
  give them `PROBE_SECS=5400`. **Poke:** `./scripts/probes.sh v202 v22` on your box. They should pass,
  and v202 should never hang. Say how long each took (each probe's `done` line now counts its frames).
  `PROBE_ARGS=--box=40` makes a fast machine draw frames the way yours does, if you want to try one.

## v2.3: the handoff pass

No rule changes (rules 22): nothing in `resolve.gd`, every save replays, and the world's hash is as it
was. The owner is handing the game to their dad, so this pass is about a first-time player's war. It was
tested on Windows under **Godot 4.7.1** (the owner's choice): say which Godot you run.

- **The tutorial, start to finish** (new probe `v23`, the real client on a fresh install's defaults:
  the land, your own battles, your own dice). **Poke:** play the tutorial yourself from the title's
  "First time? Play the Tutorial". Does any lesson contradict what the screen says? Does any SEAL or
  ORDERS ask a question you can't answer?
- **Deployment offers what fits.** The Isthmus dealt 15 to three lands that hold 14 (and on some deals
  10 of 15 fit): it asked about the man who could never be placed. **Poke:** a two-commander game on the
  Isthmus, several seeds: does "N of M placed" ever leave a number you can't place?
- **Recruits with no room aren't asked about.** **Poke:** hold three lands that don't touch each other:
  the log says the extras go home, the tally says "· N no room", and ORDERS goes on without a question.
- **Two lands at one land, priced as two fronts.** The order card ("each a front"), the dispatch's odds
  and the advisor's plan price a split as it fights (`Combat.fronts_capture_rate`), and so does the AI.
  **Poke:** order 6 from Ridge and 5 from Harbor at a Gate of 9: the card should read worse than 11
  from one land. Does the AI still send split attacks it can't win?
- **The mix** (`game/data/levels.json`, a limiter on the master bus): effects no longer drown the
  speech, the music's takes match, the tent's ambience is audible. **Poke:** anything now too quiet or
  too loud? Any clipping when a big volley lands?
- **The words:** How to Play, the dice help and the README now say what the engine does under rules 22
  (fronts, the decisive roll's odds, six behind walls, supply from the capital); "You seiz", "You is
  owed", "You raise… and carries off" are fixed. **Poke:** read How to Play at 1440×900: does any page
  run off the screen? (Its words shrink to fit now.)
- **The window fits the screen** it opens on (Windows/Linux): 85% of it. **Poke:** your resolution, and
  the window size the game opened at.
- **New 3D models** (the B variants of the land's buildings, the quarry, the oasis). **Poke:** the
  Isthmus's Quarry and the Known World's Oasis now have landmarks: do they stand on the land, clear of
  the battlefield?
- The bot's arena command (`map=known24 n=6 … seed=500`) now prints `fingerprint 9890d7d7a2ad` (the AI
  changed; on the PC under 4.7.1 the old one, `548347c5f849`, matched the Mac's before the change). With
  `rules=20` added it prints `f782eba38886`, the same as before this pass: older games' AI is untouched.
- **The review table on Windows** now runs its actions and cancels them (it couldn't before). **Poke:**
  `python3 tools/review/test_review.py` on Linux too: 21 OK.
- **Exported builds:** three maps (the Marches, the Ring, the Thousand Isles) had no data in any export
  until now. **Poke:** if you can export (`./scripts/export.sh`), start a war on each of the six maps in
  the build, not the editor; `tools/export_smoke.gd` does it headless against an exported pack.
- **Fixed: the crash at exit** (signal 11, before this pass too) after a war left in its first second or
  two for a war on another map: the war being left took the new one up and dropped its first land build
  unwaited. **Poke:** `tools/study/quit_early.gd -- frames=120 maps=known24,world30` (and `frames=10,600`)
  must exit 0 on Linux too; `./scripts/probes.sh v23b`.
- New tests and probes: `test_v23`, `v23`, `v23b` (the crash at exit).

## v2.2: Fortune owes you for an exchange it took (rules 22); which dice are rolling where

**A rules change: new games play rules 22.** Older saves replay under their own rules.

- **The rebate.** When someone calls on Fortune against you, the exchange they threw away had gone
  your way, and half its worth now goes into your ledger toward your next favour. The battle says so:
  "… — Dad is owed for it". **Poke:** a melee where the defender spends a favour
  (every invader whose front stood should be owed); a commander already holding three favours (the
  rebate can't push past three); a battle where both sides spend. Does a commander who was "screwed out
  of good rolls" get their star back noticeably sooner, without favours flooding the game?
- **Which dice are rolling where** (melees and free-for-alls). Each pair on the dice table carries a
  tag ("from Ridge"); that front's plate on the field says the same; pairs lie left to right as their
  fronts stand; as a pair is read, a thread in the pair winner's colours (parchment if even) runs from its tag to its front, and the musket balls are
  seen to fly from the side that won the pair at the men facing it. **Poke:** a three-front melee (do
  the tags stay readable, do threads cross?); a big battle with guns (round shot arcs); the 2D chart
  battles (tags on the table, no threads: the chart has no plates); a scramble ("Ridge vs Harbor" tags).
- Arena (40 wars, same seeds, 21 → 22): favours earned 9.6 → 11.8 a game; won from behind 20% → 27%;
  close finishes 5 → 9 of 36; wins unchanged within noise. The bot's arena command
  (`map=known24 n=6 … seed=500`) now prints `fingerprint 548347c5f849`.
- **After the critics (RV-005):** each Fortune call in a melee now names only whom it owes; a
  free-for-all's pairs lie in field order; a man falls when the first ball reaches him. **Poke:** a melee
  of three commanders where the defender and one invader both call on Fortune: does each line name the
  right people?
- New tests and probes: `test_v22`, `v22`.

## v2.1: one commander's columns are separate fronts (rules 21), big battles (this push)

**A rules change: new games play rules 21.** Older saves replay under their own rules.

- **Fronts.** Attack one land from two of yours: it's a melee of two fronts, not one army. The
  defenders' firing line faces both. Your fronts never fight each other; whichever stand when the walls
  fall take it together. **Poke:** two fronts of very different sizes (12 and 3); a two-front attack
  while a third commander also storms the land; two fronts where one falls back and the other takes it;
  a reserves call on one front; a two-front surge. Does every count add up on the map after the report?
  Does the defender feel stubborn but beatable?
- **Border clashes:** now only the column crossing that border fights it. **Poke:** attack a land from
  two sides while its owner marches out at one of them. The other column should arrive untouched.
- **On screen:** the report caption "X from two sides"; in the battle, one face for you with your fronts'
  men side by side on your count ("9 + 9"); the call plate names which front you're calling for. **Poke:** a melee with
  two commanders where one comes from two lands (three fronts). Do the faces and labels still make sense?
- **Big battles:** 14+ men bring horsemen, 18+ a gun with its crew, more at 26 and 30. **Poke:** a
  battle of 40 against 35. Is it readable? Does the frame rate hold? Does the train fall when its army does?
- **The battle's words** ("THE LAST MAN STANDING!", "FALL BACK!") are gone when the next battle opens.
- Arena (40 wars, same seeds, 20 → 21): wins unchanged within noise; attackers took even fights 61% →
  56%; melees 2.4 → 11.4 a game. The AI still judges a joined attack as one force. Say if it now
  blunders into split attacks it can't win.
- New tests and probes: `test_v21`, `v21`.

## v2.0.2: the battle report on the land, made to feel like one (this push)

No rule changes (rules 20). Everything here is how the battle report looks and moves on the land (L).
Play a few rounds with the land on, with **Battle scenes** set to "Map only" and then "Show my battles".

- **Border clashes.** The two arrows charge at each other, meet head-on on the border and push there. When
  the dice land, the winner's drives the loser's back and carries on, its count falling to the survivors.
  On the land the two tin columns stand face to face at the middle of the road; the losers fall and the
  winners march on. **Poke:** two lands very close together (Cairn and Wold on the Known World), a clash
  over a sea lane, two clashes in one round, and a clash you skip past with Next before the dice land. Does
  any arrow stay that shouldn't, or vanish too soon? Does the count on the winner's arrow match the card?
- **The report's camera** leans in on each fight, hops between fights far apart, and goes back to your
  view at the end (Esc or Skip: at once). **Poke:** does it ever put a fight under the battle card or the
  caption at the top? Is it too much motion over a long report? If so, say whether a separate on/off
  switch would help: right now "Still paintings" (Films) is the only way to keep it still.
- **Lands taken** fill with their new colour and the token pops. **Counts** bump gold when they rise and
  red when they fall. **Poke:** after Skip, a whole round's changes fill at once. Does it look right?
- **A region won whole** flares its name in the winner's colours with a ring over each land. **Poke:** two
  regions completed in one round, and a region won then lost again in the same report.
- **Dragging an order** shows the arrow it will make, snapped onto the land under the cursor. **Poke:** a
  march by sea and a surge drag (from the land you're attacking). Does the preview ever point somewhere the
  order won't go?
- **A stage's banner** ("THE ASSAULTS") now slides away when the stage's first fight starts.
- **Turn timer:** let the timer run out with "N recruits still unplaced" up, in a solo game and in
  hotseat. The question should be gone for the next commander and for the battles.
- New probe: `v202` (a clash on the land, told step by step; the same clash out of the battle scene;
  surges clashing; a region won; the camera still with Films off; the timer and the planning question).

**Round two (same push): the garrisons kept, the army swelling, the land made solid.**

- **Placing recruits** on the land: each recruit adds or takes away one figure where the others stand.
  The whole garrison no longer marches in again. Zooming only shuffles them. **Poke:** place and take
  back quickly on one land; zoom in and out during the report. Does any garrison re-march, or any man end
  up in the sea or inside a building?
- **Horse and guns** join a garrison as it grows: a horseman at 10 men, a gun at 16, two of each at 22 and
  30. The 5 infantry figures stay. A big column on the march has a horseman at its head (10+) and a gun at
  its tail (16+). **Poke:** a stack of 30+ on a small coastal land. Does the train spill into the sea or
  over a neighbour's token? Does a column's horseman look right on a sea lane (it boards with the rest)?
- **The land's look:** buildings sit on soft shadows; the moorland villages' green plates are toned down;
  the mountain chalets' roofs no longer read as black holes; more trees, rounder, in copses; firmer light.
  **Poke:** does anything look darker or muddier than before, especially on the "Compatibility" renderer
  (it draws no decals)? Is the frame rate any worse on your machine?
- New probes: `v203` (the garrisons kept, the train), `v204` (the land's look from the same cameras).

## v2.0.1: your critic's crowding notes (this push)

No rule changes (rules 20). These are the fit-zoom crowding notes from the review of e5764ba. Try them at
1280×800 and at 1440×900, on the chart and on the land (L).

- **Crowns.** A capital's crown moves along its token's brow, or shrinks, to keep off another land's name.
  In the Ring's packed middle, where there's no room, the name is written over the crown. **Poke:** is
  any land's name hidden by a crown? Is a smaller crown still easy to read as a capital?
- **Region bonuses on the land.** The "+3" and its pips used to keep a spot found while the land was still
  rising. Now they find a new spot whenever the view settles. **Poke:** on the land, pan, tip and zoom,
  then let go. Does a bonus or its pips ever sit on a name or a crown?
- **Merged fate marks.** Two marks of one kind that would touch are now one disc with a "×2" tab.
  **Poke:** after a round where a land threw back several columns, can you count them? Does a "×2" tab
  cover anything that matters?
- **Tooltips.** A land's tip goes when you seal, when the battles or the round's report open, or when a
  dialog opens. Pointing at the land again brings it back. **Poke:** does any tip stay up when the cursor
  isn't on the board?
- **Esc on Settings.** I couldn't make it fail (direct, from the pause menu, with any control focused).
  If it ever leaves the Settings up, say how you opened them and what you'd clicked last.

## v2.0 (draft): the map and its battles on the land

No rule changes (rules 20), nothing in `engine/` or `session.gd`. The board stands on the map's own
land in 3D (L, or the 3D/2D chip by the zoom buttons, switches it back to the chart), and battles are
fought on that land, with the battle screen's UI unchanged over it. Settings → *The land in 3D* has a
switch for each. The project now renders with **Forward+**. On a Linux machine without Vulkan, Godot
falls back to Compatibility: say which renderer your log's first lines show, and whether the land draws.

- **The board on the land.** The same board (tokens, arrows, names, ceilings, fates, region pips, the
  land card) drawn over the land: straight down it is the chart to the pixel, then the land rises and
  the camera tips back; zoom in and it comes lower. **Poke:** play a whole round on it. Is any token,
  name or plate unreadable over a hill, a wood or the sea? Does any click land on the wrong land (a
  token behind a hill is the one to try)? Does a zoom keep the land under your cursor? Drag to pan:
  does the ground follow your hand?
- **Living lands.** Every held land's garrison stands by its token (one figure for two men, five at
  most), repainted when the land changes hands. A village in every land in its region's style; a
  landmark where the name calls for one (a mill, a gate, a beacon, a haven...); the rules as buildings:
  a star fort on a fortress, a blockhouse on a pass, a quay on a port, a palace at a capital. Ships ride
  the sea and a frigate plies every sea lane. **Poke:** does any building stand in the sea, on a road,
  on a token, or in the middle of a battle?
- **The battle report.** Every live arrow has its column of tin soldiers marching it (in a longboat over
  a sea lane). A battle tips down out of the board's own camera, and rises back to it.
- **L** switches the chart and the land at any moment. Does anything stay behind (garrisons on the
  chart, a missing token, a wrong highlight)?
- **Frame rate.** Say what fps you get on the land (and on which GPU), whole map and zoomed in. On a
  slow machine the land gives up its dearest effects a step at a time (fewer shadow splits and no
  ambient occlusion, then no shadows from the woods and no MSAA, then no shadows, then a lower
  resolution) once it runs under 40 fps for a few seconds: say if you see it change.
- **Compatibility** (Linux without Vulkan): on the Mac with `--rendering-method gl_compatibility` the
  land draws and `v20b` passes; say whether it does for you.

- **The handoff.** The board swoops in, then the same picture tips up into 3D and the land rises. At the
  end the pieces lift off and the land sinks back into the board. **Poke:** any battle. Is there a jump,
  a flash, or a token left floating at either end? Esc and "Skip battles" in the middle of it.
- **Where they stand.** Columns at the border they crossed, boats for a sea lane, the defender split to
  face every front, a border clash on the border. **Poke:** a three-way melee, a landing over a lane on
  the Known World or the Thousand Isles, a border clash. Does any army stand in the sea, in another land,
  or under the title, the call plate or the dice tray?
- **One die, one man.** The front rank aims and fires, and the loser's man drops as the shot lands.
  **Poke:** reserves arriving (more men walk in), a horse going down (four men step up), Fortune's
  rethrow. Do the men standing always match the count?
- **Sound.** A crack per musket, falls that sound like the ground (snow, sand, stone, mud), the drum
  quickening near the end, oars and the beach on a landing; a hurrah when a side wins, horses at the
  gallop, steel at the charge, the guns on a fort's or a capital's walls. Close over the land: wind,
  surf, a ship's timbers.
- **The fight's life.** The front rank reloads after it fires, the winners cheer, the beaten run with a
  look back, the fallen lie where they fell, a gunner fires his cannon and rams the next charge, and
  each army's commander watches from his horse behind it. **Poke:** does anyone stand inside a
  building, or does a building hide a fight from the camera?
- **Fixed: the land's borders.** Round one's land never found where two lands meet (no roads, no passes,
  columns halfway between the hearts). Now every crossing is found (`tests/test_v20.gd`), the roads run
  over them, bridges carry them over the lowland rivers, and columns halt at their real border.
- **Probes** are held to 60 fps now (`tools/probe.gd`): under Forward+ on a 120 Hz screen the frame-
  counting probes ran twice as fast and failed. If any probe is flaky on your machine, say at what fps.
- New probes: `v20` (the real client: a melee at the Gate and a landing), `v20b` (the board on the
  land in the real client: tokens, clicks, zoom, garrisons, the highlights, L, the report's columns, a
  battle out of the board and back), `diorama` (every map's battle), `board3d` (the board over the land).

## v1.14: a senior pass on the polish

No rule changes: new games still play **rules 20**, nothing in `engine/` changed, every save replays
as before, and the arena fingerprints are unchanged. Everything here is what the table shows, says,
and does with a key.

- **B-009..B-012 fixed** (the seat called "You"). **Poke:** play as "You" on the ring with claiming on:
  "Your pick", the tooltip's "You hold 5 of 6", "takes the lead from you." in the recap, "You have been
  defeated". Then watch the battle report for any "You's", "You raises", "You is" or "You has".
- **Fate marks:** half as big again, a broken banner for a scramble lost (not crossed swords), and
  never on a land's name. **Poke:** a busy round 2. Can you tell a scramble lost from a sword plate?
- **CUT OFF** moves under the land's name when a fate mark sits at its walls.
- **A region's bonus and pips** keep off the tokens and the names, on the region's own lands or the
  water off them. **Poke:** every map at 1280×800 and 1440×900, at the fit zoom and zoomed in. Does
  any bonus read as its neighbour's? (The Ring's Crown has no clear spot; it takes the least-covered.)
- **Keys:** a dialog over the table takes the keys; Esc closes Settings, the plan and the dice help;
  ⌘↩/Ctrl+Enter does what the dial does; Space goes on from the round's report (not in its first
  moment). **Poke:** mash Space through a battle report and see the round's report stay up; ⌘↩ with
  the pause menu, the cards or the rules open; C twice.

## v1.13: the map says what the engine knows, and the big moments land

No rule changes: new games still play **rules 20**, and every save replays as before (the arena
fingerprints below v1.12 are unchanged). Everything here is what the table shows and says.

- **Last round's columns carry their fate.** The faint arrows you plan over now say what happened:
  a red cross where a column was thrown back (or fell back, or lost the scramble), and a column
  beaten in a border clash stops halfway, where it died, with a cross there. Hover the land for the
  words ("Varek's 7 were thrown back by Dad.").
  - **Poke:** probe `v113`, and any war on the Isles or the Ring. `tests/test_v113.gd` checks every
    column's fate against the world in whole AI wars on three maps; tell us any cross that sits on a
    land the column actually took, or a clash with no half-arrow.
- **A sword plate on your lands that could be outnumbered next round**, with the most one enemy
  could bring. Your capital rings crimson as soon as it could be outnumbered at all. It updates as
  you place recruits and give orders.
  - **Poke:** it should never cover a number or the garrison shield, and on a crowded map it
    shouldn't be on every land (it needs about 1.5× your men and 3 more).
- **An amber dashed ring (supply maps): a land that holds the road home for others.** The tooltip
  names them; sealing an order that leaves one with a single man warns you.
- **Region pips** beside each region's bonus: one per land, in its holder's colour, biggest holder
  first; a pulsing ring on the last land someone needs. The tooltip adds "Varek holds 5 of 7" and,
  for a region with three ways in or fewer, where they are (Great Vane: two).
- **The land tooltip** now says all of the above; the roster shows each commander's recruits for
  next round (+N); the recruits' breakdown adds up to the total (capital and levée included, only
  lands in supply paying; it used to leave them out). A cut-off land's recruit message no longer
  says "at most 0 (1 + your -1 neighbouring lands)".
- **The recap** tells melees held, scrambles won, fall-backs and capitals taken (it used to skip
  them), names a border clash by the road it was fought on, and opens with a new leader or a
  capital won back.
- **The moments, played harder:**
  - **Against all odds:** any battle won with under a 30% chance, whoever fought, gets a gold shout,
    a fanfare, and "Decided, against N% odds" under the bar. The report's cards say it too.
  - **The last man:** a side down to one man against three or more gets "ONE MAN LEFT" and a
    drum roll; winning with him gets "THE LAST MAN STANDING!". The advisor's close-call lines now
    always play.
  - **The lead:** a new leader on points opens the recap with a flag snap, the roster's crown pops
    across, and the advisor says so when it's our lead won or lost.
  - **The endgame music carries through** the regroup, the battles and the recap of the last rounds
    (it used to drop back to the ordinary themes). The ending's music starts with the tally,
    after the film, not ducked under it; when an AI wins, the advisor's defeat line follows theirs.
  - A capital's fall filmed: the commander's line now plays after the film (it was cut off). The
    court fleeing raises a flag (a sound). The capital-choosing line is voiced.
  - **Poke:** the voice queue. Several moments in one round (a lead change, a region, a capital)
    must never talk over each other or leave the music ducked.
- **Tooling:** `scripts/check.sh` (the short pre-commit check, ~10 s: compile, tool tests, the
  newest test file) and `scripts/probes.sh` (every probe, failing on any `FAIL`, `SCRIPT ERROR` or
  hang). `tools/test_one.gd` no longer plays sessions into the real save slot.
  - **Poke:** `GODOT=godot ./scripts/probes.sh` under Xvfb end to end: it should end without
    `probes: failed:`. `v112` now also checks where each army stands in a three- and a five-way
    scramble.

## v1.13.2: your critic's trims to reading the map

- **Enemy ceilings (`≤N`)** show only on enemy lands that border yours, and on the one you hover.
  - **Poke:** round 2 on the ring and the Isles. Count the numbers on the map. Hovering a far enemy
    land should show its ceiling.
- **The "ways in" line** names its region ("2 ways into Great Vane: …"). An entrance at the land
  you hover says "(here)".
- **The land tooltip** sits beside its land on the outer side, else above or below it, and wraps
  past 400 px.
  - **Poke:** hover lands at every edge and in the middle, at 1280×800 as well as 1440×900. It must
    never cover the land you hover, run off the screen, or sit under the command bar.
- **Fate marks:** a red cross (thrown back), a pale double chevron pointing the way the survivors
  went (fell back), crossed swords (beaten in a scramble). A column beaten in a border clash still
  stops halfway.
  - **Poke:** a busy round 2. Can you tell each fate apart without hovering?

## v1.13.1: fixes from your report on 0b2fe07

- **B-005..B-008 fixed.** Poke: a seat named "You" in the recap, the tooltips and the report ("your",
  "you were"); the round banner while your battle waits for a call; Esc during the swoop; a land two of
  your columns took together (one line: "Your 10 (from A and B) took it.").

## v1.12: the fled court, a fairer Thousand Isles, a war you can hear

New games play **rules 20**.

- **A three-way scramble looks like one.** When three or more commanders march on an empty land, each
  army gets its own ground: left, right, and a row at the back that turns to face whoever it fires
  at. Each ring stands over its own army.
  - **Poke:** probe `v112`, and any war with 4–5 commanders. No two armies should share a side as if
    allied, and nothing should overlap the odds bar.
- **A fallen capital's court** flees to the land deepest among the commander's own (not the biggest
  stack), with one fresh troop and the garrison dug in to the full.
  - **Poke:** conservation and the report (`tests/test_v112.gd` checks both), and what the AI does
    with a capital that's now thinly held.
- **Map amendments.** The Thousand Isles' Great Vane pays 3 under rules 20. A rules 19 save still
  pays 4.
  - **Poke:** load an old Isles save. It must replay (no hash mismatch), and the region labels must
    show the old bonus.
- **Border clashes** clear the beaten column's arrow, even when you skip past its card.
  - **Poke:** Battles: mine, several AI clashes, Space through the report. No arrow may be left for
    a column that died in the field.
- **The war around you:** distant sounds while planning (on the ambience slider), smoke over lands
  that changed hands, and the map's light warming toward dusk in the last rounds.
  - **Poke:** it should never hide a token or number, the seat colours must stay readable at dusk,
    and it should be silent at Ambience 0.
- **B-004 fixed** (the lessons test needed local review data).
- **Fingerprints (Mac, 28 Sep 2026, rules 20)** for `arena.gd -- map=<m> n=6 seats=general,veteran,recruit,hask seed=500`:
  `known24` → `f782eba38886`, `world30` → `d9f01fe55802`. The CLI hashes below are unchanged (the
  CLI plays the old rules).

## v1.11: the review table learns

Mostly tooling: the review table, and how assets get made. What reaches the game:

- **Speech bubbles and subtitles no longer show `*stars*`.** A line like "They dare to sit in
  \*my\* capital?" printed its stars.
  - **Poke:** play a few rounds and watch the commanders' bubbles and the eliminated card.
    `grep -n '\*' game/data/lines.json` lists the lines that carry stars.
- **The volley flash is timed to the shot again.** The redone standing and kneeling volley sheets
  had lost their `shot`/`muzzle` marks, so the flash fell back to default timing.
  - **Poke:** in any battle (probes `v111`, `v18`), the flash and smoke should leave the muzzle as
    the dice land, not before and not from the soldier's chest.
- **The eliminated film is re-encoded smaller** (Theora q5).
  - **Poke:** `v19` plays it; it should look the same as before.
- **Fingerprints (Mac, 27 Sep 2026, rules 19: superseded by v1.12's above)** for `arena.gd -- map=<m> n=6 seats=general,veteran,recruit,hask seed=500`:
  `known24` → `5ccf6e1a9a75`, `world30` → `fdc5601fe4b7`.
  - **Poke:** a different fingerprint on Linux, with no code change between the two runs, means
    the engine isn't deterministic across machines. That would break shared saves: please report it
    first. CLI matches: `cli.gd -- dump --seed 1` → `finalHash=1cce342a`, seed 2 → `a71862b8`,
    seed 3 → `6946e2ea`.

## v1.10: Fortune in every fight (still worth poking)

- Every fight earns Fortune now: clashes, melees, the scramble for spoils. Expect about 1.8–2.1
  favours per commander per war (`arena.gd` prints it).
  - **Poke:** a long human war where the human never gets a favour.
- **Fortune in melees.** The defender, or the commander of any attacking front, can call on it
  after a bad exchange, and the exchange is thrown again for everyone in it.
  - **Poke:** the favour is taken from the right commander (the roster stars), and the rethrow
    shows.
- **Second-wave surges.** A surge into a land your own direct attack just took marches in to hold
  it; a surge into a land that held storms what's left.
  - **Poke:** conservation. No armies appear or vanish (the report's totals).
- **Ties are re-fired.** An even volley is thrown again as its own labelled throw.
  - **Poke:** never four or five dice in one throw without the "fired again" label.
- **The final chart is the same size in all three modes**, with capital markers inside it and
  labels that don't overlap.
  - **Poke:** 1440×900 and larger windows.
- **The CLI and the v13/ui probes** (your B1–B3 from `f5ee031`) should all pass now.

## Standing checks (every push)

- All tests, every probe, the tool tests, and the CLI with `</dev/null`.
- A soak: `arena.gd` on `known24`, `world30` and `isles24`, n=20, with both `deal=draft` and
  `deal=random`. No `VIOLATION` or `SCRIPT ERROR`, and every war ends.
- Screens fit **1440×900**: setup, settings, How to Play, game over. Look for clipped text and
  buttons off-screen.
- A save made mid-war loads and replays to the same world hash (the tests do this; a real save from
  a probe run is better still).
