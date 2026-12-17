# Cloud run 12-17: moments (branch `claude/concurrent-moments-1217`)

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

