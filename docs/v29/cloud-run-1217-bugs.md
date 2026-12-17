# Cloud run 12-17: the bugs lane (branch `claude/concurrent-bugs-1217`)

## HANDOFF (final, 13:40Z): head = the commit that carries this line

- B-019 to B-027 fixed or stale-probed; B-028 (camera stuck after Skip) reproduced, fixed (`map_board.gd` `restore_view`), probe v29s.
- Full suite 1733/0 (before B-028; only check.sh since). Whole probe set, one pass: 64 probes, 63 ok, v19 a probe-timing red, fixed and re-run ok.
- The moments lane's report of B-028 (round 4's report, Skip with Elmspire up, camera stayed, Fit/zoom didn't bring the map back, 2D showed no tokens) is from two players on ONE game by accident: unconfirmed. My reproduction matches its first half (camera left on the fight); I could not test "Fit didn't help". If it recurs after this fix, it is something else.
- Open, For Alex (shortest first): the sealed card's tease, the charge run-in, the globe's three, and the tutorial words (items 1-6 below).

## HANDOFF (second session, 08:00Z; 08:00Z state, kept for the table)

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

## B-028 (from the director, the moments lane's fresh players): the camera stuck on a battlefield after Skip

**Reproduced, fixed, probed.** Probe `tools/shots/v29s.gd`: a land battle fought to its last line, the field starts to
close, the report's Skip (`cinema.skip()`) is pressed 0, 0.4 s in (first run; the widened set is 0, 0.15, 0.4, 0.9 s on
seeds 41 and 7), and a control with no Skip. Control: the map comes back to zoom 0.607. With the Skip, on every timing: the
land and field were gone, the camera at rest, but at **zoom 1.701 (= fit x 2.8, the battle swoop's end) and 942 px from where
the report found it**: stuck down on the fight's ground, as the players saw. Second Skip in the next orders changed nothing.
Cause: `map_board.gd` `restore_view()` (what `cinema.skip()` calls) returns when `_cam_home` is empty, and `keep_home()`
keeps a home view only when `projector.is_valid()`; the swoop (`swoop_to`) moves the camera regardless, and the natural
end's `swoop_back` was disconnected by the skip. Fix: `_swooped` is set by `swoop_to`, cleared by `swoop_back`'s end and by
`restore_view()`, which now resets the view when a swoop is outstanding and no home was kept. With the fix the same runs end
at 0.607 / 0.0 px. No engine, session or `game_screen` change.

## The whole probe set, one pass on c7d3402 (started 08:25Z; Godot 4.5.1, xvfb, this box). Partial at 12:03Z

```
ok    board (0 facts, 4 shots, 8 s)
ok    board3d (6 facts, 8 shots, 1679 s)
ok    calls (7 facts, 11 shots, 111 s)
ok    dice (2 facts, 6 shots, 18 s)
ok    diorama (14 facts, 10 shots, 328 s)
ok    field (1 facts, 5 shots, 23 s)
ok    input (11 facts, 0 shots, 12 s)
ok    ui (1 facts, 16 shots, 226 s)
ok    ui2 (0 facts, 5 shots, 25 s)
ok    v110 (8 facts, 7 shots, 123 s)
ok    v111 (4 facts, 6 shots, 15 s)
ok    v112 (15 facts, 5 shots, 161 s)
ok    v113 (36 facts, 9 shots, 91 s)
ok    v114 (23 facts, 10 shots, 25 s)
ok    v13 (14 facts, 10 shots, 183 s)
ok    v14 (6 facts, 10 shots, 101 s)
ok    v14b (4 facts, 4 shots, 41 s)
ok    v15 (11 facts, 8 shots, 59 s)
ok    v16 (6 facts, 4 shots, 31 s)
ok    v17 (11 facts, 6 shots, 18 s)
ok    v18 (21 facts, 7 shots, 52 s)
FAIL  v19 (exit 1)
ok    v20 (20 facts, 15 shots, 1314 s)
ok    v201 (24 facts, 6 shots, 78 s)
ok    v202 (34 facts, 9 shots, 690 s)
ok    v203 (10 facts, 5 shots, 475 s)
ok    v204 (6 facts, 8 shots, 487 s)
ok    v20b (42 facts, 14 shots, 747 s)
ok    v21 (13 facts, 5 shots, 397 s)
ok    v22 (19 facts, 4 shots, 710 s)
ok    v23 (69 facts, 11 shots, 829 s)
ok    v23b (8 facts, 1 shots, 69 s)
ok    v24b (28 facts, 12 shots, 531 s)
ok    v24f (30 facts, 6 shots, 51 s)
ok    v24m (59 facts, 21 shots, 164 s)
ok    v24p (29 facts, 10 shots, 549 s)
ok    v25 (43 facts, 18 shots, 305 s)
ok    v26 (73 facts, 48 shots, 178 s)
ok    v27f (34 facts, 17 shots, 71 s)
ok    v27m (30 facts, 13 shots, 666 s)
ok    v27r (119 facts, 19 shots, 239 s)
ok    v27s (137 facts, 49 shots, 107 s)
ok    v27t (36 facts, 28 shots, 59 s)
ok    v27v (65 facts, 18 shots, 145 s)
ok    v27w (134 facts, 67 shots, 380 s)
ok    v28b (8 facts, 3 shots, 32 s)
```

- **v19** red: its 'capital-taken film plays' fact looks 70 frames in; on this box that is over the film's own length, so the film had closed. Probe fixed to wait 1.2 s (`p.secs`); **not re-run** (it needs the set to finish).
- The pass was still running at this note (the probes after the last line above, v28 to v29s, were pending); the rest is appended below if it finished.

## Final: the whole set finished at about 13:30Z

```
ok    v28f (43 facts, 15 shots, 1609 s)
ok    v28h (28 facts, 10 shots, 31 s)
ok    v28j (28 facts, 6 shots, 45 s)
ok    v28k (18 facts, 9 shots, 22 s)
ok    v28l (22 facts, 6 shots, 22 s)
ok    v28m (34 facts, 25 shots, 1201 s)
ok    v28n (33 facts, 8 shots, 105 s)
ok    v28p (41 facts, 11 shots, 122 s)
ok    v28q (15 facts, 3 shots, 35 s)
ok    v28r (62 facts, 18 shots, 89 s)
ok    v28s (104 facts, 33 shots, 59 s)
ok    v28t (31 facts, 13 shots, 90 s)
ok    v28v (14 facts, 5 shots, 88 s)
ok    v28w (36 facts, 12 shots, 186 s)
ok    v29 (22 facts, 3 shots, 27 s)
ok    v29b (108 facts, 41 shots, 1031 s)
ok    v29rc (23 facts, 10 shots, 209 s)
ok    v29s (50 facts, 0 shots, 724 s)
```

**64 probes, one pass on c7d3402: 63 ok, v19 red (timing, as above). v19 re-run after the probe fix: ok (12 facts). v29s (B-028): ok, 50 facts (seeds 41 and 7, Skip at none, 0, 0.15, 0.4, 0.9 s).**
