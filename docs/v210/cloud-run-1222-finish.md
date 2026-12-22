# Cloud run 12-22: the finish lane (branch `claude/concurrent-finish-1222`)

## HANDOFF (kept current)

- **State:** main (8de3e93) + bugs-1217 (aa6368e) + moments-1217 (aef1250) merged at 9271640; version **2.11**.
- **The definition of finished:** `docs/v210/FINISHED.md`. What is ticked there is proven; the rest is the work left.
- **In flight:** the probe sweep on the merged tree; the first round of fresh players.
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

## Never verified here

- **Sound** (no sound card; every run muted) and **motion at a full frame rate** (about a frame a second in a battle).
- **A real GPU**, and the Windows and Mac binaries on their own machines (their packs are proven, the programs never started).

## For Alex

1. **The version is 2.11.** a) Keep (my pick: the repo's own numbering). b) Call the finished game 3.0: one line in
   `project.godot`, and the heading in the CHANGELOG and PLAYTEST.
2. **The credits name you as "Alex"**, first name only, and say the code is yours with Claude. a) Keep. b) Your full name, or
   a studio name: `game/ui/credits_screen.gd`, the first two lines of `CREDITS`.
