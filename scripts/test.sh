#!/bin/sh
set -e
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-$HOME/Downloads/Godot.app/Contents/MacOS/Godot}"
if [ ! -x "$GODOT" ]; then
	echo "Godot not found at $GODOT"
	echo "Set GODOT=/path/to/Godot and retry."
	exit 127
fi
## v1.14: the runner can print "failed=0" over a SCRIPT ERROR (a test file that fails to compile, or
## one that dies halfway, just stops reporting), so the output is searched for one too
LOG="$(mktemp "${TMPDIR:-/tmp}/concurrent_test.XXXXXX")"
trap 'rm -f "$LOG"' EXIT
## v2.11: JOBS=4 ./scripts/test.sh runs the same files in that many processes at once, each on a user folder of its
## own (Linux only: it rests on XDG_DATA_HOME). SHARDS is how many pieces they share out (default 4 a job).
if [ "${JOBS:-1}" -gt 1 ] && [ "$(uname -s)" = Linux ]; then
	N="${SHARDS:-$((JOBS * 4))}"
	D="$(mktemp -d "${TMPDIR:-/tmp}/concurrent_shards.XXXXXX")"
	trap 'rm -f "$LOG"; rm -rf "$D"' EXIT
	export GODOT ROOT D N
	seq 0 $((N - 1)) | xargs -P "$JOBS" -I{} sh -c 'mkdir -p "$D/user{}"; XDG_DATA_HOME="$D/user{}" "$GODOT" --headless --path "$ROOT" --script res://tests/runner.gd -- "shard={}/$N" >"$D/{}.log" 2>&1; true'
	cat "$D"/*.log >"$LOG"
	grep -E "^  \\(test_" "$LOG" | sort -t: -k2 -n | tail -12
	grep -E "^  FAIL|SCRIPT ERROR" "$LOG" | head -40
	done_n="$(cat "$D"/*.log | grep -cE "^CONCURRENT (ok|FAIL)  passed=")"
	p="$(sed -nE 's/^CONCURRENT .*passed=([0-9]+).*/\1/p' "$LOG" | awk '{s+=$1} END {print s+0}')"
	f="$(sed -nE 's/^CONCURRENT .*failed=([0-9]+).*/\1/p' "$LOG" | awk '{s+=$1} END {print s+0}')"
	## a few facts are stopwatches ("monkey 1000 games in 9000ms (<30s)", "general plans a turn in 700 ms"), and beside other
	## work they time the other work: when only such facts fail, their files are run again, alone, and that run's word stands
	if [ "$f" -gt 0 ] && [ "$(grep -cE "^  FAIL" "$LOG")" = "$(grep -cE "^  FAIL (monkey 1000 games|general plans a) .*in [0-9]+ ?ms" "$LOG")" ]; then
		echo "test: only stopwatch facts failed beside the others; timed again alone:"
		mkdir -p "$D/alone"
		again=0
		for t in test_properties:monkey test_ai:general; do
			grep -qE "^  FAIL ${t#*:} " "$LOG" || continue
			XDG_DATA_HOME="$D/alone" "$GODOT" --headless --path "$ROOT" --script res://tools/test_one.gd -- "tests/${t%%:*}.gd" >"$D/alone.txt" 2>&1 || true
			grep -E "(monkey 1000 games|general plans a) .*in [0-9]+ ?ms" "$D/alone.txt"
			grep -qE "^ok .*failed=0" "$D/alone.txt" && ! grep -q "SCRIPT ERROR" "$D/alone.txt" || again=1
		done
		if [ $again = 0 ]; then
			p=$((p + f))
			f=0
		fi
	fi
	if [ "$done_n" != "$N" ] || [ "$f" != 0 ] || grep -q "SCRIPT ERROR" "$LOG"; then
		echo "CONCURRENT FAIL  passed=$p  failed=$f  (shards finished: $done_n of $N)"
		exit 1
	fi
	echo "CONCURRENT ok  passed=$p  failed=0  ($N shards, $JOBS at once)"
	exit 0
fi
rc=0
"$GODOT" --headless --path "$ROOT" --script res://tests/runner.gd 2>&1 | tee "$LOG" || rc=$?
if grep -q "SCRIPT ERROR" "$LOG"; then
	echo "test: FAIL  a SCRIPT ERROR above (the passed/failed count doesn't see it):"
	grep -A1 "SCRIPT ERROR" "$LOG" | head -8 | sed 's/^/        /'
	exit 1
fi
grep -q "CONCURRENT ok" "$LOG" || exit 1
exit $rc
