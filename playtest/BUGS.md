# playtest bugs

running ledger kept by bug clerk from playtester's reports. one file per red run lives in `playtest/reports/`.

## open

| id | severity | title | first seen | latest report |
|---|---|---|---|---|
| B-033 | glitch | stale advisor bubble "Press on! We have them now." stays visible after battle reads Decided. | 90ecb97 | [2026-12-22-0513-90ecb97](reports/2026-12-22-0513-90ecb97.md) |
| B-032 | glitch | Round 1 planning shows "Orders sealed." in faded advisor log before sealing | 90ecb97 | [2026-12-22-0513-90ecb97](reports/2026-12-22-0513-90ecb97.md) |
| B-031 | broken | lead-change banner names previous leader with a third seat's score | 90ecb97 | [2026-12-22-0513-90ecb97](reports/2026-12-22-0513-90ecb97.md) |
| B-030 | glitch | chronicle contradicts itself on R1 Briargate (capital taken + battle won AND empty walk-in) | 90ecb97 | [2026-12-22-0513-90ecb97](reports/2026-12-22-0513-90ecb97.md) |
| B-029 | glitch | dice rail brass sum plates cover bottom half of dice when auto-roll footer is visible | 90ecb97 | [2026-12-22-0513-90ecb97](reports/2026-12-22-0513-90ecb97.md) |
| B-019 | glitch | order log repeats "Attack ordered" when an existing attack is ordered again | b2a5766 | [2026-12-22-0513-90ecb97](reports/2026-12-22-0513-90ecb97.md) |

### B-033: stale advisor bubble "Press on! We have them now." stays visible after battle reads Decided.
- repro:
  1. press the attack (`CALL_PRESS`) in a battle that finishes quickly (`v210c` Large text, fast speed).
- error: battle bar shows `Decided.` while Chief of Staff bubble still says "Press on! We have them now." (`game/data/lines.json:109`, key `"press"`). (evidence: `/workspace/v210shots/v210c/v210c_large_1_verdict.png`)
- suspect: `game/ui/battle_theater.gd:2318-2320` calls `_advisor.react("happy", "press", 2.0)`, and `_advisor.hush()` is only called on close/hide/reset (`:568`, `:591`, `:601`), not when the battle reaches `Decided.` (`:1877`, `:1898`, `:2810`).
- note: first seen 90ecb97.

### B-032: Round 1 planning shows "Orders sealed." in faded advisor log before sealing
- repro:
  1. start Capital war on marches18, draft, click "Place them for me" during OPENING deployment; inspect Round 1 planning.
- error: faded log shows "Orders sealed. / You are one crown short." (evidence: `/home/box/.local/share/godot/app_userdata/CONCURRENT/playtest/20261222T095930/002.png` + `002.json`: `build: v2.10.2 90ecb974`, `round: 1`, `state: war on marches18, round 1, planning`, last action `"Place them for me"` at t=150.8)
- suspect: `game/ui/game_screen.gd:1618-1620` calls `_seal()` from `"Place them for me"` during `OPENING`; `:1644` unconditionally logs `"Orders sealed."` for both `OPENING` and `PLANNING`. `game/ui/command_bar.gd:476` renders the last 2-3 entries of `log_lines`, which is only cleared on new war (`game_screen.gd:2816`). ("one crown short" line comes from `game/ui/objective_plate.gd:761`.)
- note: first seen 90ecb97.

### B-031: lead-change banner names previous leader with a third seat's score
- repro:
  1. 3-seat game where seat A led, seat C overtakes both A and B, and B holds second (`v210b`, Large text).
- error: banner says "Grand Marshal Varek led until now. 12 points to 7." while top bar shows You 12, Varek 5, Oren 7 (7 is Oren, not Varek). (evidence: `/workspace/v210shots/v210b/v210b_large_2_lead.png`)
- suspect: `game/ui/round_beats.gd:72-79` — `best` takes `maxi(best, int(sc[pid]))` across all `pid != to` (gets Oren's 7), then line 79 prepends `"%s led until now. %s"` using `from` (Varek, 5).
- note: first seen 90ecb97.

### B-030: chronicle contradicts itself on R1 Briargate (capital taken + battle won AND empty walk-in)
- repro:
  1. run `v210c` (`SHOT_DIR=/workspace/v210shots/v210c ./scripts/shot.sh v210c`), read ending chronicle at 1440x900.
- error: says you took Briargate, Oren's crown, walls and treasury and all (table: 1 of 1 battle won), AND also says "Oren marched out of Briargate and left nobody behind. You walked in." (`v210c.gd` didn't script a walk-in.) (evidence: `/workspace/v210shots/v210c/v210c_1440_4_ending.png`)
- suspect: `engine/story.gd:106-107` emits `kind="walkin"` whenever `vacated[land] == from` (any march out) and separately emits `kind="capital"` at `:130`. `game/ui/chronicle.gd:69-72, 88-89` only downgrades `walkin` to `took` when `stood[land] > 0`, and `:140-156` (`capital`) + `:206-214` (`walkin`) do not skip a `walkin` line for a land already emitted as `capital` in the same round.
- note: first seen 90ecb97.

### B-029: dice rail brass sum plates cover bottom half of dice when auto-roll footer is visible
- repro:
  1. battle at 1440x900 (normal or Large text) with "This battle rolls to its end on its own..." hint visible.
- error: not reported (evidence: `/workspace/v210shots/v210r/v210r_1440_r2_01.png`, `/workspace/v210shots/v210c/v210c_1440_1_verdict.png`, `/workspace/v210shots/v210c/v210c_large_1_verdict.png`)
- suspect: `game/ui/battle_theater.gd:1605` (raised `ph` from 56 to 76 when `terms != ""` in `f93596f`), `:1660-1666` (`_lift_plates`), `:1667-1673` (`plate_spot` pushes up to clear `foot - 4.0` with no upper clamp against dice), `:1674-1686` (`foot_top` includes `_ctl.skip_hint`).
- note: regression from f93596f v2.10.1.

### B-019: order log repeats "Attack ordered" when an existing attack is ordered again
- repro:
  1. orders phase, select your land, click an adjacent enemy land (order made), then click the same enemy land again or press the Attack chip (land card / orders panel) for the same pair.
- error: `Attack ordered: Rift ➜ Sound with 6.` shown twice in the log for one order
- suspect: `game/ui/game_screen.gd:1155-1167` order_attack always calls log_line (no dedupe like place() at :1145). `game/core/session.gd:1313-1314` set_attack on an existing packet rewrites it and with strength=-1 resets strength to max (may also undo a lowered strength; not verified in play).
- first seen b2a5766 (play critic hand-play, code-verified by playtester, not probe-reproduced); code from 6981018 (2026-09-25), not a v2.8 regression.
- latest (bb21007): playtester says rc run log docs/v29/cloud-run-1211-rc.md:142 claims fixed in v2.9; not re-verified by hand this run.
- latest (90ecb97): playtester says rc log claims fixed in v2.9; unverified.
## fixed

| id | title | fixed in | date |
|---|---|---|---|
| B-028 | camera stuck on a battlefield after Skip as battle closes (repo-logged, verified by `v29s`) | c7d3402 (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-027 | v28f standing-orders Charge item text is "⚔ Charge", probe wants "Charge" (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | afbd3dd + 90f37c0 (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-026 | v27v + v28v battle report facts fail after report rewrites (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | 90f37c0 + 00182cf (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-025 | v27t 1440 Large: Road posting dispatch runs off the window (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | 4ec3e90 (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-024 | v27s credit version check expects v2.8, game shows v2.9.3 (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | afbd3dd (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-023 | v24m: after skipping the intro film, music, tent sounds and draft title aren't set 2 frames later (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | 90f37c0 (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-022 | v23 tutorial: advisor mentions digging in before round 3's lesson; seal stopped him twice (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | fd46a79 + 90f37c0 (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-021 | v18 capital facts fail: C9 capital guard eats the probe's press (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | b5e1461 (verified at 90ecb97, v2.10.2) | 2026-12-22 |
| B-020 | v16 roster cards-turned-in fact fails after K9 wording change (not reported; first seen bb21007, [report](reports/2026-12-15-0357-bb21007.md)) | afbd3dd (verified at 90ecb97, v2.10.2) | 2026-12-22 |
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
