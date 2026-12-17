# Cloud run 12-17: the moments lane (branch `claude/concurrent-moments-1217`)

Polish, legibility and moments: the war better to watch and to feel with what is in the repo. No new systems, no rule
changes, no `engine/` edits, nothing that changes an outcome or a hash. Started from 8de3e93 (main, v2.9.3). The box: a
4-core Linux cloud container, Godot 4.5.1, Xvfb 1440×900 (Vulkan on llvmpipe for the probes, GL compatibility for the
players), about a frame a second, no sound card.

## HANDOFF (kept current)

- **Where it is:** two moments in and pushed (the round's turning points on the map; FROM THE BRINK on the battlefield),
  with `test_v29m`, probes `v29mt` and `v29mb`, a CHANGELOG entry (v2.9.4) and a PLAYTEST section.
- **The earlier session's branch never reached GitHub** (fetched 04:30 to 05:01Z: no such ref), so the lane started again
  from main at 05:01Z. Nothing of its Gazette is on this branch; no per-round headline page is built here and the RECAP
  hook in `game_screen.gd` `_on_phase` is untouched (the 12-10 Gazette waits on Alex).
- **Ranked next** (from the players' reports, below): (3) the end of the war: its turning point, its grudges
  (`engine/story.gd` feuds) and Fortune's favourite and scorned, on the ending (neither player reached it: a probe on a
  finished kept war is the way to look); (4) the dead air between battles on the report (the camera flying over empty
  land; "fill the fly-overs with marching columns"); (5) the capital's fall shown red on the map before its painting.
- **Not this lane's, passed on:** the camera stuck on a battlefield after Skip through the regroup and the next orders
  ("I placed orders blind", player A shots 124–133; player B 086, 089) — a bug for the bugs lane; not reproduced here.

## For Alex

1. **Short names on the new banners** ("Oren breaks your South Crown", "Oren takes the lead from you"); the line under
   the banner and the bar keep the full names. a) Keep (my pick: the full "Captain Oren breaks your hold on The South
   Crown" ran off the banner at 1440 under Oren's own speech bubble). b) Full names, with the banner's font shrunk to fit.
2. **A rival drawing level is a turn of its own** ("Oren draws level with you · 11 points each at the top"): the players
   read round 4's tie as a lead lost. a) Keep (my pick). b) Only a lead taken alone is told (as `Moments.lead_change`).
3. **The brink is 30%** (`BattleClose.BRINK`, the same line as an upset, `Moments.UPSET`). a) Keep. b) Lower (25%: rarer).
4. **The version is v2.9.4** (`project.godot`, so the title's corner and `test_v29d` agree with the CHANGELOG). If the
   bugs lane also takes v2.9.4, the second to merge renumbers.

## Wants (no Ludo or ElevenLabs tonight; prompts written by docs/PROMPTING.md)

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
- **A fresh player on the changed build:** the two players played before the changes; no third player has played the
  moments yet (next, if the night allows).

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

1. **The round's turning points on the map** (`turn_beats.gd`): a region broken, the lead taken, a rival drawing level,
   each a held beat at the report's end. `test_v29m` 9 facts on the players' war; probe `v29mt` 42 facts (rounds 4, 5, 7
   played again; 1440, Large, motion off). Pictures: `m1_turns_before_player151.jpg` (what the player saw: the regroup
   with "You took 0 lands, lost 2 lands"), `m1_turns_before_r7_dust.jpg` (the report's last beat before), and the after
   pictures beside them.
2. **From the brink** (`battle_close.gd`, peeled from `battle_theater.gd`): `test_v29m` 5 facts; probe `v29mb` 15 facts
   (the players' round 2 on the battlefield at three sizes). Pictures: `m2_brink_before_player065.jpg` (the player's own
   shot: "Decided.") and `m2_brink_after_*.jpg`.
