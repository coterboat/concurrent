# Cloud run 12-11: the release candidate (branch `claude/concurrent-rc-1211`)

The owner's second games run, CONCURRENT's lane: what he plays when he is back is the exported game, proven in every
mode, with nothing left that a machine could have found. No new systems, no new features, no Ludo spend. Started from
2018a6a (v2.9.2). The box: a 4-core Linux cloud container, Godot 4.5.1 (`godot451`), Vulkan on llvmpipe under
`xvfb-run`, no sound card (the dummy audio driver), about one frame a second in a battle.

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

## Never verified here

- **Sound by ear.** The box has no sound card (Godot falls back to its dummy driver); every run is muted anyway.
  Missing sounds are checked only as load errors in the log.
- **A real GPU.** Everything ran on llvmpipe (software Vulkan). Speed, the land's quality step on integrated
  graphics, and anything a driver does differently are unseen.
- **The Windows `.exe` and the macOS `.app` themselves.** Both export cleanly and their packs pass the smoke (run by
  this box's Godot with `--main-pack`), but neither binary was launched: no Windows, no Mac here. The Mac app is
  ad-hoc signed by Godot's own signer and not notarized; Gatekeeper's answer to it is unverified.

## Misses

(none yet)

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
- **The smoke in every pack:** 16 facts each in the macOS, Windows and Linux packs (8 maps' data read raw from the
  pack, a war started on each). The exported Linux binary also ran the smoke itself (`--script`): it takes scripts.
