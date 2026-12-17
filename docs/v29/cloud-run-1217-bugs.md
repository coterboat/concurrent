# Cloud run 12-17: the bugs lane (branch `claude/concurrent-bugs-1217`)

## HANDOFF (first session, stopped on the director's order; the successor session owns the branch from here)

The first session's five commits (afbd3dd..4a24faf) are merged here with the successor's a0c38a7. Where both had fixed
the same thing the first session's version stands, because it had been run green on this box; the successor's
duplicates are noted below so they can be dropped or argued for.

**Each bug's state**

| Bug | State | Commit | Proof on this box |
|---|---|---|---|
| B-019 | already fixed in v2.8.1 (`order_attack`, `set_attack`); nothing to change. Both Attack chips call `order_attack`, and neither is offered once the order exists | none | probe `v28b` green, 8 facts (4 name B-019) |
| B-020 | stale probe, fixed: the roster says `Style.cards_said(4, 3)` | afbd3dd | `v16` green, 6 facts |
| B-024 | stale probe, fixed: the corner begins with project.godot's `config/version` | afbd3dd | `v27s` green, 137 facts |
| B-027 | stale probe, fixed: the item is "⚔ Charge" | afbd3dd | **not proven**: `v28f` was killed at 900 s before reaching that fact (run before the pacer fix); the rerun was in the queue when I stopped |
| B-021 | game fixed: `land_card.gd` `capital_guarded()` is 800 ms **or** fewer than 2 frames since the card opened (at a frame a second the queued clicks arrive past any 800 ms). `v18` and `v29rc` press at once (eaten on any box), then wait the guard out | b5e1461 | base `v18` red with the bot's two facts; head `v18` green 21 facts, `v29rc` green 23 facts |
| B-022 (a) | game fixed: `Tutorial.dug_in_taught(s)`; `Counsel.held_said(ts, taught)` says "6 and the 1 who stays home" in the designed war's rounds 1 and 2 (the same two numbers as the token, no "dug in"), at all three of its call sites | fd46a79 | `tests/test_v29g.gd`, 7 green; probe `v23` **not run at head** |
| B-022 (b) | stale probe, **not committed**: v2.9.1 (F4) made the stop come every turn on purpose, so "stopped once" is stale. My edit to `v23` is in the patch below, never run | patch | not run |
| B-023 | probe bug, **not committed**: `_holding()` winds the film's clock to now every frame, so the probe's `skip()` is always inside the cutscene's first 350 ms and is swallowed (measured: 0 ms). It passed only where the film ran out inside the 120-frame wait (this box: base green twice), and failed on the bot's faster film frames. The game is right. My edit to `v24m` is in the patch, never run | patch | mechanism measured; fix not run |
| B-025 | game fixed: `tour_screen.gd` `fit_page()` measures the page against `page_room()` two frames after `choose()` and on resize, closes the gap 8 to 5 to 3, then the brief 18 to 16 to 15; a page that fits is untouched | 4ec3e90 | base `v27t` red with the bot's fact; head green, 36 facts (one new: the Crown's page at ease on 1440, closed up at Large) |
| B-026 | stale probes, **not committed**: the lines now read "…, marching from Cairn.", "…; Dad lost 6.", and v28v's staged board disagreed with its fights (v2.9.3's S1 words said so). Edits to `v27v` and `v28v` in the patch; the actual lines are quoted under B-026 below | patch | not run after the edit |

**The patch:** `docs/v29/cloud-run-1217-unverified-probes.patch` (`git apply` it): my edits to `v23`, `v24m`, `v27v`,
`v28v`, written and never run. Delete the file once they are in or replaced.

**The successor's duplicates in a0c38a7, dropped by this merge**
- `counsel.gd`: the plain total (`held()`) at one call site. Mine keeps the token's two numbers and covers `left_open`
  and `at_risk_either` as well; test_v29g asserts its wording.
- `tour_screen.gd` `_tight` (under 800 design px, everything a notch smaller). Mine measures, so a page that fits on a
  short window keeps its sizes. `v27t`'s new fact reads `TourScreen.PAGE_GAP`.
- `v18` `p.secs(0.9)`: with the frames rule that is still right on a fast box, but mine also states the eaten press.
- **a0c38a7 committed 183 generated `.uid` / `.png.import` / `.webp.import` files and 25 rewritten `.glb.import` files.**
  CLAUDE.md says not to hand those back; this merge takes them out again (they stay on disk). Put
  `*.uid`, `*.png.import`, `*.webp.import` in `.git/info/exclude` and `git checkout` the 25 after every import.

**Box gotchas**
- **The probe pacer (4a24faf), the answer to "why does v22 hang".** Godot gives a frame at most 8 physics ticks of time
  (0.133 s). `probe.gd` `_pace()` divided its step by the whole frame, so at this box's 2 frames a second in a battle,
  `steady(0.25)` gave 0.067 s a frame and `steady(1/60)` a 240th. Instrumented base v22: one melee exchange took 390
  frames (about 200 s); three exchanges, two more battles and a second war don't fit 3300 s. Fixed: the step is
  divided by what the engine really gives, and steady() raises `max_physics_steps_per_frame` to the step.
  `tools/study/probe_pace.gd` with `--slow=500` reads 0.250 and 0.017 a frame now (0.067 and 0.004 before); `--box=40`
  and a fast box read as before. **v22 and v28f have not been run since the fix**: that is the first thing to do.
- Outside steady() a slow frame still moves the game only 0.133 s (the engine's cap, untouched): CLAUDE.md's "a frame
  a second leaps a second" is not what happens. Left alone on purpose: lifting it would make every unsteadied probe
  leap on the bot's box.
- I ran probes with `--rendering-driver opengl3` through a wrapper passed as `GODOT=` (the brief's instruction); the
  successor's notes run without it (Vulkan on llvmpipe). Menus take 30 to 150 s a probe either way; battles are the cost.
- One probe at a time (the lock). A second checkout's run waits silently; a base-tree `v23` held the queue 30 minutes.
- `compile_check.gd` does not compile `tools/shots/`: a parse error in a probe shows only when it runs (v16 cost a run).
- The full suite took about 70 minutes here with probes running beside it (1726/0 at the base).

**Next steps, ranked**
1. `git apply` the patch; run `v24m v27v v28v v28f v22 v23` (PROBE_SECS=3600); commit what is green.
2. Full suite at the head, then the CHANGELOG entry (v2.9.4, naming B-019 to B-027) and the PLAYTEST.md section.
   **Neither is written.** The suite was not run after my commits (only check.sh, green on each).
3. The whole probe set (item 2 of the brief): not started.
4. The critic's notes still open after v2.8.1: the sealed posting's empty card (a greyed tease), the charge's run-in
   not shown when a standing order makes the call, and the globe's three (bonus bars far from their continents,
   badges crowding Austria/Prussia/Russia, the wrap marked before an order exists). None started; several add
   behaviour and belong under For Alex.
5. Fresh players: not started.

**Not verified:** everything marked "not run" above; the full suite at the head; B-021's frames rule on a real
slow box with a real mouse (the probes emit the press).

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
