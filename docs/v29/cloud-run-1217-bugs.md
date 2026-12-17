# Cloud run 12-17: the bugs lane (branch `claude/concurrent-bugs-1217`)

## HANDOFF (second session, 08:00Z; newest state)

Branch `claude/concurrent-bugs-1217`, merged with the first session's five commits (their fixes stand on every overlap).
Version bumped to **v2.9.4** (project.godot + CHANGELOG + PLAYTEST section written).

| Bug | State | Proof on this box (Godot 4.5.1, xvfb) |
|---|---|---|
| B-019 | already fixed (v2.8.1) | `v28b` green |
| B-020 | stale probe fixed | `v16` green (6) |
| B-021 | game: guard = 800 ms or <2 frames; v18 presses, waits | `v18` 21 facts, `v29rc` 23 green |
| B-022 | game (a) + probe (b): the stop is every turn by v2.9.1 design | `v23` green (69 facts, 802 s) |
| B-023 | probe: the film's clock was held at "started", skip() inside 350 ms; v24m waits for the music/tent/title | `v24m` green (59). Not reproduced as a game fault |
| B-024 | stale probe fixed | `v27s` green (137), also at 2.9.4 |
| B-025 | game: `fit_page()` | `v27t` green (36) |
| B-026 | stale probes: report lines now end ", marching from X." / "; Dad lost N." | `v27v` (65), `v28v` (14) green |
| B-027 | stale probe fixed | `v28f` green (43 facts, 1384 s) |
| v22 hang | the probe pacer (first session's 4a24faf): a step is divided by what the engine gives | `v22` green (19 facts, 704 s) |

**Also fixed:** v28f's "capital shakes harder" compared two random-jitter maxima (7.0 against 7.1 px); it compares the
throws the beats asked for (9.6 against 8.0 px). v28f's 8-battle replay loop stops after a pair once 4 minutes have gone
(a box at a frame or two a second can't run eight): the fact says how many runs it used.

**Box gotchas:** Godot at `/opt/godot/Godot_v4.5.1-stable_linux.x86_64`; xvfb-run for every probe; `probes.sh` prints a
harmless `cannot open .git/concurrent_probe_screen`. `git merge`/import regenerates `.uid` / `.png.import` files and
rewrites 25 `.glb.import`: `git checkout` them and keep `*.uid *.png.import *.webp.import build/` in `.git/info/exclude`.
Export templates: `/opt/tpl` (the 4.5.1 .tpz; linux templates copied into `~/.local/share/godot/export_templates/4.5.1.stable`);
`./scripts/export.sh linux` takes 50 s. v28f takes 23 minutes and v22 12; menus 30-180 s a probe.

**Full suite at 6cef256+docs: `CONCURRENT ok  passed=1733  failed=0`, no SCRIPT ERROR.**

**Not done / not verified:** the whole probe set was not run in one pass (the ones this lane touched, and their
neighbours v29rc, v28b, are green); the critic's older ui/ux
notes (sealed card's empty space, the globe's three) were not built (see For Alex); fresh-player findings below if any.

## Baseline (8de3e93, before any change)

- Import: 90 s. It rewrote 25 tracked `.import` files (4.7.1-written) and made 183 `.uid` / `.png.import` /
  `.webp.import` files: the tracked ones restored, the generated ones excluded in `.git/info/exclude` (local, never
  committed), as the last run did.
- Compile check: 177 scripts, 0 failed.
- Full suite: `CONCURRENT ok  passed=1726  failed=0`, no SCRIPT ERROR.


## B-026: the report's lines as the game writes them now (head, before the probe edits)

- v27v: "Dad took Firth from Grand Marshal Varek, 3 against 3, marching from Moor." and "Grand Marshal Varek took Dune
  from Dad, 8 against 3, marching from Cairn."
- v28v weather: "Grand Marshal Varek held Steppe against Dad, 3 against 6; Dad lost 6."
- v28v charge: "Dad took Steppe from Grand Marshal Varek, 8 against 4 (3 there when the orders were written; Grand
  Marshal Varek put in 1 more), marching from Haven." and "Dad held Wold against Grand Marshal Varek, 5 against 6, and
  broke Grand Marshal Varek's bayonet charge: 4 men left against 5; Dad lost 2."

## For Alex

1. **B-022: the tutorial's early words.** Rounds 1 and 2 now say "We will have 6 and the 1 who stays home there."
   a) Keep (my pick: the token's two numbers, without the untaught term). b) The plain total ("7"), as the successor
   wrote it.
2. **The capital chip's guard** now also needs the card to have stood one whole frame. On a 60-frame machine nothing
   changes (800 ms rules). a) Keep. b) Clock only, and the probes wind the clock.
3. **The sealed posting's empty card** (the play critic, b2a5766: "mostly empty navy: show the brief or the map greyed
   out as a tease"). A sketch map under the seal would name the prize lands the medals ask for, so a tease is a design
   call, not a polish fix. a) Leave the seal as it is (my pick for now). b) A dimmed ground-only sketch, no labels.
4. **The charge's run-in when a standing order makes the call** (critic: "the screen never told me a charge had
   happened during the battles; show the run-in even then"). New presentation behaviour: not built. a) Leave it; the
   report line says it. b) Show the run-in on the battlefield for a standing-order charge too (the sister lane's ground).
5. **The globe's three** (bonus bars far from continents, army badges crowding Austria/Prussia/Russia, the wrap marked
   before an order exists): these touch the 3D board; I could not see them from a probe on this box. a) Leave for a
   session with the globe open. b) Offset the badges only.
6. **B-023 was the probe's, not the game's** (its `_holding()` kept the film's clock at "just started", so `skip()` sat
   inside the first 350 ms). Nothing in the game changed. If the bot's box still reds v24m, the cause is not the skip.

## Fresh players (exported Linux build, tools/playbox.sh; nothing fixed from these, they came in at the end)

**Capital-war player** (2 rounds in ~22 min; no crash, log tail only `Attempt to disconnect a nonexistent connection`
on tree_exited/focus_entered). Seen in a screenshot by me: on the battlefield "GOVERNOR QUIL" is cut off by the
speech bubble beside his plate, and the rules line ("The higher total wins the volley…") runs under both portraits
(`/tmp/playbox/capital/shots/042_a3.png`, battle_theater.gd: the sister lane's ground). Reported, not checked by me:
walk-in overlay drawn over the Ridge/Southshore labels; "PRESS ON / LIKELY 94%" overflowing its round button; "Fortune:
offered when an exchange goes badly" clipped at the left wall; the round report covering the NEXT pill; the title still
"ROUND 2 OF 5" in the Regroup; Auto-place first click read "0 of 8 placed"; the Customize help text about 7 px; the
advisor's "up to 18" against the walk-in warning's "up to 9" for one land; odds that moved after sealing
(50% to 26%) with no word; the Capital war's report still shows Score/Change beside "3 TO WIN" crowns. The player
could not find a "Capital war" button on the title (it lives in Customize, Way to win). Window black borders (108/67 px)
are most likely the box's windowing, not the game.

**Road player** (Posting I, one war, lost in round 3 of 5 to Oren's domination; no crash; the log tail is Vulkan/GL
fallback noise). The domination rule ("four-fifths of the map wins at once", 6 of 7 here) is in the rules and How to
Play but was never told at the table before it ended the war; the player read "Four-fifths of the world lay under
one flag" as odd for 6 of 7 (it is the rule's own rounding). Reported, not checked by me: the result banners
("YOU TAKE THE GATE", "CAPTAIN OREN TAKES THE GATE") drawn across the dice tray and the melee title touching both
portraits (`/tmp/playbox/road/shots/020.png`); the top score bars covering Beacon/Ridge tokens in an assault's zoom;
the advisor's log line cut with an ellipsis; "up to 18 against Docks" while the red tag sat on Harbor; round-report
"7 → now 7" against a token showing 5 (+2 on the shield); Skip on the report opening the next battle; the dice
tray's tiny captions; "Gold And: walk into a land he marched out of" cryptic. The two players agree on: tiny
text on the battlefield (captions, rules line, Fortune note), the clipped name plate, and the garrison/army number
mismatch between token, report and tooltip. These belong to the sister lane (battle_theater) or need a look
by someone with the screen: not built here.

## B-028 (from the director, the moments lane's fresh players): the camera stuck on a battlefield after Skip through regroup / next orders

**Not reproduced; no probe written; not fixed.** The players' screenshots and steps were asked for from the moments
session (`session_01YZ1zEiffgowc6Brttz4CNv`) and had not come when I stopped. Read, not run:
- `Cinema.skip()` (cinema.gd:223) aborts the theater (`battle_theater.gd` `abort()` → `_land_field.abort()`, which
  bumps `_seq` so a `close()` already awaiting is dropped), restores the map camera (`map_board.gd` `restore_view()`), and
  `_finish()` calls `stand_back`, a no-op once `_cam_home` is cleared. It returns at once when the cinema isn't active,
  so a Skip pressed in the Regroup (MANEUVER) phase or in the next round's orders does nothing to the camera.
- The one path I could not rule out: a Skip pressed while the battlefield's own `_close()` is awaiting
  (`battle_theater.gd:562`), between the words fading and the land sinking, so that `abort()` and `_close()` both finish
  (`_on_land` cleared by `abort()`, then `_close()` resumes and emits `finished`). A probe would start a land battle
  (see v20/v24b for the setup), call `cinema.skip()` at each stage of the close, then assert the land field is hidden,
  `board.camera_moving()` is false and the board is at the view the report found. Next session: start there.
