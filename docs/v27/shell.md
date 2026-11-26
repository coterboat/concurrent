# v2.7, the shell lane: handoff

Branch `claude/v27-shell-2ad4c0`, worktree `.claude/worktrees/v27-shell-2ad4c0`. Nothing committed.
Probe for the director: **`tools/shots/v27s.gd`** (`./scripts/probes.sh v27s`). No test file: nothing here
touches the engine or a session's outcome.

Status: **done.** All six items (the doors, screens that arrive, the dialogs, the setup screen, How to Play,
and the dedication, since taken off: Alex, "don't address him directly just keep it like a normal game"), the three wording fixes from the review of Dad's first hour (M2), and the last item on the
merged `v27` (M3, next): the setup screen for the five presets and the claim, How to Play corrected from the
lanes' final notes, and the seven maps checked at every size.

## The last round, and the map ending every war (the rules lane's RV-008, on `v27` at 43d2df9)

The director's sentence: "Whichever way to win you choose, taking four-fifths of the map, or being the last one
standing, wins at once. In Secret orders, an order completed in the last round wins too, unless someone's claim
has already stood its round."

- **Capital war** (How to Play): THE LAST ROUND keeps the most crowns and points breaking a tie; a new bullet,
  "AT ONCE — whichever way to win you choose, taking four-fifths of the map, or being the last one standing, wins
  at once", in place of the old "80% of the map or the last one standing still ends it at once".
- **Secret orders** (How to Play): a paragraph of its own, "The last round leaves no round to wait: an order
  completed in it wins too, unless someone's claim has already stood its round. If nobody's order is done, points
  decide. And whichever way to win you choose, taking four-fifths of the map, or being the last one standing,
  wins at once." The tip after it now opens "Until you claim, nobody knows your order" ("Until then" had lost
  what it pointed at).
- **The setup's "To win"** reads from this screen's `WIN_WORDS`, not `rules.gd`, so it says the same in its own
  words: Secret orders ends "In the last round, carrying it out is enough, unless a claim already stands.
  Otherwise points.", and both new ways end "80% of the map, or standing alone, still wins at once." (`AT_ONCE`;
  Points already said it). `rules.gd`'s help and its deal's help agree (the rules lane's).
- v27s: the words, both pages holding the sentence, and at each size Secret orders' line (the longest the screen
  says, five commanders) whole in three lines or fewer with Begin the War on the screen.
- Evidence (this worktree holding `v27` at 43d2df9, with only `setup_screen.gd`, `howto_screen.gd`, `v27s.gd` and
  this note changed): **`v27s` ok, 136 facts, 49 shots** (Secret orders' line 3 lines at 1440, Large and the
  laptop; the Capital war's 2; all 23 pages fit at each size); **`v25` ok, 45 facts**; **`check.sh` ok** (13 steps,
  no `SCRIPT ERROR`). Looked at: the Secret orders page, the setup at Large with Secret orders (the Options heading
  gives way, Begin the War on the screen).

## After the gate's pre-walk (on `v27` at 0b80dd0)

A fresh-eyes walk of the gate's screenshots found three things cut off or unlit on this lane's screens.

1. **Every map's name whole at every size** (`setup_screen.gd`). At Large text the list is about 380 px wide and
   left the text column under 140 px, so every name ran past its card ("BRECKENRII") and was cut at the list's edge
   (v2.5's C13 had let that stand). Now a card's words wrap inside it and the card grows to hold them
   (`_card_height`), and where the list is too narrow for any name beside the full-size picture, every card puts
   its name across its top on one line, the picture at 140×88 beside the facts and the blurb (`_fit_cards`,
   `cards_narrow`). All seven switch together, so the list reads as one. At 1440 and on the laptop the names still
   sit beside the pictures; at Large they go across the top. `card_words(path)` gives a probe the labels.
2. **The Road's card holds its words** (`title_screen.gd`). A fresh Road's line ran past the card ("…to a
   marshal's bat"). It reads "Ten postings, from a first command to the baton." (one line, under the card's
   name), and any line now wraps, the card growing for it (`_road_height`), so a long posting's name can't be cut.
3. **The lit answer in the seal's stops** (`confirm.gd`). The two stops at the seal build their own cards, not this
   dialog, with plain buttons: nothing lit, and Enter did nothing (the war hands every key to a card over it).
   `ConfirmDialog.answers(host, [buttons…])` gives such a row what the dialog has: the first (the safe one) lit,
   Enter or Space gives the lit one (not in its first 0.35 s), the arrows and the mouse move the light; Esc stays
   the caller's. `ConfirmDialog.lit_answer(host)` tells a probe which answer is lit. **Each caller needs one line
   (not my files):**
   - `game/core/tutorial.gd` (first lane), the stop, after `row.add_child(back)`:
     `preload("res://game/ui/confirm.gd").answers(root, [mend_b, anyway, back])` ("Hold Ridge" first and lit; its
     `mend_b.grab_focus.call_deferred()` does nothing, since `Style.button` takes no focus, and can go).
   - `game/ui/seal_warning.gd` (war lane), the walk-in warning: keep the two buttons in variables and, after both
     are in the row, `preload("res://game/ui/confirm.gd").answers(root, [back_b, anyway_b])` ("Go back" first and
     lit).
   - Their probes could hold it: `ConfirmDialog.lit_answer(gs._modal) == <the first button>` (v23 at its stop,
     v27w at the seal).

Evidence (this worktree holding `v27` at 0b80dd0, with only these files changed): compile 138, 0 failed;
**`v27s` ok, 132 facts, 46 shots** (new: at each size every map card's name whole on one line, its facts and blurb
inside the card and the list, and beside the picture the facts on one line; at each size the Road's card holding a
fresh Road's line on one line and a long posting's wrapped inside it; a card's own row through `answers()`: the
first lit, the arrows move it, Enter in the first moment does nothing, Enter after gives the lit one);
**`v27m` ok, 31 facts** (at Large its name check now takes the "whole on one line, as the other six" branch, not
C13's; its comment and its Large blurb line still say "cut at the right, C13", now stale); **`v25` ok, 45 facts**
(on the step before the picture's few px; nothing in it measures the cards). Screenshots looked at: the setup at
1440 (as v2.6, the facts on one line) and at Large (names across the top), the laptop title.

## M3 (the last item, on the merged `v27`): what changed since M2

**Run on the merged game.** Every file the director's `v27` worktree changes (118: `engine/`, the session,
rules, career, `game/tour/`, `view_events.gd`, the maps with the High Passes, the other lanes' screens, tests and
probes) was copied into this worktree first, so every check below ran on the merged game. **My files changed
on top of it: `game/ui/setup_screen.gd`, `game/ui/howto_screen.gd`, `tools/shots/v27s.gd`, this note.** The
rest of this worktree's diff is `v27`'s, byte for byte (`main.gd` and `setup_screen.gd` came over with the
first lane's `start_tutorial()` and the map lane's `MAPS` line, untouched).

1. **The setup screen for the five presets** (`setup_screen.gd`). The Rules row offers Standard, Capital War,
   Secret Orders, Recruit, Classic and Custom (from `Rules.PRESET_ORDER`). Each preset has its sentence under
   the row: Capital War "The full war, every rule on, fought for the capitals rather than for points."; Secret
   Orders "The full war, every rule on, and a sealed mission for every commander."
2. **"To win" says what the rules now do: a claim, held a round**, and for a Capital war it counts the crowns
   for this table (`win_words(values, length, seats)`, `crowns_words`):
   - Capital war, five at the table: "To win: Take three of the five crowns and hold them a round: the table is
     told, and gets one round to stop you. Otherwise the most crowns at the last round." (Both crowns in a
     duel, all three at three, three of four or five.) It counts again when a commander is added or leaves.
   - Secret orders: "To win: Carry out your secret order and keep it a round: the table is told what it was,
     and gets one round to stop you. Otherwise points at the last round."
   - With no round limit, the last sentence is "No round limit." Points are as in M2.
   - The count is `crowns_needed(seats)`, the engine's rule (more than half, three at least, both in a duel);
     v27s holds it to `engine/victory.gd` `crowns_needed` on worlds of two to six crowns.
3. **The rules card's Way to win row** (first of eleven, from `Rules.RULES`) fits 1440×900, Large and the
   laptop, set to the war's way to win (v27s facts at all three sizes, a shot of each).
4. **How to Play, corrected from the lanes' final notes** (`howto_screen.gd`):
   - **Capital war**: the crowns stay put (walls, two recruits a round, the crown); **the claim**: more than half
     the crowns as a round ends (three at least, both in a duel), everyone told, one round to take a crown back;
     **the last round**: the most crowns win, points break a tie.
   - **Secret orders**: dealt before the first man is placed; the four kinds in plain words (so many lands; a
     named region and one of your choosing; a named rival's capital, taken and held; the strongholds or the
     harbours); a completed order is a claim that shows it to the table, held a round; two at once, the higher
     score; nobody, points. The road is gone from it (a posting's order only).
   - **The Marshal's Road**: the tour lane's words (ten postings from Oren to Varek, Ysolde and Imre at one
     table; bronze for what it asks, silver and gold more; two always open; the baton).
   - **The service record**: the record lane's (merit buys rank from Ensign to General, the Marshal at the Road's
     end; the Latchkey's, the Forlorn Hope's and the Restoration Cross's feats as the examples; a trophy off every
     commander beaten; a table's war earns no one's honours).
5. **The pages the tutorial teaches from, against the first lane's lessons**:
   - "Attack — and leave home": the attack's card, quoted as it reads: "5 go · Wold keeps 1 at home", crimson
     when a rival could walk in.
   - "Digging in": where nobody can march, the shield stands on the token's face with the count in it.
   - "Reading the map": the sword plate only where it matters (the capital before the first battles; the two
     lands in the worst danger and the capital while placing; the lands your orders march out of).
   - "Fortune": the plate says what a rethrow would win back, and says so when that's only a long shot.
   - "Capitals" (the voices lane's finding, after the carry): "you choose yours at deployment: the advisor marks
     one with the crown, deep in your lands, and 'Make this our capital' on any other land of yours moves it", as
     the advisor's card now says ("name yours… pencils one in" read as typing a name). A v27s fact holds it.
   - Each mode's capital (the rules lane's last pass, `engine/victory.gd` `cap_deploy`: a Capital war's capitals
     are chosen at deployment, sealed and at once, never by the first claim). "Capitals" says the first claim is
     your capital when lands are claimed in turn, then "In a Capital war everyone chooses at deployment, however
     the lands came (its own page)", and ends "(In a Capital war the court never flees: the crown stays where it
     fell.)". "Capital war" opens with a bullet of its own: "THE CROWNS ARE CHOSEN UNSEEN — your first claim is no
     capital here. At deployment every commander chooses one at once, sealed: the advisor marks yours with the
     crown, and 'Make this our capital' moves it. Every crown is shown when the deployment is sealed." ("chooses",
     not "names", by the voices lane's lesson.) A v27s fact reads `cap_deploy` from the engine and holds both pages
     to it, so the words fail if the rule turns back. The setup's "To win" for a Capital war ("Take three of the
     four crowns and hold them a round…") says nothing about how the crowns are chosen, and stands.
   - (The battle's one plain line, "the higher throw wins the volley; the loser loses a man", already agrees
     with "Battles" and "The dice".)
6. **The seven maps**: the High Passes second; at every size each card holds its words (nothing past its
   bottom or its right edge, the blurb whole; at Large text cut at the list's right edge, as Alex let stand in
   v2.5's C13 and v27m still holds), and the High Passes, chosen, sits whole in the list (a shot of each).
7. **The setup's column gives way on a short screen** (`setup_screen.gd` `_fit_column`). Found by the new fit
   facts: five commanders, a two-line "To win" (a Capital war's or Secret orders') and the hotseat note ran
   **past the bottom of a 783-high screen by 41 px at Large text and on Dad's laptop**: the seal's bottom and the
   panel's border cut off. Now the column measures itself and, only when it would run off, gives up a step at a
   time: the Options heading (the rule above it still parts the options from the seats), then some air, then
   some of the seal's height. At Large and on the laptop the heading alone is enough; at 1440×900 nothing gives
   way; with four at the table it all comes back (v27s facts at each size). Measured a frame after a change, so
   the seat rows being replaced don't count twice.

## M2 (after the milestone was carried into `v27`): what changed since

Files changed again since the milestone: `game/ui/setup_screen.gd`, `game/ui/title_screen.gd`,
`game/ui/howto_screen.gd`, `game/ui/confirm.gd`, `game/ui/settings_panel.gd`, `tools/shots/v27s.gd`.

1. **The line under the Rules row is a sentence for a preset** (`setup_screen.gd` `rules_words`, `PRESET_WORDS`):
   - Standard: "The full war, every rule on, as the game is meant to be played. How to Play explains each one."
   - Recruit: "A gentler first war: the lands dealt at random, no capitals, no surges, plain ground."
   - Classic: "Risk II's way: every man in a battle counts, no capitals and no Fortune."
   - Custom keeps the list, as "Your own mix: lands claimed in turn · capitals · …". A preset the rules lane adds
     with no sentence here is said by the words after the dash in its `PRESET_NAMES` entry. The line is 15 px now (14).
2. **One game is a war, everywhere**: the title's **New War**, the setup screen headed **New War**, its button
   **Begin the War**; How to Play's "A new war can deal the lands…". "Campaign" is left to the Road.
3. **The tutorial first on a first launch**: the re-laid title already does it. With nothing saved and the
   tutorial unplayed, "First time? Play the Tutorial" is the first button and the lit one, New War under it
   (v27s fact "a first launch: the tutorial is the first button and the one lit"). With a war saved, Continue
   is first and lit and the tutorial second.
4. **The dialog takes a line under a choice** (for the war lane's ways on, as the director asked): a choice
   may be `[label, Callable, "a line of what it does"]`. Then every answer is 480 wide and a lined one 70 tall,
   its name (21 px bold) over its line (15 px italic); the light gilds the name. Four ways on, three of them
   lined, fit 1440×900, Large and the laptop (v27s facts). The button keeps its label as its text (unseen), so
   `_button(gs, "Watch on")` still finds it.
5. **`main.gd` `start_tutorial()` belongs to the "first" lane now.** I haven't touched its body, and won't.
6. The settings panel arrives in an eighth of a second, as the questions do (still with Films on Still paintings).
7. Wording on the new pages (M2): "A war for the crowns, chosen on the setup screen under Rules." / "A war of
   sealed instructions, chosen the same way." / the record page no longer calls every commander "he".
8. **v27s checks the soft backdrop on OpenGL** too: a second Godot on the Compatibility renderer opens a question
   over the title and checks the painting goes dark behind it (no blank, no magenta) and the panel stands on
   its navy (as v25 does for the land).

**Not done, and why:** the director's optional (4), copying `career.gd`, `session.gd` and `engine/` from `v27`
for real data behind the doors: the Road's card reads `tour.gd` (not in `v27` yet), the record's door is a
plain button with no text from the career, and nothing on the shell's screens reads the session's new seams. It
would only make this worktree's probes run on code that isn't mine.

**For the director, the rename's three lines in files that aren't mine** (each "New Game" → "New War"; **done in
`v27`**, seen at M3):
- `tools/first_war.gd:113` `_click(_button(main.current, "New Game"))` (and the words at :112 and :118): **the
  first-time walk fails without this.**
- `tools/shots/v23.gd:207` `_button(main.current, "New Game") != null`: v23 fails without it.
- `scripts/dad_readme.txt:20` `Then "New Game".`
- (words only, nothing fails: `tools/shots/v17.gd:31` and `tools/shots/v25.gd:302` say "Begin the Campaign" in
  a fact's text; the war lane's defeat choice says "New game" / "A new war".)

## What's built

### 1. The title's two new doors, and a title laid for the eye (`title_screen.gd`, `main.gd`)

- **The doors** (contract 4): `main.show_tour()` and `main.show_record()` open
  `res://game/ui/tour_screen.gd` and `res://game/ui/service_record.gd` (`extends Control`, `var main`, leaving
  by `main.show_title()`). Each is on the title only when `ResourceLoader.exists` says its file is there
  (`main.has_tour()`, `main.has_record()`), so every lane's branch runs on its own. Both work from the war's
  ending too: leaving a war for the Road fades as leaving for the title does.
- **One button is lit**, the one this player most likely wants: **Continue** when a war is saved, else
  **First time? Play the Tutorial** for a player who hasn't played it. Lit = the plate as it is under the
  mouse, its words in gold (`Style.light`). A returning player with nothing saved gets nothing lit and
  New War first.
- **The Marshal's Road is a card**, the tallest thing in the column (100 px against 56): the flag, its name in
  the display face, a line saying where the player stands, and the ten postings as a row of medals (gold,
  silver, bronze where won, a cream ring on the next one, faint rings for the rest). It reads the tour's own
  `res://game/tour/tour.gd` (`POSTINGS` and `progress()`, contract 3b) and says only what the Road is when that
  file isn't there or doesn't answer as the contract says.
  - Not begun: "Ten postings, from a first command to the baton."
  - Under way: "3 of 10 won. Next: The Pass at Highford."
  - Done: "Every posting won. The medals can still be bettered."
- **The rest stand two to a row** under it: Tutorial (once played), How to Play, Service Record, Settings, Quit.
  At its fullest the column is Continue, the first-timer's tutorial, New War, the Road, and two rows of two.
- **The version** sits in the bottom-right corner with the credit: "v2.7 · A SameTime conquest game · art &
  sound made with Ludo.ai" (`main.VERSION`).

### 6. The dedication: taken off

Alex's answer: "don't address him directly just keep it like a normal game". The title carries no dedication
and nothing that speaks to anyone by name: `TitleScreen.DEDICATION` and its line are gone. The bottom-left
corner, under the buttons, stands empty; the version and the credit stay together as one line in the
bottom-right (they read as one thing, and the column of buttons already fills the left). v27s holds it: no
`Dedication` node, no `DEDICATION` constant, no label on the title saying "dad" or "dedicat…".

### 2. Screens that arrive (`main.gd`)

- `_swap` takes a picture of the screen being left (`get_viewport().get_texture().get_image()`) and lays it
  over the screen arriving, then fades it out: **0.28 s**, sliding 44 px the way the player is going (left
  going forward into the setup, How to Play, the Road and the record; right coming back to the title).
  Into a war, and out of one, it takes **0.5 s** and goes toward the map (it grows 5%) or straight back.
- **It never eats a click.** The new screen is built, whole and live under the picture from its first frame;
  the picture ignores the mouse and the keys. A click on the setup's Back with the title's picture still at
  70% lands (probe fact).
- Its time is its own (each frame counts a tenth of a second at most), so the frame a war spends building its
  land can't swallow the fade, and the arriving screen draws once under the picture before it goes.
- **Off with Films set to Still paintings**, the place a player turns motion off. Also off for the first
  screen of a launch (the title still comes up out of the dark by itself), headless, and in every probe
  that doesn't ask (`main.probe_transitions`), so no other probe's screenshot is of a half-faded picture.
- The title doesn't also fade itself up when it arrives over another screen (`fade_in`).

### 3. Dialogs that belong to this game (`confirm.gd`, one hunk in `game_screen.gd`)

- **Every question the game asks is `confirm.gd`**: the title's, the setup's and How to Play's "Start a new
  war?", and the war's pause menu and "N recruits still unplaced" (`game_screen.gd` `_confirm` now hands its
  title, body and choices to it: see the patch below).
- **Dressed**: the screen behind goes soft and dark (a small blur and a vignette, a shader on the backdrop:
  `Confirm.backdrop()`, worn by the settings panel and the setup's rules card too); the painted panel; in a war
  a small gold line saying which war ("THE KNOWN WORLD · ROUND 3"); the title in the display face; a short
  crimson rule; the body centred; **the answers in a column**, 360 × 52 each, the first lit; and a quiet line
  "Enter chooses · Esc goes back". It arrives in an eighth of a second (still, with Films off).
- **The keys**: Enter (or Space) gives the lit answer; the arrows and Tab move the light, and so does the
  mouse as it points; **Esc closes it with no answer**, which every question has as its going back (Resume,
  Keep my war, Go back). An Enter or Space in the question's first 0.35 s answers nothing, so a key still
  coming down from the battles can't answer a question nobody has read. Ctrl-Enter (the war's seal) is no
  answer here, and the war already ignores it under a question.
- **The safe choice first**: "Start a new war?" now reads **Keep my war** first (and lit). The war's own
  questions keep their callers' order, as asked: Resume first; Place them for me / On to the orders / Go back.

### 4. The setup screen (`setup_screen.gd`)

- **"To win:"** under the Rules row, in plain words, from the table's `victory` (absent = domination):
  - Domination: "Lead on points when the last round ends. Hold 80% of the map, or stand alone, and it ends at once."
  - Domination, no round limit: "Hold 80% of the map, or be the last one standing. No round limit." (This
    replaces the separate Conquest note.)
  - Capital war: "Take the capitals. The war is won in the cities, not on points."
  - Secret orders: "Every commander is dealt a secret order. Carry yours out before a rival carries out theirs."
  - A way to win with no words here yet is named by its own label in `rules.gd`.
- **One AI commander, one seat.** Each seat's list greys out the commanders the other seats hold (with a tooltip
  saying so), and a setup saved with two seats the same commander (v2.6 let it be) opens with the later one
  given the first commander nobody holds. "Add a commander" already picked a free one.
- **A Capital war keeps its capitals**: in the rules card, setting No capitals in a Capital war makes it a war
  for domination; setting Capital war with capitals off turns them on. (Contract: the rules lane may decide
  differently; this is the screen's guard only.)
- The screen at its fullest (the Wide World, five commanders, two humans, no round limit) fits 1440×900,
  Large and the laptop (probe facts).

### 5. How to Play (`howto_screen.gd`)

- **Four new pages**, in the pages' own manner (a short opening, then CAPITALISED points, then what it means at
  the table): **Capital war** and **Secret orders** after "Cards and winning", with "Claiming the lands" moved
  beside them (the three are what a table chooses); **The Marshal's Road** and **The service record** at the end.
  Their words are mine for now, drawn from what the rules, tour and record lanes have built so far (the
  crowns staying put, more than half to win; the five kinds of order; ten postings, three medals, two open at a
  time, the baton; Ensign to Marshal, decorations, the six commanders). Correct them from the lanes' notes.
- **A page about something the build doesn't have is left out of the book** (`pages_here`): the ways to win
  when `rules.gd` has no `victory` rule, the Road and the record when the title has no door for them. "Cards
  and winning" ends by pointing to the ways to win only when they're in the book. A page asked for by its
  place in the whole book (`show_howto(n)`, `_open_rules(n)`, the older probes) still opens on that page.
- **The paintings**: `howto_pass` (an army in a mountain pass) is the Road's; `howto_port` (troops embarking at a
  quay) is the regroup's; "Reading the map" takes `howto_draft` (two commanders over the map); the service
  record takes `victory`. `howto_march` is on two pages now (Attack, and Press/reserves/fall back), not four.

## Evidence

On this PC (Godot 4.7.1, Forward+ on an RTX 3070; the OpenGL check on the Compatibility renderer), the final code:

- `./scripts/probes.sh v27s`: **ok, 90 facts, 34 shots, 68 s** (no `FAIL`, no `SCRIPT ERROR`). Its facts by item:
  - the doors: none without their files; this build has neither (so neither is offered); with both (two stand-ins
    shaped as contract 4 says, and a tour file as 3b says) both are on the title, each opens its screen with
    `main` handed over, and comes back by `main.show_title()`;
  - the eye: a first launch's tutorial first and lit; a saved war's Continue first and lit, the tutorial under it
    unlit; a returning player's New War first, nothing lit; the Road the tallest button (100 px), "3 of 10 won.
    Next: The Fourth Posting.", ten medals; its words for a Road not begun, finished, or not in the build;
  - the corners: "v2.7 · A SameTime conquest game · …" in the corner; (since: no dedication anywhere on the title);
  - screens arrive: a probe that doesn't ask cuts as before; New War puts the setup screen there at once, whole,
    under the title's picture, which takes no click; **a click on Back with the picture still at 0.7 and slid
    left lands**; the title arrives whole under the setup's picture; the fade is gone in 28 frames; into a war it
    takes 0.5 s and grows toward the map; with Films on Still paintings, no fade;
  - the questions: answers in a column, Keep my war first and lit; Enter gives the lit answer; an Enter or Space
    in the first moment answers nothing; Esc closes with no answer (the save untouched); the down arrow moves the
    light, Enter there starts the war; the mouse moves the light, a click answers;
  - the war's: the pause menu (Resume first and lit; "THE KNOWN WORLD · ROUND 1" over it); Ctrl-Enter answers and
    seals nothing; Esc closes, Esc opens, Enter resumes; recruits unplaced: Esc is Go back, Enter places them;
    four ways on (three lined) in one column, the first lit, the down arrow gilds the next; Quit to title by a click;
  - the setup: a saved setup with Captain Oren twice mended; every seat's list greys out exactly the others'
    commanders; "To win:" says the way to win, with words for Capital war, Secret orders, no round limit; the
    Rules row offers every preset rules.gd has; **Standard, Recruit and Classic are sentences, only Custom a
    list**; "New War" and "Begin the War", no campaign; No capitals in a Capital war makes it domination;
  - How to Play: the four v2.7 pages; pages for what the build lacks left out (21 of 23 here: the ways to win
    aren't in this branch's rules.gd); "Cards and winning" points on only when they're in; `show_howto(20)` opens
    "Reading the map" whatever is left out; howto_pass and howto_port used, howto_march on 2; every page painted;
  - fits: at 1440×900, Large (1252×783) and the 1366×768 laptop at Large: the title at its fullest and with a
    notice, a question, four ways on, the setup with five commanders (two human, no round limit), and **all 23
    How to Play pages**: nothing off the screen; the title's and the dialogs' smallest buttons 45 to 60 real px;
  - OpenGL: the backdrop darkens the painting behind a question (five patches, 0.25→0.11 … 0.15→0.07), no blank or
    magenta, the panel on its navy; a screen change can take its picture there.
- **On the merged tree's files too** (the director's `v27` at M2: `game/tour/`, `tour_screen.gd`, `tour_road.gd`,
  `tour_medal.gd`, `career.gd`, `session.gd`, `engine/` copied in for the run, then put back): `v27s` **ok, 90
  facts**. With the real `tour_screen.gd` in, the Road is offered; the OpenGL fact holds (5 of 5 patches darker).
  The two OpenGL `FAIL`s the director saw in `v27` came from the M1 `v27s.gd`, whose fact sampled single pixels
  (one in the title's near-black left shade): M2's samples 15×15 patches in the lit painting, values printed.
- `./scripts/probes.sh v25`: **ok, 45 facts** (the title, setup, settings and every How to Play page fit at Large
  on the laptop and at 1440; a laptop's first launch reads Large; "Keep my war" and "Start the new war" found
  and answered by click; the OpenGL land).
- `./scripts/probes.sh v26`: **ok, 73 facts** (the war's chips, unchanged).
- `./scripts/check.sh`: **ok** (tool tests, compile 109 scripts 0 failed, tests/test_v25.gd).
- Screenshots looked at: the title (first launch, war saved, returning, laptop), the fade half-way, the pause
  menu, the recruits question, four ways on (laptop), the setup (1440, Large, five commanders), the How to Play
  pages for Capital war, the Road and the record (laptop), the settings over the soft backdrop, and the OpenGL
  question.
- Not run here: the first-time walk (`tools/first_war.gd`, the director's; it needs its "New Game" line changed
  first, above).

### M3, on the merged `v27` (every file `v27` changes copied in)

- Compile: 138 scripts, 0 failed.
- `./scripts/probes.sh v27s`: **ok, 126 facts, 43 shots**. New since M2: the five presets each a sentence; "To
  win" for a Capital war counting the table's crowns (both / all three / three of four / three of five) and again
  when a commander leaves; Secret orders' line; no round limit; **the setup's count equal to `engine/victory.gd`
  `crowns_needed` for two to six crowns (2 of 2, 3 of 3, 3 of 4, 3 of 5, 4 of 6)**; the four pages saying what
  the rules, the Road and the record do (the record's three decorations checked against `career.gd`'s case, its
  ranks against its ladder); "Attack — and leave home" quoting the card as `order_card.gd` writes it; at each of
  1440, Large and the laptop: a Capital war of five on the screen with its "To win" whole in 2 lines, Begin the War
  whole (the column gave way at Large and the laptop: the Options heading only; at 1440 nothing), the rules card
  with its Way to win row (11 rows) on the screen, seven maps with the High Passes second and every card holding
  its words, the High Passes chosen and whole in the list, the column taking its room back at four; all 23 How
  to Play pages fit at each size.
- The first M3 run caught the setup's column past the screen at Large and the laptop (item 7), and then that the
  column stayed shrunk after the High Passes took the table to four (measured while the old seat rows were still
  in the tree: now a frame later). Both fixed, with facts.
- The OpenGL backdrop fact is now judged on lit patches (0.1 or brighter: a quarter darker) with dim ones only
  required not to brighten: one run had a 0.07 patch go to 0.06, lost in the painting's drift. Two spots moved
  onto the globe and the map, right of the panel.
- `./scripts/probes.sh v26`: **ok, 73 facts** (twice).
- `./scripts/probes.sh v25`: everything but one fact, in its OpenGL child: "on a graphics card the land kept every
  effect through the war's opening" (the land stepped down to 1, then 2). On OpenGL every slow frame counts toward
  a step down, and both runs had the PC at 60–100% CPU with other lanes' headless runs (an arena of 100 wars on
  the Ring, the tour's posting trials). Nothing of mine is in the war or the land (the GL child runs main as a
  script's node, not the current scene, so no screen fade either). **A third run, under four 100-war arenas and a
  posting trial: the same one fact (step 1), 43 others ok.** Not settled whether it's the load alone or the merged
  war's opening costing more frames on OpenGL: it wants a run on a quiet PC.
- `./scripts/check.sh` on the merged tree: **ok** (tool tests, compile, test_match, test_properties, test_v24,
  test_v27, test_v27f, test_v27m, test_v27r, test_v27t, test_v27v, test_v27w, test_view_events).
- **Synced again at the end** (21 files had changed in `v27` since the first copy: `game_screen.gd`, `tour.gd`,
  `tour_screen.gd`, `tutorial.gd`, the voices' and others): compile 138, 0 failed; **`v27s` ok, 126 facts;
  `v26` ok, 73 facts.** `v27`'s copies of my three files hadn't changed since I took them.
- **Each mode's capital, on `v27` at 056bd95** (233 files `v27` had committed since v2.6 and that differed here copied
  in first, its new assets imported): compile 138, 0 failed; **`v27s` ok, 128 facts, 43 shots**, all 23 pages
  fitting at 1440, Large and the laptop; the Capital war page looked at.
- Screenshots looked at: the setup at Large before and after the column fix, the laptop setup with the High Passes
  chosen, the rules card at Large, the Capital war, Secret orders, Road and record pages.

## Files changed or added

- `game/main.gd`: the doors (`show_tour`, `show_record`, `has_tour`, `has_record`, `tour_path`, `record_path`,
  `tour_data`), `VERSION`, the arriving screens (`_swap(next, how)`, `arrives`, `_picture`, class `_Veil`,
  `probe_transitions`), "Keep my war" first.
- `game/ui/title_screen.gd`: the title re-laid (lit button, the Road's card, two-to-a-row, the corners,
  `road_state`, `road_line`, class `_Pips`, `fade_in`; no dedication).
- `game/ui/confirm.gd`: the dialog, rewritten (column, light, keys, kicker, `closed`, `backdrop()`).
- `game/ui/setup_screen.gd`: the "To win" line (`WIN_WORDS`, `win_words`), one commander a seat
  (`_one_of_each`, `_seated`, greyed items), the Capital war guard, the rules card's backdrop.
- `game/ui/howto_screen.gd`: four pages, `pages_here`, `place_of`, `page_of`, `every_page`, the paintings.
- `game/ui/settings_panel.gd`: the soft backdrop.
- `game/core/style.gd`: `Style.light`, `Style.rule`.
- `game/ui/game_screen.gd` (**shared**): one hunk, `_confirm`'s body (the patch below).
- `tools/shots/v27s.gd` (new), `docs/v27/shell.md` (new).

### The one hunk in `game_screen.gd`

`_confirm`'s body only: its callers, `_modal`, the `"planning"` meta and every button's words are unchanged, so
probes v114, v201, v202, v23, soak and the first-time walk read the war's questions as before.

```gdscript
func _confirm(title: String, body: String, choices: Array) -> void:
	## v2.7: the war's questions are the game's one dialog (game/ui/confirm.gd: a column of answers, the
	## first lit, Enter gives it, Esc closes with none). _modal is that dialog while it is up
	if _modal != null:
		_modal.queue_free()
	var modal: Control = preload("res://game/ui/confirm.gd").new()
	modal.title = title
	modal.body = body
	modal.choices = choices
	modal.closed.connect(func():
		if _modal == modal:
			_modal = null)
	_modal = modal
	add_child(modal)
```

## Calls made

1. **The fade is a picture of the old screen over the new one**, not the old screen kept alive: the new screen
   is live from its first frame (so no click is ever eaten), and the screen being left is freed at once, as
   `_swap` always did (no game screen lingering to hear the next war start: the v2.3 crash).
2. **Films set to Still paintings turns the fades off** (and the dialogs' eighth of a second). That is where a
   player turns motion off; there is no separate setting.
3. **Probes see no fade** unless they ask (`main.probe_transitions = true`), so v2.6's screenshots and timings
   stand. Only the main scene (the game itself, and the first-time walk) fades.
4. **The Road is a card above the small buttons, not the first button**: Continue (or the first-timer's
   tutorial) stays first and lit, because that is what the player came back for; the Road is the largest
   and richest thing on the screen, so the eye goes to it next.
5. **Enter gives the lit answer, which is the first**, and the first is the safe one wherever this lane writes
   the order. The war's own questions keep their order (Resume first; Place them for me first), as the brief
   asked: change the dialog, not its callers. Esc is always "go back".
6. **Space answers a question too** (as Enter), held off for 0.35 s after it opens.
7. **Two seats can't hold one AI commander**: greyed in the list, and a saved setup that has one is mended
   on open (rather than refusing Begin).
8. **How to Play leaves out pages for what the build doesn't have**, so a branch without the Road or the ways
   to win doesn't describe them.
9. **The version line is "v2.7"** (`main.VERSION`), beside the credit, bottom right. With the dedication off,
   the bottom left stays empty rather than taking the credit back: version and credit read as one line.
10. **One game is a war**: New War, Begin the War (the director's call from the review of Dad's first hour).
    The title's button had said New Game and the setup screen New Campaign.
11. **A preset is a sentence under the Rules row**, the list only for Custom: the setup screen was where Dad
    would first meet "levée" and "firing line", before the tutorial had taught either.
12. **A choice may carry a line of what it does** (the dialog's third element), so the war lane's ways on can
    be the game's own dialog rather than a panel beside it.

## Needed from other lanes

- **Director**: the `game_screen.gd` hunk and the three "New Game" lines are in `v27`. Carry M3's three files
  (`setup_screen.gd`, `howto_screen.gd`, `v27s.gd`), `title_screen.gd` (the dedication taken off) and this note. Register nothing (no test file). Bump `main.VERSION` if the build ships as something other
  than v2.7. The first-time walk is the one automated run with the fades on (it plays the main scene).
- **Rules**: nothing to change. If `Victory.crowns_needed` changes, `SetupScreen.crowns_needed` must follow
  (v27s fails until it does). A new way to win wants its line in `WIN_WORDS` in `setup_screen.gd`. (The deal's
  help in `rules.gd` now says "except in a Capital war, where everyone chooses theirs at deployment": done.)
- **War**: your defeat offer (`war_watch.gd` `offer`) can now be the game's own dialog:
  `gs._confirm(Recap.defeat_title(fell), still_standing(s), [["Watch on", cb, "The reports run by themselves, at
  speed. Stop when you've seen enough."], ["See how it ends", cb, "…"], ["A new war", cb, "…"], ["Main menu", cb]])`
  gives the column, the light, Enter and Esc, the soft backdrop and the war's name over the title. Esc closes
  it with no choice (connect to the dialog's `closed` signal, via `gs._modal`, for your "watched as it always
  was" default). If you keep your own panel: `add_child(preload("res://game/ui/confirm.gd").backdrop())` in place
  of the dim, and `Style.rule(72, 3)` under its title, to match. Your call.
- **Voices**: `audio.gd:474` `_next_line` prints `Condition "slot >= slot_max" is true` when a queued line's
  callback belongs to a screen already freed (seen leaving a war mid-line in v27s). Harmless, noisy; a
  `is_instance_valid(cb.get_object())` before `cb.is_valid()` would quiet it.
- **Tour, record**: nothing. The title reads `Tour.POSTINGS` and `Tour.progress()` only.

## What to poke at

- The title on a fresh install, with a war saved, and after the tutorial: which button is lit, and does the eye
  go to the Road next.
- Every screen change: title → setup → back; title → How to Play → back; Begin the War → the war; the
  pause menu's Quit to title; the ending's Main menu. Quick, never in the way, and gone with Films on Still
  paintings.
- Click fast through a fade (New War, then Back at once): the click must land.
- The pause menu: Esc opens it, Esc closes it, Enter resumes, the arrows move the light. The recruits question:
  Enter places them, Esc goes back.
- A saved setup from v2.6 with two seats the same commander: the second gets his own.

## CHANGELOG words

> **The shell (v2.7).** The title has two new doors, the Marshal's Road and the Service Record, each shown
> only when its screen is in the build. The title is laid for the eye: the button you most likely want is lit
> (your saved war, or a first-timer's tutorial), the Road is a card of its own with its ten postings as medals,
> and the rest stand two to a row; the version is in the corner with the credit.
> Screens arrive instead of cutting: the one you leave fades over the next (a quarter of a second, half a
> second into or out of a war), which takes your click from its first frame; Films set to Still paintings
> turns it off. Every question the game asks is one dialog now, the pause menu included: the screen behind
> goes soft, the answers stand in a column, Enter gives the lit one, the arrows move the light, Esc goes back.
> "Start a new war?" offers Keep my war first. One game is a war everywhere (New War, Begin the War). The setup
> screen says how the war is won (for a Capital war, how many crowns at this table, and that a claim must be
> held a round), sums up its rules in a sentence for a preset (the list only for Custom), and two seats can no
> longer be the same AI commander. How to Play has pages for Capital war, Secret orders, the Marshal's Road and
> the service record, and leaves out any the build doesn't have; the pages the tutorial teaches from say what the
> board and the cards now show; the pass and port paintings are used at last. Probe `v27s`.

## How to Play words

In `game/ui/howto_screen.gd` `PAGES`: "Capital war", "Secret orders", "The Marshal's Road", "The service record"
(and one sentence at the end of "Cards and winning"), corrected from `docs/v27/rules.md`, `tour.md` and
`record.md` (M3, item 4); "Attack — and leave home", "Digging in", "Reading the map" and "Fortune" brought in
line with the first lane's (M3, item 5). The map lane's line for the High Passes belongs on a Maps page, and How
to Play has none (maps are described on their setup cards): left for the director to place, if anywhere.
