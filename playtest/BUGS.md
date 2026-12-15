# playtest bugs

running ledger kept by bug clerk from playtester's reports. one file per red run lives in `playtest/reports/`.

## open

| id | severity | title | first seen | latest report |
|---|---|---|---|---|
| B-027 | not reported | v28f standing-orders Charge item text is "⚔ Charge", probe wants "Charge" | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-026 | not reported | v27v + v28v battle report facts fail after report rewrites | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-025 | not reported | v27t 1440 Large: Road posting dispatch runs off the window | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-024 | not reported | v27s credit version check expects v2.8, game shows v2.9.3 | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-023 | not reported | v24m: after skipping the intro film, music, tent sounds and draft title aren't set 2 frames later | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-022 | not reported | v23 tutorial: advisor mentions digging in before round 3's lesson; seal stopped him twice | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-021 | not reported | v18 capital facts fail: C9 capital guard eats the probe's press | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-020 | not reported | v16 roster cards-turned-in fact fails after K9 wording change | bb21007 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |
| B-019 | glitch | order log repeats "Attack ordered" when an existing attack is ordered again | b2a5766 | [2026-12-15-0357-bb21007](reports/2026-12-15-0357-bb21007.md) |

### B-027: v28f standing-orders Charge item text is "⚔ Charge", probe wants "Charge"
- repro: not reported (red in probe v28f; playtester: reproducible)
- error: `the standing orders offer the Charge where the table plays it: item text is "⚔ Charge"; probe compares == "Charge"`
- suspect: game/ui/order_card.gd:469 (e0d49c6). stale probe: tools/shots/v28f.gd:340.

### B-026: v27v + v28v battle report facts fail after report rewrites
- repro: not reported (red in probe v27v, v28v; playtester: reproducible)
- error: `lines now end ", marching from Cairn." where v27v.gd:719 wants "...from Dad, 8 against 3."; also red: "a red seat's gain is not the loss colour", "a rival's lead comes after Dad's own fights" (v27v.gd:768); v28v: Dad's charge line ordering/gain colour and the rival's charge gain`
- suspect: game/ui/recap.gd:790-796 came_from (aae5367). likely probes not updated after the v2.8.x/v2.9 report rewrites (recap.gd touched by 12 commits in range); colour/order not hand-verified.

### B-025: v27t 1440 Large: Road posting dispatch runs off the window
- repro: not reported (red in probe v27t; playtester: reproducible, 2/2 runs)
- error: `crown_besieged panel at (774,107) size (444,685) and baton (444,689) in a 1252x782 viewport: bottom ~796 > 782`
- suspect: real layout. suspect the Road posting page (dispatch panel sizing).

### B-024: v27s credit version check expects v2.8, game shows v2.9.3
- repro: not reported (red in probe v27s; playtester: reproducible)
- error: `credit is "v2.9.3 · A SameTime conquest game · art & sound made with Ludo.ai"; probe wants begins_with("v2.8")`
- suspect: stale probe: tools/shots/v27s.gd:166 (285fa05 made the version follow CHANGELOG).

### B-023: v24m: after skipping the intro film, music, tent sounds and draft title aren't set 2 frames later
- repro: not reported (red in probe v24m; playtester: reproducible, 2/2 runs)
- error: `music is "" (not "plan"), the tent's sounds aren't playing, and the draft title is "" not "THE COMMANDERS TAKE THEIR SEATS"`
- suspect: the film's done callback (game/ui/game_screen.gd:2617-2632, _film :2635-2651; cutscene.gd:143-153 emits done after a 0.4 s fade tween) hasn't run yet. cause not traced; passed at b2a5766.

### B-022: v23 tutorial: advisor mentions digging in before round 3's lesson; seal stopped him twice
- repro: not reported (red in probe v23; playtester: reproducible)
- error: `(a) rounds 1 and 2 say nothing of the shield or digging in, round 3's lesson — advisor says "Captain Oren could bring up to 5 against The Gate... We will have 1 dug in there." in round 1-2; (b) the seal stopped him once, in round 2, for Ridge (r2 ridge, r4 ridge)`
- suspect: (a) game/core/counsel.gd:62 + held_said (~:145-158, aae5367 v2.9.1) says "N dug in" whenever garrison>=1, ignoring the tutorial's lesson order. design contradiction with game/core/tutorial.gd:129 (t-r3a). (b) cause not traced. tools/shots/v23.gd:208, :230.

### B-021: v18 capital facts fail: C9 capital guard eats the probe's press
- repro: not reported (red in probe v18; playtester: reproducible)
- error: `the crown moves to cairn" + "after deployment every commander has a capital, ours where we put it`
- suspect: the C9 guard (2379fbb, game/ui/land_card.gd:101-104, CAPITAL_GUARD_MS=800) eats the probe's press, which comes 8 frames after select. stale probe: tools/shots/v18.gd:63-71. (the guard is wall-clock; on a slow box 8 frames can be <800 ms or not.)

### B-020: v16 roster cards-turned-in fact fails after K9 wording change
- repro: not reported (red in probe v16; playtester: reproducible)
- error: `the roster counts the cards turned in (8 lands · +5 · 4 cards (3 turning in))`
- suspect: stale probe: K9 (753f95a, game/core/style.gd:218) changed the wording on purpose. suspect tools/shots/v16.gd:67.

### B-019: order log repeats "Attack ordered" when an existing attack is ordered again
- repro:
  1. orders phase, select your land, click an adjacent enemy land (order made), then click the same enemy land again or press the Attack chip (land card / orders panel) for the same pair.
- error: `Attack ordered: Rift ➜ Sound with 6.` shown twice in the log for one order
- suspect: `game/ui/game_screen.gd:1155-1167` order_attack always calls log_line (no dedupe like place() at :1145). `game/core/session.gd:1313-1314` set_attack on an existing packet rewrites it and with strength=-1 resets strength to max (may also undo a lowered strength; not verified in play).
- first seen b2a5766 (play critic hand-play, code-verified by playtester, not probe-reproduced); code from 6981018 (2026-09-25), not a v2.8 regression.
- latest (bb21007): playtester says rc run log docs/v29/cloud-run-1211-rc.md:142 claims fixed in v2.9; not re-verified by hand this run.

## fixed

| id | title | fixed in | date |
|---|---|---|---|
| B-018 | tools/first_war.gd 30 s watchdog still trips on this box (broken; first seen ec97c35, [report](reports/2026-11-05-1613-f43f499.md)) | b2a5766 (v2.8) | 2026-11-28 |
| B-017 | v204 "sits in the land" fact expects the seating coat v2.5 removed on Compatibility (broken; first seen ec97c35) | f43f499 (v2.6) | 2026-11-05 |
| B-016 | v24p token meshes don't match the old drawing (glitch; first seen d6c1f58) | 1953944 (v2.4.2) | 2026-11-04 |
| B-015 | v21 reports -1 left standing (broken; first seen d6c1f58) | 1953944 (v2.4.2) | 2026-11-04 |
| B-014 | v22 never sees the musket shots fly (broken; first seen bacccac) | 1953944 (v2.4.2) | 2026-11-04 |
| B-013 | v202 border-clash probe hangs (broken; first seen bacccac) | 1953944 (v2.4.2) | 2026-11-04 |
| B-012 | recap lead-change line "takes the lead from You." / "You takes the lead from ..." (glitch; `game/ui/recap.gd:50`, first seen cd3b208, [report](reports/2026-09-29-1253-cd3b208.md)) | 115854f (v1.14) | 2026-10-01 |
| B-011 | claiming phase reads "You's pick" (glitch; `game/ui/command_bar.gd:322`, first seen cd3b208, [report](reports/2026-09-29-1253-cd3b208.md)) | 115854f (v1.14) | 2026-10-01 |
| B-010 | defeat notice reads "You has been defeated" (renders "YOU HAS BEEN DEFEATED") (glitch; `game/ui/game_screen.gd:1810`, first seen cd3b208, [report](reports/2026-09-29-1253-cd3b208.md)) | 115854f (v1.14) | 2026-10-01 |
| B-009 | land tooltip region line reads "You holds it all" / "You holds N of M" (glitch; `game/ui/land_tip.gd:57`, first seen cd3b208, [report](reports/2026-09-29-1253-cd3b208.md)) | 115854f (v1.14) | 2026-10-01 |
| B-008 | land tooltip lists one merged column once per origin (glitch; `game/ui/land_tip.gd:35-39`, first seen 0b2fe07, [report](reports/2026-09-28-2108-0b2fe07.md)) | 373d7a3..412335d (v1.13.1) | 2026-09-29 |
| B-007 | Esc during battle zoom-in opens battle screen instead of skipping (glitch; `game/ui/cinema.gd:246`, first seen 0b2fe07, [report](reports/2026-09-28-2108-0b2fe07.md)) | 373d7a3..412335d (v1.13.1) | 2026-09-29 |
| B-006 | round banner one round behind during battles (glitch; `game/ui/game_screen.gd:426`, first seen 0b2fe07, [report](reports/2026-09-28-2108-0b2fe07.md)) | 373d7a3..412335d (v1.13.1) | 2026-09-29 |
| B-005 | human seat possessive reads "You's" (glitch; `game/ui/recap.gd:141`, first seen 0b2fe07, [report](reports/2026-09-28-2108-0b2fe07.md)) | 373d7a3..412335d (v1.13.1) | 2026-09-29 |
| B-004 | review lessons test never sees `_test_*` batches (broken; `tools/review/review.py:467` vs `tools/review/test_review.py:29`, first seen 5d5d2a1, [report](reports/2026-09-27-2314-5d5d2a1.md)) | 8616731 | 2026-09-28 |
| B-003 | ui.gd 11_game_over.png showed round 2 regroup, not game over (glitch; `tools/shots/ui.gd:103-114`, first seen f5ee031) | ec9bced | 2026-09-27 |
| B-002 | cli.gd play spins forever on stdin EOF (broken; `tools/cli.gd:178-180`, `:210-212`, read `:278-280`, first seen f5ee031) | ec9bced | 2026-09-27 |
| B-001 | v13 shot probe crashes godot (crash; `tools/shots/v13.gd:220` closed cards dialog after `_turn()` freed it, first seen f5ee031) | ec9bced | 2026-09-27 |
