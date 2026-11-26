#!/bin/sh
# Windowed screenshot probe: ./scripts/shot.sh board   (PNGs land in $SHOT_DIR, default /tmp)
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
# (v2.7) It goes through probes.sh, so it waits its turn when another session's probe is up; its
# PNGs land in $SHOT_DIR/<name>/, beside the probe's log.
cd "$ROOT" || exit 1
SHOT_DIR="${SHOT_DIR:-/tmp}" exec ./scripts/probes.sh "${1:-board}"
