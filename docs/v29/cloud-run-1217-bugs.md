# Cloud run 12-17: the bugs lane (branch `claude/concurrent-bugs-1217`)

## HANDOFF (kept current; newest first)

- The first session (a model that ran out of usage) never pushed its branch; this log starts from main (8de3e93) at 05:00Z.
- **Box gotchas.** Godot 4.5.1 at `/opt/godot/Godot_v4.5.1-stable_linux.x86_64` (`GODOT=`). Windowed probes:
  `xvfb-run -a -s "-screen 0 1440x900x24" ./scripts/probes.sh vNN` (`probes.sh` prints a harmless
  `cannot open .git/concurrent_probe_screen`). Menus/shots run fast (v27s: 49 shots in 99 s) but a battle replayed
  under `p.steady` is slow here: v28f stalls after its first battle's facts (see below).
- Fixed and proven: B-020, B-021, B-024 (stale probes, green). B-027 probe fixed (see below).

## Per bug

- **B-020** v16: stale probe. K9 (style.gd `cards_said`) made the roster say "N cards (M turning in)". Probe now asks for
  "cards" and "turning in". Green.
- **B-021** v18: the C9 capital guard ignores a press within 800 ms of the click on the land; the probe pressed 8 frames
  later. Game is right (a real player's double-click must not move the crown). Probe waits `p.secs(0.9)`. Green.
- **B-024** v27s: the credit follows the CHANGELOG version; probe wants `v2.` not `v2.8`. Green.
- **B-019** was already fixed in v2.8 (game_screen.gd `order_attack`, tests/test_v28b.gd, probe v28b); re-verified below.
- **B-025** v27t: real layout. Short windows (< 800 design px, i.e. 1440x900 Large) now set the Road dispatch a notch
  tighter (`tour_screen.gd` `_tight`).
- **B-022 (a)**: counsel.gd's threat line said "N dug in" in rounds 1-2 of the staged tutorial; it now says the plain
  total there until round 3 teaches the shield.

## For Alex

(none yet)
