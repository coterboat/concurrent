# Cloud run 12-22: the finish lane (branch `claude/concurrent-finish-1222`)

## Pictures, before and after (newest first; `docs/v210/pictures/`, before on the left)

| Pair | What changed | Still wrong in the after |
|---|---|---|
| `10_gazette.jpg` | the paper's columns shared out, its words true, "Fold the paper" whole | the lead's picture is small for its frame |
| `09_ending.jpg` | the last stand told; the words off the corners | the right-hand panel is half empty after a short war |
| `08_press_on.jpg` | the odds inside the button, on two lines | small: 14 px under a battle |
| `07_plan_when_a_point_behind.jpg` | behind at the last, the plan attacks and says why (it said hold) | "a risk I would take" is an odd thing to say of the last round |
| `06_taken_crowns_and_cards.jpg` | taken crowns stand on the map; the commander cards' lines centred | "NORTHSHORE" still runs behind the tokens |
| `05_title_credits.jpg` | the way to the credits and the licences | the button is plainer than its neighbours |
| `04_ending_panels_clear_of_corners.jpg` | the ending's words clear of the red corner pieces | the two rivals' names still share a line's end on the chart |
| `03_score_plates_and_rule_line.jpg` | the rule between the portraits; each total's terms under it | the plates still cover the lower half of the dice |
| `02_name_plate_whole.jpg` | a commander's words start past his name | the bubble is wider than its few words |
| `01_verdict_off_the_dice.jpg` | the verdict on a band of its own, off the "−1"s | it says what the shout above it has just said |

The art lane's 19 pairs (faces, Gazette plates, endings, emblems, How to Play) are in `docs/v210/pairs/`, with their own README.

## HANDOFF (kept current)

- **State:** main (8de3e93) + bugs-1217 (aa6368e) + moments-1217 (aef1250) merged at 9271640; + the per-round Gazette
  (gazette-1210 acde0f4) at 1bc8d3d; + the art lane's heads (art-1222 98666fb, 089a739, 7ff006d), the last at b87307c; version **2.11**.
- **The definition of finished:** `docs/v210/FINISHED.md`. What is ticked there is proven; the rest is the work left.
- **In flight:** the probe sweep; fresh players' round two (Secret orders, the Road, hotseat; boxes `sec`, `road`, `hot`).
- **Next:** close FINISHED.md's open boxes worst first; merge `claude/concurrent-art-1222` when the director sends its head;
  re-export; the walk; the last sweep.

**Box gotchas**
- The setup script worked: Godot 4.5.1 at `/opt/godot/Godot_v4.5.1-stable_linux.x86_64` and xvfb were there. xdotool wasn't
  (`apt-get install -y xdotool`).
- Export templates: the 4.5.1 `.tpz` unzipped (linux, windows x86_64, macos.zip, version.txt) into
  `~/.local/share/godot/export_templates/4.5.1.stable`.
- An import rewrites 25 `.glb.import` files: `git checkout` them. `*.uid *.png.import *.webp.import build/` are in
  `.git/info/exclude`.
- The suite: `JOBS=4 ./scripts/test.sh`, 4 minutes. `git config core.hooksPath` is set here, so a commit runs check.sh.
- A sweep that calls `probes.sh` with every name takes its own turn back at once and starves another waiter: run it one
  name at a time with a pause between.

## Log

- **Merge.** Conflicts in PLAYTEST, CHANGELOG, project.godot and tests/runner.gd only, both sides kept. Full suite on the
  merged tree: `CONCURRENT ok  passed=1840  failed=0` (16 shards, 4 at once), no SCRIPT ERROR.
- **The three readability faults** reproduced as facts first (probe `v211b` on the old code: every fact red at 1440 and
  Large), then fixed; before and after in the probe's shots.
- **No credits page, and no licences shipped** (the typefaces' OFL and Godot's MIT ask for both): built.

- **The two Gazettes** sit together: extras during the war (Settings turns them off), the war's own page at the ending, one
  How to Play page for both. No extra prints for the last round.
- **Round one of the players** (tutorial 51 min, won; domination 52 min, lost 5 to 6; Capital war 52 min, won; no crash).
  All three: "I'd show it to a friend, but not as finished". What stopped each: "the tutorial never tells a newcomer what
  winning is"; "a beginner who trusts the advisor loses without knowing why"; "the words can't be fully trusted yet". The
  fixes are in the CHANGELOG. Seen and left: the 3D battlefield's crowding at The Gate (a mountain in the field, officers
  in each other's lines); three ranks for a tutorial win; the many names for a soldier; the wiped-out film flying the
  fallen commander's flag (a want on the art lane's list already).
- **The suite's one red under load:** `monkey 1000 games (<30s)` is a wall-clock fact; with three games running it took 41 s,
  alone 9.4 s.

## Never verified here

- **Sound** (no sound card; every run muted) and **motion at a full frame rate** (about a frame a second in a battle).
- **A real GPU**, and the Windows and Mac binaries on their own machines (their packs are proven, the programs never started).

## For Alex

1. **The version is 2.11.** a) Keep (my pick: the repo's own numbering). b) Call the finished game 3.0: one line in
   `project.godot`, and the heading in the CHANGELOG and PLAYTEST.
2. **The credits name you as "Alex"**, first name only, and say the code is yours with Claude. a) Keep. b) Your full name, or
   a studio name: `game/ui/credits_screen.gd`, the first two lines of `CREDITS`.
