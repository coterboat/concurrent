# Cloud run 12-11: the release candidate (branch `claude/concurrent-rc-1211`)

The owner's second games run, CONCURRENT's lane: what he plays when he is back is the exported game, proven in every
mode, with nothing left that a machine could have found. No new systems, no new features, no Ludo spend. Started from
2018a6a (v2.9.2). The box: a 4-core Linux cloud container, Godot 4.5.1 (`godot451`), Vulkan on llvmpipe under
`xvfb-run`, no sound card (the dummy audio driver), about one frame a second in a battle.

## Where it ends (16:55 UTC)

- **Part A, done.** Every preset exports; every pack passes v2.3's smoke; the four ways to play walk green in the
  exported Linux binary, both steps, nothing missing in eight logs. The Mac build could not be made before this run.
- **Part B, done.** Eleven fresh players on the exported build; every mode has had a run with nothing broken and nothing
  that stopped the player. 27 fixes, words and screen only (engine/ and session.gd's rules untouched: every kept war
  replays as played). Two were secrecy leaks in hotseat.
- **Part C, half.** The signal checks on all 229 lines (6 flags); the words were never heard (the Gemini key's free-tier
  quota, 20 a day per model, shared). The checker's proof meets its bar only with the listener. Card CONC-VOICE-1211.
- **Last full suite:** `CONCURRENT ok  passed=1726  failed=0` at a8ab3d6 (the last code commit), no SCRIPT ERROR.
- **Probe v29rc:** 23 facts green. **Probe v22:** see "Left red" below.

## Left red

- **Probe v22, at the head:** `probes: FAIL  v22 (hung: killed after 3300 s)`, with 2 facts ok ("Dad storms The Gate
  from two of his own lands…", "on the field each of his columns carries its name on its plate…"), then nothing after
  the shot `v22_03_shots_in_flight`. I touched the battlefield's line under the title (C2) and its skip words (C5), so I
  ran it at the run's base as well: **at 2018a6a it stands at the same 2 facts and stalls at the same point**, 38 minutes
  in on the same box (that run's last line was still to come when this was written; its budget is 3300 s too). The
  brief's known red at the base was one old fact in v22 ("the first man falls as the first ball reaches him"); on this
  box it does not reach that fact at the base either. So v22 is red here at the base and at the head alike, by the
  same stall: not one of this run's changes. It was never seen green on this box.
- Nothing else red: the full suite (1726/0), probes v29rc (23), v26 (73) and v28h (28) green at their last runs.

## For Alex

One question each, my pick first.

1. **`project.godot` now says `textures/vram_compression/import_etc2_astc=true`.** Without it the macOS preset
   (universal) refuses to export at all from the command line: "Cannot export for universal or arm64 if ETC2 ASTC
   texture format is disabled". The game has no VRAM-compressed texture (every texture is lossless, and
   `.godot/imported` holds no s3tc file), so it changes nothing imported and nothing in the pack's size. a) Keep it
   (my pick: `./scripts/export.sh` can build the Mac zip). b) Revert it and build the Mac app from the editor's
   Export dialog, which offers to switch it on.
2. **`export_presets.cfg` gains a Linux preset** (preset 2). I needed it to run the exported game on this box. a) Keep
   it (my pick: the playtest bot's box is Linux, and it costs nothing in the other presets). b) Drop it.
3. **The presets' version fields are blank now**, so each build carries `config/version` (2.9.x): the Mac's Get Info
   said 1.0 and the Windows file properties 1.0.0.0 while the title said 2.9.2. a) Keep (my pick). b) Put fixed
   numbers back.

4. **Skip battles** (four players in this run read it as skipping only the others' battles, or as ending the report;
   round 11's too) (on the battlefield) puts the battlefield away for the round; the round's other fights still play
   out on the map's report, which its own Skip ▶▶ ends. Two first-time players in a row (round 11's, and this run's
   Capital-war player) read it as "settle the rest of the round now" and found it slow. The words now say what it
   does. a) Keep it as it is, with the true words (my pick: no behaviour change in a release candidate). b) Make it end
   the report too (straight to the round's summary): a change of behaviour, small, but yours to call.
5. **The advisor's plan in a Capital war says nothing of the crowns** (the Capital-war player: "the plan was to attack
   Reef, Vale and Pass, with no word about crowns"; "Keep is down to 1, strike it" was their idea). a) Leave the
   advisor as he is for this release (my pick: new advice is a new behaviour). b) A crowns line in his plan in a
   Capital war, for a later version.

6. **When a rival's claim stands, the advisor's plan doesn't plan how to break it** (the Secret-orders player: he said
   "take Reef this round, or the war is lost", and his plan was one attack on Sound, no surge into Reef). a) Leave him
   (my pick for this release: new planning is a new behaviour). b) Teach the plan to aim at the claim, later.
7. **The surge card shows no odds** for its second fight (the same player). a) Leave it. b) Odds on the surge card, as
   the attack card has (a new readout; my pick for a later version, not this one).

8. **The Road's first posting, played safe, is a standoff.** The Road player held every land strongly; Captain Oren
   (easy) never attacked or marched in five rounds ("You and Captain Oren fought 0 battles"), so silver (take Ridge) and
   gold (walk into a land he marched out of) were out of reach, and they spent four rounds clicking hold. The briefing
   says "He charges at whatever he sees first, so let him". a) Leave it: a cautious player gets bronze, and the medals
   reward the risk (my pick for this release: changing Oren or the posting is a new behaviour). b) Stage Oren to march
   out once in Posting I (the scenario seam can stage an AI seat's sheets), later.

   **Diagnosis (the director's ask; replayed, nothing played by hand; `tools/study/first_command.gd`):** it is (a), the
   AI as designed, not (b) and not a fault. Posting I has no scenario: no fixed start, no handicap (`Tour.POSTINGS`,
   `first_command`: an ordinary war on the Isthmus, the lands claimed). In the kept war, Oren's only land beside the
   player's was Ridge, his capital, and the player's only land beside his was the Gate, held at 18, 27, 35 and 43. His
   chance to take the Gate with everyone who could march was 78% (neutral, round 1), then 84%, 71%, 64%, 59%: always
   over his bar (`p_win` 0.5). He held anyway because his planner prices an attack as the target's value times that
   chance, less the men it expects to lose, less the **exposure** of the land the column leaves (`engine/ai.gd`
   `_build`: `exposure`, the rise in the chance of losing that land, times its worth). Leaving his capital in front of a
   stack of 18 to 43 costs more than the Gate is worth, so every round he put 3 on Ridge, 2 each on Beacon and Mill,
   marched them into Ridge at the regroup, and sealed no attack. A player who stacks the Gate gets a standoff with this
   Oren, every time; nothing in the posting or the code is wrong.
   **On the advisor's plan instead** (12 seeds, 5000 to 5011, the player taking the plan's recruits, orders and marches
   every round): Oren sent columns in 10 of the 12 wars (27 columns in all, 0 to 7 a war) and won 5 of them; the player
   won 7. So the standoff is the cautious player's, not the posting's; with the advisor's plan Posting I is a real war.
   The briefing's "He charges at whatever he sees first, so let him" is only true while what he sees is thin.

## Never verified here

- **The fixes' long tail on a real machine.** Every fresh player played at about a frame a second. The waits they hit
  (fly-overs, banners, tips refreshing every 20 frames) are this box's; on a real machine they are a 60th as long, which
  I have reasoned and not seen.

- **Sound by ear.** The box has no sound card (Godot falls back to its dummy driver); every run is muted anyway.
  Missing sounds are checked only as load errors in the log.
- **A real GPU.** Everything ran on llvmpipe (software Vulkan). Speed, the land's quality step on integrated
  graphics, and anything a driver does differently are unseen.
- **The Windows `.exe` and the macOS `.app` themselves.** Both export cleanly and their packs pass the smoke (run by
  this box's Godot with `--main-pack`), but neither binary was launched: no Windows, no Mac here. The Mac app is
  ad-hoc signed by Godot's own signer and not notarized; Gatekeeper's answer to it is unverified.

## Misses

- **C4, the claimed land's tip, fixed wrongly first.** My first fix keyed on what had changed; it passed every probe and
  four claims by hand, and two players still saw the tip stale. The second (C4′) checks the tip's own words against the
  board; the probe proves it by changing the board under the tip with no event at all.
- **Hotseat's leaks came one at a time.** I fixed the log (H1) and a second player found the seal's float (H6); a third
  found the advisor's last words (H8). A wider sweep of everything a commander leaves on the screen at the hand-off,
  done once, would have saved two players.
- **The v29rc probe outgrew the default budget** (it plays five wars); it declares its own (`## probe-secs: 2400`).

- **My walk's first stall check was wrong.** It read the claiming phase (a land a few seconds on this box) as the war
  standing still, and failed at round 1 in both the build and the editor. Its key now counts the lands claimed, as
  `tools/first_war.gd` does. Cost: about 15 minutes.
- **My walk assumed a war lasts three rounds.** Governor Quill won the Secret orders walk in round 3 by holding his
  mission (a fair ending). The walk now says so plainly, and Secret orders walks two rounds.
- **S1's words turned a staged test red** (`test_v28v`'s charge report: its board said Vale held 3, its fight 4, and the
  report now says the difference). The full suite caught it at 418fef2 (1719 passed, 1 failed) before the push; the
  staged board now agrees with its fight.
- **A push went out before I had read its suite.** The chain that ran the suite at a5e691e pushed without checking it.
  The suite was green (1718/0), but the order was wrong; later pushes wait for the suite's line.

## Log

### Part A: the exported game

- **Templates:** Godot 4.5.1's export templates from the release page, checked against the release's SHA512-SUMS
  (`8a65c735…755b57e5`), installed under `~/.local/share/godot/export_templates/4.5.1.stable`.
- **The first export-only fault: the Mac build could not be made.** `--export-release "macOS"` failed: "Cannot export
  for universal or arm64 if ETC2 ASTC texture format is disabled". The README's `./scripts/export.sh` has never built
  the Mac zip (the CHANGELOG has no Mac build; Dad's was the Windows one). Fixed in `project.godot` (question 1).
- **Decision: a Linux preset** (question 2), so the exported game itself runs on this box.
- **Decision: blank version fields in the presets** (question 3).
- `scripts/export.sh` rewritten: every preset in one command (or one: `mac`, `windows`, `linux`), into `build/` (git
  ignores it) or `BUILD_DIR`; checks first that every map's data image imports as Keep File; `--smoke` runs
  `tools/export_smoke.gd` inside each build's own pack; `--walk` walks the four ways to play in the Linux build; it
  prints each build's size and sha256.
- **Box hygiene:** this box's Godot 4.5.1 import rewrites 25 of the 4.7.1-written `.import` files and makes `.uid` and
  `.png.import` files. None is handed back (CLAUDE.md): the tracked ones are restored after each import, the generated
  ones excluded in `.git/info/exclude` (local, never committed). `docs/playtests/1210-round11/` (round 11's shots,
  untracked in the checkout I was given) is excluded the same way and left untouched.
- **B-019** (the bot's one open bug) was already fixed in v2.9 (CHANGELOG, "B-019: an attack ordered again"); the ledger
  waits for the bot's next run on main.
- **The smoke in every pack:** 16 facts each in the macOS, Windows and Linux packs (8 maps' data read raw from the
  pack, a war started on each). The exported Linux binary also ran the smoke itself (`--script`): it takes scripts.

### The walks (tools/modes_walk.gd in the exported Linux binary, fresh user folders, muted, films on)

All four ways to play, each started from the title as a player starts it, played, left from the pause menu, the game
closed, opened again, Continue, one more round, left again. **Every step green, 45 facts, and not one missing resource,
sound or film in eight logs** (the only engine lines: the dummy audio driver on a box with no sound card, and leaks at
exit after a quit mid-war).

| Mode | Step 1 | Step 2 | Notes |
|---|---|---|---|
| Capital war | 3 rounds, Continue at round 4 (80 min) | round 5 played, Continue at 5 (35 min) | |
| Secret orders | 2 rounds, Continue at 3 (56 min) | round 4, Continue at 4 (27 min) | the first try ended in round 3: Quill held his mission a round (a fair ending); walks two rounds since |
| The Road (Posting I) | 1 round, Continue at 2 (20 min) | round 3, Continue at 3 (16 min) | the first try ended at round 3's end; walks a round a step since |
| Hotseat (two people, with Quill) | 3 rounds, 15 hand-offs, Continue at 4 (106 min) | round 5, 5 hand-offs, Continue at 5 (45 min) | |

### Part B: the fresh players

Each played the exported Linux build through `tools/playbox.sh` (screenshots, clicks, keys), with no access to the
source. Night 2's eleven rounds were read first; what they had already found is not counted again.

- **Capital war, player 1** (36 minutes, two rounds, stopped at the limit, no crash): "I'd play again. The
  simultaneous-orders idea is tense, and the advisor's warnings are good. What stopped me most was pace … What
  confused me most was the counting." Fixed: C1 to C5 in the CHANGELOG (probe `v29rc`, 8 facts, red with the fixes
  stashed). Questions 4 and 5 above. Not changed (with reasons in the CHANGELOG): the token counts (round 11's #7),
  the box's slowness, the faint toast, Godot's two disconnect errors at launch.
- **Secret orders, player 1** (the whole war, four rounds; Quill won by holding his mission; no crash): "I'd play again.
  The claim-and-counterclaim finish was dramatic, and the walk-in warnings and odds cards are genuinely good. What hurt
  most: clicks register several seconds late and the attack card jumps around while you click it. The thing that
  confused me most was the endgame." Fixed: S1 to S4 (`test_v29f`, probe `v29rc` now 11 facts). Their war is kept in
  `wars/`. Questions 6 and 7.
  - **The claimed land's tip, seen stale again on the build that had the fix.** I could not make it fail: by hand, in a
    playbox of my own on the same build, two claims under the pointer each changed the tip at once. My probe's first
    form claimed by the advisor's pick and on the chart; it now claims by a click on the 3D land, as a fresh install
    opens, and the old code passes it too. So the probe does not prove the player's case; I hardened the code (the tip
    follows the land it was drawn for, and the world it reads) and say so plainly here. The next player's shots will
    tell.
- **The Road, player 1** (Posting I won on points, bronze, Posting II opened; 38 minutes; no crash): "The game looks
  gorgeous and it explains itself well: the odds panels, the sword-plate tooltip and the advisor's plan answered every
  question I had. But the first posting is a standoff where the AI never moves, so the medals it dangles can't be
  earned." Fixed: R1 (the log a placement behind) and R2 (a neutral's road). Question 8. The Gate's shield worked out
  from the replay as right. Their war is kept.
- **Hotseat, player 1** (Anna and Bert with Quill; the claiming, the deployment, two rounds; stopped at the limit; no
  crash): "I'd play it again with a friend … The thing that bothered me most is that the advisor's log tells the second
  player what the first player just secretly did. That breaks the one thing a hotseat cover screen is for." Fixed: H1 to
  H4. **H1 was the run's one real secrecy fault**, there since the log began: the bar's last lines were the previous
  commander's own placements and orders.
- **Hotseat, player 2** (Anna and Ben with Quill; claiming, deployment, two rounds; no crash): "I would play this again:
  hotseat with cover screens works … What hurt most were the long waits during the draft and battles, not being able
  to see which lands border each other … and one case where a private warning stayed on the other player's screen."
  That case was **a second secrecy leak** (H6: the seal's "WALK-IN?" over Anna's Keep on Ben's map; he took Keep).
  Fixed, with H7 (the report opening under the last sealer's log) and H5 (reserves said as reserves).
- **The Road, player 2** (Posting I, three rounds, leading 7 to 2 at the limit; no crash): "I'd play again: the walk-in
  tension, the advisor's 'could bring up to N' warnings and the round reports are good. What hurt most was the pace."
  Fixed: R3 (a held assault says the men put in after the orders) and **C4′: the claimed land's tip, stale for the
  fourth time.** I own this one: my first fix (C4) keyed on what had changed and passed every probe and four claims by
  hand, and still failed two players. The tip now checks its own words against the board every 20 frames; with that
  check taken out, both claim facts go red, so the check is what holds it.
- **Secret orders, player 2** (won in round 4; 40 minutes; no crash): "Yes, I'd play again. Writing orders felt tense and
  fair, and the attack card's odds and walk-in warnings are excellent. What confused me most was that the secret order
  is dealt only after the draft." **The mode's clean run:** nothing broken, nothing that stopped them. One line fixed
  (their won claim still said "hold it through the next round's end").
- **Capital war, player 2** (three rounds, stopped at 55 minutes; no crash): "I'd play again. The simultaneous orders, the
  walk-in warnings and the odds on every order card are good, and the advisor's plan is a real help. What hurt most was
  pace." Not clean: a wrong number in the report (C6: two columns joined in the scramble, one said to have come through)
  and an advisor line that overstated a rival's crowns (C7). Both fixed, with C8 (two banners at once). A third player
  goes in.
- **Hotseat, player 3** (claiming, deployment, one full round and the regroup; no crash): "I'd play it again with a
  friend. The cover-screen flow keeps each player's plans private, and the attack card … is excellent. What fought me
  most was input lag on the map." **The mode's clean run:** their one "Broken" was the box's input lag (clicks at a
  frame a second); nothing stopped them. One small privacy item fixed after it (the advisor's last words to Ben stayed
  in the box into the report Anna watched): **that fix was not played by a fresh player.**
- **The Road, player 3** (Posting I, three rounds, 6 to 5 down at the limit; no crash): "I'd play again. The ideas of a
  simultaneous seal, the walk-in warning and the odds card are good, and the advisor explains well." **The mode's clean
  run:** their "Broken" was the box's input lag; the claimed land's tip "corrected itself later" (C4′ doing its work, 20
  frames at a frame a second). Nothing stopped them.

- **Hotseat, player 4** (on build9, with H8; one round; no crash): "Two people could play this side by side without
  seeing each other's plans." H8 played; hotseat closed.
- **Capital war, player 3** (three rounds, a surge into Quill's capital; no crash): "Reading the rivals, then surging
  through Keep into an emptied enemy capital, felt great." Not clean: the capital moved unasked under a quick click (C9,
  fixed, with the log's nameless line). A fourth player goes in.
- **Capital war, player 4** (round 1: took Oren's capital Vale, "one crown from victory"; no crash): "I'd play again:
  taking a rival's capital in round 1 felt great." Their "Broken": the crowns' banner standing 90 s (the box's frames;
  fixed to real time, C11) and Skip battles settling their own assault (question 4: four players now). A fifth goes in.
- **Capital war, player 5** (on build11; claiming, deployment, round 1 and the regroup; no crash): "The ideas are good,
  and I'd play again on a faster machine: the walk-in warning, the advisor showing its reasons, and the Fortune
  re-throw. Pace stopped me more than anything." **The mode's clean run:** nothing broken, nothing that stopped them but
  the box's pace. Their stale tips are C4′'s check at work on this box (it says a land again every 20 frames: 20 s at a
  frame a second; on a machine at 60 frames, a third of a second).

**Part B, closed:** every mode has had a run with nothing broken and nothing that stopped the player: Secret orders
(player 2), the Road (player 3), hotseat (player 3, and player 4 on its last secrecy fix), Capital war (player 5). Eleven
fresh players in all, about seven hours of play on the exported build.

### Part C: the voice audit

- **The listening pass is blocked.** The environment's Gemini key is saved with the header `Authorization`, so the proxy
  sends it as a Bearer token and Google refuses it ("Expected OAuth 2 access token", `API_KEY_SERVICE_BLOCKED`, on a
  three-word generateContent and on ListModels). An API key goes in `x-goog-api-key`; only the owner re-saves a secret.
  Not worked around; the director told (options: wait for the key; ElevenLabs' speech-to-text, which is connected, on
  the director's say since it spends other credits; or ship the signal checks alone). Calls spent on Gemini: 2 (both
  refused, nothing billed).
- **Then the director found the route** (Google's OpenAI-compatible endpoint takes the key as the proxy sends it) and
  the listener was rewired to it: one call answered ("CHARGE"), and every call after it was refused **429: the free
  tier's 20 requests a day per model** (gemini-3.5-flash is gemini-3.6-flash there), shared with every lane on this key,
  "retry in 16h41m". The pass needs about 260. Stopped; nothing billed. Calls: 3 before (refused at auth), about 30
  after (1 answered). The listener stays wired and paced, with a cached proof, for a day with quota or a paid key.
- **The signal checks ran on all 229 shipped lines** (every voice file a line names; the 7 `_sample.mp3` are not lines):
  6 flagged (one 6.5 dB quiet, five off their voice's pace: short shouts like "Charge!"), no clipping, no long silence at
  either end. `docs/v29/voice-audit.md` and `.json`, flags only, with the words column "not heard" and the reason at the
  top.
- **The checker's proof, signal checks only:** 3 of the 5 damaged copies flagged (clipped: clip and loud; 2.5 s of
  silence added: head; another voice's line: pace) and 0 of the 20 clean lines. The truncated and spliced copies pass
  the signal checks: only the words find those. So the proof's bar (all five) is **not met** without the listener, and
  the report says so.
