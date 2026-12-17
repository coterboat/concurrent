# Cloud run 12-17: moments (branch `claude/concurrent-moments-1217`)

Two sessions worked this lane. The first (to 05:10 UTC) built v2.10's Gazette, the crown and the claim, the final count,
the herald and the lead; its log is the second half of this file, whole. The second took over at 04:30 UTC, started from
main at 05:01 (the first's branch had not reached GitHub), and merged the first's work when it appeared at 06:55. Polish,
legibility and moments: no new systems, no rule changes, no `engine/` edits, nothing that changes an outcome or a hash.
The box: a 4-core Linux cloud container, Godot 4.5.1, Xvfb 1440×900, about a frame a second, no sound card.

## HANDOFF (the second session; kept current)

**State at the head (1f9af8d, 11:55Z; every push after a green full suite, the last 1833/0):** v2.10, both sessions' work.
- The first session's four moments (Gazette, crown and claim, final count, herald and lead; its handoff below).
- The second session's, each with its probe and `tests/test_v29m.gd`:
  | Moment | Files | Probe |
  |---|---|---|
  | A region broken, a rival drawing level, told on the map at the round's end | `game/ui/turn_beats.gd` | `v29mt` |
  | The walk-in gamble answered ("Nobody walked into Olivespire… the gamble held") | `TurnBeats.gamble_beats`, `SealSaid.remember` | `v29mt` |
  | The reveal says whose the attacks are ("You held · Oren 4.") | `TurnBeats.whose` | `v29mt` |
  | A capital named on the map's card as it falls, fitted inside the card | `cinema.gd` `_reveal_result`, `_fit_result` | `v29mt` |
  | FROM THE BRINK! on the battlefield; ONE MAN LEFT never over a verdict; never 100% while both stand | `game/ui/battle_close.gd` | `v29mb` |
  | A fallen commander says nothing more | `leader_face.gd` `LAST_WORDS`, `game/ui/rival_words.gd` | `v29mf` |
  | A melee's or scramble's outcome not under the map before its battle | `TurnBeats.bar_words` | (`test_v29m`) |
  | The title remembers the last war | `game/ui/last_war.gd` | `v29mw` |
  | The chronicle tells a Fortune favour that paid, and an assault beaten off | `Chronicle.fortune_paid`, `fell_back` | (`test_v29m`) |
  | A Capital war from the player's side: a crown taken back, "DOCKS HOLDS!", a rival's brink in the loss's colour | `CrownMoments.fall_caption`, `took_line`; `BattleClose.fell_back_said`, `shout_color` | `v29md` |
  | The Gazette's walk-ins only where nobody stood | `WarGazette.stood_said` | (`test_v29m`) |
  | In a war won by a claim, the lead is "on points", the crowns first | `TurnBeats.points_said`, `round_beats.gd` | (`test_v29m`) |
- **Player D (a Capital war, 10:15–11:00Z):** retaking your own capital, a defence told from your side, a rival's brink in
  the loss's colour (probe `v29md`). The Gazette's walk-ins fixed (`WarGazette.stood_said`); **next to check:** its
  "You: 11 lost" (their shot 095), and the Capital war's points read as the race.
- The first session's `gazette*.gd` are `war_gazette*.gd` now (the 12-10 Gazette has its own `gazette_page.gd`).
- **Players:** A and B (one shared war, see Misses) before the changes; C and D after them (each a whole war, won; both
  named "the gamble held" as relief). Their wars are kept in `wars/`; the tests and probes replay them.
- **Ranked next:** the map between orders (both sessions' players: "only the ships and the smoke move"; needs a real frame
  rate to judge); the report's camera over empty land between fights; words rising over the map onto land and region
  names ("BROKEN", "HELD", "NEW CAPITAL": board-wide); the ending's chronicle remembering a failed gamble (player C's
  41% assault and retreat).
- **Passed on, not this lane's:** the camera stuck on a battlefield after Skip through the regroup and the next orders
  ("I placed orders blind", player A shots 124–133; player B 086, 089): a bug for the bugs lane; not reproduced here.

## For Alex

Shortest first; each with my pick.

1. **The brink is 30%** (`BattleClose.BRINK`, the same line as an upset, `Moments.UPSET`). a) Keep. b) Lower (25%: rarer).
2. **The title's "Last war" line** (over the credit, from the career's log). a) Keep (my pick: the pause between wars
   remembers one). b) Drop it: one call in `title_screen.gd` `_last_war()`.
3. **The gamble's beat says so for every land left open that nobody came for**, warned or "he knows" (sealed anyway
   twice: the seal stops no more but the beat still comes). a) Keep (my pick). b) Only after a warning was shown.
4. **A rival drawing level is a turn of its own** ("Oren draws level with you · 11 points each at the top"): the players
   read round 4's tie as a lead lost. a) Keep (my pick). b) Only a lead taken alone is told (as `Moments.lead_change`).
5. **Two newspapers.** The first session's ending Gazette is now `war_gazette*.gd`; the 12-10 per-round Gazette
   (`claude/concurrent-gazette-1210`, not on GitHub from this box) has `gazette_page.gd`. They no longer collide by
   path; whether a table wants both is yours.
6. **Short names on the second session's banners** ("Oren breaks your South Crown", "Oren draws level with you"); the line under
   the banner and the bar keep the full names. a) Keep (my pick: the full "Captain Oren breaks your hold on The South
   Crown" ran off the banner at 1440 under Oren's own speech bubble). b) Full names, with the banner's font shrunk to fit.
7. **"Men fell in this war" leaves out border clashes and spoils** (player D's Gazette: "You: 11 lost", their reports far
   more). `session.gd` `_absorb` counts a clash or a spoils fight as a battle, never its dead (`armies_lost`), and the
   Gazette's bill, the career and the service record read that count. a) Count them (my pick; `session.gd`, so not done
   by this lane: every count of men lost would grow). b) Leave the count, and have the bill say "fell in the assaults".
8. **Three battlefield legibility items, seen by four fresh players, not fixed tonight** (`battle_theater.gd`). The
   director passed them from the bugs lane at 08:07Z; the messages reached this session only at 11:56Z (held through the
   10:10Z restart), too late to fix behind a green suite by the 12:30Z wrap-up. Each wants a fix with its probe:
   a) **The rival's name plate clipped** ("GOVERNOR QUIL"), cut by the speech bubble beside it: bugs lane's Capital-war
      player `/tmp/playbox/capital/shots/042_a3.png` (on that box); here, player D's `pb/dina/shots/083*.png` (Quill's
      bubble over his name).
   b) **Result banners over the dice tray**, the tray's "-1" marks over the words ("YOU TAKE THE GATE"): bugs lane's Road
      player `/tmp/playbox/road/shots/020.png`; here, player C's `pb/carla/shots/034_rep1i.png`, `083_rep2j.png`,
      `148_b5i.png`, player D's `022_clash1*.png`, `031_harb1.png`, `053*.png`, and this lane's own probe picture
      `docs/v29/moments-1217/m8_docks_holds_after_large.jpg`.
   c) **Text too small on the battlefield** (the tray's captions, the rules line under both portraits, the Fortune note
      over the horse): both of the bugs lane's players; here, player C's `031_b1b.png`, player D's `025*.png`, `071*.png`.
   (Paths under `pb/` are in this box's scratchpad, `/tmp/claude-0/s/890871794685/scratchpad/pb/`, gone when the box is;
   the pictures in `docs/v29/moments-1217/` are kept.)

## Wants (no Ludo or ElevenLabs tonight; prompts written by docs/PROMPTING.md)

- **The "wiped out" film in the fallen commander's taker's colours** (player C: the film flew Quill's green when they had
  taken Oren's last land; the victory film's English flags not their red). A film a colour, or a film whose flags take the
  seat's colour: "A toy-soldier diorama on a tabletop: a small fortress whose flag is being hauled down, a plain white
  flag going up in its place, painted tin soldiers in plain uniforms standing in front of it, the flagpole fully in frame
  with room above it, camera still, warm lamplight." (Flags left plain so the game can tint them; the theme kept.)

- **A brink line for the advisor** (the cloned voice, VoiceStudio on the Mac, never a Ludo voice): today a fight won
  from the brink takes his close-run line ("close_win"). Lines to record in his voice, by the speech lab: "*Exhales*
  From the brink, Commander. I had written that one off." / "Two men. Two men held it. Remember their names."
- **A "region broken" sting** (sound, 2 credits): "A short, falling brass phrase on a single natural trumpet, three notes
  stepping down and ending on a held low note that fades, recorded in a large stone hall; a muffled snare roll under the
  first two notes, then silence." Today the beat uses the existing "hold".

## Never verified here

- **Sound by ear** (no sound card; every run muted) and **motion at a real frame rate** (the box draws about a frame a
  second: the banners' hold, the camera's stand-back and the shout's scale were judged from stills and the probes' facts,
  not watched).
- **The new beats in a war the bot plays with battles on and Skip pressed**: the beats are inside the report and Skip ends
  the report, as designed; not played by a fresh player after the change.
- **The moments in a fresh player's hands:** player C played the build with the turns, the gamble, the reveal, the brink
  and the title line (d901aba). They saw the gamble beat and the reveal; no region was broken nor a lead tied in their
  war, and no fight came back from the brink, so those two were seen only in the probes on the earlier players' war.
  Their fixes (c8a75d1) and the chronicle's Fortune line were not played by a fresh player.
- **The guards that never went red here:** "ONE MAN LEFT" over a verdict and "100%" while a man stands (`v29mb`): no kept
  fight brings either on.

## Misses

- **The two players shared one war.** `tools/playbox.sh` picked its display by looking for a free one; both boxes, started
  the same second, took :90, and the two subagents drove one game between them. Their reports still describe what the
  game showed (and agree), but player B's "the war vanished at round 9" was player A stopping the shared game. Found by
  their identical wars and their boxes' display files; fixed (`-displayfd`) and tested with two boxes started at once.
- **The first banner fact passed a clipped banner.** "Its words whole" compared the label's minimum size with its own
  size; the label ran past its banner and the fact said ok. It now measures the words in the label's font against the
  banner's rect. Seen only because I looked at the picture.
- **The probe's first run missed round 7's beat:** it waited on a beat while the report ran on under it. The report is
  paused while the probe looks.

## Log

### What the players said (05:25–05:32Z; both played the same war, see Misses)

Player A (95 minutes, round 8 of 10, leading 14 to 8) and player B (90 minutes, the same war):
- **Landed:** the capital assaults (Queensholt held at 7 against 7 with Oren's Fortune re-throw; Sunreach stormed from 90%
  down to 26% and won with 2 men: "real dread, then real triumph", "best moment of the war"); the capital-falls card and
  Oren's lines; the walk-in warning before sealing; the battlefield ("the best part of the game").
- **Flat:** the Sunreach win ended "with a whisper": "Decided." and the camera drifting; round 7's region lost and lead
  cut "only red lines in the report"; round 5's comeback "a wall of text", "You take the lead" buried; the capital shown
  red on the map before its painting; a caption over an empty field; long camera flights over empty land.
- **Lost or bored:** the camera stuck on a battlefield after Skip (passed on); clicks landing twice (the shared war); the
  fly-overs.
- **Ending:** never reached.
- **One thing:** "give each turning point (capital, region, lead change) its own short headline instead of a line in a long
  list"; "keep the armies and arrows on the map during every transition".

### Built, in the order the players ranked it

(3, after the merge) **The walk-in gamble answered**: the players' study (`SealSaid.found` on each round's sheet, then
who held the land): rounds 2 (Olivespire), 4 (Blackford walked into, Ironford held), 5 (Olivespire walked into, Warmwater
and Ironford held), 8 (Olivespire held). `test_v29m` 17 facts; probe `v29mt` 72 facts with rounds 2 and 5 sealed through
the warning. Pictures `m3_gamble_*`.


1. **The round's turning points on the map** (`turn_beats.gd`): a region broken, the lead taken, a rival drawing level,
   each a held beat at the report's end. `test_v29m` 9 facts on the players' war; probe `v29mt` 42 facts (rounds 4, 5, 7
   played again; 1440, Large, motion off). At the merge with the first session (06:55) the lead taken went (its
   `round_beats.gd` tells it); the broken region and the level stay. Pictures: `m1_turns_before_player151.jpg` (what the player saw: the regroup
   with "You took 0 lands, lost 2 lands"), `m1_turns_before_r7_dust.jpg` (the report's last beat before), and the after
   pictures beside them.
2. **From the brink** (`battle_close.gd`, peeled from `battle_theater.gd`): `test_v29m` 5 facts; probe `v29mb` 15 facts
   (the players' round 2 on the battlefield at three sizes). Pictures: `m2_brink_before_player065.jpg` (the player's own
   shot: "Decided.") and `m2_brink_after_*.jpg`.

(4) **The reveal says whose the attacks are** and (5) **ONE MAN LEFT not over a verdict**, from the first session's player
list (d901aba). (6) **The title remembers the last war** (43511b0). Then a fresh player on that build (player C, below),
and from their report (c8a75d1, 7b6fe11 and after): (7) a fallen commander's words, (8) the bar's words before a melee
or a scramble, (9) never 100% while a man stands, (10) a capital named on the map's card, fitted inside it, (11) the
chronicle's Fortune favour and an assault beaten off, (12) a quiet "dust settles" passing in half the time.

### Player C (a fresh player on d901aba, 07:28–08:05Z, the Isthmus against Oren and Quill, won in round 4)

- **Landed:** "THE CAPITAL FALLS!" and its film; the walk-in warning, then "Nobody walked into The Gate… the gamble held"
  ("relief"); the herald "A GREAT BATTLE AT RIDGE… 20% to take it", then FALL BACK; the Fortune re-throw at Beacon ("the
  best moment of the war"); "GOVERNOR QUILL'S CAPITAL IS AT STAKE".
- **Flat or wrong:** the scramble's outcome under the map before its battle; Oren's elimination line 11 of the report; the
  "wiped out" film in Quill's green; the fallen Oren still talking (twice); the retreat on auto-roll ("did I decide
  that?"); 22 against 22 at Ridge a plain "YOU TAKE RIDGE"; the count's 7 against 8 (caught mid-count); "100% to take
  Ridge" with a man left; an earthwork and a fort hiding the field; words over names and dice; "Harbor vs Quarry" on a
  scramble at The Gate; "4 placed · 1 can't fit" with 4 recruits.
- **Ending:** "mostly told my war", but not the 41% assault beaten off nor the Fortune re-throw.
- **Fixed** as listed above; **not changed** (with reasons in the CHANGELOG): the count, the film's colours (wants), the
  words over names (board-wide), the battlefield's camera and props (another lane's ground), the scramble's front tags
  and the recruits' note (not moments: passed on in this list for the bugs lane).


---

# The first session's log (to 05:10 UTC), whole

## HANDOFF (05:10 UTC, 17 Dec; this session stopped on the director's word, its model's limit running out)

**Branch `claude/concurrent-moments-1217`, four commits on main `8de3e93`. Do not rebuild these:**

| Commit | Moment | Files | Probe (facts) |
|---|---|---|---|
| `f64025a` | 1. The Gazette: the war's front page on the ending | `game/ui/gazette.gd` (words), `game/ui/gazette_page.gd` (page), `game/ui/game_over.gd` (button, `open_gazette`), `tools/study/gazette.gd` | `v210g` (93) |
| `0cc05fc` | 2. The crown and the claim: the battle's verdict names the capital; a claim made or broken closes the round's report; the winner heads the ending's table | `game/ui/crown_moments.gd`, calls in `battle_theater.gd`, `cinema.gd`, `game_over.gd` | `v210c` (24) |
| `8c621cd` | 3. The final count: the last report counts the scores out, the winner last ("See who won" is gone) | `game/ui/final_count.gd`, `recap.gd` (`go_on`, `counting`), one call in `game_screen.gd` | `v210f` (53) |
| the head | 4. The herald and the lead: a great battle (or a capital at stake) heralded on the map; a lead change closes the round | `game/ui/round_beats.gd`, two calls in `cinema.gd` | `v210b` (20) |

Tests: `tests/test_v210.gd` (60 facts, registered in `tests/runner.gd`). CHANGELOG v2.10 and PLAYTEST v2.10 cover all
four. `project.godot` says version 2.10 (a test holds it to the CHANGELOG's newest heading).

**How green.** `scripts/check.sh` green at every commit. Full suite: baseline 1726/0 on main; **on `0cc05fc`
(moments 1 and 2) 1778 passed, 1 failed, no SCRIPT ERROR**, the one failure being the version string ("2.10.0" where
the CHANGELOG says 2.10), fixed in the head. **The full suite has not been run on moments 3 and 4**: stopped before it
could be. In its place, the 13 test files that touch the report, the battlefield and the ending were run one by one
at the head (test_v114, v27v, v28b/h/j/k/l/v, v29b to v29f: all `failed=0`, no SCRIPT ERROR), and all four probes are
green at the head. **First thing for the successor: `GODOT=… ./scripts/test.sh` at the head** (about 45 minutes on
this box; run it in a worktree so edits don't mix into it).

**This newspaper and the 12-10 Gazette.** I could not compare them: `git fetch origin claude/concurrent-gazette-1210`
answers "couldn't find remote ref" from this box, and nothing of it is in main (two mentions, no code). What this one
is: an ending-only front page (opened by "Read the Gazette" beside "Watch it played back"), written at the war's end
from the annals (`Career.annals`), the scores (`session.history`), the tallies (`session.stats`), Fortune's ledger
(`session.luck_of`) and the story's facts (`engine/story.gd`, read only). It is not a per-round paper, keeps no state,
adds nothing to a save, and has no seam in `_on_phase` (the CHANGELOG's v2.9 note speaks of "the Gazette's seam in
`_on_phase`", so the 12-10 one was probably a round-by-round paper: if that branch turns up, the two may sit side by
side, a paper a round and this extraordinary edition at the end, sharing `gazette_page.gd`'s sheet).

**Added 05:12 UTC, from three director notes that reached this session only after it had stopped (queued 04:02,
04:27 and 05:00; the first said not to build a Gazette).** The 12-10 Gazette is a round's headline page: 25 files
staged on `claude/concurrent-gazette-1210` (base 4209242), with `game/core/gazette.gd`, `game/ui/gazette_page.gd`,
`tests/test_v29g.gd`, probe `v29g`, and one hook in `game_screen.gd` `_on_phase` RECAP after `_maybe_defeat_notice()`.
Mine is the war's ending page and touches none of that hook, but **`game/ui/gazette_page.gd` is the same path in both,
so the two will collide when merged.** The fix is a rename on this branch before the merge (say
`game/ui/war_gazette.gd` and `game/ui/war_gazette_page.gd`, class-less scripts: update the preloads in `game_over.gd`,
`gazette_page.gd`, `tests/test_v210.gd`, `tools/shots/v210g.gd`, `tools/study/gazette.gd`). Not done here: the lane
was told to start nothing new. It is its own commit (`f64025a`), so it can also be dropped whole if Alex wants one
paper, though commits 2 to 4 add lines beside it in `game_over.gd` and `tests/test_v210.gd`.

**In flight: nothing.** Everything written is committed. Nothing was backed out.

**Next, ranked by what the three players said (their reports are below, whole):**
1. **The map between orders is a static board** (all three: "only the ships and the smoke move"). Not started. The 3D
   land is `game/world3d` (`land_board.gd` already smoulders lands that fell and turns the day); candidates with no new
   art: flags or pennons on tokens moving in a shader, a slow idle on the army figures, a marked stand-off across a
   border (player 1's "14 against 11 across the Gate went unmarked").
2. **The reveal after round 1** ("Orders revealed, 1 attack", and it was the player's own; a walk-in warned of that
   never came, and nothing said the gamble held). A line when a warned walk-in did not come; the reveal's caption
   saying whose attacks.
3. **A commander's fall told late or covered** (player 1, items 1 and 2: "Oren fallen" on a chip two beats before
   his capital's fall; the "HAS FALLEN" card covering a region won for three beats).
4. **The capital's painting comes at step 9 of 10** (player 2, item 1). The words are fixed at the battle (moment 2);
   the painting still waits for the engine's event at the reckoning. Moving it needs care: the report applies events
   in order.
5. **The crowns plate's alarm** (player 2, item 4): red "ONE CROWN FROM VICTORY" before anyone has moved in a
   two-crown duel, calm once both are held. See For Alex.
6. **The chronicle's gaps** (player 3: two lines saying the same fact; the playback's caption blank on rounds 2 and
   3; its table counting lands, not the score). The Gazette covers the telling; the chronicle itself is untouched.
7. **The battlefield's own timing and words** (player 1: "ONE MAN LEFT" after "Decided."; the advisor's "giving as
   good as they get" after three lost to none; a 98% battle rolling volley by volley; dead air on an empty field).

**Box gotchas.**
- Windowed runs: `GODOT=/opt/godot/gw` (a wrapper: `xvfb-run -a -s "-screen 0 1440x900x24" godot --rendering-driver
  opengl3 "$@"`), `SHOT_DIR=… ./scripts/probes.sh v210g`. Headless: `GODOT=/opt/godot/Godot_v4.5.1-stable_linux.x86_64`.
  The pre-commit hook skips the Godot checks unless `GODOT` is exported in the shell that commits.
- Godot 4.5.1's import rewrites 59 tracked `.import` files and makes 180-odd `.uid`/`.import` files: restore the
  tracked ones (`git checkout -- …`), list the generated ones in `.git/info/exclude`. None is committed.
- A wrapping Label with no least width makes a container thousands of pixels tall (the paper stood 11,037 px): give
  it `custom_minimum_size.x`, and size a sheet yourself instead of letting a PanelContainer grow.
- `Style.label` sets a font colour on every label: a probe that asks "has a colour override" learns nothing.
- A staged battle against an AI's land may not happen: he can march out the same round. Stage against a garrison.
- `tools/playbox.sh` needs `./scripts/export.sh linux` first (templates under
  `~/.local/share/godot/export_templates/4.5.1.stable`); three players at once on four cores took 20 to 36 minutes a war.

**Never verified here.** Sound, by ear: every run is muted and the box has no sound card (the claim's drumroll, the
count's drum taps and its roll before the winner, the paper's thump, the herald's roll are chosen from existing files
by name, unheard, and may collide with the report's own fanfare a moment later). Motion at a real frame rate: the
paper's drop (a third of a second), the count's pace (about 5 s for three commanders, 8 for five), two-beat heralds in
a late war with several great battles. The final count inside a played war with a long report above it at Large text
(the probe shows it on a loaded war, whose last report has one line). The Gazette with five commanders on a long war
(the type steps down to 75%; the kept wars have at most three). No fresh player has played any of the four.

## For Alex

1. **The version is 2.10.** I bumped `config/version` and headed the CHANGELOG v2.10. a) Keep (my pick). b) Call it
   2.9.4: change both together (a test holds them equal).
2. **The final count hides lands and armies** on the war's last report and does not re-sort the rows when it ends
   (the winner's row is lit where it stands). a) Keep (my pick: a point is a land, so the columns give the count away).
   b) Put the columns back once the count is made.
3. **Heralds have no cap a round.** a) Keep and see how a late war feels (my pick). b) One a round, the first.
4. **The crowns plate's "ONE CROWN FROM VICTORY" at the start of a two-crown duel** (player 2: "the alarm rang when
   nothing had happened and went quiet when it had"). It is true of both commanders from the first frame. a) Say it
   only of a commander who has taken a crown (my pick, not built: it is the plate's rule, yours to change). b) Leave.
5. **The Gazette says "you"** for the default seat, as the chronicle does. a) Keep. b) Third person ("the Commander").
6. **Player 3: "Utterly magnificent" for a one-point win in which the only battle was lost**, and the Captain's Spurs
   "taken from him, beaten in the field" when nothing was taken. The advisor's voiced line is never replaced by me; a
   closer-run line would be a new voice line (see Wants). The medal's condition is `career.gd`'s: not touched.

## Wants (for a night with Ludo and the voice tools; written by docs/PROMPTING.md's rules, unreviewed)

- **Voice, advisor, a narrow win** (`victory_close`): "We have it, Commander. By a whisker... but we have it." Speak:
  relieved, a breath out before the first word, dry on "by a whisker".
- **Voice, advisor, the claim made** (`claim_made_us`, for the new beat): "Both crowns, Commander. Now we *hold*."
  Speak: low and urgent, the last word hard.
- **Voice, each rival, a great battle heralded against him** (`herald_them`, one line each, in character): Oren: "Oh.
  That is rather a lot of them." Speak: a nervous laugh on "Oh".
- **Sound, the press**: a hand press coming down on paper, one heavy wooden thump with a short creak before it, about
  a second, dry room, no music (the Gazette's drop now borrows `dice_clunk`).
- **Sound, the count**: a single side-drum tap, tight and dry, and a four-second roll ending in one flam (the final
  count borrows `drum_tap` and `drumroll`).
- **Art, the Gazette's masthead device**: a small engraved crest for between the masthead's words, black line on
  transparent, a crowned globe with crossed sabres, woodcut style, no lettering, square.
- **Art, an engraving of the player**: the player's portrait is a silhouette, and the paper's engraving of it is a
  black shape; a line-engraved bicorne-and-epaulettes bust, three-quarter view, no face detail, would print better.


Alex's game dev night, the MOMENTS lane: make the war better to watch and to feel with what is already in the
repo. No new systems, no rule changes, no `engine/` edits, no new art, music or voice (Ludo and ElevenLabs are not
reachable from this box). Started from `8de3e93` (main, v2.9.3). The box: a 4-core Linux cloud container, Godot
4.5.1, OpenGL on llvmpipe under `xvfb-run`, no sound card. The sister lane (`claude/concurrent-bugs-1217`) has the
nine open bugs and the stale probes; nothing here touches an existing `tools/shots` file.

Baseline before any change: `compile check: 177 scripts, 0 failed`; `CONCURRENT ok  passed=1726  failed=0`, no
SCRIPT ERROR.

## What the players said

Three players who had never read the source each played the exported Linux build through `tools/playbox.sh`
(screenshots, clicks, keys), with one question: where did a moment that should have landed fall flat, and where
were you bored or lost?

**Player 2, a Capital war** (The Marches, a duel with Captain Oren; took his capital in round 1, the claim stood,
won at the end of round 2; the whole war). Fell flat:
1. "The capital fell and the game moved on to a hamlet." The battle ended "YOU TAKE HIGHFORD" / "Decided." with no
   word that it was a crown; the next beat was Oren's 1 army against 1 neutral; the painting "CAPTAIN OREN'S CAPITAL
   FALLS" arrived at step 9 of 10, after two neutral skirmishes and "The Reckoning".
2. A blue flag still flew over the palace just stormed, during a long empty camera pull-out.
3. "The claim was a ledger line." "You claim the war with 2 of the 2 crowns!" sat in the Round 1 Report among
   "Sunreach: 7, then +1 fresh…", just above "Captain Oren takes the lead." No banner, no beat of its own.
4. "The alarm rang when nothing had happened and went quiet when it had." Round 1, before any move: a red "ONE CROWN
   FROM VICTORY". Holding both crowns: a plain "THE CROWNS · 2 TO WIN".
5. The deciding round had no tension: the usual "THE BATTLES" card, and the war's last shot was a rival's capture of a
   neutral hamlet.
6. "The ending hid the win." "THE FINAL RECKONING" was a garrison ledger with "Captain Oren 7 / You 4" and a button
   "See who won"; the side panel still said "They have next round to take one back". The victory screen ranked
   "1. Captain Oren, 2. You" under "VICTORY FOR YOU!".
7. The big score number argued with the war all game (Oren 5 to 7 against 4 while the player held both crowns).
8. Every 1-against-1 neutral skirmish got the same panel and pause as the capital assault.
9. Small: a land showing 0 armies while owned; "takes Blackford with 2 left" over a token reading 1; an arrow out of a
   land already taken; "Round 1 of 10" during the regroup; the crown reveal at deployment only a panel change.
10. "The map between orders is a static board. Only the ships and the smoke over the sacked capital move."
Landed: the battle screen (the zoom, miniatures falling, Oren's "That is, hm. That is not ideal."); the capital painting
itself and "My capital?! Oh, Mother is going to be furious."; the ending's chronicle and the promotion.

**Player 3, to the end of a war** (The Isthmus, a duel with Captain Oren, Short; won 6 to 5; the whole war, then the
ending, the playback, the medals and the record). "The ending is a table of numbers that leaves out the one fight this
war had. I would not show it to the friend I played." Fell flat:
1. "The story omits the war's only clash." Round 3: 32 thrown at Ridge against 36, 17 lost, thrown back. The chronicle
   has four lines, two of them the same fact; nothing on Ridge, a grudge or luck; most of the panel empty.
2. Praise that doesn't fit: "Utterly magnificent" for a 1-point win in which the only battle was lost; the Captain's
   Spurs says "taken from him, beaten in the field" and nothing was taken from him.
3. The playback is silent where it matters: rounds 2 and 3 have a blank caption; its table counts lands (4 to 3), not
   the 6 to 5 score.
4. "The Final Reckoning" is a garrison ledger with 6 to 5 already printed above a "See who won" button.
5. The victory film is generic (nine flags from nations not in this war).
6. Skipping the big battle tells you nothing: about 20 s of bare landscape, then "The dust settles"; who won only in
   the report's ledger prose.
7. "The reveal reveals nothing." "Orders revealed, 2 attacks" (both the player's); the final round: "Nobody attacks".
8. The advisor said the same line three rounds running.
9. A caption contradicted the battle ("Neutral holds with 1 left", then the Gate was taken); capturing the choke got
   no fanfare.
10. The resolve opens dead: the counts snap back to before the recruits, and the advisor still says "Awaiting your
    orders, Commander." for about 10 s.
11. Small: "Your throw" needed a click, not Space; "24 beats 10" over a 6 and a 1; the Ridge battle opened on an empty
    field; the map looked the same in every shot apart from ships drifting.
12. After the ending the title shows only a badge, and the war can't be opened again from the record.
Landed: the battle theatre ("They are breaking! Press the attack!"); the walk-in warning and "TOSS-UP 45%"; the final
round's board turning red, and Oren's introduction.

**Player 1, a Standard war** (The Isthmus, three commanders, Short; won 7 to 2; the whole war and its ending). Fell
flat:
1. "A commander died off-screen." Oren's capital and his last land fell in round 1; the first sign was a chip saying
   "Oren fallen" under "THE RECKONING"; "CAPTAIN OREN'S CAPITAL FALLS!" came two steps later.
2. A stale card hid a region: "CAPTAIN OREN HAS FALLEN" stayed centre-screen through the next three beats, covering
   "YOU HOLD ALL OF NORTHSHORE".
3. "Taking a capital in the battle screen is just YOU TAKE BEACON, small, over the dice rail." Back on the map the
   banner still read "Assault on Beacon", with "+2 NOR…" clipped at the edge.
4. "ONE MAN LEFT" arrives after the count reads 0 and "Decided." Twice.
5. "Lead changes are buried." "Governor Quill takes the lead." is line 9 of 13 in the report, the same weight as
   "Ridge: 5, +2 recruits…". Nothing on the map.
6. The reveal had no suspense after round 1: "ORDERS REVEALED, 1 ATTACK", and it was the player's. The walk-in warned
   of twice never came, and nothing said the gamble held.
7. The war's biggest battle (the Gate, 17 against 16) got no build-up and no payoff.
8. The advisor's line contradicted the screen ("They are giving as good as they get" after three lost to none).
9. A 98 to 100% battle still rolls volley by volley.
10. "The ending doesn't tell this war." Five lines in a tall empty panel; no Gate, no 10 dead, no Fortune; round 3
    (repulsed at Quill's capital) missing; "See who won" under a table already reading 7 to 2.
11. Opening overload: commander cards, dice and "THE COMMANDERS TAKE THEIR SEATS" all compete.
12. "Between orders the map is a static board." The 14-against-11 stand-off across the Gate went unmarked. The advisor
    repeats "Place your recruits, Commander." after all are placed.
13. Dead air around battles: an empty field for several seconds each way.
14. The final round's dusk is moody, but tokens get hard to read.
Landed: Fortune ("That exchange cost you dear: 84% → 50%", then "FORTUNE! THROWN AGAIN"); round 1's reveal (four
arrows at once, two rivals converging on the Gate); the rivals' voices.

### What they agree on, and the order it set

| What | Who | Built |
|---|---|---|
| The ending is a table; it doesn't tell this war (its one battle, its luck, its quarrel) | all three | 1. the Gazette |
| A capital taken is "YOU TAKE X"; the claim is a ledger line; the winner second on the ending | 2, 1 | 2. the crown and the claim |
| "See who won" under a score that already says it; the final reckoning is a garrison ledger | all three | 3 |
| Lead changes buried; the biggest battle gets no build-up | 1, 3 | 4 |
| The map between orders is a static board | all three | 5 |

## What was built, in order

### 1. The Gazette (v2.10)

Built before the players reported, on the brief's word that the 12-10 Gazette was never pushed (nothing of it is in
the repo: `grep -ri gazette` finds two mentions, no code). Player 3 then asked for exactly it: "does the ending tell the
story of THIS war (its turning point, who had a grudge against whom, who was lucky or unlucky), or is it a table of
numbers?" His answer was the table, and that the war's one battle was missing; the Great Battle column was added for
that.

What it is: `game/ui/gazette.gd` (the words: `edition(session)`, pure, from the annals, the scores and the tallies) and
`game/ui/gazette_page.gd` (the broadsheet over the ending). "Read the Gazette" sits beside "Watch it played back".

Before (the ending as it was, with the new button), the paper coming down, and three editions:

![the ending](img-1217/gazette_points_1440_0_ending.webp)
![the drop](img-1217/gazette_points_1440_1_dropping.webp)
![a war won on points](img-1217/gazette_points_1440_2_gazette.webp)
![a war won by sealed orders](img-1217/gazette_orders_1440_2_gazette.webp)
![Large text, a commander put out](img-1217/gazette_out_large_2_gazette.webp)

Decisions made alone: the paper says "you" for the default seat (as the chronicle does), not a third-person name; the
quarrel is counted uncooled (a rival's grudge cools by a fifth a round because he plans by it; a paper remembers); the
turn of a war won by a claim is the round the claim was made, whatever the points said; a war with much to say is set
in smaller type rather than scrolled (a front page doesn't scroll).

Evidence: `tests/test_v210.gd` 45 facts; probe `v210g` 93 facts, 13 shots.

### 2. The crown and the claim

The Capital-war player's first three items, and the Standard player's third. `game/ui/crown_moments.gd` (new: the
words and the beats, pure), called from `battle_theater.gd` (the verdict and its shout), `cinema.gd` (a beat for a claim
made and one for a claim broken, the round's last) and `game_over.gd` (the winner heads the table).

Before (the players' own shots) and after (probe `v210c`):

| Before | After |
|---|---|
| ![](img-1217/crown_before_verdict.webp) | ![](img-1217/crown_1440_1_verdict.webp) |
| ![](img-1217/crown_before_claim.webp) the claim, a line in the report | ![](img-1217/crown_1440_2_claim.webp) and first on the map, at Large: ![](img-1217/crown_large_2_claim.webp) |
| ![](img-1217/crown_before_ending.webp) | ![](img-1217/crown_1440_4_ending.webp) |

(The "CUT OFF" tags in the claim's picture are the probe's: it sets the armies by hand, and the map says what it sees.)

Decisions made alone: the claim is told last in the round, after the dust settles (it is the round's conclusion, and
every event is on the map by then, so its beat rewinds nothing); the capital's painting stays where the engine's event
is (see the CHANGELOG's "not changed"). Evidence: test_v210 53 facts in all; `v210c` 22 facts, 8 shots.

### 3. The final count

All three players, in nearly the same words. `game/ui/final_count.gd` (new), put in the last report by `recap.gd` in
place of its standings; `recap.go_on()` is the button, the key and NEXT.

| Before (player 2's shot) | Opens | Counting | Counted (and at Large, a war won by orders from behind on points) |
|---|---|---|---|
| ![](img-1217/count_before.webp) | ![](img-1217/count_points_1440_0_opens.webp) | ![](img-1217/count_points_1440_1_counting.webp) | ![](img-1217/count_points_1440_2_counted.webp) ![](img-1217/count_orders_large_2_counted.webp) |

(The probe shows the report alone on a dark ground, with "A quiet round" for its lines: a kept war loaded at its end
has no last round's events in hand. In a war played, the round's lines are above the count as before.)

Decisions made alone: the rows stand in the order the commanders went into the round and are not re-sorted at the
end (the winner's row is lit where it stands; a row jumping to the top read as a glitch on this box); lands and armies
are off this table (the ending has them, and here they give the count away); the first press during a count ends the
count rather than leaving. Evidence: `v210f` 53 facts, 13 shots.

### 4. The herald and the lead

The Standard-war player's items 5 and 7. `game/ui/round_beats.gd` (new), two calls in `cinema.gd` `_build_beats`.

![a great battle heralded, Large text](img-1217/beats_large_1_herald.webp)
![the lead taken closes the round](img-1217/beats_1440_2_lead.webp)

A miss on the way: the probe first staged the great battle against Varek's 16, and Varek marched all 16 out the same
round (a walk-in for us, fairly), so there was nothing to herald. It is staged against a garrison now, which cannot
march. Decisions made alone: "great" is a rule of the fight itself (24 men, 8 on the smaller side), not "the round's
biggest", because the report is rebuilt as battle calls are made and a beat already shown must not vanish; there is no
cap on heralds a round (the PLAYTEST section asks whether a late war feels slow for it). Evidence: `v210b` 20 facts.

