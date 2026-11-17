#!/bin/sh
# Wait for the playtest bots (the playtester's verdict and the play critic's review) on a push to
# main, pull them, and print what they found: tools/playtest/await_bots.py (--help for the options).
## (on Windows `python3` is the Microsoft Store's stub, which only says to install Python: a Python that
## runs, then, as check.sh and review.sh find it; the bots' loop's --claim and --done failed silently there)
PY=""
for p in python3 python; do
	[ -z "$PY" ] && "$p" -c "" >/dev/null 2>&1 && PY="$p"
done
[ -n "$PY" ] || { echo "await_bots: no Python that runs (python3 or python)"; exit 127; }
exec "$PY" "$(dirname "$0")/../tools/playtest/await_bots.py" "$@"
