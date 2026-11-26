# v2.7, the first lane: Dad's first hour (handoff)

Worktree `.claude/worktrees/eloquent-jang-083ea7`, branch `claude/eloquent-jang-083ea7`. Nothing committed.
Test file for the director to register in `tests/runner.gd`: **`tests/test_v27f.gd`**. Probes: **`v23`**
(rewritten) and **`v27f`** (new).

Status: **M1 in, and carried into `v27` by the director** (the designed tutorial, the battle's words, the order
card, the board's marks; `tests/test_v27f.gd` registered there). **M2: Oren's staged rounds are live** on the
rules lane's `scenario.script` (copied from `v27`: `engine/`, `session.gd`, `rules.gd`, `view_events.gd`), and
the one change for the director to carry is The Gate's 6 in `game/core/tutorial.gd` (and `tests/test_v27f.gd`,
30 facts now, `tools/tutorial_study.gd`, `tools/shots/v23.gd`, this note). All of it is in `v27` (5856f3c).

**M3 (26 Nov), the final gate's two probes**, worked on `v27`'s tree copied here:
- **v24b: a regression, mine.** M1 moved a battle's reason ("4 attackers on 1 front against 2 defenders, whose
  whole firing line answers every front") off the screen into ? Dice. In a storm on more than one front that is
  the line that says what the column still fighting faces when the other falls back, and it changes mid-battle,
  so it's back under the odds bar for a storm (a battle with fronts), at 17 (15 px on the laptop; it was 14),
  with the plain rule moved below it (`battle_theater.gd` `_bar_odds`, `_OddsBar._draw`, the rule line's offsets).
  A duel keeps its single plain line, its reason in ? Dice. v27f now holds the storm's line too (its battle is a
  storm from two lands): at 15 px or more, ending above the rule line.
- **v114: the map lane's two lines, refined** (`map_board.gd` `_bonus_spot`, measured, not guessed: a temporary
  log of each region's best spot on and off its own name, on both maps). The Ring's Crown has no clear spot (seven
  lands packed in the middle): its best on its own name covers 32% of a token's box, its best off it 37%. The
  Breckenridge and Vail's Eagle at Large text has a spot off its name over 16%. So no flat price for the own name
  does both (counted like a token, the Crown went onto the tokens; not counted, the Eagle stayed on its letters).
  Now: a spot on its own name isn't clear; where none is clear, sitting on its own name costs a quarter of the box,
  and token cover past a quarter costs six times over, so the bonus leaves its name only for a spot that keeps the
  tokens readable. With that, two more things the search hadn't counted: a land's name weighs 21 times a token
  (it was 3: the Crown chose a land's name over its own), the other regions' names weigh as a land's (Divide went
  onto Tenmile's), and the CUT OFF plates count as a token's box. Result: the Crown at 23% of a token's box,
  clear of every land's name; every alpine region clear of every name at both text sizes. Still seen, and left:
  in v114's picture of a Ring cut to pieces, the Crown's "+7" sits under Wind Gate's CUT OFF plate (before v2.7
  its pips sat on Ember Gate's). Weighing the plates heavier (5 or 21 times) broke one probe or the other.
- **M3's evidence**, on `v27`'s tree at 5856f3c with these changes: **v24b ok 28 facts, v114 ok 23, v27m ok 31,
  v201 ok 24, v27f ok 28 (the new storm-line fact: 15.3 px on the laptop, above the rule line), v23 ok 57;
  check.sh green** (test_v27f, test_v27m and the rest). Files to carry: `game/board/map_board.gd`,
  `game/ui/battle_theater.gd`, `tools/shots/v27f.gd`, this note.

**M4 (26 Nov, afternoon), the pre-walk's five findings on Dad's first evening**, on `v27` at 0b80dd0:
1. **His first battle's rules panel no longer opens by itself.** "How a throw is scored" opened beside the table
   in the first two battles (Settings `dice_help_seen`, from before v2.7) and covered Captain Oren's name, count
   and dice. The plain line under the odds says the rule now, so the panel waits for ? Dice
   (`battle_theater.gd`; the Settings key stays, unread and unwritten).
2. **Fortune isn't offered while the battle is still his.** At 90% or more after the exchange (`STILL_SAFE`) the
   pause asks nothing: the exchange stands by itself, as LET IT STAND would, and the favour waits for a battle
   that needs it. The engine's pause is untouched and his answer is recorded as before (it stands), so a war
   replays as played. "Dear" only for a loss of 10 points or more (`DEAR`): *That exchange cost you: 88% → 81%.*
   In every war, not only the tutorial (round 2's "cost you dear: 99% → 96%" was the finding).
3. **The odds word is the number's.** New `game/ui/odds_said.gd` chooses the word a player reads from the number
   he's shown: near certain at 95 and over (never "lock"; "certain" only where nobody stands to fight), likely 61
   to 94, a toss-up 40 to 60, unlikely 15 to 39, a long shot under 15. On the order card (its folded odds say their
   numbers now: *If they reinforce fully (6): unlikely, 30%*), the land card's *Attack · likely* (the number in its
   tooltip) and the battle's call plate (*From here: likely — 70% to take it*). `Combat.odds_word`, its bands and
   tests, and the AI are as they were. **Still reading "lock", in files not mine:** the Review panel
   (`orders_panel.gd`, war lane: `"Attack · %s" % o["word"]` and its tooltip at 324-326, the word at 392 and 400)
   and the advisor's plan (`counsel.gd` `draft`, voices: *Attack Ridge with 9 from The Gate — lock.*). Each is
   `OddsSaid.of(o)` (or `OddsSaid.word(p)`) in place of the word, one line apiece: the director's call.
4. **No land's tip while a card is open.** `game_screen.gd` `_on_hover` keeps the tip off the screen while a land
   card or an order card is open (its words are still made: probe v24m reads them), and `_tip_watch` takes it
   down the moment a card opens from the click on the land whose tip was up. `tools/shots/input.gd` (not mine,
   one line) closes the surge's card before its "hovering a land shows its card" check.
5. **Round 1 says only what he's been taught.** `t-r1c` drops "(the shield)"; the round's report says "N held
   lands dug in deeper" in the tutorial only from round 3's report on, after the lesson (`Tutorial.says_dug_in`,
   a one-condition hook in `cinema.gd`, the voices lane's file). Seen and left: "1 in the garrison" on the land
   card and the tip in round 1 (the garrison is round 3's idea too); not among the five.
6. **The stop's safe answer is lit, and Enter takes it** (the shell lane's `ConfirmDialog.answers`, Dad's readme:
   "Enter: answer a question with the lit choice"). The stop builds its own buttons, so it never went through
   `confirm.gd`. Now `tutorial.gd` hands its row to `answers(root, [mend_b, anyway, back])`: *Hold Ridge* is lit;
   the arrows and the mouse move the light; Esc stays the war's. It is `load()`ed, not preloaded: `confirm.gd` names
   the `Settings` autoload, and `tests/test_v27f.gd` and `counsel.gd` preload `tutorial.gd`, so a preload (even
   inside the function, which is resolved at compile time) would fail the full runner (CLAUDE.md's gotcha). The
   dead `mend_b.grab_focus` is gone. v23 answers the stop with Enter now, half a second in.
- **M4's evidence**, on `v27` at 0b80dd0 with these changes: **v23 ok 69 facts** (the stop's mend lit, *Hold
  Ridge*, and Enter gave it: the stop closed and Ridge kept 11; the first battle opens no panel;
  three Fortune plates, each under 90% after the exchange, the first at *cost you dear: 85% → 26%* storming Beacon,
  and round 2's 99% → 96% on Ridge asked nothing; the cards read *NEAR CERTAIN 97%* and *LIKELY 86%*; no tip over
  the Docks card or either order card, and Beacon's tip with every card shut; no "shield" or "dug in" in the 24
  lines of rounds 1 and 2), **v27f ok 34** (*LIKELY 70%* at all three screens, *unlikely, 34%* under More; staged:
  *cost you: 94% → 87%* offered without "dear", and at 99% after the exchange no button, no plate, it stands),
  **input ok 11, v24m ok 59, v18 ok 19, v110 ok 8, v26 ok 73, v201 ok 24; check.sh green**.
  Files to carry: `game/ui/battle_theater.gd`, `game/ui/order_card.gd`, `game/ui/land_card.gd`, new
  `game/ui/odds_said.gd`, `game/core/tutorial.gd`, `game/ui/game_screen.gd` (the tip's two hook lines),
  `game/ui/cinema.gd` (voices' file: the one condition and its preload), `tools/shots/v23.gd`,
  `tools/shots/v27f.gd`, `tools/shots/input.gd` (one line), this note.

## What's built

### The tutorial is a designed war (`game/core/tutorial.gd`, `main.gd` `start_tutorial()`)

The same position every time, through contract 1's `config["scenario"]` (`start`, `rounds` 5, `script`), and a
fixed seed (1831), so the dice in it are the same too:

- **We** hold Harbor (the capital, 2 and 1 dug in), Docks (2 and 1) and The Gate (6 and 1, the choke).
  **Oren** holds Ridge (3 and 1) and Mill (2 and 1, his capital).
  **Locals** hold Beacon (1) and Quarry (3), and never march. No claiming, no deployment: it opens on round 1's
  recruits.
- **Round 1, his triumph.** The lessons teach where recruits go (The Gate takes 3: one, plus one for each land
  of ours beside it) before any could vanish, then the game's one idea first: *every order happens at once*.
  The advisor points: Oren has his eye on Beacon; when his men march on it, Ridge is left with one. He strikes
  Ridge from The Gate, sees the card say "9 go · The Gate keeps 1 at home", seals, and walks in. Oren's staged
  sheet (`Tutorial.SCRIPT["1"]`) empties Ridge onto Beacon.
- **The regroup** names it: "That was a walk-in: Oren marched out of Ridge, and we marched into what he left",
  and names the one march worth making, toward Oren (Docks to The Gate).
- **Round 2, his danger.** Ridge faces Oren on two sides; the lesson gives Ridge's room (2), then points at
  Mill, Oren's capital beside it. The card opens on everyone, as it always has, and says "Ridge keeps 1" in
  crimson with "Captain Oren could bring up to 5 from Beacon." At SEAL the advisor stops him, once:
  the map stands back, Ridge is ringed with "−8" over it, Oren's column is drawn coming in from Beacon, and the
  card says *Ridge would keep 1. Every man you send leaves Ridge. Captain Oren could bring up to 5 from Beacon,
  beside it, and his orders happen at the same moment as yours: one man won't stop him.* Its buttons: **Hold
  Ridge** (or **Keep N in Ridge** when the rest would still be worth sending), **Seal anyway**, **Go back**.
  Oren's staged sheet (`SCRIPT["2"]`) throws Beacon's men at Ridge: they break on a Ridge that kept its men,
  or walk into one that didn't.
- **After that** Oren plays as the easy commander he is. Round 3 teaches digging in (the shield) and Fortune
  (the star); round 4 the ≤ and the surge; the last round says only land counts.
- **The guard at the seal** (`Tutorial.stop`, called first in `game_screen.gd` `_seal`): through the whole
  tutorial a sheet that leaves the capital for the taking is stopped, every time (once a turn); the walk-in
  stop above happens once a tutorial. A land is "left open" when a rival's best punch from a neighbour the
  sheet isn't marching on (everyone he could march, plus the most he could place) would take it more than a
  quarter of the time; the mend keeps the fewest that make his attack a long shot. It marks the war lane's
  `walkin_said` for the lands it named, so their seal warning doesn't ask a second time.
- **The board's marks arrive with their lessons** (`Tutorial.marks`): the number, the shield, the crown and
  the +N in round 1; the sword plate with round 2's lesson; the ≤ with round 4's.

### A first battle he can read (`battle_theater.gd`, for every war)

- Under the odds bar, **one plain line at 19** (17 px on the laptop, 23 at 1080p/150%): *The higher throw
  wins the volley; the loser loses a man.* (plus *Behind these walls one more defender fires.* at a fortress or
  a capital; a melee, a scramble and a decisive battle have their own line). The formula ("pips × 5 + the men
  firing...") is the line's tooltip and stays in **? Dice**; the battle's edge ("4 men against 4: both fire a
  full line...") moved from under the bar into **? Dice**. When the battle is decided the line says so.
- **Fortune's plate is honest about a long shot.** Under 15%: *That exchange cost you: 9% → 0%. Thrown again,
  you're back to 9%: still a long shot.*, the button reads *Throw it again anyway* and doesn't shine; the dial
  (LET IT STAND) is the default. Otherwise *That exchange cost you dear: 92% → 50%. Thrown again, you're back to
  92%.* ("dear" only for 10 points or more; M4), and at 90% or more after the exchange it isn't offered at all.
  Every time it's offered the plate's top line says what Fortune is: *✦ Fortune: once a battle, you may
  have a bad exchange thrown again, as if it never happened. You hold 1.*
- The odds head 17 → 18; the dice-tier and Fortune captions under each commander 15/14 → 16.

### An order card that leads with what matters (`order_card.gd`, for every war)

Title; the slider (− / + / the number); then **"5 go · Wold keeps 1 at home"** at 19 bold (crimson when a
rival could walk in, with *"Varek could bring up to 7 from Shoal."* under it); then **Odds LIKELY
72%**; then **More ▾** and **Cancel attack**; then **✓ OK**. Under More (open or shut stays as left for the
session): the odds if they reinforce, Fortune's favours, the reserves, *If it turns*, and *Surge onward…*. A
surge already ordered stays on the face of the card. Its buttons stand `Style.CHIP_H`. The phase's banner
("ORDERS PHASE") gives way when the card or the tutorial's stop opens: in v23's first run a quick click put the
banner over the card's title.

### A board that isn't wearing five marks a land (`game/board/board_marks.gd`, `map_board.gd`)

- **A land whose men all stay home wears its shield on its face**, the count in it, not a big "0" with the
  shield on its shoulder (the walk: "his capital reads a big 0 with four men in it").
- **The sword plate** points where it matters: before the first battles, only on the capital; in later
  reinforcement steps, on the two lands in the worst danger and the capital; in the orders step, only on the
  lands the sheet marches out of, and the capital. `BoardFacts.threats` still knows every threat (the advisor,
  the tooltip and the probes read it).
- **The ≤** stays where v1.13.2 put it (enemy lands beside yours): it is on theirs, never one of the marks on
  yours, and it tells you where to put the men you mean to attack with.

## Every lesson's words, for Alex to read

In the order Dad meets them, as the tutorial's seed plays (numbers are filled in from his board; the key is
what probe v23 checks). Each is the advisor's one idea for that moment; his own advice still shows on the
pages after it.

**Round 1, the recruits**
- `t-r1a`: "Welcome, Commander. Red is ours, blue is Oren's. Each round starts with fresh recruits for our own
  lands. A land takes one, plus one for each land of ours beside it: The Gate can take 3. Click The Gate to put
  them there."
- `t-r1a3`, The Gate full: "The Gate is full. Put the last 2 recruits on Harbor or Docks."
- `t-placed`: "All placed. Press ORDERS on the dial."

**Round 1, the orders**
- `t-r1b`: "Now the heart of the game: every order happens at once. Oren has his eye on Beacon, where the
  locals hold out. When his men march on it, Ridge is left with one. Strike Ridge: click The Gate, then Ridge."
- `t-r1c`, once ordered: "Every man you send leaves home: The Gate keeps 1. Only Quarry's locals
  stand beside it, and they never march. Press SEAL: every order happens at once."

**The regroup, after round 1's battles**
- `t-march`: "That was a walk-in: Oren marched out of Ridge, and we marched into what he left. After every
  round's battles comes the regroup: men may march one land, between our own lands. Drag from Docks to The
  Gate, toward Oren, then press MARCH." (Later regroups: the same without the first sentence; "Nobody needs to
  this time: press MARCH." when no march helps.)

**Round 2, the recruits**
- `t-r2a`: "Ridge faces Oren on two sides now, Beacon and Mill. He could bring up to 10 against it. Ridge can take
  2 recruits (one, plus one for The Gate beside it): put them there."
- `t-r2a3`, Ridge full: "Ridge is full. The other 3 recruits can go on any land of ours."

**Round 2, the orders**
- `t-r2b`: "Mill, under the crown, is Oren's capital, and it borders Ridge. Strike it if you like: click Ridge,
  then Mill."
- `t-r2d`, the attack ordered with everyone: "Press SEAL when you're ready."
- **The stop**, at SEAL (once a tutorial): WAIT, COMMANDER / *Ridge would keep 1* / "Every man you send leaves
  Ridge. Captain Oren could bring up to 5 from Beacon, beside it, and his orders happen at the same moment as
  yours: one man won't stop him." [Hold Ridge] [Seal anyway] [Go back]. (With 2 or more left: "…: 3 may not
  stop him." With men to spare after keeping enough, the first button is "Keep 7 in Ridge".)
- `t-r2e`, after Hold Ridge: "Ridge keeps all 9, and Mill can wait. Press SEAL."
- `t-r2c`, if he keeps enough himself: "Ridge keeps 7, enough to make Oren's attack a long shot. Press SEAL."
- **The capital's stop**, any round (an example; the seed never needs it): *Harbor is our capital* / "This sheet leaves Harbor with 1, and Captain
  Oren could bring up to 6 from The Gate, beside it. Lose it and its two recruits a round go with it."

**Round 3**
- `t-r3a`, the recruits: "See the shield beside each number: the men dug in there. Each round we hold a land,
  one more digs in. They never march, so a land with a shield can send every other man and still stand."
- `t-r3b`, the orders: "The lit star beside your name, top right, is Fortune's favour. Once a battle, when an
  exchange goes badly for you, you may have it thrown again. Spend it while the battle can still be won."

**Round 4**
- `t-r4a`, the recruits: "The ≤ beside an enemy land is the most it could hold once Oren places his recruits:
  what your attack might meet."
- `t-r4b`, the orders: "Surge: after ordering an attack, drag on from the land you're attacking to the next one.
  If the attack wins, the men who took it push on, after every other battle."

**The last round**
- `t-last`, the recruits: "Final round. Score is lands plus region bonuses, counted when it resolves: men left
  standing count for nothing. Place them, then take what land you can, and keep enough at home to hold what you
  have."; the orders: "Final round. Take what land you can, and keep enough at home to hold what you have: only
  land counts when it resolves."

**The battle and the card (every war)**
- Under the odds: "The higher throw wins the volley; the loser loses a man." (+ " Behind these walls one more
  defender fires."); a melee: "Every front throws at the defenders at once; each higher throw kills a man."; a
  scramble: "Every army fires on the others at once; the last one standing takes it."; one throw: "One throw
  each: the higher total wins."
- Fortune's plate: "✦ Fortune: once a battle, you may have a bad exchange thrown again, as if it never
  happened. You hold 1." then "That exchange cost you dear: 92% → 50%. Thrown again, you're back to 92%." or, on
  a long shot, "That exchange cost you: 9% → 0%. Thrown again, you're back to 9%: still a long shot." with the
  button "Throw it again anyway (T)".
- The order card: "9 go · The Gate keeps 1 at home"; when a rival could walk in, in crimson, and under it
  "Captain Oren could bring up to 5 from Beacon."; then "Odds NEAR CERTAIN 97%" (the word from the number: M4).

## Evidence

- `tests/test_v27f.gd` under `tools/test_one.gd`: **30 passed, 0 failed** on the real seam (the new fact: the
  session stages Oren's round 1 itself), no SCRIPT ERROR.
- `./scripts/check.sh`: green (tool tests, compile, test_match, test_properties, test_v24, test_v27, test_v27f,
  test_view_events).
- **The study** (`tools/tutorial_study.gd`, headless), **on the rules lane's real `scenario.script`** (M2,
  copied from `v27`; the session stages Oren's rounds 1 and 2 itself) and The Gate at 6 (Calls made, 9):

  | who, and Oren's first two rounds (40 seeds each, 2000 to 2039) | won | capital held | capital lost in round 1 | walked into Ridge, round 1 | Ridge held after round 2 | rounds (3 / 4 / 5) | margin: by 1 point / by 5 or more |
  |---|---|---|---|---|---|---|---|
  | follows the lessons, Oren staged | **40** | **40** | 0 | **40** | 35 | 25 / 4 / 11 | 5 / 34 (and 1 by 4) |
  | seals anyway at the stop, Oren staged | 39 | 40 | 0 | 40 | **0** | 6 / 4 / 30 | 25 (and 1 lost by 1) / 14 |
  | follows the lessons, Oren's own brain (no script) | 40 | 40 | 0 | 37 | 29 | 21 / 3 / 16 | 9 / 31 |

  `tools/tutorial_study.gd -- n=40 mode=follow|ignore [staged=0]`. The player who follows walks into Ridge in
  every war now by design: Oren's staged sheet empties Ridge onto Beacon (down to the one man a land with
  nobody dug in keeps, as the lesson says: "Ridge is left with one"), and nine march on that one man. With The
  Gate at 4, as first built, seven did, and on the real seam a lone defender held them off in 1 seed of 40
  (2030): he wins a volley 42% of the time, and the staged sheet lets Oren's officers throw back one lost
  exchange. Nine against one fails about once in 400 wars.

  **Oren from round 3, playing his own game, with the grudges rules 24 gives him**: 11 attacks across 66
  rounds of 40 wars (one every six rounds), 3.5 men an attack, 7 assaults on our lands (3 held off), 4 of our
  lands taken in all 40 wars. With his grudges turned off (`grudge=0`, the v2.6 brain from round 3, same seeds):
  11 attacks, 3.5 men an attack, 5 lands taken, and the same 40 wins. In a two-seat war the one he holds a
  grudge against is the one he was going to fight anyway, so the grudge changes nothing he does: he still reads
  as the easy commander he is. (Sealing anyway draws more from him: 18 attacks in 104 rounds, 10 lands taken.)

  The tutorial's own seed, 1831, still marked by `mode=pick` on the real seam: the follower walks into Ridge
  with 9, Oren's staged attack breaks on Ridge in round 2 (4 left and a man dug in), and he wins 8 to 1 after
  all five rounds, every lesson in its round; sealing anyway, Oren walks into Ridge in round 2, and he wins in
  round 3 by taking Mill.
- **On the real seam (M2):** **v23 ok, 57 facts, 148 s**: the walk-in with 9, the stop once in round 2, Ridge
  held with 5, every lesson in its round r1 to r5, capital held, won 8 to 1 after 5 rounds; sealing anyway, Oren
  took Ridge. **v27f ok, 25 facts. `first_war.gd` step 1 on a fresh folder: 0 failed, 108 s. check.sh green.**
  (v23's first run on the seam failed in round 1: its click on The Gate didn't select it, so no attack was
  ordered. It didn't happen again on the rerun; v23 now logs any missed click and clicks again, as a player
  would. Worth a glance in Alex's walk: does The Gate, under the ORDERS PHASE banner, take the first click?)
- Before the seam: **Probe `v23`** (the tutorial at 1366×705, Large text, clicked as the screen says): **ok, 57 facts, 11
  shots, 138 s**. In the real game (Oren's own brain: the seam isn't in yet) it played the seed as the study
  said: placed all 5 recruits by clicking with none sent home; the card read "7 go · The Gate keeps 1 at home";
  his first battle's line at 17.5 px; walked into Ridge (the report: "Walk-in: You took Ridge while Captain Oren
  was away."); the regroup named it; round 2's card "5 go · Ridge keeps 1 at home" in crimson; the stop, once,
  "Ridge would keep 1"; Hold Ridge; Ridge held with 2; every lesson in its own round, r1 to r5
  (t-r1a, t-r1a3, t-placed, t-r1b, t-r1c, t-march, t-r2a, t-r2b, t-r2e, t-r3a, t-r3b, t-r4a, t-r4b, t-last);
  capital held throughout; won 7 to 2 after 5 rounds. The second tutorial, sealing anyway: told plainly, then
  Ridge lost to Oren in round 2, capital standing.
- **Probe `v27f`** (a Standard war on the Known World, Dad against Oren and Quill, at 1440×900, 1440 at Large
  and the laptop): **ok, 25 facts, 17 shots, 35 s**. Round 1's recruits: a sword plate on the capital alone
  (Keep, 5), 6 lands wearing their shield on their face, at most 4 marks on any land of his (Keep); the orders:
  a plate only where the sheet marches out; the card's home line "5 go · Keep keeps 1 at home" at 19.0 / 21.8 /
  17.1 px, the card whole on every screen with every button 30 px or more, More opening the rest on the laptop
  (the reinforce odds, Fortune, *If it turns*) and shutting it again; the battle's line at 19.0 / 21.8 / 17.1 px,
  clear of the odds bar, the formula in its tooltip, the edge in ? Dice; Fortune on a long shot says so and
  doesn't shine, and on a battle worth it, shines. (The Fortune plate is staged in the probe; v23 meets the
  engine's own offer.)
- **Probes `v25` and `v26`** in this tree, with all of the above: **v25 ok, 45 facts, 18 shots; v26 ok, 73
  facts, 48 shots** (the battle's chips 32 px on the laptop, none over the dial or the words). v26's laptop
  battle, the same battle the walk's screenshot showed, now reads "The higher throw wins the volley; the loser
  loses a man." under the odds, where two 9 px lines were.
- **`tools/first_war.gd` step 1**, headless on a fresh user folder: **0 failed, 163 s** (the tutorial reaches
  its first orders and is offered on Continue as "The Isthmus, round 1"; the Known World war after it as
  before). No patch needed.

## Files changed or added

- new: `game/core/tutorial.gd`, `game/board/board_marks.gd`, `tests/test_v27f.gd`, `tools/shots/v27f.gd`,
  `tools/tutorial_study.gd`, `docs/v27/first.md`
- changed: `game/core/counsel.gd` (`lesson()` hands a designed tutorial to `Tutorial.lesson`; the old branch
  stays for a tutorial saved before v2.7), `game/main.gd` (`start_tutorial()` only), `game/ui/battle_theater.gd`,
  `game/ui/order_card.gd`, `game/board/map_board.gd` (also the map lane's two-line `_bonus_spot` fix, as the
  director applied it in `v27`: a region's own name counts as covered), `tools/shots/v23.gd` (rewritten)
- `game/ui/game_screen.gd` (shared): the two preloads, `BoardMarks.apply(self)` in `_refresh`'s planning
  branch, `Tutorial.stop(self)` first in `_seal`, the regroup's words through `Tutorial.march_item`, and the
  deployment banner's words ("Choose your capital (the crown), then place your starting armies", twice).

## Calls made

1. **The tutorial has no deployment.** The scenario start opens on round 1's recruits, so "Name your capital"
   is gone from it; the capital is set (Harbor) and the lesson's first line says red is ours, blue Oren's.
2. **Round 2's mend holds Ridge** rather than sending a token column at a capital behind its walls: the
   advisor raised Mill ("Strike it if you like"), and the stop shows Ridge can't spare the men ("Mill can
   wait"). Keeping one more than Oren could bring still lost Ridge a third of the time, so "open" is measured by
   the odds (more than 25%), and the mend keeps enough for a long shot.
3. **The card still opens on everyone** (the engine's default since v1.0): changing it would change every
   war's feel. What's on the face of the card now says what that costs, and in the tutorial that default is
   what stages the danger.
4. **The ≤ isn't moved** outside the tutorial (it's on the enemy's lands, never one of the five marks on
   yours, and probe v113 pins it); the sword plates and the "0" were what crowded a land of his.
5. **Fortune stays in the tutorial**, taught on its plate the moment it's offered (for everyone) and by the
   lesson in round 3, rather than turned off for it: his first real war has it.
6. **The tutorial's seed is fixed (1831)**, chosen by `tutorial_study.gd mode=pick` from those where the
   follower walks in, is stopped, holds Ridge and wins, the one who seals anyway loses Ridge, and Oren's own
   brain still plays it as designed. "Play again" from the ending deals a new seed on the same position.
7. **The regroup's lesson names a march toward Oren** (`Tutorial.march_pick`), not the chief of staff's first
   (which was Harbor to Docks, away from the fight).
8. Every lesson is one idea, ranked over the advisor's own advice, which still shows on its later pages.
9. **The Gate starts with 6, not 4** (after the real seam came in): nine march on Ridge's lone man instead of
   seven, so the walk-in is by design, not by the dice (see the study). It makes the tutorial no harder for
   Oren's later rounds than before: the follower's numbers are the same within a war or two.

## Needed from other lanes (through the director)

- **rules**: nothing more. `scenario.script` (`Session.staged_for`, `Ai.staged`) takes my sheets as written;
  the study and `test_v27f.gd` use it (they check `staged_for`). If a later rules change moves Oren's play,
  rerun `tools/tutorial_study.gd -- mode=pick n=50 seed=1800` and check 1831 is still MARKED; if not, take a
  MARKED seed into `Tutorial.SEED` and run v23.
- **voices**: two words in `counsel.gd` `advice()` (theirs): the deployment's capital item says "Name our
  capital, Commander" (read as typing a name, finding 8). Suggested: "Choose our capital, Commander: I have
  marked %s with the crown, deep in our lands. Select another of our lands and choose 'Make this our capital' to
  move it. It pays two recruits a round and fights like a fortress."
- **war**: `seal_warning.gd` and my stop both run in `_seal`; mine first. In `v27` the director skips theirs
  in a tutorial war, so the tutorial asks once, in the advisor's words; mine still marks their `walkin_said`
  for the lands it named (harmless now). v23 answers their card with "Seal anyway" if it ever shows.
- **record**: the tutorial's ending (their "Now a real war"); v23 presses "Main menu" or falls back to
  `main.show_title()` if the new ending has none.
- **director**: `tests/test_v27f.gd` into `tests/runner.gd` (done in `v27`); `tools/first_war.gd` needs no patch (the tutorial
  reaches its first orders at once now: it opens on them). Probe `calls`' shot `34_order_card_stance` now shows
  the card folded (the standing order is under More); to keep it showing, one line before its `edit_order`:
  `load("res://game/ui/order_card.gd").more_open = true`. No probe fact depends on it.

## What to poke at

- The tutorial at 1366×768 at Large: the stop's card beside Ridge, and the order card under the phase banner
  when you order within two seconds of it.
- Ignore round 2's stop ("Seal anyway"): the report should say Oren walked into Ridge.
- An ordinary war's round 1: one sword plate at most (the capital's), and no big 0 anywhere.
- Any battle: the line under the odds; ? Dice for the edge; a Fortune offer on a lost cause.
- An order card's More, opened once: it stays open on the next card.

## CHANGELOG words (draft)

**v2.7, Dad's first hour (the first lane).** The tutorial is a designed war: the same position every time, and
its first two rounds staged so the game's one idea lands twice. In round 1 Oren marches out of Ridge and you
walk in; in round 2 you're about to empty Ridge beside his men, and the advisor stops you, once, and shows you
the minus. You can't lose it in round 1, and the advisor won't let you seal away your capital without saying
so. The lessons come one idea a round, naming your own lands: where recruits go, everyone moves at once, what
stays home, digging in, Fortune, the ≤, the surge. For every war: the battle's rule in one plain line you can
read on a laptop (the formula in ? Dice); Fortune's plate honest about a long shot; the order card leads with
how many go, what stays home and the odds, the rest under More; a land whose men all stay home wears its shield
on its face, and the sword plates point only where they matter (the capital before the first battles; the lands
your orders march out of).
Evidence: tests/test_v27f.gd 29/29; probes v23 and v27f; tools/tutorial_study.gd (40 seeds: the player who
follows the lessons wins all 40 and never loses his capital; the one who seals anyway loses Ridge in all 40).
