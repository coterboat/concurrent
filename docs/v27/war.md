# v2.7, the war lane: handoff

Branch `claude/v27-war-470ec1`, worktree `.claude/worktrees/v27-war-470ec1`. Nothing committed.
Test file for the director to register in `tests/runner.gd`: **`tests/test_v27w.gd`**. Probe: **`tools/shots/v27w.gd`**
(`PROBE_ARGS=--only=first,orders,hotseat,crowns,seal,clock,fallen` runs some of it).

Status: **all five are in, on the real Capital war and Secret orders (the rules lane's M2), with the claim as a
third state; the two findings from the review of Dad's first hour; and the defeat offer dressed as the game's
questions.** The stand-in is gone: `game/ui/objective_facts.gd` reads only the session.

## What's built

### 1. Your orders on the table: Secret orders (`objective_plate.gd`, `objective_reveal.gd`, `objective_bar.gd`)

- **It opens with a flourish.** The first time a commander sits down to their own sheet (the deployment, before
  a man is placed), the order comes to the table folded under a wax seal; the seal cracks (chips of red wax fly)
  and the parchment opens: SEALED ORDERS, "For Dad's eyes only", its name, the order in a sentence, a bar of how
  near it is, and "Carry it out as a round ends and the war is yours. Every rival holds an order of their own,
  sealed." Space, Enter, Esc, a click outside it or **To the table** flies it down onto its plate.
- **The plate stays within reach all war**, on parchment under the round's own plate: YOUR SEALED ORDER, its
  name, the bar (a notch a step when there are few), its progress in its own words ("6 of 9 lands held", "2 lands
  still to take", "Varek has 3 lands left"). Point at it and it opens to the whole order, its lands lit on the
  map and the rest standing back; click to keep it open (a second click puts it away). As it lands, its lands
  are lit for a moment.
- **Progress shows as the orders open**: the bar moves on, and a +1 (or a crimson −1) rises off it. While the
  battles are told the plate keeps the order as it stood: the report doesn't run ahead of itself.
- **A new order** (a Reckoning whose rival fell to another) opens the same way, headed NEW ORDERS.
- **Rules M2's real orders, read as they are:** a Reckoning (take a named rival's capital and hold it) is one step, so
  its words are "Quill's capital still stands" until taken, and it never counts as "close" (its claim tells the
  table the moment it's done). "Close" is for orders of three steps or more.
- **Rivals' orders stay sealed** (until a claim reveals one): a small wax seal on every face in the roll call ("Holds a sealed order. What it
  says, only Varek knows."). **The advisor says a rival is close to something**: once for each rival a war, as a
  round's orders open, as his first page and in his dispatches, naming the rival and never the order ("Varek is
  close to something, Commander. Whatever that sealed order says, it is nearly done. Watch what Varek reaches
  for."). Close: a fifth of the order, or a single step, to go.
- **Hotseat**: each commander sees only their own, and only on their own turn: nothing on the pass screen, the
  sealing, the battles or the round's report.

### The claim: the third state (`objective_plate.gd`, `objective_facts.gd`)

Rules 24 ends both new ways the same way: reaching the goal as a round ends is a **claim**, told to the table; it
wins if it still stands as the next round ends. On the table, louder than "one short":
- **A Capital war:** the plate turns to **VAREK CLAIMS THE CROWNS**, "The war ends with this round, unless one is
  taken back", his crowns marked in crimson as the ones to take back and "Take back Cairn, Dune or Sound this round."
  Ours: **WE CLAIM THE CROWNS** in gold, "They have this round to take one back: hold …".
- **Secret orders:** the claim reveals the order. A public panel under your own plate: **VAREK CLAIMS THE WAR**, "Grand
  Marshal Varek's order, revealed:", its name, its words, **"Break it this round: take 2 lands from Grand Marshal
  Varek."** and "Unbroken, the war ends with this round."; a look at it lights the lands that break it. Your own claim:
  the plate reads **YOUR CLAIM STANDS**, gold-rimmed, "Done, and the table knows it. Hold it through this round's end
  and the war is yours.", and what to keep.
- **Said once a round, never twice** (the director's call, 25 Nov): the banner for a claim is the voices lane's stage's
  (`table_talk.gd` puts BREAK THE CLAIM / HOLD THE CROWNS / HOLD YOUR ORDERS on the reinforcement phase's banner as
  the orders open, with a drumroll and the advisor), and a broken claim is told in the round's report (the advisor's
  relief, the claimant's word). This plate raises its own banner for a claim or a broken claim only where the stage
  hasn't told it (no stage, or nothing said); its dispatches keep a quiet record ("Grand Marshal Varek claims the war:
  break it this round."). **"One crown short" is this plate's banner alone** (ONE CROWN FROM VICTORY, 2.4 s into
  the orders): nobody else says it. With news the stage told, the next untold news gets the banner.
- **The advisor's first page** (rank 99 for a rival's claim, naming the crowns or the order and what breaks it).
- **The words follow the clock:** at the round's report (where the voices lane's recap says the claim in large red,
  "Break them next round") the plates say "next round"; once the orders open, "this round".
- **The battle report doesn't run ahead of itself:** a claim made in the round being told shows when the report is
  done (everything is frozen as the sheets are sealed).

### 2. The crowns: a Capital war (`objective_plate.gd`)

- **The plate** under the round's: THE CROWNS · 3 TO WIN, a row a crown: the crown, its land, the holder's mark
  and name (in bold when it was taken, italic when its founder holds it), the tooltip whose it was. A crown
  pointed at lights its land. In the battle report each crown changes hands on the plate as it falls, not before.
- **One crown short, a warning that can't be missed**: the plate goes crimson and pulses, headed ONE CROWN FROM
  VICTORY with "Varek holds 2 of the 3. One more, held as a round ends, wins the war."; as the next orders open a
  crimson banner crosses the map ("Grand Marshal Varek holds 2 of the 3 crowns that win. Take one back this round,
  or the war ends with it."), a drum, his crowns pulsing; and it's the advisor's first page, naming the crowns to
  take back. The banner comes once while it stands (the plate and the page keep saying it), and again if it lapses
  and comes back. When it's ours: a gold banner, and the advisor names the crown nearest our lands.
- **Before any crown stands** (the rules lane's last pass: a Capital war names its capitals at deployment, sealed and
  all at once, so the draft's last chooser no longer places his knowing the others'): while the lands are claimed the
  plate reads THE CROWNS, "No capital is claimed with the lands. At deployment each commander names one, unseen by
  the others, and those are the crowns the war is won by."; at the deployment, "Name your capital as you deploy: it
  is your crown. The others name theirs unseen. Every crown is shown when the deployment is sealed." (also after a
  random deal). No count yet: the engine counts the crowns that win from the crowns named. Once sealed, the four
  crowns and THE CROWNS · 3 TO WIN.

### 3. A knocked-out commander's way on (`war_watch.gd`)

The play critic (cd3b208): out at the end of round 3, "spectating 7 of 10 rounds". The moment the last human
falls, over the round's report, the game asks (as it asks every question now: `confirm.gd`, the screen soft
behind, the answers in a column, the first lit, Enter, the arrows, Esc):

- **Watch on** (lit). The reports run by themselves, at speed: no battlefield, a moment of the report every 0.42 s
  (a fight stays until its dice land), the round's report up 5 s and then on by itself (the last reckoning waits
  to be read). A plate under the round's own: what's running ("The battles · 4 of 13", "Next round in 3…"),
  ❚❚ Hold / ▶ Go on, To the end ▶▶, and A new war. In a Capital war it stands under the crowns.
- **See how it ends.** The commanders finish the war in moments under a TO THE END banner ("Round 6 of 8 · Varek
  leads with 25"), the map and the roster turning round by round, and the ending opens with its own film and
  music; the banner's last line says how it was won (`outcome()`). Every round is resolved, saved and kept in the
  war records exactly as a watched one is.
- **A new war** (or **Back to the Road** when the war was a posting). Each answer carries its line of what it does
  (`confirm.gd`'s third element). Main menu isn't among them: the brief asked for three, Esc watches on, and the pause
  menu has Quit to title.
- Esc watches on, as the old notice's "Watch the rest" did.

### 4. The planning clock on the bar (`command_bar.gd`, `_Clock`)

Whenever a clock is set: a brass ring round the dial that runs down clockwise from the top, and its minutes on a
plate hung from the dial's foot. Amber for the last half minute (the dispatches say "Half a minute to seal,
Commander." once), crimson for the last ten seconds, each of which ticks (`tick.mp3`, louder for the last three)
and makes the plate beat. When it runs out the dispatches say the sheet went as it stood. It times the
deployment, the orders and the regroup.

### 5. The seal's walk-in warning (`seal_warning.gd`, `BoardFacts.walk_ins`)

The play critic (0b2fe07). At SEAL (the dial, the drawer's button, ⌘/Ctrl-Enter), when the sheet marches out of
a land and leaves it for a neighbour it isn't marching on: the seal waits, once; the land is ringed, the rest
stands back, the neighbour's column is drawn coming in, "WALK-IN?" rises off it, and a card beside it says
**"Marsh is the walk-in.** Your orders leave 1 man in Marsh. Grand Marshal Varek could bring up to 6 from Throne
and stroll in." (with "It is our capital." and "It holds the road home for …" when so, and any other lands left
open). **Go back** or **Seal anyway**, Go back lit so Enter (or Space) takes it, as Dad's readme says of every
question; the arrows and the mouse move the light, Esc goes back (the shell lane's `Confirm.answers`, the gate's
pre-walk). Said once: the same sheet seals the second time.
- **Never for the advisor's own columns**: a land his plan strips too, with no more men sent, is his call, and his
  dispatches already say it. His plan leaves a walk-in most rounds (measured: 6 of 6 rounds on two maps).
- **After "Seal anyway" twice in a war** the land is named in the dispatches as the seal goes, and the seal doesn't
  wait.

### The review of Dad's first hour (the director's two findings)

- **Recruits with no room say so, and why.** The tally read "3 of 5 recruits placed · 2 no room" while his advisor
  said "All placed". Now: **"3 placed · 2 can't fit"**, and under it "A land holds 1 recruit, plus 1 for each land
  of yours beside it." (before they're placed: "0 of 3 placed", "2 can't fit: a land holds 1, plus 1 for each land
  of yours beside it."), the tooltip adding that they go home at the seal. The count is 20 px, the reason 14 px or
  more on every screen, both in full. (The advisor's own words there are the "first" lane's.)
- **His first claim is his capital, said before and as he makes it.** On his first pick the tally reads **"Pick
  Dad's capital"** over "The land you claim first is your capital: +2 recruits a round."; as he claims it the
  dispatches say "Ridge is Dad's capital: 2 recruits a round, and it fights like a fortress." and ♛ CAPITAL rises off
  the land. His second pick reads "Dad's pick".
- **Except in a Capital war, where it isn't true any more** (`Facts.crowns_at_deployment`, the engine's
  `Victory.deploy_capital`): the first pick reads "Dad's pick" over **"No capital yet: each is named at deployment,
  sealed."**, the claim says nothing of a capital (none is founded: the session doesn't call `Capitals.claimed`), and
  the game's own DEPLOYMENT banner asks for the capital, as after a random deal.

### The gate's pre-walk (two legibility findings, 26 Nov afternoon, on `v27` at 0b80dd0)

- **A claim's page said two orders.** "…now we know it: Hold 12 lands as a round ends. Take 2 lands from Grand Marshal
  Varek. Or the war is lost…" read as two orders to the player. Now his order is quoted as his, then the one thing
  to do: **"Grand Marshal Varek's sealed order is done, and the table knows it now: "Hold 12 lands as a round ends."
  To break it, take 2 lands from Varek this round, or the war is lost when it ends."** The crowns' page the same
  way: "Grand Marshal Varek has claimed the war with 3 crowns: Cairn, Dune and Keep. To break it, take one of them
  back this round, or the war is lost when it ends." (and the two banner lines this plate raises when the stage
  hasn't). By his name, never "him": a commander may be a woman (the Lioness). `Facts.to_break` is the phrase.
- **The roster cut a long name with half the strip empty** (a duel: "Grand Marsha…"). With two or three commanders a
  trimmed name now takes the strip's spare room, shared among the trimmed names, never past the round's plate
  (`roster.gd` `_fit_names`, refitted when the window or the plate changes size); four or more keep `NAME_MIN`, so
  `v26`'s and `v114`'s measures stand as they were.
- **The walk-in card lit no answer** (the shell lane's fix, carried here): its own buttons never went through
  `confirm.gd`. Now `Confirm.answers(root, [Go back, Seal anyway])`: Go back, the answer that doesn't lose him a land,
  is lit, and Enter takes it. On `v27` at 43d2df9: `v27w`'s seal part **15 of 15** (Go back lit as the card opens;
  the arrows move the light to Seal anyway and back; Enter gives Go back, the sheet as it was), `v26` 73 of 73.
- **The orders panel said the old odds words** ("lock", and "toss-up" beside 70%) where the order card says "near
  certain" and "likely" (the first-hour lane's fix, carried here): `orders_panel.gd` takes the first lane's
  `OddsSaid.of(o)` and its colour for a land's Attack chips, its tooltip (with the number now), the review
  drawer's word for each attack, and "if they reinforce"; its own `ODDS_COLOR` (with "lock") is gone. On `v27` at
  f96083e: `v27w`'s seal part **17 of 17**: Marsh's Attack chips "toss-up, toss-up, unlikely", none "lock"; the
  drawer's word for Marsh ➜ Shoal the order card's, "unlikely" at 26% where the old bands said "long shot"; `v26`
  73 of 73, `v25` 45 of 45.

## Evidence

**The pre-walk's two findings** (this tree brought up to `v27` at 0b80dd0, `.import` files aside): `test_v27w` 25 of
25 (`to_break`'s words); `v27w`'s orders, crowns and new roster parts **60 of 60**: each claim page with his order in
quotes before the one thing to do, and in full on the bar at 16 to 18 px on all three screens; the roster in a duel
and at three seats, every name whole ("Grand Marshal Varek" 128 px for 126) and the roster 204 px or more clear of
the round's plate on all three screens. **`v26` 73 of 73, `v114` 23 of 23, `v27m` 31 of 31** (its duel screenshot
now shows the whole name).

**With the rules lane's M2** (a fresh copy of `v27`'s `game/`, `engine/`, `tests/`, `tools/shots/`, `maps/` and the
harness, 25 Nov evening, keeping my four files of this round): `check.sh` green, all thirteen steps (test_v24, v27,
v27f, v27m, v27r, v27t, v27v, v27w and the rest); 138 scripts compile. `test_v27w` **24 passed**. The claim states,
driven headless through the real engine exactly as `v27w` drives them: Secret orders on seed 278 (Varek pushed to 9 of
12, close; his order done as round 2 ends, `Claimed:blue`; 2 lands taken from him, `ClaimBroken:blue`; Dad's order
done as round 4 ends, `Claimed:red`; held through round 5, **winner red, how "orders"**); a Capital war on seed 280
(one short; three crowns as round 2 ends, `Claimed:blue` since 2; Oren's crown back, `ClaimBroken:blue`).
Windowed on the same tree: **`v26` 73 of 73**; **`v27w` 108 of 109**, the one a timing slip in the probe (it looked
for the plates gone in the frame the ending began, before they had heard of it; given four frames, the orders-and-claims section re-run alone: 28 of 28). Its
new facts, all on real wars: the orders dealt by the session open at the deployment; Varek at 9 of 12 is "close", once,
never named; his claim isn't shown while the round that made it is told; then VAREK CLAIMS THE WAR crosses the map
2.4 s into the next orders, his revealed order under Dad's plate on all three screens with "Break it this round: take
2 lands from Grand Marshal Varek.", the advisor's first page (rank 99), a look lighting the lands that break it; THE
CLAIM IS BROKEN as it's broken and the panel gone; OUR CLAIM STANDS with YOUR CLAIM STANDS on the plate; held a round,
outcome "orders" for Dad. The Capital war: one short (banner, page), VAREK CLAIMS THE CROWNS (the plate, his three
crowns marked, the banner clear of the plate on all three screens, page rank 99), the claim kept off the plate during
its own report, THE CLAIM IS BROKEN and the plate standing down. Hotseat with the session's own orders: each sees only
their own, nothing on the pass screen.

**With the rules lane's final pass** (`engine/`, `session.gd`, `rules.gd` copied from `v27` on 26 Nov: a Capital war
names its capitals at deployment; the commanders claim by lot among their near-best): `check.sh` green, all thirteen
steps; `test_v27w` **25 passed**. `v27w` whole: **116 of 119**, every fact on the new drafts and wars green; the three
red were the new "crowns to come" facts matching a whole label where they meant a phrase (the plate itself right in
the screenshots). Fixed, and the crowns parts re-run: **27 of 27**, among them a Capital war drafted on seed 282 (the
first pick "Dad's pick" over "No capital yet: each is named at deployment, sealed."; the plate's words while the lands
are claimed, clear of the roster and the bar on all three screens; his first claim founds no capital and nothing says
so; at the deployment no crown stands and the plate says the others name theirs unseen; sealed, four crowns, one each).
**`v26` 73 of 73.**

**With the voices lane's stage** (`table_talk.gd`, `banter.gd`, `moments.gd`, `recap.gd`, `lines.json`,
`game_screen.gd` copied from `v27`): `v27w`'s orders-and-claims and crowns sections, 46 of 46 at first, then with the
report's wording **48 of 48**. Every claim and broken claim told once: the stage's BREAK THE CLAIM / HOLD YOUR ORDERS
as the orders open, clear of both plates; no banner of this plate's after it (`banner_said` has no "claim"; the stage's
`stage_said` has it); the dispatch line once; the broken claims told by the stage (the advisor's relief in the report)
and not again. Screenshots of a claim round from the report to the orders looked at, for orders and for crowns: the
report's red line, the stage's banner, the plates beside it, nothing drawn over anything else; the only clash was the
"this round" / "next round" wording at the report, fixed.

**Before the rules lane's M2:**

**On the merged files** (`v27`'s `game/`, `engine/`, `tests/`, `tools/shots/` and the harness, copied over this tree
on 25 Nov, 19:30, with only my two newer files kept), every run through `scripts/probes.sh`:

| probe | facts | failed |
|---|---|---|
| `v27w` | 93 | 0 |
| `v23` | 57 | 0 |
| `v24m` | 59 | 0 |
| `v114` | 23 | 0 |
| `input` | 11 | 0 |
| `v15` | 11 | 0 |

and on this tree before the merge (same game code of mine, the rules lane's M1 in): `v26` 73, `v25` 45, `calls` 7,
`ui` 1, `ui2` clean; the director has `v26` and `ui` green on the merged tree too. Those are all the probes that seal
through the screen, the ones the walk-in warning could stop.

`v27w`'s 93, in brief:
- **the claims and the tally** (11): "Pick Dad's capital" before the first claim, the line in full at 14 to 17 px on
  all three screens; "Keep is his capital" in the dispatches as it's made; the second pick "Dad's pick"; "1 placed ·
  5 can't fit" with its reason in full at 14 to 17 px, the count on one line; before placing, "0 of 1 placed".
- **the orders** (19): the order opens at the deployment, before a man is placed; its words; on the screen with a
  60/69/54 px button; Space flies it to the plate; its 8 lands lit as it lands, then the map again; a seal on all 4
  faces; the advisor says Varek is close, never his order, once; a look shows it whole and lights its lands, clear of
  the bar and the roster on all three; a click keeps it; the plate holds the order as it stood while the battles are
  told (2), and the next orders show the gain (2 to 3, +1).
- **hotseat** (7): nothing on the pass screen; each turn opens only its own order, the other's nowhere on the screen;
  gone once sealed.
- **the crowns** (14): four crowns, 3 win; the plate clear of the bar and roster, rows 25 to 32 px; a crown lights its
  land; one short: crimson plate, the banner 2.3 s into the orders, whole on all three screens and clear of the plate,
  the advisor's first page naming the crowns; ours: "We hold 2 of the 3… Firth borders our lands."
- **the seal** (12), **the clock** (12) and **the fallen** (18) as before, now with: the advisor's plan sealing at once
  though it leaves Firth open; the offer's three ways on each with their line, Watch on lit, 72 to 92 px tall (re-run alone after Main menu came out: the fallen's 18 facts green); "See how it
  ends" 7 rounds in 6 s, 8 rounds logged with 8 hashes; Watch on: 15 moments in 14 s against 37 s or more at the
  normal pace.

- `tests/test_v27w.gd` under `tools/test_one.gd`: **21 passed, 0 failed**, no `SCRIPT ERROR`: the walk-ins (9), whose
  order may be shown when (one human, hotseat), "close", the stand-in's progress, each order's words, the crowns
  (founded, taken, as the report shows them, how many win).
- `./scripts/check.sh`: green, with the rules lane's M1 copied in (test_match, test_properties, test_v24, test_v27,
  test_v27w, test_view_events). The merged tree compiles here: 135 scripts, 0 failed.
- The advisor's draft costs 4 to 14 ms (Known World, Wide World), so the seal can afford to ask it.

## Files changed or added

- The pre-walk's round: `game/ui/objective_plate.gd` (the two claim pages, the two banner lines),
  `game/ui/objective_facts.gd` (`to_break`), `game/ui/roster.gd` (`_fit_names`), `tests/test_v27w.gd`,
  `tools/shots/v27w.gd` (the page facts; the `roster` part), this note.
- The round before (capitals named at deployment): `game/ui/command_bar.gd` (the draft's first pick),
  `game/ui/objective_facts.gd` (`crowns_at_deployment`), `game/ui/objective_plate.gd` (`_crowns_to_come`),
  `tests/test_v27w.gd`, `tools/shots/v27w.gd` (the `crowndraft` part). Before it (the claim, the stand-in out):
  `objective_facts.gd`, `objective_plate.gd`, the test and the probe. The rest of the tree is `v27`'s as copied.
- **Committed on `claude/v27-war-470ec1`** (Alex's yes, by the director, 26 Nov): this lane's files only, by path.
  `game/ui/game_screen.gd` is left out: `v27`'s copy is newer and already holds the hook lines below.
- New, mine: `game/ui/war_watch.gd`, `game/ui/seal_warning.gd`, `game/ui/objective_facts.gd`,
  `game/ui/objective_plate.gd`, `game/ui/objective_reveal.gd`, `game/ui/objective_bar.gd`, `tests/test_v27w.gd`,
  `tools/shots/v27w.gd`, `docs/v27/war.md` (and the `.uid` Godot writes beside each new script)
- `game/ui/command_bar.gd`: the clock; the "can't fit" tally; the capital on the first claim; `set_counsel` asks
  the plate for its pages
- `game/ui/roster.gd`: the wax seal on each face in a Secret orders war
- `game/core/board_facts.gd`: `walk_ins`, `in_danger` (the threat line, shared with `threats`), `threat_on`'s `but`
- `game/ui/game_screen.gd` (shared): hook lines only, none inside `_confirm`: three preloads, `var watch`,
  `var objective`, their creation at the end of `_ready`'s list, `_maybe_defeat_notice` calls `watch.offer(fell)`
  (in place of its `_confirm` call), `_theater_wants` asks `watch.fast()`, `_seal` asks `SealWarning.stop(self)`
- Copied in from the director, not mine: the whole merged `v27` tree's `game/`, `engine/`, `tests/`, `tools/shots/`,
  `tools/probe.gd`, `tools/first_war.gd`, `scripts/probes.sh`, `scripts/shot.sh`, `CLAUDE.md` and the plan (25 Nov, 19:30),
  to reproduce `v27w` there. **Since that carry, mine and newer than `v27`'s: `game/ui/war_watch.gd`** (the offer's three
  lined answers, no Main menu) **and `tools/shots/v27w.gd`** (the stand-in set whatever `orders_of` says; seed 278 for
  the advisor's plan; the normal pace counted from the report's own delays; `_settle()`; the offer's lines).

## Calls made

1. **Watching at speed tells the report on the map, no battlefield.** A beaten commander wants the story.
2. **"See how it ends" is a time-lapse, not a cut**: half a second a round, the map turning, then the ending.
3. **The last reckoning isn't skipped while watching on**: it waits to be read.
4. **The defeat offer is a `confirm.gd` question** (the director's second suggestion): three answers, each with its
   line under it; no Main menu (an unlined fourth stood thinner than the rest, and the brief asked for three).
5. **The clock's ring sits round the dial, its minutes on a plate under it**: the one place on the full bar with room.
6. **The walk-in warning stops the seal once, never over the advisor's own plan, quiet after two "Seal anyway"s.**
7. **The advisor may say a rival is close to something: once for each rival a war, naming the rival, never the
   order.** "Close" is a fifth of the order, or a single step, to go.
8. **A rival's order is never shown, in any phase**; hotseat, each one's own on their own turn only.
9. **A war picked up again doesn't replay the seal's ceremony**: the plate pops up with a flourish instead.
10. **The crowns banner crosses the map once while a commander stays one short**; the plate and the advisor keep
    saying it every round.
11. **Crowns stay gold on the plate; who holds one is the mark and the name in their colour** (tinting the crown
    in the holder's colour made Varek's blue crown read grey).
12. **The claim is its own state, louder than one short**: a rival's claim in crimson, ours in gold. Its banner is
    the voices lane's stage's when the stage has told it (the director's call: said once a round); this plate keeps
    its states, the revealed order and what breaks it, the advisor's first page, and the "one short" banner.
13. **A claimant's order is shown to everyone, in every phase but the pass screen and the ending** (the rules make it
    public); your own claim on your own plate.
14. **A Reckoning never counts as "close"** (one step: its claim says it) and reads "Quill's capital still stands".

## Gotcha for whoever writes the next probe

A war just sealed resolves two frames later (`session.gd` `_finish_window` awaits two `process_frame`s). A probe that
starts a new war inside those two frames gets the old round resolved inside the new war: `v27w` found its next war
already in round 2's report, a `CenterContainer` over the dial. A player can't start a war that fast, so the game is
fine; `v27w`'s `_settle()` waits out `RESOLVING` before every new war.

## Needed from another lane

- **rules:** nothing now (M2 read as built: `crowns()` with its `claim`, `orders_of`, `Victory.claimants` through the
  players' `claim`, the `Claimed`/`ClaimBroken` events).
- **voices:** two questions for `table_talk.gd`, by name: `told_claim(me: String, pid: String, since: int) -> bool` (has
  the stage told `me` the claim `pid` made in round `since`: today its private `_claims_told` tag) and
  `told_broken(pid: String) -> bool` (has it told `pid`'s claim broken this round: today a look through its `staged`
  for `claim_lost`, `claim_breaker`, `claim_broken_us/_them` in the round fought). The plate asks these by name when
  they exist (`has_method`), and reads the two fields until then.
- **director:** register `tests/test_v27w.gd`. The first-time walk (`tools/first_war.gd`) seals through the screen
  after adopting the advisor's plan, which the walk-in warning leaves alone; not run here (it opens a window
  outside the probe queue).
- **first:** the advisor's own line when recruits can't fit ("All placed.") is theirs to make agree with the tally.

## What to poke at

- Get knocked out early (a 4-seat Known World, leave your capital bare): the question is up at once; try each answer.
- Set a 90-second clock: the ring, the half minute, the last ten seconds.
- Attack with everything from a border land that touches a second rival: SEAL stops once and names it. Then press
  Advisor's plan and SEAL: it seals at once.
- Claim lands in turn: the first pick says it's your capital. In a Capital war it says the capitals are named at
  deployment, and the crowns' plate says the same until they are.
- A Secret orders war (once rules' M2 is in): the seal cracks at the deployment; point at the plate; watch the bar
  after a good round. Hotseat: neither commander sees the other's.
- A Capital war: take a rival's crown and hold your own; then let one rival hold two of three.

## Words for the CHANGELOG (the director's to place)

- **A beaten commander's way on.** Out early, you were a spectator for the rest of the war. Now the game asks at
  once: watch on (the reports run by themselves at speed, a plate to hold them or leave), see how it ends (the
  commanders finish the war in moments, the map turning round by round, and the ending opens), or a new war.
- **The planning clock on the bar.** A ring runs down round the dial with its minutes beneath; amber for the last
  half minute, crimson and ticking for the last ten seconds. It was only in the review drawer.
- **The walk-in, before the seal** (the play critic, 0b2fe07). Orders that leave a land bare to a neighbour you
  aren't attacking stop the seal once: the land ringed, his column drawn coming in, a card naming land, commander
  and numbers. Never over the advisor's own plan, and quiet once you've sealed anyway twice.
- **Your sealed order on the table** (Secret orders): it opens with a cracked seal at the deployment, then sits on
  parchment under the round's plate with how near you are; point at it to see its lands. Rivals' stay sealed; the
  advisor may say one is close to something.
- **The crowns** (Capital war): which land, who holds it, how many win; one short, the plate turns crimson, a
  banner crosses the map and the advisor says which to take back.
- **Dad's first hour:** recruits that can't fit say so and why; the first land claimed says it is the capital (in a
  Capital war, that the capitals are named at deployment).

## Words for How to Play (the shell lane's pages)

- **Secret orders.** Your order is on parchment under the round's plate, top left. Point at it to read it whole and
  see its lands lit; click to keep it open. The bar shows how near you are. Every rival holds one too, sealed (the
  wax seal on each face). Your advisor may tell you one of them is close to something, never what.
- **Capital war.** The crowns are listed under the round's plate: each land, who holds it, and how many win. When
  anyone is one crown short, the list turns crimson and a banner crosses the map as the orders open.
- **Knocked out?** Watch the rest at speed, see in moments how it ends, or start a new war.
- **The planning clock.** A ring runs down round the SEAL dial; the last ten seconds tick. At nothing, your sheet is
  sealed as it stands.
- **Walk-ins.** If your orders leave a land bare to a neighbour you aren't attacking, SEAL asks once before it seals.
- **Claiming lands.** The first land you claim is your capital: 2 recruits a round, and it fights like a fortress.
  In a Capital war every commander names his capital at deployment instead, unseen by the others.
- **Room for recruits.** A land holds 1 recruit, plus 1 for each land of yours beside it; recruits with no room go
  home at the seal.
