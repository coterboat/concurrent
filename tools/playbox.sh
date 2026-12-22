#!/bin/bash
# A box for a fresh player (v2.9.3, the release-candidate run): the exported Linux game on a screen of its own
# (Xvfb, 1696×1060: the game opens its window at 85% of the screen, so it plays at 1440×900 in the middle of it), a user folder of its own, and a hand on it through screenshots, clicks and keys, so someone who
# never read the source can play the build as a player does. Linux only (Xvfb, xdotool, ImageMagick's import).
#   tools/playbox.sh start NAME [BUILD]   the game opens on a fresh user folder (BUILD: build/linux/CONCURRENT.x86_64)
#   tools/playbox.sh shot NAME [LABEL]    a screenshot, numbered in the box's shots folder; prints its path
#   tools/playbox.sh click NAME X Y       a left click at X,Y on the 1696×1060 screen, as in the screenshot (rclick for the right button)
#   tools/playbox.sh drag NAME X1 Y1 X2 Y2
#   tools/playbox.sh scroll NAME X Y up|down [N]
#   tools/playbox.sh key NAME KEY         an xdotool key name: Escape, Return, space, Tab, F11, ctrl+z…
#   tools/playbox.sh type NAME TEXT
#   tools/playbox.sh move NAME X Y        the pointer only (for a tooltip)
#   tools/playbox.sh wait NAME SECS       let the game run (at most 120 s a call)
#   tools/playbox.sh alive NAME           is the game still running? (and the log's last errors)
#   tools/playbox.sh stop NAME            the game and its screen closed (the user folder is kept)
# The box lives in $PLAYBOX_ROOT/NAME (default /tmp/playbox/NAME): shots/, user/ (the game's user folder, so its
# saves and kept wars), game.log. It never touches anyone's own settings or saves. The game is run as a player runs
# it, with its own settings: on a box without a sound card Godot plays to its dummy driver, so it is silent.
set -u
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
PB="${PLAYBOX_ROOT:-/tmp/playbox}"
cmd="${1:-}"; name="${2:-}"
[ -n "$cmd" ] && [ -n "$name" ] || { sed -n 2,18p "$0"; exit 2; }
box="$PB/$name"
disp_of() { cat "$box/display" 2>/dev/null; }

case "$cmd" in
	start)
		build="${3:-$ROOT/build/linux/CONCURRENT.x86_64}"
		[ -x "$build" ] || { echo "no build at $build (./scripts/export.sh linux)"; exit 1; }
		[ -e "$box/pid" ] && kill -0 "$(cat "$box/pid")" 2>/dev/null && { echo "$name is already running"; exit 1; }
		mkdir -p "$box/shots" "$box/user"
		## v2.9.4: the X server picks a free display itself and says which (-displayfd). Two boxes started at the same
		## moment both found :90 free and shared one game (12-17: two players drove one war without knowing it)
		rm -f "$box/displayfd"
		Xvfb -displayfd 3 -screen 0 1696x1060x24 -nolisten tcp 3>"$box/displayfd" >"$box/xvfb.log" 2>&1 &
		echo $! >"$box/xpid"
		n=""
		for _ in $(seq 100); do n="$(tr -dc 0-9 <"$box/displayfd" 2>/dev/null)"; [ -n "$n" ] && break; sleep 0.1; done
		[ -n "$n" ] || { echo "Xvfb never said its display (see $box/xvfb.log)"; exit 1; }
		echo ":$n" >"$box/display"
		for _ in $(seq 50); do [ -e "/tmp/.X11-unix/X$n" ] && break; sleep 0.1; done
		DISPLAY=":$n" XDG_DATA_HOME="$box/user" nohup "$build" >"$box/game.log" 2>&1 &
		echo $! >"$box/pid"
		echo "started $name on :$n (user folder $box/user); give it 30-60 s to reach the title"
		;;
	shot)
		label="${3:-}"
		i=$(( $(ls "$box/shots" 2>/dev/null | wc -l) + 1 ))
		f="$box/shots/$(printf '%03d' $i)${label:+_$label}.png"
		DISPLAY="$(disp_of)" import -window root "$f" && echo "$f"
		;;
	click|rclick)
		b=1; [ "$cmd" = rclick ] && b=3
		DISPLAY="$(disp_of)" xdotool mousemove "$3" "$4" sleep 0.15 click $b && echo "clicked $3,$4"
		;;
	drag)
		DISPLAY="$(disp_of)" xdotool mousemove "$3" "$4" sleep 0.1 mousedown 1 sleep 0.2 mousemove "$5" "$6" sleep 0.2 mouseup 1 && echo "dragged"
		;;
	scroll)
		b=4; [ "${5:-up}" = down ] && b=5
		DISPLAY="$(disp_of)" xdotool mousemove "$3" "$4" sleep 0.1 click --repeat "${6:-1}" --delay 120 $b && echo "scrolled ${5:-up}"
		;;
	key)
		DISPLAY="$(disp_of)" xdotool key "$3" && echo "pressed $3"
		;;
	type)
		DISPLAY="$(disp_of)" xdotool type --delay 60 "$3" && echo "typed"
		;;
	move)
		DISPLAY="$(disp_of)" xdotool mousemove "$3" "$4" && echo "moved to $3,$4"
		;;
	wait)
		s="${3:-5}"; [ "$s" -gt 120 ] && s=120
		sleep "$s"; echo "waited $s s"
		;;
	alive)
		if kill -0 "$(cat "$box/pid" 2>/dev/null)" 2>/dev/null; then echo "running"; else echo "NOT running"; fi
		grep -E "SCRIPT ERROR|^ERROR|signal" "$box/game.log" | grep -v -i "alsa\|audio\|status < 0" | tail -5
		;;
	stop)
		kill "$(cat "$box/pid" 2>/dev/null)" 2>/dev/null
		sleep 2
		kill "$(cat "$box/xpid" 2>/dev/null)" 2>/dev/null
		rm -f "$box/pid" "$box/xpid"
		echo "stopped $name"
		;;
	*) sed -n 2,18p "$0"; exit 2 ;;
esac
