#!/bin/sh
# Standalone builds you can copy to another computer (no Godot needed there), every preset in one command:
#   ./scripts/export.sh                  -> build/CONCURRENT-mac.zip, build/windows/CONCURRENT.exe, build/linux/
#   ./scripts/export.sh mac              -> just the Mac zip (or: windows, linux)
#   ./scripts/export.sh --smoke          -> and prove each build's pack: every map's data image shipped raw
#                                           ("Keep File"), a war started on every map inside it (tools/export_smoke.gd)
#   ./scripts/export.sh linux --walk     -> and (Linux only, windowed, ~1 h a mode on a slow box) the ways to
#                                           play walked in the exported game on fresh user folders (tools/modes_walk.gd)
# BUILD_DIR=/some/folder puts the builds there instead of build/ (which git ignores). Each build's size and
# sha256 are printed at the end. Nothing is signed, notarized or uploaded.
# Needs Godot's export templates once: open Godot → Editor → Manage Export Templates → Download and Install
# (about 1.3 GB, from godotengine.org).
# v2.3: runs on the Windows PC too (Git Bash): its Godot and its template folder are found.
# v2.9.3: every preset (Linux added, to prove the export on a Linux box), sizes and sha256, --smoke and --walk.
set -e
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-}"
for g in "$HOME/Downloads/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot" "$HOME/Documents/godot/Godot_v4.7.1-stable_win64_console.exe" "$(command -v godot)"; do
	[ -z "$GODOT" ] && [ -n "$g" ] && [ -x "$g" ] && GODOT="$g"
done
[ -n "$GODOT" ] || { echo "Godot not found: set GODOT=/path/to/Godot"; exit 127; }
VER="$("$GODOT" --version | tr -d '\r' | sed -E 's/^([0-9]+\.[0-9]+(\.[0-9]+)?)\.stable.*/\1.stable/')"
case "$(uname -s)" in
	Darwin) TPL="$HOME/Library/Application Support/Godot/export_templates/$VER" ;;
	MINGW*|MSYS*|CYGWIN*) TPL="$APPDATA/Godot/export_templates/$VER" ;;
	*) TPL="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$VER" ;;
esac
if [ ! -d "$TPL" ]; then
	echo "Export templates for Godot $VER are not installed (looked in $TPL)."
	echo "Open Godot → Editor → Manage Export Templates → Download and Install, then rerun."
	echo "(Or double-click build/CONCURRENT.app from ./scripts/make_launcher.sh — it needs no templates.)"
	exit 2
fi

WHICH=all
SMOKE=0
WALK=0
for a in "$@"; do
	case "$a" in
		all|mac|windows|linux) WHICH="$a" ;;
		--smoke) SMOKE=1 ;;
		--walk) WALK=1 ;;
		*) echo "export.sh: unknown argument $a (all, mac, windows, linux, --smoke, --walk)"; exit 2 ;;
	esac
done
OUT="${BUILD_DIR:-$ROOT/build}"
mkdir -p "$OUT"
OUT="$(CDPATH= cd -- "$OUT" && pwd)"
LOGS="$OUT/logs"
mkdir -p "$LOGS"

sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
size() { wc -c < "$1" | tr -d ' '; }

# CLAUDE.md: a map's data image must import as "Keep File", or every exported build loses that map
bad=0
for f in "$ROOT"/maps/art/*_data.png; do
	if ! grep -q 'importer="keep"' "$f.import" 2>/dev/null; then
		echo "FAIL $(basename "$f") is not imported as Keep File (importer=\"keep\" in its .import): the export would lose that map"
		bad=1
	fi
done
[ $bad -eq 0 ] || exit 1
echo "ok   every map's data image imports as Keep File ($(ls "$ROOT"/maps/art/*_data.png | wc -l | tr -d ' ') maps)"

"$GODOT" --headless --path "$ROOT" --import >"$LOGS/import.log" 2>&1 || true

BUILT=""
build() { # preset, output path
	mkdir -p "$(dirname "$2")"
	if ! "$GODOT" --headless --path "$ROOT" --export-release "$1" "$2" >"$LOGS/export_$1.log" 2>&1; then
		grep -E "^ERROR" -A2 "$LOGS/export_$1.log" | grep -v "Storing File" | head -8
		echo "FAIL the $1 export (its log: $LOGS/export_$1.log)"
		exit 1
	fi
	BUILT="$BUILT $1=$2"
}
want() { [ "$WHICH" = all ] || [ "$WHICH" = "$1" ]; }
want mac && build macOS "$OUT/CONCURRENT-mac.zip"
want windows && build Windows "$OUT/windows/CONCURRENT.exe"
want linux && build Linux "$OUT/linux/CONCURRENT.x86_64"

# the smoke, inside each build's own pack (the editor's Godot reads it with --main-pack: tools/ isn't in the pack)
if [ $SMOKE -eq 1 ]; then
	SMOKEDIR="$(mktemp -d "${TMPDIR:-/tmp}/concurrent_smoke.XXXXXX")"
	for b in $BUILT; do
		p="${b%%=*}"; f="${b#*=}"
		case "$p" in
			macOS) unzip -o -q "$f" "CONCURRENT.app/Contents/Resources/CONCURRENT.pck" -d "$SMOKEDIR"; pck="$SMOKEDIR/CONCURRENT.app/Contents/Resources/CONCURRENT.pck" ;;
			Windows) pck="$f" ;;
			Linux) pck="$(dirname "$f")/CONCURRENT.pck" ;;
		esac
		mkdir -p "$SMOKEDIR/user_$p"
		## a user folder of the smoke's own on Linux (XDG_DATA_HOME) and Windows (APPDATA); on the Mac the smoke fences
		## itself (its own save slot, Settings.persist off), so the player's settings and save are never written
		if XDG_DATA_HOME="$SMOKEDIR/user_$p" APPDATA="$SMOKEDIR/user_$p" "$GODOT" --headless --main-pack "$pck" --script "$ROOT/tools/export_smoke.gd" >"$LOGS/smoke_$p.log" 2>&1 \
			&& grep -q "SMOKE done, 0 failed" "$LOGS/smoke_$p.log" && ! grep -q "SCRIPT ERROR" "$LOGS/smoke_$p.log"; then
			echo "ok   $p: the smoke passed inside its pack ($(grep -c "^SMOKE ok" "$LOGS/smoke_$p.log") facts)"
		else
			grep -E "SMOKE FAIL|SCRIPT ERROR" "$LOGS/smoke_$p.log" | head -8
			echo "FAIL $p: the smoke inside its pack (its log: $LOGS/smoke_$p.log)"
			bad=1
		fi
	done
	rm -rf "$SMOKEDIR"
fi

# the ways to play (and Settings), in the exported Linux game itself, each on a fresh user folder: begun, three rounds,
# left, closed, opened again, continued (windowed: under xvfb-run on a box with no screen)
if [ $WALK -eq 1 ]; then
	bin="$OUT/linux/CONCURRENT.x86_64"
	[ -x "$bin" ] || { echo "FAIL --walk needs the Linux build (./scripts/export.sh linux --walk)"; exit 1; }
	for m in ${WALK_MODES:-points capital orders road hotseat tutorial settings}; do
		u="$OUT/walk_$m"
		rm -rf "$u" && mkdir -p "$u"
		for step in 1 2; do
			XDG_DATA_HOME="$u" "$bin" --script "$ROOT/tools/modes_walk.gd" -- mode=$m step=$step $([ "$m" = orders ] && echo rounds=2)$([ "$m" = road ] || [ "$m" = tutorial ] && echo rounds=1) >"$LOGS/walk_${m}_$step.log" 2>&1 || true
			if grep -q "MODES done, 0 failed" "$LOGS/walk_${m}_$step.log" && ! grep -qE "SCRIPT ERROR|Failed loading resource|No loader found|Cannot open file|Resource file not found" "$LOGS/walk_${m}_$step.log"; then
				echo "ok   $m step $step: $(grep -c "^MODES ok" "$LOGS/walk_${m}_$step.log") facts, nothing missing in the log"
			else
				grep -E "MODES FAIL|SCRIPT ERROR|Failed loading resource|No loader found|Cannot open file|Resource file not found" "$LOGS/walk_${m}_$step.log" | head -8
				echo "FAIL $m step $step (its log: $LOGS/walk_${m}_$step.log)"
				bad=1
				break
			fi
		done
	done
fi

echo
echo "Godot $VER, $(git -C "$ROOT" rev-parse --short HEAD)$(git -C "$ROOT" diff --quiet HEAD -- . ':!build' 2>/dev/null || echo ' (with uncommitted changes)')"
for b in $BUILT; do
	f="${b#*=}"
	printf '%-8s %s  %s MB (%s bytes)  sha256 %s\n' "${b%%=*}" "${f#$ROOT/}" "$(( $(size "$f") / 1048576 ))" "$(size "$f")" "$(sha "$f")"
	if [ "${b%%=*}" = Linux ]; then
		p="$(dirname "$f")/CONCURRENT.pck"
		printf '%-8s %s  %s MB (%s bytes)  sha256 %s\n' "" "${p#$ROOT/}" "$(( $(size "$p") / 1048576 ))" "$(size "$p")" "$(sha "$p")"
	fi
done
exit $bad
