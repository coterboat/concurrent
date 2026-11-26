# v2.7 record lane: what a war leaves behind

Handoff note, kept current. Worktree `.claude/worktrees/v27-record-22c96c`, branch `claude/v27-record-22c96c`.
Nothing committed. Test file for the runner: `tests/test_v27r.gd` (already registered by the director at M1).

## Milestones

| | What | State |
|---|---|---|
| M1 | `Career` (contract 3) and the chronicle's words, with tests | **in** (carried into `v27`) |
| M2 | Taken the rules lane's M1: `own`, `story`, `outcome()` used; the replay kept only for what they don't carry | **in** |
| M3 | The ending as a ceremony, with the director's four review findings | **in** |
| M4 | The map played back (`chronicle.gd`'s film) | **in** |
| M5 | The service record screen (contract 4's door) | **in** |
| M6 | Medal pictures as review batch `v27r_medals` | **in**: 29 pictures (The Reprieve at M8, two takes), and three made again; **34.0 credits** in all (3,030.7 → 2,996.7) |
| M7 | The tour lane's request: a posting's terms, a medal earned in a war lost leads, Back to the Road first | **in** |
| M8 | The rules lane's M2: a Capital war and Secret orders, each won by a claim held through a round, in the ending's words, the chronicle, the playback and the record; The Reprieve | **in** |
| M9 | Alex's word, "Install Claude's picks, I review after": a picture for each of the 29 installed, two of them image edits; his review table left undecided | **in**: 2.0 credits (2,996.7 → 2,994.7); the lane's total **36.0** |
| M10 | The outside review RV-009 (F3, F2) and the pre-walk's three layout findings, from v27 at 0b80dd0 | **in** (below) |

## What's built

**The ending** (`game/ui/game_over.gd`, rewritten around what was there; the painting, the standings and the
chart stay):
- The headline, then **how it was won, in a sentence that names the winner**, from `session.outcome().how` for all
  five ways a war ends (`Chronicle.how_said`; nothing is read off "80%" any more):
  - points: "Quill led on points after 5 rounds, by 1 point." (in a Secret orders war "No sealed orders stood at
    the end." first; in a Capital war with no crown held, "Nobody held a crown at the end.");
  - domination: "Hask held 6 of the world's 7 lands as round 4 ended, where 6 would do.";
  - conquest: "You were the last commander standing, in round 7.";
  - **a Capital war, by the claim**: "Hask held three of the four crowns from round 5 to the end of round 6. The
    claim stood." (or, when it took one more while it stood, "Hask claimed the war with three of the four crowns
    in round 5, and held all four crowns as round 6 ended. The claim stood."); **by the last round's count**:
    "You held the most crowns as the last round ended: two of the four, to Hask's one." / "You and Hask held two
    crowns each as the last round ended, and you were ahead on points.";
  - **Secret orders**: "Hask's sealed orders, carried out: twelve lands held from round 7 to the end of round 8.
    Quill's orders were done as well; the higher score took the war." The order said as what was done: "all of
    the Spine and all of the Crownlands held" (the region of his choosing named from the board), "Vienne, Ysolde's
    capital, taken and held", "the road from A to B opened and held", "six of the nine fortresses and passes held".
- **The closing words printed** (review finding 3): the winner's boast when a rival won, and the advisor's line,
  in quotes under the headline with who said them. The same lines `game_screen.gd` speaks a moment later
  (`Lines` keeps the take it picks for both).
- **The standings in plain words** (finding 4): Points · Lands taken · Walked into · Battles won ("7 of 12") ·
  The dice ("kind", "fair", "cruel", "blessed", "cursed"; the numbers in the tooltip), and one line under the
  table saying what points and the dice are. Card sets moved into the name's tooltip. **In the tutorial (and any
  two-seat war) the short table:** Points, Lands taken, Battles won.
- **A Capital war's crowns** (above the chronicle): "The crowns · 3 of them make a claim", then each crown where it
  stands, whose it was and who holds it, in the holder's colour, the winner's bold: "♛ Throne, Oren's crown: held
  by Hask", "♛ Silk, Hask's crown: still Hask's", "♛ Shoal, your crown: held by Hask".
- **A Secret orders war's orders, every one opened** (above the chronicle): ✔ or ✘, who, the order's title, and
  its words as the packet gave them, in quotes (the order itself, its first sentence, without the "as a round
  ends" they all share; the whole text in the tooltip), then how far it got: "carried out" for the winner's,
  "done", or "0 of 8".
- **The chronicle** in the right column, its full height: "The war, as it will be told", six to ten lines, written
  in one after another. A line is a click target: it opens the map played back at its round. "▶ Watch it played back" under it.
  **It follows the pen**: where the lines run past the panel (at Large text, beside a war's crowns or orders), the
  newest one written is scrolled into sight, so the ceremony rests on the claim and the ending.
- **Honours**, under the chart, when the war was a person's: the rank plate (its name, a bar filling to where this war left it,
  "+10 merit this war. 2 more merit to Major.", the merit's sum in its tooltip), then the decorations: each new
  one dropped in from large with a slight turn, a drum, and a glint across it; ones held before set down quietly
  with ×n. Then the promotion: **the plate counts up through each rank passed** (Ensign, a tap of the drum,
  Lieutenant, another, Captain with a punch and the fanfare), "PROMOTED" over it ("FIRST WAR · PROMOTED" on a
  first war, which reads "YOUR SERVICE RECORD BEGINS" until then), and only then the bar fills and the line says
  the way on from the rank it stopped at ("2 more merit to Major"). Until that beat the line says only the merit
  this war, so no shot of it mid-ceremony can pair one rank with another's next step. As many as the shelf holds at the size the ending is drawn (four at 1440, three at Large), "and
  N more in your service record" past that; the shelf lays itself out again when the window or text size changes.
  A posting's medal on the Road first, bronze, silver or gold (the tour lane's `Tour.war_ended`), or its empty place.
- **A posting** (the tour lane's request): above the chronicle, the posting's name and this war's medal ("Silver,
  up from Bronze", "no medal this time (you hold Gold)"), then each medal's terms ticked ✔ or ✘, then the news: a
  posting whose seal this war broke, or "The Marshal's Road is walked to its end. The baton is yours." **A medal
  earned in a war lost leads**: the headline is "Bronze for The Pass at Highford" in gold, the line under it
  "Commodore Hask took the war on points after 8 rounds, by 3 points, and your task was done all the same", and
  the victory painting behind. **Back to the Road** is the first button after any posting.
  A click anywhere on the ending brings the ceremony to its end at once.
- **The way on:** Play again · **Rematch** (the same seed: the lands dealt as they were) · Service record · Main
  menu. **After the tutorial** (finding 2): **Now a real war** (to the setup) · Play the tutorial again · Service
  record · Main menu. **After a posting:** Back to the Road · Fight it again · Service record · Main menu.
- **Nothing over the headline** (finding 1): while the ending is up, any leader face's bubble (they're
  `top_level`, z 50, in `leader_face.gd`) is taken down the moment it shows. Done from my side, no other file
  touched: `game_over.gd` finds the faces in its parent and calls their own `hush()`.

**The map played back** (`game/ui/chronicle.gd`, the Control half): the game's own board (`map_board.gd`, not
interactive), each round's world from the replay so the tokens, the crowns and the counts are as they stood, and
lands taking their new owner's colour the way they do in the war (the board's ink). A ledger of who holds how many
lands with sliding bars, and under it "So far": the chronicle's lines up to this round, the newest bright; the round
in big type; the chronicle's lines landing on their rounds; a fallen capital
burns a moment. A reel under it: a notch a round, a diamond where the chronicle has a line, a crown where a
capital fell, **a red seal where a claim to the war was made or broken** (and the drum's boom when the reel reaches
it); click or drag anywhere on it. **Beside each name in the ledger: a Capital war's crowns in hand ("♛ 3"), and
"CLAIM" while a claim of theirs stands** (made, not yet broken), to the end for the winner's. ◀ ▶, Space to play or pause, ← →, Home, End, Esc. It plays on its own
when opened, holding each round as long as its words take to read.

**The service record** (`game/ui/service_record.gd`, from the title once the shell wires it; `main.show_record()`):
the name and the tally ("5 wars fought, 3 won · the best run 2 in a row"), the rank with the eight chevrons of the
ladder, its line and what the next asks; the case of 29 (won ones bright with ×n, the rest outlines; a click
shows its plate: what it was for, when it was won, or what it asks); the six commanders with their faces, how hard
they are, the score ("3 – 1", green when ahead), how the last war went, and the trophy taken off them; the wars
fought, newest first, with the decorations each earned. Esc or Back to the title.

**Medals drawn in code** (`game/ui/medal.gd`): a ribbon in its stripes from a bar, a body in its metal
(gold, silver, bronze, blued iron) and shape (disc, cross pattée, star, shield, laurel), its device struck on its
face (28 devices, from a key to a spyglass and a cracked seal), a glint for the pinning. A picture at `assets/medals/<id>.webp`
replaces it once installed (**all 29 are, since M9**: the drawing is the fallback for one Alex rejects, and the posting's
medal, which has no picture). **Unwon: its shadow, the same shade for a picture and a drawing** (`self_modulate`), so
one falling back to its drawing doesn't stand out in the case as a wire outline among shadows.

## Contract 3 as built (`res://game/core/career.gd`)

- `Career.war_ended(session) -> Dictionary`: `{"rank_before", "rank_after", "medals": [id], "first": bool}` as
  the plan says (`rank_*` are what `rank()` returns), and also `"new"` (never held before), `"merit"`
  (`[{"what", "n"}]`), `"counted"` (written), `"again"` (already counted: the same answer as the first time),
  `"table"` (a hotseat war), `"won"`, `"facts"`. **`{}` for a war with no human in it.** Safe to call twice.
- `Career.read()`, `Career.rank() -> {"id", "name", "next", "progress"}` and `"index"`, `"line"`, `"merit"`,
  `"need"`, `"asks"`.
- `Career.versus(ai_id) -> {"wars", "won", "lost", "last"}`. `last` is `""` when they never met **or somebody
  else won the last war they shared** (voices: greet neutrally on `""`).
- Also `Career.MEDALS`, `RANKS`, `COMMANDERS`, `medal(id)`, `holds(id)`, `trophy_of(ai_id)`, `road()`,
  `annals(session)`.
- Written only when the save slot is the player's own, or `Career.PATH` points at the caller's own file. Under a
  test or probe it still says what the war would have earned (`"counted": false`) and writes nothing.

### What it takes from the rules lane (contract 2)

`history[i]["own"]` and `["story"]` are used as the session keeps them; `outcome()` gives the how and its detail
(the margin; a Capital war's `crowns`, `held`, `need`, `since`, `count`; Secret orders' `order`, `also`, `since`),
`crowns()` the crowns and their holders, `orders_of()` each order opened. **The story's `claim` and `claim_broken`**
are told by the chronicle and marked in the playback; **a capital's fall in a Capital war** (`crown`: its founder) is
told as a crown that stays where it stood ("Hask took Cape from Dad, and Quill's crown changed hands again"; no
court flees), and the record counts capitals taken and lost from the story, so a founder taking his own crown back
is neither a capital lost nor one taken (the log counts it as both).
The war is also **replayed** once at the ending (from `setup_dict` and `rounds_log`, each round checked against
its hash): for each round's world (the playback's tokens and crowns), its events (Fortune called on, for The
Honest Die) and the odds each upset was won at (the story says only "under 30%"; The Forlorn Hope asks for
under 25%). A replay that doesn't hold is thrown away: the chronicle is then told from the story, the playback
paints the lands bare from `own`, and The Honest Die and The Forlorn Hope can't be earned that war. With
neither story nor `own` (a v2.6 session), the chronicle tells what `history`, `capital_log` and `cash_log` hold.

## The ranks (merit to reach)

| Rank | Merit | Its line |
|---|---|---|
| Ensign | 0 | You carry the colours, and learn to keep them. |
| Lieutenant | 1 | A platoon answers to you, and watches to see if you flinch. |
| Captain | 5 | A company of your own. Its dead are yours too. |
| Major | 12 | The colonel's right hand, and the one who counts the cost. |
| Colonel | 22 | A regiment marches under your name. |
| Brigadier | 35 | Three regiments, and the first map that is yours to mark. |
| General | 50 | The army is yours. So is the blame. |
| Marshal | 70, **and the Marshal's Road walked to its end** | The baton. There is nobody left to ask. |

**Merit:** a war seen through 1, won or lost; a win adds each rival commander beaten (easy 1, medium 2, hard 3);
a decoration 2 the first time; a posting's medal 1, 2 or 3 (bronze, silver, gold), read live from
`Tour.progress()`. A rank once held is kept. Dad's first won war against one easy rival is about 8 to 10 merit
(Captain); a marshal is some 25 wars and the Road.

## The decorations (29)

Read out when pinned on (**For**), and what the empty place in the case says (**Asks**). *Once*: the career earns it
a single time; the rest can be won again (×n).

| Decoration | For | Asks |
|---|---|---|
| The Campaign Ribbon *(once)* | For a first war seen through to its end. | See a war through to its end, won or lost. |
| The Victor's Laurel *(once)* | For a first war won. | Win a war. |
| The Latchkey | For three lands walked into in one war, each left without a man to hold it. | Walk into three undefended lands in one war. |
| The Bolted Door | For a war won without one land lost to a walk-in. | Win a war of five rounds or more and never leave a door open. |
| The Forlorn Hope | For a battle won at worse than one chance in four. | Win a battle the odds gave you less than one chance in four of. |
| The Restoration Cross | For a capital lost and taken back. | Lose your capital, then take it back. |
| The Ember Star | For a war won after standing last on the table past its midpoint. | Win a war after standing last at its midpoint or later. |
| The Honest Die | For a war won without once calling on Fortune. | Win a war with Fortune at the table and never ask her for a second throw. |
| The Black Dice | For a war won with the dice against you from the first throw to the last. | Win a war the dice did their best to lose you. |
| The Iron Crown | For a war ended early: the world held, or no rival left standing. | End a war before its last round. |
| The Crownbreaker | For two capitals taken in one war. | Take two capitals in one war. |
| The Broken Sword | For a commander driven from the war by your hand. | Take a rival's last land. |
| The Hair's Breadth | For a war won on points by three or fewer. | Win on points by three or fewer. |
| The Last Square | For a lost war fought to its last round, the capital never taken. | Lose a war on points with your capital still your own. |
| The Crossed Sabres | For ten battles won in one war. | Win ten battles in one war. |
| The Grand Table | For a war won against three rivals or more. | Win a war with three or more rivals at the table. |
| The Sealed Packet | For secret orders carried out to the letter. | Win a Secret orders war. |
| The Throne Room | For a Capital war won: the crowns held, and the war with them. | Win a Capital war. |
| **The Reprieve** (v2.7, M8) | For a rival's claim to the war broken by your hand, with a round to do it in. | Break a rival's claim to the war: take back a crown, or undo an order carried out. |
| The Triple Laurel *(once)* | For three wars won running. | Win three wars running. |
| The Long Service Stripe *(once)* | For ten wars seen through. | See ten wars through. |
| The Wanderer's Compass *(once)* | For wars won on five different maps. | Win on five different maps. |
| The Six Standards *(once)* | For every commander beaten at least once. | Beat all six commanders. |
| The Captain's Spurs | Taken from Captain Oren, beaten in the field. | Win a war with Captain Oren at the table. |
| The Commodore's Pennant | Struck from Commodore Hask's mast, the day he lost. | Win a war with Commodore Hask at the table. |
| The Governor's Ledger | Governor Quill's own book, closed for him. | Win a war with Governor Quill at the table. |
| The Marshal's Baton | Grand Marshal Varek's baton, handed over without a word. | Win a war with Grand Marshal Varek at the table. |
| The Viceroy's Seal | Viceroy Ysolde's seal, off her own hand. | Win a war with Viceroy Ysolde at the table. |
| The Admiral's Glass | Admiral Imre's spyglass. She saw it coming, and it came. | Win a war with Admiral Imre at the table. |

The exact thresholds: The Black Dice is the dice's swing at −2.0 battles or worse (the standings' "cruel" is
−0.75); The Honest Die wants five battles fought and the war read back; The Bolted Door five rounds.

## The chronicle (a real one, seed 281, Known World, three seats)

> Dad sat down to the Known World against Grand Marshal Varek and Captain Oren.
> R1 The whole of Midsea answered to Varek now: four more men a round.
> R1 Varek led from the first round and was never headed.
> R2 The whole of Eastshore answered to Varek now: three more men a round.
> R3 Oren took Reef, and Varek's court fled with what it could carry.
> R3 Varek walked into two lands left without a man to hold them.
> R4 Varek took Reef back.
> R5 Pass, Oren's capital, fell to Varek.
> R5 And again: Varek walked into two more lands their own commanders had left empty.
> After six rounds the count stood 25 to 9 to 2. The war was Varek's.

Everyone by their full name the once, in the opening; after that a commander by the name a chronicler would use
(Varek, Oren), a person by theirs. "You" reads in the second person throughout ("your capital", "you were never
caught", "The war was yours."). Kinds told: the opening; a capital's fall and its taking back; who drove whom out;
a region won (or taken whole from a rival, or broken); walk-ins (and "And again" the second time); battles won or
held against the odds, with the men; the lead taken, the last change of it named as **the round it swung**, or a
winner who led from the first round; the first blow; a single round's sweep; the hardest round; a rival's
high-water mark; a big set of cards; the ending, by how it was won. Each line has two turns of phrase where it
recurs, picked by the war's seed: the same war reads the same every time.

## The medal pictures (installed as Claude's picks; Alex reviews after)

Batch `v27r_medals` in the review table (`Review Table.command`, or `python tools/review/review.py serve --open`),
29 items in two groups (decorations, trophies). Each is a hand-painted decoration on its ribbon, cut out, set on
a 2:3 transparent canvas (`assets/medals/<id>.webp`, 256×384). **The batch lives in this worktree's `review/`
(gitignored)**: to review it in the main checkout's table, copy `review/v27r_medals/` across whole (its `raw/` and
`.takes/` with it).

**M9, at Alex's word ("Install Claude's picks, I review after"):** every one of the 29 is installed as my pick,
through the batch's own install step: `python tools/ludo/v27r_content.py --install --picks`. **His review table is
left as it was, every item undecided**: no verdict is written for him. Each item's text says it's my pick (and why,
where it's worth a second look), and the picked take's chip says "Claude's pick". **His verdicts win**: the table's
**Install accepted** installs the take he accepts, takes out one he rejects (picture and `.import`: the decoration
goes back to its drawing), and leaves my pick where he hasn't decided. **Redo rejected** folds his note into the prompt
(about 1 credit each).

What I picked, and what to look at twice:
- **25 are the only take there is**, and each shows its device in its metal and shape. Two to look at twice: **The Long
  Service Stripe**'s ring has twelve stars, not ten; **The Commodore's Pennant** is a chequered flag on a staff more
  than a long pennant on a mast (the weakest pick: it is near The Campaign Ribbon's flag).
- **The Honest Die: take B** (take A was a button with five holes). **The Wanderer's Compass: take B** (take A a plain
  star).
- **The Broken Sword: take D, an image edit of take C.** Takes A to C drew the blade whole, asked three ways. **The
  Reprieve: take C, an image edit of take B**, whose seal had no crack. I first left those two drawn in code, and the
  case read badly: the earned Broken Sword was a flat drawing among paintings, repeated down the wars-fought list, and
  the unwon Reprieve a wire outline among shadows. Both looked like mistakes. So each became one image edit of its
  nearest take (`EDITS`, `--edit <id>`), 1.0 credit each (2,996.7 → 2,994.7): the blade snapped with its point
  standing apart (a little past the shield's rim), and the seal cracked across (thin at the case's size). The
  drawing stays as the fallback, now shaded like a picture when unwon (above).
Every earlier take is kept in the batch beside the one picked: `review/v27r_medals/medals/.takes/`, `raw/`.
**One medal is still drawn: a posting's** (bronze, silver or gold, on the ending's shelf in a war on the Marshal's
Road, `03b_posting_*`). Beside the painted decorations it reads flatter, though at its size not as a mistake. It has
no picture because how a posting's medal looks is shared with the Road's own screen (the tour lane's); three
pictures (about 3 credits) are the director's call, made with that screen in view.
Regenerate: `python tools/ludo/v27r_content.py --make` (only what's missing), `--redo <id> …` (a new take, the
earlier ones kept), `--edit <id>` (an image edit of its nearest take), `--cost` first.

## RV-009 and the pre-walk (M10)

- **F3, the promotion the last posting earns** (confirmed): the ending counted the war before the Road wrote the
  posting's medal, so the rank it ends at had neither that medal's merit nor the Road's end, which the Marshal asks
  for, and the record kept the rank below as the one held. Now `Career.war_and_road(session, road_of)` reads the
  rank the war began at, lets the Road write, and only then counts the war (`war_ended(session, rank_before)`); the
  ending calls it. The test (`_road_first`: a General with the Road one bronze short, its last posting won) **failed
  first on the old order** ("General to General", the bronze's 1 merit missing, the record's rank still 6) and passes
  now: General before, Marshal after, the merit 78 then 91, the record holding the Marshal.
- **F2, a record that can't be written** (partial, quick, so fixed): `_write` says when it failed (the open, the
  writing, the rename; a `push_warning` naming which) and leaves the record as it was; the war is `counted` only once
  the file is in place, else `"unsaved"`. The ending then claims nothing: no promotion beat, the plate at the rank
  the war began at under "NOT KEPT", "+N merit this war. Your service record couldn't be written, so this war isn't
  in it.", and the shelf's count says "and N more this war", not "in your service record". **The Road's half**: the
  tour lane's `Tour.war_ended` now says `"unsaved"` when tour.json couldn't be replaced, and the ending then says so
  under the posting ("The Road couldn't be written, so this medal isn't kept, and nothing opens on it yet.", in place
  of the postings it opened or the baton), the posting's medal on the shelf "(not kept)". The rank needs nothing more:
  the career reads the Road live, so a medal the Road didn't keep isn't in the rank after.
- **03b at Large, the chronicle's top line cut**: following the pen scrolled by pixels. It now comes to rest on a
  line's top: the least scroll that shows the newest line, moved on to the next line's start, with the room for it
  under the lines (the lines sit in a box whose bottom margin is that room).
- **05_record at Large, the war's row trimmed** ("Oren won, o…"): each war's words wrap now, whole, the decorations
  at the top of the row.
- **v23's "and 3 more in your service record" alone in an empty strip: mid-ceremony**, the chronicle at its third
  line and the decorations still to be pinned; but the count was there from the start, before the medals it counts
  the rest of. It now comes in once the last decoration shown is pinned (on the ceremony's own tweens, so `finish()`
  settles it with the rest).

## Calls made

- **Whose career.** A war with exactly one human is that human's. An all-AI war writes nothing. **A hotseat war is
  the table's**: in the list of wars fought (who sat down, who won), no merit, no decoration, no score against a
  commander. The ending says so in one line where the honours would be.
- **The tutorial counts.** It's a war: finishing it pins The Campaign Ribbon on and makes at least a lieutenant.
  Won, it is about 10 merit (the war 1, Captain Oren beaten 1, The Campaign Ribbon, The Victor's Laurel and The
  Captain's Spurs 2 each), which makes a **captain**: Dad's first hour ends two ranks up.
- **Rank is merit** (above), kept once held. The last rank asks for the Road when `tour.gd` is in the build.
- **The standings' short table** is the tutorial's and any two-seat war's (the review asked for the tutorial; a
  duel has nobody else's walk-ins or dice to compare).
- **Card sets left the standings** for the name's tooltip: the column read as a spreadsheet, and the chart marks
  each set where it was turned in.
- **Rematch** keeps the seed. On a dealt war the lands come out as they were; on a draft the dice's throws do.
- **A war is counted once**, by its `war_id`, so an ending shown again (a finished save loaded) says what it said.
- **The trophies** are one decoration per commander, taken the first time he's beaten, and The Six Standards
  once all six are. A person sitting in a commander's chair (a hotseat seat with an AI's portrait) gives none.
- **Chronicle names**: full names in the opening line, short after ("Varek"), as a person writing it down would.
- **The two new ways to win each earn a decoration, already in the case**: The Sealed Packet and The Throne Room
  (M1). **And one more for the turn of those wars, The Reprieve**: a rival's claim broken by your hand (the story's
  `claim_broken` names who took the land that broke it). About a third of all claims are broken (the rules lane's
  arenas); it is the moment a player at the table remembers.
- **The claim in the how line is said as held "from round S to the end of round R"**, not "held through round R":
  the claim is made as a round ends and must stand to the end of the next.
- **The orders opened go above the chronicle, not under the standings** (as the crowns do): under the standings
  they pushed the honours off the screen at Large. Each in the packet's own words, cut to the order itself.
- **The chronicle follows the pen** (above) rather than shrinking its type: at Large text, beside the crowns or the
  orders, ten lines don't fit, and the claim and the ending are the ones to see.
- **Medal pictures**: 28 at 1 credit each into `v27r_medals`, by `docs/PROMPTING.md` (the whole object in frame
  with margin, said positively, numerals described as things since generated letters come out garbled).
- **Claude's picks installed without a verdict in Alex's table** (M9): his word was to install my picks and review
  after, so the review table stays his to decide. A `--picks` switch on the batch's install step installs them,
  and a rejection now takes a picture out, so his review can overturn any pick with the table's own button.
- **No decoration left drawn among the paintings**: the mixed case read as a mistake, so the two without a right take
  became image edits of their nearest takes, and an unwon drawing is now a shadow like an unwon picture.

## What I need from other lanes

- **Shell:** the title's "Service Record" door already points at `res://game/ui/service_record.gd`
  (`main.show_record()` in the shell's worktree). Nothing more.
- **Tour:** nothing. `Tour.war_ended` (with `best`, `won`, `opened`, `baton`, `terms`) and `Tour.progress()` are
  read as `game/tour/tour.gd` has them (checked against the real file: 10 postings read, `war_ended` found). When
  there is no `tour.gd`, a posting's ending has no Road medal. "Back to the Road" calls `main.show_tour()`, or
  opens `game/ui/tour_screen.gd` itself on a main without it.
- **Voices:** `Career.versus(ai_id)` is ready to greet by. A promotion or decoration line for the advisor would
  land well at the PROMOTED beat (`game_over.gd` `_promotion_at`): if you write one, tell me its key.
- **Director:** none of the ending's old facts in other probes should break (the chart is still found by its
  `mode` and `session`; "Main menu" and "Play again" keep their words). `tools/shots/v16.gd`, `v19.gd`,
  `v110.gd` call `show_result()` mid-war: it skips the honours there.

## Evidence

- `tests/test_v27r.gd` under `tools/test_one.gd`: **103 passed, 0 failed** (M10 adds F3's three facts, watched failing
  first, and F2's two), no `SCRIPT ERROR`, on the rules lane's
  M2 files (copied from `v27`) and the tour lane's. (One more without `tour.gd`: "with no Road in the build, 70
  merit is the baton" only runs when the Road isn't there.) M8's: twelve Capital wars and twelve Secret orders wars
  on the Known World (four AI seats) read back: the claim in the sentence, the claim told (and the claim broken,
  where a war broke one), no court fleeing in a Capital war, its crowns counted from the story, every order opened,
  and the three older ways each in a sentence that names the winner; The Reprieve's condition; 29 decorations. M9's:
  each decoration is its picture exactly where one is installed (29 of 29), no picture installed that isn't a
  decoration's, a medal with no picture of its own (a posting's) drawn, and one not yet won the same shadow for a
  picture and a drawing.
- Probe `v27r` (`./scripts/probes.sh v27r`): **119 facts, 0 failed**, no `SCRIPT ERROR`, 19 shots, on v27 at 43d2df9. M10 adds: the
  chronicle at rest with its top line whole and its last in sight (every ending, at 1440 and Large: the ordinary,
  the posting's, the Capital war's, the Secret orders'); each war in the record's list in its words whole (Dad's and
  a seasoned record, both sizes); the count of the rest never in before the decorations on the shelf (watched frame
  by frame through the ceremony); a record that can't be written: "NOT KEPT", no promotion claimed; the Road unable to write: its medal "not kept", nothing claimed opened. M9 adds, at 1440
  and at Large: the case, the plate and the ending's shelf each showing every decoration as its picture exactly where
  one is installed (29 of 29 in the case), the ones not won in shadow. M8 adds a
  Capital war (seed 72: Hask claimed it with three of the four crowns in round 5 and held all four through round 6)
  and a Secret orders war (seed 91: Hask's twelve lands from round 7 through round 8, Quill's order done the same
  round), each played by the commanders and shown with Dad's chair handed back, at 1440 and at Large: the claim in
  the how line, each crown with whose it was and who holds it, every order opened with the winner's carried out,
  the claim's line in the chronicle, **the chronicle settled on the claim and the ending, both in sight**, all on the
  screen, nothing showing through; the playback opened at the claim waiting there ("Play"), "♛ 3 CLAIM" beside Hask,
  the reel's seal, the claim in the caption, and the claim still standing at the war's end. **The
  screenshots, the probe's log and the medal sheets are in `docs/v27/record_shots/`** (webp, about 2 MB, with a
  `.gdignore` so Godot leaves them alone). The war it plays: Dad against Varek and Oren on the Known World, short,
  seed 2707; Oren won it on points by 12, and Dad came away a Captain with The Campaign Ribbon, The Latchkey, The
  Last Square and The Crossed Sabres. Facts at 1440×900 and at Large (1252×783), among them: everything on the
  screen with buttons at least 44 px; **nothing of the war showing through a settled ending** (the ending drawn
  in full, its painting whole-screen and opaque, nothing over it: on the ordinary, the tutorial's and the
  posting's endings); the headline whole; a rival's bubble taken down; the closing words printed; the chronicle
  whole with its ending in sight; **the settled rank line naming the next rank from the rank it shows**; the
  shelf showing what fits and counting the rest; after the tutorial "Now a real war" first; a posting's three
  terms ticked; a medal earned in a war lost leading; the playback playing on its own, the reel taking a click,
  every line on its round, the last round the world the war ended on, no leftover flourishes after a drag; the
  service record's rank, case of 29, six commanders and the war in the list; the player's own career and Road
  untouched.
  Looked at: `02_ending_1440/large`, `03_tutorial_ending_large`, `03b_posting_1440/large`, `04_played_back_1440/large`,
  `05_record_1440/large`, `06_seasoned_1440/large`, `08_capital_war_1440/large/played_back`,
  `09_secret_orders_1440/large/played_back`, `reprieve_two_takes`; at M9 every shot again with the pictures in, and
  `m9_picks` (the 29 as installed), `m9_edits` (the two edits beside their takes), `m9_mixed_case` (the case as it
  read with two left in code, for the record).
- **The see-through tutorial shot (the director's question) was the probe's:** it was taken a third of a second
  into the ending's 0.6 s fade-in. `finish()` now settles the fade with the rest of the ceremony (a click mid-fade
  does too), and the probe takes every ending shot settled, with the fact above.
- **"Ensign … 2 more merit to Major" (v23's shot) was mid-ceremony:** the plate held the old rank until the
  promotion beat while its line was already the new rank's. It now counts up through each rank passed and says
  the way on only once it stops (above, under the ending).
- `./scripts/check.sh`: **green** (tool tests, compile, `test_v27r`, `test_v27`, `test_v24`, match, properties,
  view events).

## Files (all mine; nothing outside the plan's table)

Added: `game/core/career.gd`, `game/ui/chronicle.gd`, `game/ui/medal.gd`, `game/ui/service_record.gd`,
`tests/test_v27r.gd`, `tools/shots/v27r.gd`, `tools/ludo/v27r_content.py`, `docs/v27/record.md`,
`docs/v27/record_shots/` (screenshots, for looking at: the director's call whether they're committed).
Changed: `game/ui/game_over.gd`. Written by the Ludo runs: `tools/ludo/manifest.json` (29 `v27r_medal_*`
entries; `honest_die` and `compass` at v2; `reprieve` at v3 and `broken_sword` at v4, both `edit` now), `assets/ludo_ledger.json`.
**Installed at M9 (new, to carry): `assets/medals/`, 29 `<id>.webp` (553,794 bytes, 16 to 24 KB each, 256×384) and
their 29 `<id>.webp.import` (27,620 bytes)**, written by `--install --picks` and Godot's import. The import's
rewrites of other `.import` files and the `.uid` files it added were put back: none are carried.
Copied in, not mine (the director's, the rules lane's and the tour lane's): `game/tour/tour.gd`, `game/tour/trial.gd`,
`engine/types.gd`, `engine/income.gd`, `engine/setup.gd`, `engine/story.gd`, and at M8 `engine/ai.gd`,
`engine/autoplay.gd`, `engine/map.gd`, `engine/resolve.gd`, `engine/telemetry.gd`, `engine/victory.gd`,
`game/core/rules.gd`, `game/view_events.gd`; `game/core/session.gd`, `tests/test_v24.gd`, `tests/test_v27.gd`,
`tests/runner.gd`, `tools/shots/v24b.gd`, and the six base files.

## Waiting on

- Nothing. Alex's review of `v27r_medals` after the fact: all 29 installed as my picks, every item undecided in his
  table, and any verdict he gives wins at the next Install accepted.

## What to poke at

- Win a war, lose one, win the tutorial: the shelf, the promotion beat, the merit line. Does PROMOTED land?
- Open the playback from a line of the chronicle; drag along the reel; Space, ← →, Esc.
- A five-seat war on the Wide World: does the ending still hold at Large text? (Probe checks three seats.)
- Load a finished war from the wars folder: the ending should say what it said, and count nothing.
- The service record after a hotseat war: in the list as "at one table with …".
- A Capital war: does the claim land when it's made (the chronicle's line, the playback's seal and CLAIM)? Break
  one: is The Reprieve pinned on? A five-seat Secret orders war at Large: the orders above the chronicle, and the
  chronicle coming to rest on the ending.

## CHANGELOG words (for the director)

> **What a war leaves behind.** The ending is a ceremony now. Under the headline, how the war was won in its own
> words, and what was said over it, printed. The standings speak plainly (Points, Lands taken, Walked into,
> Battles won, and whether the dice were kind or cruel), and the tutorial's are shorter. Beside the chart, the war
> told in six to ten lines (the round it swung, the capital that fell, the walk-in, who broke whom), and the map
> played back round by round, the lands changing colour as they changed hands, with a reel to scrub along.
> Then what it leaves behind: a **service record** (from the title), a rank that climbs from Ensign to Marshal, 29
> hand-painted decorations pinned on when a war earns them (The Latchkey, The Forlorn Hope, The Restoration Cross, a trophy off
> each commander…), and the score against each of the six. A Capital war's ending names who holds each crown and
> how the claim stood; a Secret orders war's opens every commander's orders; the chronicle and the playback mark the
> claims made and broken, and breaking one earns The Reprieve. A Rematch on the same lands; after the tutorial, "Now a
> real war". The game counts a war once, writes only a player's own (no test or probe), and an all-AI war
> writes nothing. Hotseat wars are the table's: listed, no honours.

## How to Play words (for the shell's page)

> **Your service record.** Every war you see through to its end is kept, won or lost. It earns merit, and merit
> buys rank, from Ensign to General; the baton of a Marshal waits at the end of the Marshal's Road. Feats worth
> telling someone about earn decorations: walk into three undefended lands in one war, win a battle at worse than
> one chance in four, take your capital back, break a rival's claim to the war. Beat a commander and you take
> something of his. The Service Record
> on the title shows your rank, the case of decorations (the ones still to win show what they ask), and your score
> against each commander. A war two people play at one table is kept as the table's, and earns no one's honours.
