# v2.8, the record lane: what a career gives the player

Alex, after walking rc2: "how else can we continue to expand upon the Marshall's Road and progression in general?" The
tour lane has the Road's postings; this lane has what a career gives: a rank that is worn, and a record worth reading.
Nothing here touches `engine/` or changes an outcome: the career is outside the war, and a Standard war from New Game
plays exactly as v2.7 did.

## What's in

| # | Slice | State |
|---|---|---|
| 1 | **RV-011 F1**: an ending shown again after the Road's write failed now shows the promotion the Road's medal brings | **in**, test watched failing first |
| 2 | **A rank is worn**: before the player's name at the table (the roll call's face, the war's ribbon), on the setup card, on the ending, in the service record | **in** |
| 3 | **The ranks page** in the service record: eight boards, what each rank took (its merit, the war it came in, the day), what the next asks, how merit comes | **in** |
| 4 | **Honours of war**, the lifetime page: wars, battles won, lands taken, capitals taken and lost, the longest odds won, the map most fought on, the nemesis, the one beaten most, decorations | **in** |
| 5 | **`rank_badge.gd`**, a Control the shell lane stands on the title (seam below) | **in**, handed to the shell lane |
| 6 | **The Road's medal painted** on the ending's shelf: bronze, silver, gold (Ludo, 6 takes, Claude's picks installed) | **in**, 6.0 credits |
| 7 | **The Far Postings** (the tour lane's second leg): their medals add merit at the Road's rates; every one won is a decoration of its own, The Far Postings, painted | **in**, 1.0 credit |

## 1. RV-011 F1, a ceremony shown again after a failed Road write

The finding (Codex, medium, deferred in v2.7): the Road's write fails while the career's succeeds; the ending is shown
again; the Road writes this time, but the career, already holding the war, handed back its cached answer, so the
promotion that medal brings went unshown. Now `war_ended`'s shown-again branch reads the rank as it stands: when it is
above the cached `rank_after`, the answer carries it, the record keeps it as the rank held (and the day it came), and a
third showing says the same. Five lines and a test (`_shown_again`): **watched failing first** on the old code ("General
to General", the record's rank 6) and passing now (General to Marshal, rank 7, the war counted once).

## 2. A rank is worn

- `Career.wears()`: a rank to wear is the player's own save slot (`on()`: never a test's, a probe's or the export
  smoke's) and at least one war in the record. A fresh player sees nothing new, nor does any other lane's probe.
- `Career.worn(name, rank)`: "Colonel Dad". "You" reads "Colonel (you)" in a list (the headline keeps "you"); a blank or
  a placeholder ("Player 2") the rank alone; a name that already starts with a rank or a title ("General Alex", "Sir
  Hugh") keeps as it is.
- `Career.wearer(session)`: the seat that wears it, the one person at the table. A table of two people is the table's
  war, nobody's career, so nobody wears a rank there.
- Where it shows:
  - **at the table**: the board pinned on the player's face in the roll call (`roster.gd`, drawn over the face's frame),
    the rank and name on hover; "Colonel Dad" on the war's ribbon (`command_bar.gd`) when it fits there (the name alone
    when it doesn't; the record read once a war, not at every refresh of the bar);
  - **on the setup card**: the board on the player's face, the rank and name on hover (`setup_screen.gd`);
  - **on the ending**: the standings and a victory's headline wear **the rank the war was fought at** (the promotion is
    still the rank plate's beat, not spoiled above it); never at a first war. The rank plate wears its board beside
    the rank's name, and the promotion steps the board through each rank passed with the name (a pop at each, a bigger
    one at the last);
  - **in the service record**: the board beside the name, the name worn.
- The board alone (no words) at the table and on the setup card: the roll call's names are trimmed at 96 px and the
  setup's row is full at Large text, so the words live where there's room (the ribbon, the ending, the record, the title).

## 3. The ranks page

Each rank's board (dim for the ones to come), its name and line, and:

- **held**: "Held · 22 merit · in your 10th war, 19 Nov". From v2.8 on the record writes down each rank as it comes
  (`ranks`: the day and the war). Ranks reached before tonight are read back from the war list (`Career.rank_history`:
  the merit added up war by war). The Road's medals are left out of that reading because the record doesn't keep their
  days. A rank the list can't place is "Held" without a day;
- **the next**: what it asks, in the record head's words ("2 more merit to Brigadier", the Marshal adding the Road);
- **the rest**: "Asks 50 merit".

Beside it is a "Merit" box: the player's merit, how merit comes (a war 1; a rival beaten 1, 2, 3; a decoration 2; a
Road medal 1, 2, 3), and that a rank once held is kept. The left and right arrows turn the pages.

## 4. Honours of war

`Career.honours()` reads the page's numbers. The record keeps the lifetime counts **from tonight on**, in a new `life` key
(written only when set, as the rule goes): lands taken (`captures`, plus how many were walked into), battles won of
fought, capitals taken and own capitals lost (`war_facts` now counts the losses, not just whether there was one), and
**the longest odds won**: the least chance of any battle won ("1 in 9: 2 against 6 at Vail, Breckenridge and Vail, 21
Nov"), from the upsets the replay already reads.

- The maps fought on are read back from the war list the first time, then counted.
- The nemesis (the commander who has beaten you most) and the one beaten most come from `versus`, which v2.7 already
  keeps. Of two tied, the harder commander is named.
- For a record from before v2.8, the page says so: "The battles, lands, capitals and odds are counted from your 7th war
  on, when the record began to keep them."
- A fresh record says what the page will hold.

## 5. The rank badge (the seam with the shell lane)

`res://game/ui/rank_badge.gd`, an HBoxContainer, preloaded (no class_name, no autoload):

    const RankBadge := preload("res://game/ui/rank_badge.gd")
    var b: Control = RankBadge.new()        # its parts exist at once; it reads the record when it enters the tree
    b.font_size = 16                        # the board scales with it: 44 px high at 16
    b.words = false                         # the board alone
    b.rank_id = "colonel"                   # a rank of its own (the ranks page), whatever the record holds
    b.pressed.connect(func(): main.show_record())   # clickable (and 44 px tall) when something listens
    RankBadge.worn() -> bool                # is there a rank to wear?
    b.refresh()                             # after changing the above once it's in the tree, or after a war

A shoulder board drawn in code:
- navy with gold lace for the officers, gold bullion for the generals;
- the device by rank: a lace bar (Ensign), one star, two stars, a crown (Major), a crown and a star, a crown and two
  (Brigadier), crossed sabres and a star (General), crossed batons in a wreath (Marshal).

Its tooltip is the rank's line and what the next one asks. With nothing to wear it sets `visible = false`, so a fresh
player's title and every other lane's probe are unchanged. Agreed with the shell lane by message: the API above. Where it
stands on the title is the shell's call; my suggestion was beside the Service Record button. *(The shell's hunk, when it
answers: below.)*

## 6. The Road's medal painted

`tools/ludo/v28r_content.py` makes two takes per metal into the review batch `v28r_road`: an eight-pointed star (the code
drawing's shape) and a round medal. Each has the code drawing's ribbon (navy, gold, crimson) and a road climbing a
mountain to a flag on the summit. All six read well (contact sheet in `docs/v28/record_shots/`).

**Claude's pick: the round medal (take B) for all three.** At the shelf's 52 by 74, the road's zigzag and the summit's
flag read on its face; the star's rays crowd them. The three make one set. Installed through the batch's own step
(`--install --picks`); Alex's verdict in the review table wins. The batch and every take are kept.

The ending's shelf now asks `Medal` for `road_<metal>` (the empty place: the bronze in shadow), so it is painted when the
picture is in the build and drawn from the same spec when not. Credits: **6.0** (balance 3,986.7 before, of which 2,994.7
extra; `getAccount` checked first).

## The tour lane (what the Road's medals feed)

Proposed to the tour lane by message:

1. Merit per posting's medal is unchanged (bronze 1, silver 2, gold 3), read live from `Tour.progress()`, each posting
   at its best. New postings feed it automatically.
2. The Marshal asks for the Road's end **as the tour lane says it**: `Career.road()["finished"]` now asks `Tour.baton(prog)`
   when it answers a bool. So postings the tour lane adds past the baton don't stand in the Marshal's way, and the rank
   follows whatever the baton means. It falls back to "every posting has a medal" when the method isn't there.
3. A tutorial win as First Command needs nothing here. The career already counts the tutorial war, the medal's merit
   comes in through `progress()`, and F3's order holds (the rank is read before the Road writes).

**The tour lane's answer (its own proposal, which I took whole)**:
- A tutorial won counts as First Command (`"tutorial": true` on it in `progress()` and `war_ended`). Its medal earns
  Road merit like any posting's.
- A **second leg, the Far Postings** (XI to XV), opens once five of the first ten are won. It is kept apart so the
  career's counts don't move: `POSTINGS`, `progress()` and `baton()` stay the first ten. The second leg reads through
  `Tour.LEG2`, `Tour.leg2_progress()` (the same shape) and `Tour.leg2_done(prog)`.

What the career does with it (slice 7, built against v28 68d7b11's tour.gd, judging the answers rather than whether the
methods exist):
- (a) `Career.road()` adds the Far Postings' merit at `MERIT_ROAD` rates to the Road's (`"merit"`, so `merit_of()`
  and `rank()` count it) and reports them apart (`"far": {"known", "postings", "won", "merit", "done"}`). `"done"` and
  `"postings"` stay the first ten, so the rank's words don't move.
- (b) **The Far Postings**, a 30th decoration (once): a gold cross with a flag on a navy, gold and teal ribbon. It is
  earned at a war's end when `Tour.leg2_done(Tour.leg2_progress())` is true and the record doesn't hold it, read
  after the Road has written (F3's order), so it is pinned on the war that wins the last Far Posting. It is worth 2
  merit like any decoration. A take was painted into the decorations batch `v27r_medals` and installed as Claude's pick
  through its own step (1.0 credit); Alex's verdict wins.
- (c) The baton, and so the last rank, stays the first leg's: every Far Posting won without the first ten is no
  Marshal.
- The service record's Merit box counts the Far Postings' medals among the Road's; the decorations card says how many
  are won.

## For PLAYTEST.md (what to poke at)

- Play one war after another on one machine. From the second war, the rank stands before your name: the board on your
  face in the roll call and on the setup card, "Colonel …" on the war's ribbon (the name alone when it won't fit), the
  standings and a victory's headline. At a table of two people, nobody wears a rank.
- Get promoted at an ending: the rank plate's board steps through each rank with the name.
- Win the last of the Far Postings: The Far Postings is pinned on that ending, once; each Far Posting's medal adds merit
  as a Road medal does, and the Marshal still asks for the first ten.
- Service Record, The ranks: does each held rank say what it took and the war it came in? Is the next one's ask the same
  as the head's?
- Service Record, Honours of war: do the numbers match the wars you played tonight? (Lands, battles, capitals and the
  longest odds count from the first war played on v2.8; an older record says from which war.) The nemesis is the
  commander who has beaten you most.
- A posting's medal on the ending's shelf is painted in its metal; a posting lost shows the bronze in shadow.
- Any rank's board, at 1440×900 and at Large text: whole, nothing on top of it.

## Calls made

- **The board alone at the table and on the setup card**, the words elsewhere. Pinned on the face's lower left, which
  costs no width on two full rows. The face's lower right is the sealed order's in a Secret orders war.
- **The ending wears the rank the war was fought at**, not the one it brought. The promotion stays the plate's moment.
- **No rank before the record holds a war**, so a fresh player's screens (and `first_war.gd`'s first launch) are as before.
- **The lifetime counts start tonight**: they aren't invented for older wars. Older records get the maps and ranks read
  back from the war list (the only place those wars are kept), and the page says from which war the rest count.
- **The Marshal follows `Tour.baton`**, as above.
- **The round Road medal**, as above.
- **RV-011 F1's fix writes the record** when the re-shown ending finds a higher rank. The floor is then right on disk,
  not only in `rank()`'s reading.

## Evidence

- `tests/test_v28r.gd`: **36 passed, 0 failed**. RV-011 F1 was watched failing first (3 facts failing on the old code).
  The other facts cover: the rank worn and its edge names; nothing worn under a test or before a war; the wearer, nobody
  at a table of two; a first war's lifetime counts equal to its facts; the longest odds kept at the least; a pre-v2.8
  record's maps read back; ranks read back from the list, written ones as written, a list that has lost its first wars;
  the nemesis and the one beaten most; a fresh record; the badge standing aside, all eight boards, the player's own with
  its tooltip, a click with the game's main opening the record; the Far Postings' merit beside the Road's, no baton
  without the first leg, the decoration earned once and pinned on the war that wins the last of them.
- `tests/test_v27r.gd`: **104 passed** (one fact now allows the Road's three pictures beside the decorations'; the 30th
  decoration's condition among the ones tested).
- `./scripts/check.sh`: green (tool tests, compile, test_match, test_properties, test_v27, test_v27r, test_v28r,
  test_view_events).
- Probe `v28r` (`./scripts/probes.sh v28r`), **on v28's own tree at 80a72b0** (the tour lane's second leg carried):
  **62 facts, 0 failed**, 18 shots, at 1440 and Large. Probe `v27r` still
  **119 facts, 0 failed** with the plate's board on the ending's shelf, the Road painted and the 30th decoration in the case. The facts cover:
  - the setup card's board, whole on the screen;
  - the roll call's board, over the face's frame;
  - the ribbon "Colonel Dad", whole;
  - a real war's ending: the standings "Colonel Dad", the headline rule, the rank plate's board at the rank the war
    ended at, the commander's name as it was, everything on the screen;
  - the posting's gold painted, and the medal not won in shadow;
  - the war counted once;
  - the record's head worn, and three pages;
  - the ranks: eight, held, next, asks, what the Captain took read back, the current marked, the merit, every word whole;
  - honours: every card against `Career.honours()`, the Road on the decorations card, the nemesis's face, the
    since-note, every word whole;
  - the arrows;
  - the Far Postings against the tour lane's real leg (a Road file of the probe's own, five of the ten and all five Far
    Postings won): `Career.road()` reads 5 won, 10 merit, the leg done, the Road's own count unmoved and no baton; a
    war's end pins The Far Postings on; the case shows it lit and painted; honours says "and 5 of the Far Postings";
  - a fresh record wearing nothing;
  - the player's own career untouched, and the player's own Road.
- Shots in `docs/v28/record_shots/`.

## Files

New:
- `game/ui/rank_badge.gd`, `tests/test_v28r.gd`, `tools/shots/v28r.gd`, `tools/ludo/v28r_content.py`, `docs/v28/record.md`
- `game/ui/rank_badge.gd.uid`, `tests/test_v28r.gd.uid`, `tools/shots/v28r.gd.uid` (the new scripts' own, as v2.7's
  are tracked)
- `docs/v28/record_shots/` (the probe's shots as webp, and the Road medal takes' contact sheet)
- `assets/medals/far_postings.webp` (22,276 bytes) and its `.webp.import` (957)
- `assets/medals/road_bronze.webp` (21,380 bytes), `road_silver.webp` (22,646), `road_gold.webp` (21,458), and their three
  `.webp.import` (about 950 bytes each)

Changed, the lane's own:
- `game/core/career.gd`, `game/ui/service_record.gd`, `game/ui/game_over.gd`, `tests/test_v27r.gd`

Changed, shared (the hunks):
- `game/ui/roster.gd`: two preloads after `ObjectiveFacts`; a 10-line block in `_make_row` after `faces[pid] = face` (the
  board on the wearer's face); the panel's tooltip line wears the rank.
- `game/ui/command_bar.gd`: one preload after `Facts`; three vars and `func _worn()` before `refresh()`; in `refresh()`,
  `_ribbon.text = _worn(s, focus_pid)`.
- `game/ui/setup_screen.gd`: two preloads after `Board`; a 10-line block in `_seat_row` after `row.add_child(pic)`.
- `tools/ludo/manifest.json`: six entries `v28r_road_<metal>_<a|b>` and one `v27r_medal_far_postings` appended.
- `assets/ludo_ledger.json`: the same seven generations recorded (ludo.py's own ledger, +210 lines).
- `tests/runner.gd` (the director's): `const V28rTest = preload("res://tests/test_v28r.gd")` and
  `V28rTest.new().run(Callable(self, "_ok"), self)`.
