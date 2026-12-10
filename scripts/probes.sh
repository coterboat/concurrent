#!/bin/sh
# Every screenshot probe, one at a time, as facts: ./scripts/probes.sh [name ...]
#   ./scripts/probes.sh              every probe in tools/shots/
#   ./scripts/probes.sh v112 v111    just these
# A probe fails on a `FAIL` line (its p.ok() facts), a SCRIPT ERROR, a non-zero exit, or a hang
# (each is time-boxed: PROBE_SECS, default 900 s, or longer where a probe's header declares its own budget on a
# line `## probe-secs: N` among its first 40; the longer of the two stands). PNGs land in $SHOT_DIR (default: a
# fresh folder under /tmp), for looking at.
# Windowed: it needs a display (the bot uses Xvfb). Run it alone when the owner's Godot is open.
# PROBE_ARGS go to every probe: `PROBE_ARGS=--box=40` plays each frame as 40/60 of a second, as the
# bot's software-GL box does (tools/probe.gd). Every probe is silent (`PROBE_ARGS=--sound` to hear one).
# One probe runs at a time on a machine, across every checkout and worktree of this clone (v2.7): a
# second run waits its turn. PROBE_SCREEN=N opens the windows on screen N (Godot's --screen), out of
# the way of whoever is working at the machine.
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
GODOT="${GODOT:-}"
for g in "$HOME/Downloads/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot" "$HOME/Documents/godot/Godot_v4.7.1-stable_win64_console.exe" "$(command -v godot)"; do
	[ -z "$GODOT" ] && [ -x "$g" ] && GODOT="$g"
done
[ -n "$GODOT" ] && [ -x "$GODOT" ] || { echo "probes: Godot not found (set GODOT=/path/to/godot)"; exit 127; }
SHOT_DIR="${SHOT_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/concurrent_probes.XXXXXX")}"
SECS="${PROBE_SECS:-900}"
names="$*"
[ -z "$names" ] && names="$(ls tools/shots/*.gd | sed -E 's#tools/shots/(.*)\.gd#\1#')"
failed=""
## v2.7: one probe at a time on this machine. Several sessions work side by side in worktrees, and two
## game windows opening at once have hung a probe (v13) and put a walk's window on the wrong screen
## (v2.6.1). The turn is a folder in the clone's own .git, which every worktree shares; a turn whose
## holder has gone (killed, crashed) is taken over.
LOCK="$(git rev-parse --git-common-dir 2>/dev/null)/concurrent_probe.lock"
[ "$LOCK" = "/concurrent_probe.lock" ] && LOCK="${TMPDIR:-/tmp}/concurrent_probe.lock"
## Clearing a turn whose holder has gone is one waiter's job at a time (the outside review, RV-010: two
## waiters who both saw the dead holder could each remove "it", the second removing the first's new turn,
## and two probes then ran at once). The one who holds $LOCK.clear looks again before removing anything;
## a clearer that died itself is given a minute or two.
clear_dead() {
	if ! mkdir "$LOCK.clear" 2>/dev/null; then
		[ -n "$(find "$LOCK.clear" -maxdepth 0 -mmin +1 2>/dev/null)" ] && rmdir "$LOCK.clear" 2>/dev/null
		return 0
	fi
	now="$(cat "$LOCK/pid" 2>/dev/null)"
	if [ "$now" = "$1" ]; then
		if [ -z "$now" ] || ! kill -0 "$now" 2>/dev/null; then
			rm -rf "$LOCK"
		fi
	fi
	rmdir "$LOCK.clear" 2>/dev/null
	return 0
}
take_turn() {
	said=0
	blank=0
	while ! mkdir "$LOCK" 2>/dev/null; do
		holder="$(cat "$LOCK/pid" 2>/dev/null)"
		if [ -n "$holder" ]; then
			kill -0 "$holder" 2>/dev/null || { clear_dead "$holder"; continue; }
		else
			## taken, and no name on it yet: its holder is between two lines, or died there
			blank=$((blank + 1))
			[ $blank -ge 10 ] && { clear_dead ""; blank=0; continue; }
		fi
		[ $said = 0 ] && echo "probes: waiting for another session's probe to finish" && said=1
		sleep 2
	done
	echo $$ >"$LOCK/pid"
}
give_turn() {
	[ "$(cat "$LOCK/pid" 2>/dev/null)" = "$$" ] && rm -rf "$LOCK"
	return 0
}
trap give_turn EXIT
trap 'give_turn; exit 130' INT TERM
SCREEN=""
## A machine's own screen for the windows lives in the clone's .git, which every worktree shares and nothing
## commits: `echo 0 > "$(git rev-parse --git-common-dir)/concurrent_probe_screen"` (Alex's PC: his left screen).
[ -z "$PROBE_SCREEN" ] && PROBE_SCREEN="$(tr -d '[:space:]' < "$(git rev-parse --git-common-dir 2>/dev/null)/concurrent_probe_screen" 2>/dev/null)"
[ -n "$PROBE_SCREEN" ] && SCREEN="--screen $PROBE_SCREEN"
for n in $names; do
	[ -f "tools/shots/$n.gd" ] || { echo "probes: no probe $n"; failed="$failed $n"; continue; }
	mkdir -p "$SHOT_DIR/$n"
	log="$SHOT_DIR/$n/probe.log"
	take_turn
	## v2.9.1: a probe that is only slow says so in its header (v23 plays a whole tutorial war twice, past
	## 1500 s on a loaded 4-core box) instead of every run raising PROBE_SECS for all of them
	own="$(head -40 "tools/shots/$n.gd" | sed -nE 's/^## probe-secs: *([0-9]+).*/\1/p' | head -1)"
	secs="$SECS"
	[ -n "$own" ] && [ "$own" -gt "$secs" ] && secs="$own"
	start=$(date +%s)
	SHOT_DIR="$SHOT_DIR/$n" perl -e 'alarm shift; exec @ARGV' "$secs" \
		"$GODOT" --path . $SCREEN res://tools/probe.tscn -- "--script=res://tools/shots/$n.gd" $PROBE_ARGS >"$log" 2>&1
	rc=$?
	give_turn
	facts=$(grep -c "^PROBE ok" "$log")
	if [ $rc = 0 ] && ! grep -qE "^PROBE FAIL|SCRIPT ERROR" "$log"; then
		echo "probes: ok    $n ($facts facts, $(ls "$SHOT_DIR/$n" | grep -c png) shots, $(($(date +%s) - start)) s)"
	else
		[ $rc = 142 ] && echo "probes: FAIL  $n (hung: killed after $secs s)" || echo "probes: FAIL  $n (exit $rc)"
		grep -E "^PROBE FAIL|SCRIPT ERROR" "$log" | head -8 | sed 's/^/        /'
		failed="$failed $n"
	fi
done
echo "probes: screenshots and logs in $SHOT_DIR"
[ -z "$failed" ] || { echo "probes: failed:$failed"; exit 1; }
