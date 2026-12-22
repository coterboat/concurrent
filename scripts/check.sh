#!/bin/sh
# The short check before a commit (about 15 s): ./scripts/check.sh
#   - compiles every script
#   - the tool tests (the review table, the note rewriter)
#   - the newest tests/test_vNN.gd, and any test file you changed
#   - with engine/ or session.gd changed: the view, properties and match tests too
# The full suite (./scripts/test.sh, a few minutes) is still the thing to run before a push.
#
# It runs as the git pre-commit hook (scripts/githooks/pre-commit) once a checkout says
#   git config core.hooksPath scripts/githooks
# which `./scripts/check.sh --install` does. Skip it once with `git commit --no-verify`.
# Without Godot on this machine it checks what it can and says it skipped the rest.
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" ## GitHub Desktop runs hooks with a bare PATH

if [ "$1" = "--install" ]; then
	git config core.hooksPath scripts/githooks
	echo "check: installed; every commit in this checkout runs scripts/check.sh first"
	exit 0
fi

GODOT="${GODOT:-}"
for g in "$HOME/Downloads/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot" "$HOME/Documents/godot/Godot_v4.7.1-stable_win64_console.exe" "$(command -v godot)"; do
	[ -z "$GODOT" ] && [ -x "$g" ] && GODOT="$g"
done
## v2.11: the steps don't depend on each other, so they run at the same time (at most four, one Godot user folder
## each on Linux), each into its own log; the lines come out in order when all are in.
TMP="$(mktemp -d "${TMPDIR:-/tmp}/concurrent_check.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
failed=0
nstep=0

## A GDScript runtime error doesn't quit headless Godot: it hangs. So every run is time-boxed
## (perl's alarm survives the exec), and its output is searched for SCRIPT ERROR.
one() {
	## one <n> <label> <seconds> <must-say or ""> <command...>: one line per step, the tail of the log when it fails
	LOG="$TMP/$1.log"
	label=$2
	secs=$3
	must=$4
	mkdir -p "$TMP/user$1"
	user="${XDG_DATA_HOME:-}"
	[ "$(uname -s)" = Linux ] && user="$TMP/user$1"
	shift 4
	start=$(date +%s)
	## (dash would wait on the last call's own status; the `if` keeps it)
	if ( [ -n "$user" ] && export XDG_DATA_HOME="$user"; exec perl -e 'alarm shift; exec @ARGV' "$secs" "$@" ) >"$LOG" 2>&1 \
		&& ! grep -q "SCRIPT ERROR" "$LOG" && grep -q -- "$must" "$LOG"; then
		echo "check: ok    $label ($(($(date +%s) - start)) s)" >"$LOG.said"
	else
		{
			echo "check: FAIL  $label"
			grep -E "SCRIPT ERROR|FAIL|Error|error:|Traceback" "$LOG" | head -12 | sed 's/^/        /'
			tail -4 "$LOG" | sed 's/^/        /'
		} >"$LOG.said"
		: >"$LOG.failed"
	fi
}

step() {
	nstep=$((nstep + 1))
	one $((100 + nstep)) "$@" &
	[ $((nstep % ${CHECK_JOBS:-4})) = 0 ] && wait
}

tell() {
	wait
	for f in "$TMP"/*.said; do
		[ -f "$f" ] && cat "$f"
	done
	ls "$TMP"/*.failed >/dev/null 2>&1 && failed=1
	[ $failed = 1 ] && echo "check: something failed; fix it, or commit anyway with git commit --no-verify"
	exit $failed
}

## what this commit touches: the staged files when git is committing, else everything changed
changed="$(git diff --cached --name-only 2>/dev/null)"
[ -z "$changed" ] && changed="$(git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard)"

## (on Windows `python3` is the Microsoft Store's stub, which only says to install Python: a Python
## that runs, then)
PY=""
for p in python3 python; do
	[ -z "$PY" ] && "$p" -c "" >/dev/null 2>&1 && PY="$p"
done
if [ -n "$PY" ]; then
	step "tool tests: the review table" 120 "" "$PY" tools/review/test_review.py
	step "tool tests: the note rewriter" 120 "" "$PY" tools/ludo/test_notes.py
	step "tool tests: ludo" 120 "" "$PY" tools/ludo/test_ludo.py
	step "tool tests: playtest notes" 120 "" "$PY" tools/playtest/test_read.py
else
	echo "check: skip  tool tests (no python3)"
fi

if [ -z "$GODOT" ]; then
	echo "check: skip  the Godot checks (no Godot found; set GODOT=/path/to/Godot)"
	tell
fi

step "compile every script" 120 ", 0 failed" "$GODOT" --headless --path . --script res://tools/compile_check.gd

## the newest version's tests (test_v20 is 2.0, test_v112 is 1.12, test_v19 is 1.9), plus any test file changed
newest="$(ls tests/test_v2*.gd 2>/dev/null | sed -E 's#^tests/test_v2([0-9]+)\.gd$#\1 &#' | sort -n | tail -1 | cut -d' ' -f2)"
[ -z "$newest" ] && newest="$(ls tests/test_v1*.gd 2>/dev/null | sed -E 's#^tests/test_v1([0-9]+)\.gd$#\1 &#' | sort -n | tail -1 | cut -d' ' -f2)"
tests="$newest $(echo "$changed" | grep -E '^tests/test_.*\.gd$')"
if echo "$changed" | grep -qE '^engine/|^game/core/session\.gd$|^game/view_events\.gd$'; then
	tests="$tests tests/test_view_events.gd tests/test_properties.gd tests/test_match.gd"
fi
for t in $(echo $tests | tr ' ' '\n' | sort -u); do
	[ -f "$t" ] || continue
	step "$t" ${CHECK_SECS:-300} "" "$GODOT" --headless --path . --script res://tools/test_one.gd -- "$t"
done

tell
